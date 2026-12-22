// The saved sign-in survives everything except the server saying the token
// is no longer valid: a 5xx, a Cloudflare 52x, a rate limit, an answer that
// is not JSON or a keychain that cannot be read must not sign the user out,
// and startup must not hang on "loading" when the keychain fails.
import 'dart:convert';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:recipespellbook/providers/auth_provider.dart';
import 'package:recipespellbook/services/auth_service.dart';
import 'package:recipespellbook/services/desktop_google_auth.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _channel = MethodChannel('plugins.it_nomads.com/flutter_secure_storage');

/// The keychain as the plugin sees it; [broken] makes every call fail.
final _keychain = <String, String>{};
var _broken = false;

void _installKeychain() {
  TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(_channel, (call) async {
    if (_broken) throw PlatformException(code: 'keychain', message: 'User interaction is not allowed.');
    final args = (call.arguments as Map).cast<String, Object?>();
    final key = args['key'] as String?;
    switch (call.method) {
      case 'read':
        return _keychain[key];
      case 'write':
        _keychain[key!] = args['value'] as String;
        return null;
      case 'delete':
        _keychain.remove(key);
        return null;
      case 'containsKey':
        return _keychain.containsKey(key);
    }
    return null;
  });
}

const _cook = {'id': 'u1', 'email': 'cook@example.com', 'name': 'Cook', 'tier': 'premium'};

void _saveSession() {
  _keychain
    ..['auth_jwt'] = 'jwt'
    ..['auth_user'] = jsonEncode(_cook)
    ..['auth_provider'] = 'google';
}

MockClient _server(int status, {String? body}) => MockClient(
      (_) async => http.Response(body ?? jsonEncode({'user': {..._cook, 'tier': 'family'}}), status),
    );

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    _keychain.clear();
    _broken = false;
    _installKeychain();
    SharedPreferences.setMockInitialValues({});
    AuthService.confirmAfter = Duration.zero;
    AuthService.instance.debugSetSession(null, null);
  });

  tearDown(() => AuthService.instance.debugSetSession(null, null));

  test('the server confirming the token signs in with the fresh account', () async {
    _saveSession();
    final state = await http.runWithClient(AuthService.instance.initialize, () => _server(200));

    expect(state.isSignedIn, isTrue);
    expect(state.user?.tier, 'family');
    expect(jsonDecode(_keychain['auth_user']!)['tier'], 'family');
  });

  test('an account whose role the server leaves out keeps the one it had', () async {
    _keychain
      ..['auth_jwt'] = 'jwt'
      ..['auth_user'] = jsonEncode({..._cook, 'role': 'admin'});
    final kept = await http.runWithClient(AuthService.instance.initialize, () => _server(200));
    expect(kept.user?.isAdmin, isTrue);

    // What the server does say always wins.
    final demoted = await http.runWithClient(
      AuthService.instance.initialize,
      () => _server(200, body: jsonEncode({'user': {..._cook, 'role': 'user'}})),
    );
    expect(demoted.user?.isAdmin, isFalse);
  });

  test('a JSON 401 ends the session and forgets it', () async {
    _saveSession();
    final state = await http.runWithClient(AuthService.instance.initialize, () => _server(401, body: '{}'));

    expect(state.isSignedIn, isFalse);
    expect(_keychain.containsKey('auth_jwt'), isFalse);
    expect(_keychain.containsKey('auth_user'), isFalse);
  });

  test('a server in trouble that takes the token on the second try keeps it', () async {
    _saveSession();
    var calls = 0;
    final state = await http.runWithClient(
      AuthService.instance.initialize,
      () => MockClient((_) async => calls++ == 0
          ? http.Response('{"error":"Invalid token"}', 401)
          : http.Response(jsonEncode({'user': _cook}), 200)),
    );
    expect(state.isSignedIn, isTrue);
    expect(_keychain['auth_jwt'], 'jwt');
  });

  test('a session the server ended is said once at start, and again when it ends while the app runs', () async {
    _saveSession();
    await http.runWithClient(AuthService.instance.initialize, () => _server(401, body: '{}'));
    expect(AuthService.instance.sessionJustEnded, isTrue);
    final next = await http.runWithClient(AuthService.instance.initialize, () => _server(401, body: '{}'));
    expect(next.isSignedIn, isFalse);
    expect(AuthService.instance.sessionJustEnded, isFalse);

    AuthService.instance.debugSetSession(const AuthUser(id: 'u1', email: 'cook@example.com'), 'jwt');
    final container = ProviderContainer();
    addTearDown(container.dispose);
    container.read(authProvider.notifier);
    await http.runWithClient(() async {
      await AuthService.instance.get('/v1/sync/pull');
      for (var i = 0; i < 50 && AuthService.instance.isSignedIn; i++) {
        await Future<void>.delayed(const Duration(milliseconds: 5));
      }
    }, () => _server(401, body: '{}'));
    expect(AuthService.instance.isSignedIn, isFalse);
    expect(container.read(authProvider).error, AuthError.sessionEnded);
  });

  test('signing out everywhere keeps this device signed in with the new token', () async {
    AuthService.instance.debugSetSession(const AuthUser(id: 'u1', email: 'cook@example.com'), 'jwt');
    final requests = <String>[];
    await http.runWithClient(() async {
      expect(await AuthService.instance.signOutEverywhere(), isTrue);
    }, () => MockClient((r) async {
          requests.add('${r.method} ${r.url.path}');
          return http.Response('{"token":"jwt_new"}', 200);
        }));
    expect(requests, ['POST /v1/auth/sign-out-all']);
    expect(AuthService.instance.currentJwt, 'jwt_new');
    expect(_keychain['auth_jwt'], 'jwt_new');
    // An older server does not know it.
    await http.runWithClient(() async {
      expect(await AuthService.instance.signOutEverywhere(), isFalse);
    }, () => _server(404, body: '{"error":"Not found"}'));
    expect(AuthService.instance.currentJwt, 'jwt_new');
  });

  test('a non-JSON 401 (proxy/WAF) keeps the saved session', () async {
    _saveSession();
    final state = await http.runWithClient(
      AuthService.instance.initialize,
      () => _server(401, body: '<html>Unauthorized</html>'),
    );

    expect(state.isSignedIn, isTrue);
    expect(_keychain['auth_jwt'], 'jwt');
  });

  test('a renewed token from /me is persisted', () async {
    _saveSession();
    final state = await http.runWithClient(
      AuthService.instance.initialize,
      () => _server(200, body: jsonEncode({'user': _cook, 'token': 'jwt_renewed'})),
    );

    expect(state.isSignedIn, isTrue);
    expect(state.jwt, 'jwt_renewed');
    expect(_keychain['auth_jwt'], 'jwt_renewed');
  });

  for (final status in [403, 500, 502, 503, 520, 522, 429, 404]) {
    test('a $status keeps the saved session', () async {
      _saveSession();
      final state = await http.runWithClient(
        AuthService.instance.initialize,
        () => _server(status, body: '<html>Bad gateway</html>'),
      );

      expect(state.isSignedIn, isTrue);
      expect(state.user?.name, 'Cook');
      expect(state.user?.tier, 'premium', reason: 'the saved account, not a guess');
      expect(_keychain['auth_jwt'], 'jwt');
    });
  }

  test('a 200 that is not the account keeps the saved session', () async {
    _saveSession();
    final state = await http.runWithClient(
      AuthService.instance.initialize,
      () => _server(200, body: '<html>Checking your browser</html>'),
    );

    expect(state.isSignedIn, isTrue);
    expect(_keychain['auth_jwt'], 'jwt');
  });

  test('offline keeps the saved session', () async {
    _saveSession();
    final state = await http.runWithClient(
      AuthService.instance.initialize,
      () => MockClient((_) async => throw http.ClientException('Connection refused')),
    );

    expect(state.isSignedIn, isTrue);
    expect(_keychain['auth_jwt'], 'jwt');
  });

  test('a keychain that cannot be read starts signed out without throwing', () async {
    _saveSession();
    _broken = true;
    final state = await http.runWithClient(AuthService.instance.initialize, () => _server(200));

    expect(state.isSignedIn, isFalse);
    expect(state.isLoading, isFalse);
    _broken = false;
    expect(_keychain['auth_jwt'], 'jwt', reason: 'it may read on the next start');
  });

  test('a keychain that refuses writes keeps a confirmed session', () async {
    _saveSession();
    final state = await http.runWithClient(() async {
      // Reads work, writes fail (a macOS prompt that was denied).
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(_channel, (call) async {
        if (call.method == 'read') return _keychain[(call.arguments as Map)['key']];
        throw PlatformException(code: 'keychain', message: 'denied');
      });
      return AuthService.instance.initialize();
    }, () => _server(200));

    expect(state.isSignedIn, isTrue);
    expect(AuthService.instance.isSignedIn, isTrue);
  });

  test('saving the last account never throws', () async {
    _broken = true;
    await AuthService.instance.saveLastBoundUserId('u1');
    expect(await AuthService.instance.getLastBoundUserId(), isNull);
  });

  test('startup settles on signed out when the keychain fails', () async {
    _saveSession();
    _broken = true;
    final container = ProviderContainer();
    addTearDown(container.dispose);

    await http.runWithClient(() => container.read(authProvider.notifier).initialize(), () => _server(200));

    final state = container.read(authProvider);
    expect(state.isLoading, isFalse);
    expect(state.isSignedIn, isFalse);
  });

  test('the session is checked with the server once at startup, however many ask', () async {
    _saveSession();
    final container = ProviderContainer();
    addTearDown(container.dispose);
    var checks = 0;
    // A token the server no longer takes: the check is easy to count, and
    // the session ends without push or store sign-ins following it.
    final server = MockClient((request) async {
      if (request.url.path.endsWith('/v1/auth/me')) checks++;
      return http.Response('{"error":"Token expired"}', 401);
    });

    await http.runWithClient(() async {
      // main.dart starts it; the app shell waits for it, then again later.
      final notifier = container.read(authProvider.notifier);
      await Future.wait([notifier.initialize(), notifier.initialize()]);
      await notifier.initialize();
    }, () => server);

    expect(checks, 2, reason: 'a refusal is checked once more, whoever asks');
    final state = container.read(authProvider);
    expect((state.isLoading, state.isSignedIn), (false, false));
  });

  test('a refused sign-in gives a code, not the server text', () async {
    final state = await http.runWithClient(
      () => AuthService.instance.restoreFromTransfer(token: 'old', userId: 'u1'),
      () => _server(401, body: '{"error":"Token expired"}'),
    );
    expect(state.error, AuthError.transferExpired);

    final offline = await http.runWithClient(
      () => AuthService.instance.restoreFromTransfer(token: 'old', userId: 'u1'),
      () => MockClient((_) async => throw http.ClientException('Connection refused')),
    );
    expect(offline.error, AuthError.network);
  });

  group('desktop Google sign-in', () {
    tearDown(() => DesktopGoogleAuth.openBrowser = (_) async => true);

    test('Cancel stops waiting for the browser at once', () async {
      DesktopGoogleAuth.openBrowser = (_) async => true;
      final signIn = DesktopGoogleAuth.signIn(clientId: 'client');
      while (!DesktopGoogleAuth.isWaiting) {
        await Future<void>.delayed(const Duration(milliseconds: 5));
      }

      await DesktopGoogleAuth.cancel();

      expect(await signIn.timeout(const Duration(seconds: 5)), isNull);
      expect(DesktopGoogleAuth.isWaiting, isFalse);
    });

    test('waits minutes, not five of them', () {
      expect(DesktopGoogleAuth.timeout, lessThan(const Duration(minutes: 5)));
    });

    test('a browser that cannot be opened ends the sign-in', () async {
      DesktopGoogleAuth.openBrowser = (_) async => false;
      expect(await DesktopGoogleAuth.signIn(clientId: 'client'), isNull);
      expect(DesktopGoogleAuth.isWaiting, isFalse);
    });

    test('stray requests like /favicon.ico do not abort sign-in', () async {
      addTearDown(DesktopGoogleAuth.cancel);
      late Uri capturedAuthUrl;
      DesktopGoogleAuth.openBrowser = (url) async {
        capturedAuthUrl = url;
        return true;
      };

      final signIn = DesktopGoogleAuth.signIn(clientId: 'client');
      while (!DesktopGoogleAuth.isWaiting) {
        await Future<void>.delayed(const Duration(milliseconds: 5));
      }

      final redirectUri = Uri.parse(capturedAuthUrl.queryParameters['redirect_uri']!);
      final state = capturedAuthUrl.queryParameters['state']!;

      await HttpOverrides.runWithHttpOverrides(() async {
        // Browser fetches /favicon.ico before the OAuth redirect arrives.
        final faviconResp = await http.get(redirectUri.replace(path: '/favicon.ico'));
        expect(faviconResp.statusCode, 404);
        expect(DesktopGoogleAuth.isWaiting, isTrue);

        // Now send the actual OAuth callback.
        final callbackResp = await http.get(redirectUri.replace(queryParameters: {
          'state': state,
          'code': 'test_auth_code',
        }));
        expect(callbackResp.statusCode, 200);
      }, _RealHttpOverrides());

      final result = await signIn.timeout(const Duration(seconds: 5));
      expect(result, isNotNull);
      expect(result!.code, 'test_auth_code');
      expect(DesktopGoogleAuth.isWaiting, isFalse);
    });
  });

  group('AuthUser', () {
    test('initials handles extra spaces, empty names, and blank fields', () {
      expect(const AuthUser(id: '1', email: 'a@b.com', name: 'Jane Doe').initials, 'JD');
      expect(const AuthUser(id: '1', email: 'a@b.com', name: '  Jane   Doe  ').initials, 'JD');
      expect(const AuthUser(id: '1', email: 'a@b.com', name: '   ').initials, 'A');
      expect(const AuthUser(id: '1', email: 'a@b.com', name: '').initials, 'A');
      expect(const AuthUser(id: '1', email: '').initials, '?');
    });

    test('toJson preserves role across round-trip', () {
      const admin = AuthUser(id: '1', email: 'admin@b.com', role: 'admin');
      final restored = AuthUser.fromJson(admin.toJson());
      expect(restored.role, 'admin');
      expect(restored.isAdmin, isTrue);
    });
  });
}

class _RealHttpOverrides extends HttpOverrides {}
