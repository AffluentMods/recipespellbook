import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart' show PlatformException;
import 'revenuecat_stub.dart' if (dart.library.io) 'revenuecat_native.dart';
import '../utils/platform_utils.dart' show supportsRevenueCatSdk;

// ════════════════════════════════════════════════════════════════
//  REVENUECAT CONFIG
// ════════════════════════════════════════════════════════════════

/// RevenueCat API keys and configuration.
/// Replace with your actual keys from the RC dashboard.
class RCConfig {
  RCConfig._();

  /// Google Play API key (injected via --dart-define-from-file)
  static const String googleApiKey = String.fromEnvironment('REVENUECAT_GOOGLE_API_KEY');

  /// Apple App Store API key (injected via --dart-define-from-file)
  static const String appleApiKey = String.fromEnvironment('REVENUECAT_APPLE_API_KEY');

  /// Entitlement identifiers (must match RC dashboard)
  static const String premiumEntitlement = 'premium';
  static const String familyEntitlement = 'cloud_sync_family';

  /// Offering identifier
  static const String defaultOfferingId = 'default';

  /// Product identifiers — both are one-time lifetime purchases.
  /// Premium: $6.99 — single user, cloud sync included.
  /// Family:  $19.99 — family sharing, cloud sync included.
  static const String premiumLifetimeId = 'rs_premium_lifetime';
  static const String familyLifetimeId = 'rs_family_lifetime';

  // — Stripe Payment Links (for web/desktop checkout) —
  // Two separate hosted Stripe Checkout links, one per product.
  // Append ?client_reference_id=USER_ID so the backend webhook can match
  // the purchase to the logged-in user.
  static const String stripePremiumUrl = String.fromEnvironment(
    'STRIPE_PREMIUM_URL',
    defaultValue: '',
  );
  static const String stripeFamilyUrl = String.fromEnvironment(
    'STRIPE_FAMILY_URL',
    defaultValue: '',
  );

  /// Whether Stripe checkout links are configured.
  static bool get hasWebPurchaseLink =>
      stripePremiumUrl.isNotEmpty && stripeFamilyUrl.isNotEmpty;

  /// Get the right Stripe checkout link for a given plan.
  /// planIndex: 0 = Premium, 1 = Family
  static String webPurchaseLinkForPlan(int planIndex) {
    return planIndex == 0 ? stripePremiumUrl : stripeFamilyUrl;
  }
}

// ════════════════════════════════════════════════════════════════
//  SUBSCRIPTION TIERS
// ════════════════════════════════════════════════════════════════

/// Tiers ordered from lowest to highest. Gate checks use index comparison:
///   `tier.index >= requiredTier.index`
enum SubscriptionTier {
  free,
  premium,   // $6.99 one-time — single user, cloud sync included
  family;    // $19.99 one-time — family sharing, cloud sync included

  // Keep old names as aliases so backend strings still resolve
  static const cloudSync = premium;
  static const cloudSyncFamily = family;
  static const creator = family;

  String get displayName {
    switch (this) {
      case free:
        return 'Free';
      case premium:
        return 'Premium';
      case family:
        return 'Family';
    }
  }

  /// Maximum photo/image storage in bytes for this tier.
  int get maxStorageBytes {
    switch (this) {
      case free:
        return 50 * 1024 * 1024; // 50 MB
      case premium:
        return 2 * 1024 * 1024 * 1024; // 2 GB
      case family:
        return 5 * 1024 * 1024 * 1024; // 5 GB
    }
  }

  String get storageLabel {
    switch (this) {
      case free:
        return '50 MB';
      case premium:
        return '2 GB';
      case family:
        return '5 GB';
    }
  }

  /// Whether this tier includes cloud sync capability.
  bool get hasCloudSync => this != SubscriptionTier.free;

  /// Whether this tier includes paid family/sharing features (shared cookbooks,
  /// recipes, meal plans). Any paid tier grants these now that there is a single
  /// plan — the legacy `family` tier is grandfathered in. (Shared shopping lists
  /// are free and gated separately via GatedFeature.sharedLists.)
  bool get hasSharing => this != SubscriptionTier.free;

  /// Map a backend tier string (from User.tier) to the enum.
  static SubscriptionTier fromBackendString(String? tier) {
    switch (tier?.toLowerCase()) {
      case 'premium':
      case 'cloudsync':
        return SubscriptionTier.premium;
      case 'family':
      case 'cloudsyncfamily':
        return SubscriptionTier.family;
      case 'creator':
      case 'admin':
        return SubscriptionTier.family;
      default:
        return SubscriptionTier.free;
    }
  }

  /// RevenueCat entitlement identifier for this tier.
  String get entitlementId {
    switch (this) {
      case free:
        return '';
      case premium:
        return RCConfig.premiumEntitlement;
      case family:
        return RCConfig.familyEntitlement;
    }
  }
}

// ════════════════════════════════════════════════════════════════
//  OFFERING INFO (for custom paywall)
// ════════════════════════════════════════════════════════════════

/// A simplified package for display in your custom paywall.
class RCPackageInfo {
  final String identifier;
  final String title;
  final String priceString;
  final String? introPrice;
  final String? period;
  final Package rcPackage; // The actual RC Package for purchasing

  const RCPackageInfo({
    required this.identifier,
    required this.title,
    required this.priceString,
    this.introPrice,
    this.period,
    required this.rcPackage,
  });
}

/// Why a store call failed, for a message in plain words.
enum StoreError {
  /// The payment waits for approval (a parent, a cash payment, the bank).
  pending,

  /// The store or RevenueCat could not be reached.
  network,

  /// Purchases are turned off on this device or for this person.
  notAllowed,

  /// The product is not for sale here right now.
  unavailable,

  /// The purchase belongs to another account.
  otherAccount,

  /// Another purchase is still going on.
  busy,

  /// Anything else.
  other,
}

// ════════════════════════════════════════════════════════════════
//  REVENUECAT SERVICE
// ════════════════════════════════════════════════════════════════

class RevenueCatService {
  RevenueCatService._();
  static final instance = RevenueCatService._();

  bool _initialized = false;
  SubscriptionTier _currentTier = SubscriptionTier.free;

  /// What the store says (RevenueCat), and what the account on the server
  /// says (a Stripe purchase, a tier granted by the server). The tier in use
  /// is the higher of the two, so neither can take away what the other gave.
  SubscriptionTier _storeTier = SubscriptionTier.free;
  SubscriptionTier _backendTier = SubscriptionTier.free;
  bool _isCancelled = false;
  DateTime? _expirationDate;
  final _listeners = <void Function(SubscriptionTier)>[];

  /// The account signed in to the app, and the one the store SDK works for
  /// (null: nobody). While they differ, or a switch is under way, what the
  /// SDK reports by itself belongs to someone else and is left out.
  String? _account;
  String? _sdkAccount;
  int _switching = 0;

  bool get _reportsThisAccount => _switching == 0 && _sdkAccount == _account;

  SubscriptionTier get currentTier => _currentTier;

  /// The tier the store's purchases alone give (free without the SDK).
  SubscriptionTier get storeTier => _storeTier;
  bool get isCancelled => _isCancelled;
  DateTime? get expirationDate => _expirationDate;
  bool get isInitialized => _initialized;

  void addListener(void Function(SubscriptionTier) listener) =>
      _listeners.add(listener);

  void removeListener(void Function(SubscriptionTier) listener) =>
      _listeners.remove(listener);

  void _notifyListeners() {
    for (final l in _listeners) {
      l(_currentTier);
    }
  }

  // ── Lifecycle ──

  /// Initialize RevenueCat SDK. Call once at app start after auth.
  Future<void> initialize({String? userId}) async {
    if (_initialized) return;

    if (!supportsRevenueCatSdk) {
      // Desktop/web: skip SDK initialization.
      // Subscription status comes from backend via setTierFromBackend().
      _initialized = true;
      debugPrint('[RevenueCat] Desktop/web mode — using backend-only tier validation');
      return;
    }

    try {
      final apiKey = defaultTargetPlatform == TargetPlatform.android
          ? RCConfig.googleApiKey
          : RCConfig.appleApiKey;

      // These keys come from --dart-define (see RCConfig). A build that forgot
      // `--dart-define-from-file=.env` leaves the key empty, and passing an
      // empty key to Purchases.configure crashes NATIVELY on iOS (a precondition
      // failure) — which this Dart try/catch cannot catch. Guard it so a
      // mis-built binary degrades to free mode instead of crashing on launch.
      if (apiKey.isEmpty) {
        _initialized = true; // don't retry; run in free mode
        debugPrint('[RevenueCat] API key missing for this platform — build '
            'without --dart-define-from-file=.env? Skipping SDK init (free mode).');
        return;
      }

      final config = PurchasesConfiguration(apiKey);

      if (userId != null) {
        config.appUserID = userId;
      }

      await Purchases.configure(config);
      _account = userId;
      _sdkAccount = userId;

      // Listen for customer info changes
      Purchases.addCustomerInfoUpdateListener(_onCustomerInfoUpdated);

      _initialized = true;
      debugPrint('[RevenueCat] Initialized (signed in: ${userId != null})');

      // Sync initial state
      await refreshStatus();
    } catch (e) {
      debugPrint('[RevenueCat] Init failed: $e');
      // Gracefully degrade — app works in free mode
    }
  }

  /// Refresh subscription status from RevenueCat.
  Future<void> refreshStatus() async {
    if (!supportsRevenueCatSdk) return;
    // The last sign-in did not reach the store: that comes first.
    final account = _account;
    if (account != null && _sdkAccount != account) return login(account);
    try {
      final info = await Purchases.getCustomerInfo();
      _syncFrom(info, account);
    } catch (e) {
      debugPrint('[RevenueCat] Refresh failed: $e');
    }
  }

  /// Identify user in RevenueCat (call after sign-in).
  Future<void> login(String userId) async {
    if (_account != null && _account != userId) {
      // The person before had this one; it says nothing about the next.
      _storeTier = SubscriptionTier.free;
      _resolveTier();
    }
    _account = userId;
    if (!_initialized || !supportsRevenueCatSdk) return;
    _switching++;
    CustomerInfo? info;
    try {
      info = (await Purchases.logIn(userId)).customerInfo;
      _sdkAccount = userId;
      debugPrint('[RevenueCat] Logged in');
    } catch (e) {
      debugPrint('[RevenueCat] Login failed: $e');
    } finally {
      _switching--;
    }
    if (info != null) _syncFrom(info, userId);
  }

  /// Log out of RevenueCat (call on sign-out). Creates anonymous user.
  Future<void> logout() async {
    _account = null;
    if (!_initialized || !supportsRevenueCatSdk) return;
    _switching++;
    CustomerInfo? info;
    try {
      info = await Purchases.logOut();
      _sdkAccount = null;
      debugPrint('[RevenueCat] Logged out');
    } catch (e) {
      debugPrint('[RevenueCat] Logout failed: $e');
    } finally {
      _switching--;
    }
    if (info != null) _syncFrom(info, null);
  }

  /// Update tier from the backend user profile. The backend tier is a
  /// FLOOR next to the store's: it can UPGRADE the tier (e.g. a web purchase
  /// the store SDK can't see) but never takes away a purchase RevenueCat
  /// verified from the store, and a later store update (Restore, a late
  /// customer-info event) never takes away the backend's. Take the higher.
  void setTierFromBackend(String? backendTier) {
    _backendTier = SubscriptionTier.fromBackendString(backendTier);
    _resolveTier();
  }

  /// The tier in use: the higher of the store's and the backend's.
  void _resolveTier() {
    final resolved = _backendTier.index > _storeTier.index ? _backendTier : _storeTier;
    if (resolved != _currentTier) {
      debugPrint('[RevenueCat] Tier: store=$_storeTier backend=$_backendTier, now $resolved');
      _currentTier = resolved;
      _notifyListeners();
    }
  }

  /// Test hook: what the store reports (RevenueCat's customer-info JSON), as
  /// a customer-info update would.
  @visibleForTesting
  void debugSyncFromCustomerInfo(Map<String, dynamic> json) => _syncFromCustomerInfo(CustomerInfo.fromJson(json));

  /// Manually set tier (for testing only).
  @visibleForTesting
  void setTier(SubscriptionTier tier) {
    if (tier != _currentTier) {
      _currentTier = tier;
      _notifyListeners();
    }
  }

  /// Reset to free tier.
  void reset() {
    _currentTier = SubscriptionTier.free;
    _storeTier = SubscriptionTier.free;
    _backendTier = SubscriptionTier.free;
    _isCancelled = false;
    _expirationDate = null;
    _notifyListeners();
    debugPrint('[RevenueCat] Reset to free tier');
  }

  // ── Purchases ──

  /// Get available offerings (raw RC object — use .current for default offering).
  Future<Offerings?> getOfferings() async {
    if (!_initialized || !supportsRevenueCatSdk) return null;

    try {
      return await Purchases.getOfferings();
    } catch (e) {
      debugPrint('[RevenueCat] getOfferings failed: $e');
      return null;
    }
  }

  /// Convenience: get packages from the current/default offering.
  Future<List<RCPackageInfo>> getPackages() async {
    if (!supportsRevenueCatSdk) return [];
    final offerings = await getOfferings();
    final current = offerings?.current;
    if (current == null) return [];

    return current.availablePackages.map((pkg) {
      final product = pkg.storeProduct;
      return RCPackageInfo(
        identifier: pkg.identifier,
        title: product.title,
        priceString: product.priceString,
        introPrice: product.introductoryPrice?.priceString,
        period: _packagePeriod(pkg.packageType),
        rcPackage: pkg,
      );
    }).toList();
  }

  /// Purchase a specific package. Null when the store sheet was closed, or
  /// when someone else signed in meanwhile (the purchase stays with the
  /// account that made it). Throws what the store threw; see [errorKind].
  Future<SubscriptionTier?> purchasePackage(Package package) async {
    if (!supportsRevenueCatSdk) return null;
    final account = _account;
    if (account != null && _sdkAccount != account) {
      // The store would book the purchase on someone else: sign in there first.
      await login(account);
      if (_sdkAccount != account || _account != account) throw PurchasesErrorCode.networkError;
    }
    try {
      // purchases_flutter 9+ returns a PurchaseResult (customerInfo +
      // storeTransaction) instead of a bare CustomerInfo.
      final result = await Purchases.purchasePackage(package);
      return _syncFrom(result.customerInfo, account) ? _currentTier : null;
    } catch (e) {
      // The platform throws a typed PurchasesErrorCode on some versions and a
      // PlatformException (whose text carries the readable code) on others —
      // handle both without importing PlatformException into this shared file.
      final msg = e.toString();
      final code = _codeOf(e);
      final cancelled = code == PurchasesErrorCode.purchaseCancelledError ||
          msg.contains('PurchaseCancelled') ||
          msg.contains('userCancelled: true');
      if (cancelled) {
        debugPrint('[RevenueCat] Purchase cancelled');
        return null;
      }
      final alreadyOwned = code == PurchasesErrorCode.productAlreadyPurchasedError ||
          msg.contains('ProductAlreadyPurchased') ||
          msg.contains('already active for the user');
      if (alreadyOwned) {
        // They already own it (reinstall / restored device / entitlement not
        // yet synced) — recover the purchase instead of surfacing an error.
        debugPrint('[RevenueCat] Product already owned — restoring');
        return await restorePurchases();
      }
      rethrow;
    }
  }

  /// Show the RevenueCat native paywall.
  Future<PaywallResult> presentPaywall({Offering? offering}) async {
    if (!supportsRevenueCatSdk) return PaywallResult.cancelled;
    return await RevenueCatUI.presentPaywall(offering: offering);
  }

  /// Show the RevenueCat customer center (manage subscriptions).
  Future<void> presentCustomerCenter() async {
    if (!supportsRevenueCatSdk) return;
    try {
      await RevenueCatUI.presentCustomerCenter();
    } catch (e) {
      debugPrint('[RevenueCat] Customer center failed: $e');
    }
  }

  /// Check whether the user is eligible for a free trial / introductory offer.
  /// Returns true if eligible for any of the given product IDs.
  Future<bool> checkTrialEligibility(List<String> productIds) async {
    if (!_initialized || !supportsRevenueCatSdk) return false;
    try {
      final result = await Purchases.checkTrialOrIntroductoryPriceEligibility(productIds);
      return result.values.any(
        (e) => e.status == IntroEligibilityStatus.introEligibilityStatusEligible ||
               e.status == IntroEligibilityStatus.introEligibilityStatusUnknown,
      );
    } catch (e) {
      debugPrint('[RevenueCat] Trial eligibility check failed: $e');
      // Assume eligible on error — better UX than hiding the trial text
      return true;
    }
  }

  /// Restore previous purchases. Returns the tier in use afterwards. Throws
  /// when the store could not be asked, so the caller can say so instead of
  /// "no purchases found" (see [isNetworkError]).
  Future<SubscriptionTier> restorePurchases() async {
    if (!supportsRevenueCatSdk) return _currentTier;
    final account = _account;
    try {
      final info = await Purchases.restorePurchases();
      _syncFrom(info, account);
      return _currentTier;
    } catch (e) {
      debugPrint('[RevenueCat] Restore failed: $e');
      rethrow;
    }
  }

  /// RevenueCat's code for [e]; null when it is not one of its errors.
  static PurchasesErrorCode? _codeOf(Object e) {
    if (e is PurchasesErrorCode) return e;
    if (e is! PlatformException) return null;
    try {
      return PurchasesErrorHelper.getErrorCode(e);
    } catch (_) {
      return null; // not a numeric RevenueCat code
    }
  }

  /// What went wrong in a store call.
  static StoreError errorKind(Object e) => switch (_codeOf(e)) {
        PurchasesErrorCode.paymentPendingError => StoreError.pending,
        PurchasesErrorCode.purchaseNotAllowedError ||
        PurchasesErrorCode.insufficientPermissionsError =>
          StoreError.notAllowed,
        PurchasesErrorCode.productNotAvailableForPurchaseError => StoreError.unavailable,
        PurchasesErrorCode.receiptAlreadyInUseError ||
        PurchasesErrorCode.receiptInUseByOtherSubscriberError ||
        PurchasesErrorCode.purchaseBelongsToOtherUser =>
          StoreError.otherAccount,
        PurchasesErrorCode.operationAlreadyInProgressError => StoreError.busy,
        _ => isNetworkError(e) ? StoreError.network : StoreError.other,
      };

  /// Whether [e], from a RevenueCat call, means the store or RevenueCat
  /// could not be reached.
  static bool isNetworkError(Object e) {
    final code = _codeOf(e);
    if (code == PurchasesErrorCode.networkError ||
        code == PurchasesErrorCode.offlineConnectionError ||
        code == PurchasesErrorCode.productRequestTimeout) {
      return true;
    }
    final msg = e.toString();
    return msg.contains('NETWORK_ERROR') ||
        msg.contains('NetworkError') ||
        msg.contains('OFFLINE_CONNECTION_ERROR') ||
        msg.contains('OfflineConnectionError') ||
        msg.contains('SocketException');
  }

  // ── Internal ──

  void _onCustomerInfoUpdated(CustomerInfo info) {
    if (_reportsThisAccount) _syncFromCustomerInfo(info);
  }

  /// Takes [info], asked for while [account] was signed in, unless someone
  /// else is by now. Whether it was taken.
  bool _syncFrom(CustomerInfo info, String? account) {
    if (_account != account || _sdkAccount != account) {
      debugPrint('[RevenueCat] The account changed meanwhile: result left out');
      return false;
    }
    _syncFromCustomerInfo(info);
    return true;
  }

  void _syncFromCustomerInfo(CustomerInfo info) {
    final entitlements = info.entitlements.active;
    // An active entitlement (whatever its identifier) decides. Only the list
    // of bought products says nothing about refunds: a product whose
    // entitlement is there but no longer active was refunded, and does not
    // count. A bought lifetime product no entitlement knows still does, so an
    // owner whose product is not linked in RevenueCat (or was bought in the
    // Test Store) does not see "already purchased" next to Free.
    final refunded = {
      for (final e in info.entitlements.all.values)
        if (!e.isActive) e.productIdentifier.split(':').first,
    }..removeAll([for (final e in entitlements.values) e.productIdentifier.split(':').first]);
    final owned =
        info.allPurchasedProductIdentifiers.where((id) => !refunded.contains(id.split(':').first)).toList();
    // Known paid lifetime product ids across App Store / Play / Test Store.
    // Match both exact IDs and Google Play base-plan suffixes (e.g. id:plan).
    final paidLifetimeIds = <String>[
      RCConfig.premiumLifetimeId, // rs_premium_lifetime
      RCConfig.familyLifetimeId,  // rs_family_lifetime (legacy)
      if (kDebugMode) 'lifetime', // RevenueCat Test Store (debug only)
    ];
    bool matchesId(String productId, String expected) =>
        productId == expected || productId.startsWith('$expected:');
    final ownsPaid = owned.any((id) => paidLifetimeIds.any((p) => matchesId(id, p)));

    if (entitlements.containsKey(RCConfig.familyEntitlement) ||
        owned.any((id) => matchesId(id, RCConfig.familyLifetimeId))) {
      _storeTier = SubscriptionTier.family; // grandfathered legacy family buyers
    } else if (entitlements.isNotEmpty || ownsPaid) {
      _storeTier = SubscriptionTier.premium;
    } else {
      _storeTier = SubscriptionTier.free;
    }

    // Get cancellation/expiry info from the highest active entitlement
    final activeEntitlement = entitlements.values.isNotEmpty
        ? entitlements.values.first
        : null;

    if (activeEntitlement != null) {
      _isCancelled = activeEntitlement.unsubscribeDetectedAt != null;
      final expStr = activeEntitlement.expirationDate;
      _expirationDate = expStr != null ? DateTime.tryParse(expStr) : null;
    } else {
      _isCancelled = false;
      _expirationDate = null;
    }

    // A Stripe-bought or server-granted plan the store does not know about
    // stays: the tier is the higher of this and the backend's.
    _resolveTier();
  }

  String? _packagePeriod(PackageType type) {
    switch (type) {
      case PackageType.monthly:
        return 'month';
      case PackageType.annual:
        return 'year';
      case PackageType.sixMonth:
        return '6 months';
      case PackageType.threeMonth:
        return '3 months';
      case PackageType.twoMonth:
        return '2 months';
      case PackageType.weekly:
        return 'week';
      case PackageType.lifetime:
        return 'lifetime';
      default:
        return null;
    }
  }
}