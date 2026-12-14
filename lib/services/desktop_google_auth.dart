import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:crypto/crypto.dart';
import 'package:flutter/foundation.dart';
import 'package:url_launcher/url_launcher.dart';

/// Result of the desktop Google OAuth flow.
/// Contains the auth code + PKCE verifier for server-side token exchange.
class DesktopGoogleAuthResult {
  final String code;
  final String codeVerifier;
  final String redirectUri;

  const DesktopGoogleAuthResult({
    required this.code,
    required this.codeVerifier,
    required this.redirectUri,
  });
}

/// Desktop Google OAuth sign-in using Authorization Code + PKCE flow.
///
/// Opens the user's default browser for Google sign-in, catches the
/// redirect on a temporary localhost server, and exchanges the auth code
/// for an ID token — which can then be sent to the app's backend.
///
/// No Firebase app, website, or webhook required.
class DesktopGoogleAuth {
  DesktopGoogleAuth._();

  /// How long the app waits for the browser to come back. Enough to pick an
  /// account and pass a second sign-in step; the user can cancel sooner.
  static const timeout = Duration(minutes: 3);

  /// Opens the sign-in page in the browser. A test stands in for it.
  @visibleForTesting
  static Future<bool> Function(Uri url) openBrowser =
      (url) => launchUrl(url, mode: LaunchMode.externalApplication);

  /// The local server of the sign-in in progress, if any.
  static HttpServer? _server;

  /// Whether a sign-in is waiting for the browser.
  static bool get isWaiting => _server != null;

  /// Stops waiting for the browser: closes the local server, so the sign-in
  /// in progress returns null as if it had been cancelled.
  static Future<void> cancel() async {
    final server = _server;
    _server = null;
    await server?.close(force: true);
  }

  /// Perform the full Google OAuth flow on desktop.
  ///
  /// Returns the auth code, code verifier, and redirect URI for
  /// server-side token exchange (secret stays on server).
  /// Returns null if cancelled/failed.
  static Future<DesktopGoogleAuthResult?> signIn({
    required String clientId,
  }) async {
    // A sign-in left waiting is replaced by this one.
    await cancel();

    // ── 1. Generate PKCE code verifier + challenge ──
    final codeVerifier = _generateCodeVerifier();
    final codeChallenge = _generateCodeChallenge(codeVerifier);
    final state = _generateState();

    // ── 2. Start localhost server on a random available port ──
    final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    _server = server;
    final port = server.port;
    final redirectUri = 'http://127.0.0.1:$port';

    debugPrint('[DesktopGoogleAuth] Listening on $redirectUri');

    // ── 3. Build Google OAuth URL ──
    final authUrl = Uri.https('accounts.google.com', '/o/oauth2/v2/auth', {
      'client_id': clientId,
      'redirect_uri': redirectUri,
      'response_type': 'code',
      'scope': 'openid email profile',
      'state': state,
      'code_challenge': codeChallenge,
      'code_challenge_method': 'S256',
      'access_type': 'offline',
      'prompt': 'select_account',
    });

    // ── 4. Open browser ──
    bool launched;
    try {
      launched = await openBrowser(authUrl);
    } catch (e) {
      debugPrint('[DesktopGoogleAuth] Could not open the browser: $e');
      launched = false;
    }
    if (!launched) {
      if (identical(_server, server)) _server = null;
      await server.close();
      debugPrint('[DesktopGoogleAuth] Failed to launch browser');
      return null;
    }

    // ── 5. Wait for the redirect ──
    String? authCode;
    final deadline = DateTime.now().add(timeout);
    final iterator = StreamIterator<HttpRequest>(server);
    try {
      while (true) {
        final remaining = deadline.difference(DateTime.now());
        if (remaining <= Duration.zero) {
          throw TimeoutException('Timed out waiting for redirect', timeout);
        }
        // Cancel closes the server, which ends moveNext() with false.
        final hasNext = await iterator.moveNext().timeout(remaining);
        if (!hasNext) {
          debugPrint('[DesktopGoogleAuth] Cancelled');
          return null;
        }

        final request = iterator.current;
        final uri = request.requestedUri;
        final isCallbackPath = uri.path.isEmpty || uri.path == '/';
        final hasOAuthParams = uri.queryParameters.containsKey('code') ||
            uri.queryParameters.containsKey('error') ||
            uri.queryParameters.containsKey('state');
        if (!isCallbackPath || !hasOAuthParams) {
          request.response.statusCode = HttpStatus.notFound;
          await request.response.close();
          continue;
        }

        final receivedState = uri.queryParameters['state'];
        final error = uri.queryParameters['error'];
        authCode = uri.queryParameters['code'];

        if (error != null) {
          debugPrint('[DesktopGoogleAuth] OAuth error: $error');
          await _sendResponse(request, 'Sign-in was cancelled or failed. You can close this tab.');
          return null;
        }

        if (receivedState != state) {
          debugPrint('[DesktopGoogleAuth] State mismatch - possible CSRF');
          await _sendResponse(request, 'Sign-in failed (state mismatch). Please try again.');
          return null;
        }

        if (authCode == null) {
          debugPrint('[DesktopGoogleAuth] No auth code in redirect');
          await _sendResponse(request, 'Sign-in failed. Please try again.');
          return null;
        }

        // Show success page in browser
        await _sendResponse(request, 'Signed in successfully! You can close this tab and return to Recipe Spellbook.');
        break;
      }
    } on TimeoutException {
      debugPrint('[DesktopGoogleAuth] Timed out waiting for redirect');
      return null;
    } on StateError {
      debugPrint('[DesktopGoogleAuth] Cancelled');
      return null;
    } finally {
      await iterator.cancel();
      if (identical(_server, server)) _server = null;
      await server.close();
    }

    // ── 6. Return auth code + PKCE verifier for server-side exchange ──
    // The server holds the client secret and exchanges with Google.
    debugPrint('[DesktopGoogleAuth] Got auth code, returning for server exchange');
    return DesktopGoogleAuthResult(
      code: authCode,
      codeVerifier: codeVerifier,
      redirectUri: redirectUri,
    );
  }

  // ── Helpers ──

  static Future<void> _sendResponse(HttpRequest request, String message) async {
    request.response
      ..statusCode = 200
      ..headers.contentType = ContentType.html
      ..write('''
<!DOCTYPE html>
<html>
<head>
  <title>Recipe Spellbook</title>
  <style>
    body {
      font-family: -apple-system, BlinkMacSystemFont, 'Segoe UI', Roboto, sans-serif;
      display: flex; justify-content: center; align-items: center;
      min-height: 100vh; margin: 0;
      background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
      color: white;
    }
    .card {
      background: rgba(255,255,255,0.15); backdrop-filter: blur(10px);
      border-radius: 16px; padding: 48px; text-align: center;
      box-shadow: 0 8px 32px rgba(0,0,0,0.2);
    }
    h1 { margin: 0 0 12px; font-size: 24px; }
    p { margin: 0; opacity: 0.9; font-size: 16px; }
  </style>
</head>
<body>
  <div class="card">
    <h1>Recipe Spellbook</h1>
    <p>$message</p>
  </div>
</body>
</html>
''');
    await request.response.close();
  }

  /// Generate a random 128-character code verifier for PKCE.
  static String _generateCodeVerifier() {
    final random = Random.secure();
    final bytes = List<int>.generate(64, (_) => random.nextInt(256));
    return base64UrlEncode(bytes).replaceAll('=', '');
  }

  /// Generate the S256 code challenge from the verifier.
  static String _generateCodeChallenge(String verifier) {
    final bytes = utf8.encode(verifier);
    final digest = sha256.convert(bytes);
    return base64UrlEncode(digest.bytes).replaceAll('=', '');
  }

  /// Random state parameter for CSRF protection.
  static String _generateState() {
    final random = Random.secure();
    final bytes = List<int>.generate(32, (_) => random.nextInt(256));
    return base64UrlEncode(bytes).replaceAll('=', '');
  }
}
