// Moderation: nothing happens to an account or a publication without a
// question first, what was published can be read before deciding, a ban can
// be undone, and a list that did not load says so.
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:recipespellbook/l10n/app_localizations.dart';
import 'package:recipespellbook/services/auth_service.dart';
import 'package:recipespellbook/ui/screens/admin/admin_moderation_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _Server {
  final requests = <String>[];
  final bodies = <String, Object?>{};
  bool hasUnban = true;
  bool reportsDown = false;

  static http.Response _json(Object body, [int status = 200]) =>
      http.Response(jsonEncode(body), status, headers: {'content-type': 'application/json'});

  static const _account = {
    'id': 'ar1',
    'reason': 'harassment',
    'note': 'Rude in every note',
    'reported': {'id': 'u1', 'name': 'Rowdy', 'email': null},
    'reporter': {'id': 'u2', 'name': 'Kim'},
  };

  MockClient get client => MockClient((r) async {
        final path = r.url.path;
        final key = '${r.method} $path';
        requests.add(key);
        if (r.body.isNotEmpty) bodies[key] = jsonDecode(r.body);
        if (path == '/v1/admin/publications') {
          return _json({
            'publications': [
              {'id': 'p1', 'title': 'Odd soups', 'publisher': {'id': 'u1', 'name': 'Rowdy'}, 'recipeCount': 1},
            ],
          });
        }
        if (path == '/v1/admin/publications/p1') {
          return _json({
            'id': 'p1',
            'title': 'Odd soups',
            'publisher': {'id': 'u1', 'name': 'Rowdy'},
            'flags': [
              {'reason': 'scan_unavailable'},
            ],
            'recipes': [
              {
                'id': 'r1',
                'title': 'Soup one',
                'ingredients': [
                  {'name': 'nettles', 'amount': '2', 'unit': 'cups'},
                ],
                'steps': [
                  {'instruction': 'Stir it well.'},
                ],
              },
            ],
          });
        }
        if (path == '/v1/admin/account-reports') {
          return _json({
            'reports': [_account],
          });
        }
        if (path == '/v1/admin/reports' && reportsDown) return _json({'error': 'down'}, 500);
        if (path == '/v1/admin/reports' || path == '/v1/admin/flags') {
          return _json({'reports': <Object>[], 'flags': <Object>[]});
        }
        if (path.endsWith('/unban') && !hasUnban) return _json({'error': 'Not found'}, 404);
        if (r.method == 'POST') return _json({'ok': true});
        return _json({}, 404);
      });
}

void main() {
  late _Server server;

  setUp(() {
    server = _Server();
    SharedPreferences.setMockInitialValues({});
    AuthService.instance.debugSetSession(const AuthUser(id: 'boss', email: 'b@example.com', role: 'admin'), 'jwt');
  });
  tearDown(() => AuthService.instance.debugSetSession(null, null));

  Future<void> open(WidgetTester tester, Future<void> Function() body) => http.runWithClient(() async {
        tester.view.physicalSize = const Size(1000, 3000);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        await tester.pumpWidget(const ProviderScope(
          child: MaterialApp(
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: AdminModerationScreen(),
          ),
        ));
        await tester.pumpAndSettle();
        await body();
        // Let a message run out before the tree goes.
        await tester.pump(const Duration(seconds: 8));
        await tester.pumpAndSettle();
      }, () => server.client);

  const resolve = 'POST /v1/admin/account-reports/ar1/resolve';

  testWidgets('a ban asks first and can be called off', (tester) async {
    await open(tester, () async {
      expect(find.text('Rude in every note'), findsWidgets);
      await tester.tap(find.text('Ban').first);
      await tester.pumpAndSettle();
      expect(find.text('Ban Rowdy?'), findsOneWidget);
      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();
      expect(server.requests, isNot(contains(resolve)));

      await tester.tap(find.text('Ban').first);
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(FilledButton, 'Ban').last);
      await tester.pumpAndSettle();
      expect(server.bodies[resolve], {'action': 'ban'});
      expect(find.text('Rowdy is banned'), findsOneWidget);
    });
  });

  testWidgets('a warning asks first', (tester) async {
    await open(tester, () async {
      await tester.tap(find.text('Warn').first);
      await tester.pumpAndSettle();
      expect(server.requests, isNot(contains(resolve)));
      expect(find.text('Warn Rowdy?'), findsOneWidget);
      await tester.tap(find.widgetWithText(FilledButton, 'Warn').last);
      await tester.pumpAndSettle();
      expect(server.bodies[resolve], {'action': 'warn'});
    });
  });

  testWidgets('a publication is read before it is removed, and removing asks', (tester) async {
    await open(tester, () async {
      await tester.tap(find.text('Open and review').first);
      await tester.pumpAndSettle();
      expect(find.text('Soup one'), findsOneWidget);
      expect(find.text('2 cups nettles'), findsOneWidget);
      expect(find.text('Stir it well.'), findsOneWidget);
      expect(find.textContaining('photos were not checked'), findsOneWidget);

      await tester.tap(find.text('Remove'));
      await tester.pumpAndSettle();
      expect(find.text('Remove "Odd soups"?'), findsOneWidget);
      expect(server.requests, isNot(contains('POST /v1/admin/publications/p1/remove')));
      await tester.tap(find.widgetWithText(FilledButton, 'Remove').last);
      await tester.pumpAndSettle();
      expect(server.requests, contains('POST /v1/admin/publications/p1/remove'));
    });
  });

  testWidgets('a ban is lifted, and an older server is told apart', (tester) async {
    await open(tester, () async {
      await tester.tap(find.text('Lift ban'));
      await tester.pumpAndSettle();
      expect(server.requests, contains('POST /v1/admin/users/u1/unban'));
      expect(find.text('Rowdy can sign in again'), findsOneWidget);
    });
    server.hasUnban = false;
    await tester.pumpWidget(const SizedBox());
    await open(tester, () async {
      await tester.tap(find.text('Lift ban'));
      await tester.pumpAndSettle();
      expect(find.textContaining('Could not lift the ban'), findsOneWidget);
    });
  });

  testWidgets('a list that did not load is not "all clear"', (tester) async {
    server.reportsDown = true;
    await open(tester, () async {
      expect(find.textContaining('could not be loaded'), findsOneWidget);
    });
  });
}
