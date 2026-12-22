import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../services/auth_service.dart';
import '../services/collab_service.dart';
import '../services/family_service.dart';
import '../services/notification_service.dart';
import '../services/recipe_translation_service.dart';
import '../services/revenuecat_service.dart';
import '../services/sync_service.dart';
import '../ui/widgets/recipe_image.dart';
import '../utils/platform_utils.dart';

// ════════════════════════════════════════════
//  PROVIDERS
// ════════════════════════════════════════════

/// The main auth state provider. Use this everywhere in the app.
final authProvider = StateNotifierProvider<AuthNotifier, AuthState>((ref) {
  return AuthNotifier(ref);
});

/// Convenience: current user (null if signed out).
final currentUserProvider = Provider<AuthUser?>((ref) {
  return ref.watch(authProvider).user;
});

/// Convenience: whether user is signed in.
final isSignedInProvider = Provider<bool>((ref) {
  return ref.watch(authProvider).isSignedIn;
});

// ════════════════════════════════════════════
//  NOTIFIER
// ════════════════════════════════════════════

class AuthNotifier extends StateNotifier<AuthState> {
  AuthNotifier(Ref ref) : super(const AuthState.initial());

  final _service = AuthService.instance;

  /// The one restore of the session, once it has started.
  Future<void>? _initializing;

  /// Restores the saved session at app startup. Always ends in a settled
  /// state: if restoring fails in a way nobody expected, the app starts
  /// signed out instead of waiting on "loading" for ever.
  ///
  /// It runs once: main.dart starts it and the app shell waits for the same
  /// run, so the session is checked with the server (/v1/auth/me) once per
  /// launch. A call after that returns the same, finished, run.
  Future<void> initialize() => _initializing ??= _initialize();

  Future<void> _initialize() async {
    state = const AuthState.loading();
    try {
      // Web: detect OAuth bridge token in URL fragment (from /app-auth/callback)
      if (kIsWeb) {
        final bridgeResult = await _tryWebBridgeSignIn();
        if (bridgeResult != null && bridgeResult.isSignedIn) {
          await _handleSignInResult(bridgeResult);
          return;
        }
      }

      final result = await _service.initialize();
      state = result;
      if (result.isSignedIn) {
        await _service.saveLastBoundUserId(result.user!.id);
      }
      _syncAuthToServices();
    } catch (e) {
      debugPrint('[Auth] Restoring the session failed: $e');
      if (state.isLoading) state = const AuthState.initial();
    }
  }

  /// Parse URL fragment for OAuth bridge token and sign in.
  /// Returns the new AuthState if successful, null otherwise.
  Future<AuthState?> _tryWebBridgeSignIn() async {
    try {
      final uri = Uri.parse(Uri.base.toString());
      final fragment = uri.fragment;
      if (fragment.isEmpty || !fragment.contains('rsb_jwt=')) return null;

      // Fragment can be either "rsb_jwt=..." (raw query string)
      // or "/?rsb_jwt=..." (hash-based routing with query params)
      Map<String, String> params;
      if (fragment.startsWith('/') || fragment.contains('?')) {
        final fragUri = Uri.parse(fragment);
        params = fragUri.queryParameters;
      } else {
        params = Uri.splitQueryString(fragment);
      }
      final jwt = params['rsb_jwt'];
      final userId = params['rsb_user_id'];
      if (jwt == null || jwt.isEmpty || userId == null || userId.isEmpty) return null;

      final result = await _service.restoreFromTransfer(
        token: jwt,
        userId: userId,
        displayName: params['rsb_name'],
        email: params['rsb_email'],
        avatarUrl: params['rsb_avatar'],
      );
      return result;
    } catch (e) {
      debugPrint('[Auth] Web bridge sign-in failed: $e');
      return null;
    }
  }

  /// Sign in with Google OAuth.
  Future<void> signInWithGoogle() async {
    state = state.copyWith(isLoading: true, error: null);
    debugPrint('[Auth] Starting Google sign-in...');
    final result = await _service.signInWithGoogle();
    debugPrint('[Auth] Result: isSignedIn=${result.isSignedIn}, error=${result.error}');

    if (result.isSignedIn) {
      await _handleSignInResult(result);
    } else if (result.error != null) {
      state = AuthState(error: result.error);
    } else {
      // User cancelled — restore previous state (or stay signed out)
      state = state.copyWith(isLoading: false);
    }
  }

  /// Stop a desktop Google sign-in that is waiting for the browser.
  Future<void> cancelSignIn() => _service.cancelGoogleSignIn();

  /// Sign in with Apple.
  Future<void> signInWithApple() async {
    state = state.copyWith(isLoading: true, error: null);
    final result = await _service.signInWithApple();

    if (result.isSignedIn) {
      await _handleSignInResult(result);
    } else if (result.error != null) {
      state = AuthState(error: result.error);
    } else {
      state = state.copyWith(isLoading: false);
    }
  }

  /// Core sign-in handler — accounts are local, period.
  /// Local data stays on device regardless of which account signs in.
  /// No dialog, no choices, no data deletion.
  Future<void> _handleSignInResult(AuthState result) async {
    final newUserId = result.user!.id;
    final lastBoundUserId = await _service.getLastBoundUserId();

    if (lastBoundUserId != null && lastBoundUserId != newUserId) {
      // Different account — clear sync and cached per-account state so the new
      // account gets a full sync without inheriting the previous account's
      // permissions, family cache, or purchase flags. Local data is NEVER deleted.
      debugPrint('[Auth] Account switch (local data preserved)');
      await _clearAuthFromServices();
      await SyncService.instance.clearLastSyncAt();
    }

    await _completeSignIn(result);
  }

  /// Finish sign-in: save bound user ID, update state, sync services.
  Future<void> _completeSignIn(AuthState result) async {
    await _service.saveLastBoundUserId(result.user!.id);
    state = result;
    _syncAuthToServices();
  }

  /// Sign out and clear all auth state.
  /// Local DB is preserved (local-first: data stays on device).
  Future<void> signOut() async {
    await _service.signOut();
    state = const AuthState.initial();
    await _clearAuthFromServices();
  }

  /// Delete the user's account and sign out.
  Future<bool> deleteAccount() async {
    state = state.copyWith(isLoading: true);
    final success = await _service.deleteAccount();
    if (success) {
      state = const AuthState.initial();
      await _clearAuthFromServices();
    } else {
      state = state.copyWith(isLoading: false, error: AuthError.deleteFailed);
    }
    return success;
  }

  /// Restore auth session from a transfer bundle.
  /// Called when receiver device claims a transfer that includes auth info.
  Future<bool> restoreFromTransfer({
    required String token,
    required String userId,
    String? displayName,
    String? email,
    String? avatarUrl,
  }) async {
    state = state.copyWith(isLoading: true, error: null);
    final result = await _service.restoreFromTransfer(
      token: token,
      userId: userId,
      displayName: displayName,
      email: email,
      avatarUrl: avatarUrl,
    );

    if (result.isSignedIn) {
      // Handle as account switch — clear sync state for new account
      await _handleSignInResult(result);
      return true;
    } else {
      state = state.copyWith(isLoading: false, error: result.error);
      return false;
    }
  }

  /// Update the user's display name and/or avatar URL.
  /// Returns true on success. Updates the auth state with the new user data.
  ///
  /// If [errorCallback] is provided, it will be called with the HTTP status
  /// code and parsed response body on failure (e.g. for name_cooldown).
  Future<bool> updateProfile({
    String? name,
    String? avatarUrl,
    void Function(int statusCode, Map<String, dynamic> body)? errorCallback,
  }) async {
    final updated = await _service.updateProfile(
      name: name,
      avatarUrl: avatarUrl,
      errorCallback: errorCallback,
    );
    if (updated != null) {
      state = state.copyWith(user: updated);
      return true;
    }
    return false;
  }

  /// Take the account as re-read from the server (see
  /// [AuthService.refreshCurrentUser]), for example a new tier after a
  /// Stripe checkout.
  void applyRefreshedUser(AuthUser user) {
    if (!state.isSignedIn || state.user?.id != user.id) return;
    state = state.copyWith(user: user);
  }

  /// Clear any auth error (e.g. after user dismisses error dialog).
  void clearError() {
    state = state.copyWith(error: null);
  }

  // ── Sync JWT to other services ──

  void _syncAuthToServices() {
    final jwt = _service.currentJwt;
    final user = _service.currentUser;
    if (jwt != null) {
      if (supportsFirebaseMessaging) {
        NotificationService.instance.registerOnLogin(jwt);
      }
    }
    if (user != null) {
      // Identify user in RevenueCat first, THEN set backend tier.
      // login() may reset tier to free if RC can't verify purchases,
      // so setTierFromBackend() must come after to override.
      void setTier() {
        final now = _service.currentUser;
        if (now?.id != user.id) return; // signed out or someone else by now
        RevenueCatService.instance.setTierFromBackend(now!.tier);
      }

      RevenueCatService.instance.login(user.id).then((_) => setTier()).catchError((Object e) {
        debugPrint('[Auth] RevenueCat login failed: $e');
        setTier();
      });
    }
  }

  Future<void> _clearAuthFromServices() async {
    if (supportsFirebaseMessaging) {
      NotificationService.instance.clearAuth();
    }
    try {
      await RevenueCatService.instance.logout();
    } catch (e) {
      debugPrint('[Auth] RevenueCat logout failed: $e');
    }
    RevenueCatService.instance.reset();
    await CollabService.instance.reset();
    FamilyService.instance.reset();
    SyncService.instance.reset();
    RecipeImage.clearUrlCache();
    RecipeTranslationService.instance.clearCache();
  }
}

// ════════════════════════════════════════════
//  HELPER: Check if Apple Sign-In is available
// ════════════════════════════════════════════

/// Apple Sign-In is only offered on iOS (see [supportsAppleSignIn]).
/// Everywhere else, only show Google.
bool get isAppleSignInAvailable => supportsAppleSignIn;