import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../services/revenuecat_stub.dart' if (dart.library.io) '../../../services/revenuecat_native.dart';
import '../../../utils/responsive_utils.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../l10n/app_localizations.dart';
import '../../../providers/auth_provider.dart';
import '../../../providers/subscription_provider.dart';
import '../../../services/auth_service.dart';
import '../../../services/revenuecat_service.dart';
import '../../../utils/platform_utils.dart';
import '../../widgets/app_snackbar.dart';
import '../../widgets/sheet_chrome.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/tokens.dart';
import '../../../theme/calm_page_transitions.dart';

/// Premium: what it does, what it costs and that it is paid once. A single
/// lifetime unlock for cloud sync and family sharing. The price is the
/// store's own; without it none is shown.
class PaywallScreen extends ConsumerStatefulWidget {
  const PaywallScreen({super.key});

  @override
  ConsumerState<PaywallScreen> createState() => _PaywallScreenState();
}

class _PaywallScreenState extends ConsumerState<PaywallScreen>
    with SingleTickerProviderStateMixin, WidgetsBindingObserver {
  bool _purchasing = false;
  String? _livePrice; // the store's; none is shown without it
  bool _priceFailed = false;

  /// A Stripe checkout was opened in the browser and not confirmed yet.
  bool _checkoutPending = false;
  bool _checkingPurchase = false;

  /// The "complete your purchase" dialog, while it is open.
  BuildContext? _checkoutDialogContext;

  late AnimationController _enterController;
  late Animation<double> _fadeIn;
  late Animation<Offset> _slideUp;

  @override
  void initState() {
    super.initState();
    _enterController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 400),
    );
    _fadeIn = CurvedAnimation(parent: _enterController, curve: Curves.easeOut);
    _slideUp = Tween<Offset>(begin: const Offset(0, 0.05), end: Offset.zero)
        .animate(CurvedAnimation(parent: _enterController, curve: Curves.easeOutCubic));
    _enterController.forward();
    _loadPrice();
    WidgetsBinding.instance.addObserver(this);
  }

  /// Coming back to the app after the browser checkout: check the account
  /// once more so the purchase shows up without pressing Refresh.
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed && _checkoutPending) {
      _checkWebPurchase(silent: true);
    }
  }

  /// Pull the real store price so the card never mismatches App Store / Play.
  /// Uses the SAME package-matching as _handlePurchase so the displayed price is
  /// always the one that actually gets charged; without a confident match no
  /// price is shown.
  Future<void> _loadPrice() async {
    if (!supportsRevenueCatSdk) return;
    if (_priceFailed) setState(() => _priceFailed = false);
    String? price;
    try {
      final offerings = await RevenueCatService.instance.getOfferings();
      final pkgs = offerings?.current?.availablePackages ?? const <Package>[];
      var idx = pkgs.indexWhere((p) => p.packageType == PackageType.lifetime);
      if (idx < 0) {
        idx = pkgs.indexWhere((p) => p.storeProduct.identifier == RCConfig.premiumLifetimeId);
      }
      if (idx >= 0) price = pkgs[idx].storeProduct.priceString;
    } catch (e) {
      debugPrint('[Paywall] price: $e');
    }
    if (!mounted) return;
    setState(() {
      _livePrice = (price?.isEmpty ?? true) ? null : price;
      _priceFailed = _livePrice == null;
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _enterController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context)!;
    final c = context.appColors;
    final authState = ref.watch(authProvider);
    ref.watch(subscriptionProvider);
    final price = _livePrice;

    return Scaffold(
      backgroundColor: c.surface,
      body: SafeArea(
        child: FadeTransition(
          opacity: _fadeIn,
          child: SlideTransition(
            position: calmMotion(context) ? const AlwaysStoppedAnimation(Offset.zero) : _slideUp,
            child: Column(
              children: [
                Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: Padding(
                    padding: const EdgeInsets.all(Space.xs),
                    child: IconButton(
                      tooltip: l10n.actionClose,
                      onPressed: () => Navigator.pop(context),
                      icon: const Icon(Icons.close_rounded),
                    ),
                  ),
                ),
                Expanded(
                  child: Responsive.constrainWidth(
                    context,
                    maxWidth: 520,
                    child: ListView(
                      padding: const EdgeInsets.fromLTRB(Space.xl, Space.xs, Space.xl, Space.xl),
                      children: [
                        const _PhotoStrip(),
                        const SizedBox(height: Space.xl + 2),
                        Text(
                          l10n.premiumHeadline,
                          style: theme.textTheme.headlineSmall?.copyWith(
                            fontSize: 31,
                            height: 1.15,
                            fontWeight: FontWeight.w600,
                            color: c.textPrimary,
                          ),
                        ),
                        const SizedBox(height: Space.sm),
                        Text(
                          price == null ? l10n.premiumOnceNote : l10n.premiumPayOnce(price),
                          style: TextStyle(
                            fontSize: 17,
                            height: 1.4,
                            fontWeight: FontWeight.w600,
                            color: c.textPrimary,
                          ),
                        ),
                        if (_priceFailed || (price == null && !supportsRevenueCatSdk))
                          Text(
                            l10n.priceBeforePay,
                            style: TextStyle(fontSize: 15, height: 1.4, color: c.textSecondary),
                          ),
                        if (_priceFailed)
                          Align(
                            alignment: AlignmentDirectional.centerStart,
                            child: TextButton(
                              onPressed: _loadPrice,
                              style: TextButton.styleFrom(padding: EdgeInsets.zero),
                              child: Text(l10n.priceLoadAgain),
                            ),
                          ),
                        const SizedBox(height: Space.md),
                        for (final feature in [
                          l10n.paywallFeatureCloudSync,
                          l10n.paywallFeatureFamilySync,
                          l10n.compareSharedCookbooks,
                          l10n.paywallFeatureAutoBackups,
                          l10n.paywallFeatureAi,
                          l10n.themeMakeOwn,
                        ])
                          Padding(
                            padding: const EdgeInsets.symmetric(vertical: Space.sm),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Icon(Icons.check_rounded, size: 22, color: c.positive),
                                const SizedBox(width: Space.md),
                                Expanded(
                                  child: Text(
                                    feature,
                                    style: TextStyle(fontSize: 16, height: 1.35, color: c.textPrimary),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        const SizedBox(height: Space.md),
                        Text(
                          l10n.premiumFreeStays,
                          style: TextStyle(fontSize: 15, height: 1.4, color: c.textSecondary),
                        ),
                      ],
                    ),
                  ),
                ),
                _buildCTA(authState, l10n, price),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ════════════════════════════════════════════════════════════════
  //  THE BUTTON, AND THE SMALL LINKS UNDER IT
  // ════════════════════════════════════════════════════════════════

  Widget _buildCTA(AuthState authState, AppLocalizations l10n, String? price) {
    final c = context.appColors;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: c.surface,
        border: Border(top: BorderSide(color: c.hairline)),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(Space.xl, Space.md, Space.xl, Space.xs),
        child: Center(
          heightFactor: 1,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 480),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (!authState.isSignedIn)
                  Padding(
                    padding: const EdgeInsets.only(bottom: Space.sm),
                    child: Text(
                      l10n.signInRequiredBeforePurchase,
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 14, color: c.textSecondary),
                    ),
                  ),
                FilledButton(
                  onPressed: _purchasing ? null : () => _handlePurchase(authState),
                  style: FilledButton.styleFrom(
                    minimumSize: const Size(double.infinity, 54),
                    maximumSize: Size.infinite,
                    textStyle: const TextStyle(fontSize: 16.5, fontWeight: FontWeight.w700),
                  ),
                  child: _purchasing
                      ? SizedBox(
                          width: 22,
                          height: 22,
                          child: CircularProgressIndicator(strokeWidth: 2.5, color: c.textTertiary),
                        )
                      : Text(price == null ? l10n.premiumGet : l10n.paywallGetPlan(l10n.paywallPlanPremium, price)),
                ),
                Wrap(
                  alignment: WrapAlignment.center,
                  children: [
                    _trustLink(l10n.restoreAPurchase, _restorePurchases),
                    _trustLink(l10n.paywallPrivacyPolicy, () {
                      launchUrl(Uri.parse('https://recipespellbook.app/privacy'), mode: LaunchMode.externalApplication);
                    }),
                    _trustLink(l10n.paywallTerms, () {
                      launchUrl(Uri.parse('https://recipespellbook.app/terms'), mode: LaunchMode.externalApplication);
                    }),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _trustLink(String label, VoidCallback onTap) {
    return TextButton(
      onPressed: onTap,
      style: TextButton.styleFrom(
        foregroundColor: context.appColors.textSecondary,
        padding: const EdgeInsets.symmetric(horizontal: Space.md),
        textStyle: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
      ),
      child: Text(label),
    );
  }

  // ════════════════════════════════════════════════════════════════
  //  PURCHASE LOGIC
  // ════════════════════════════════════════════════════════════════

  /// Restore: the store on mobile, the account on the server elsewhere.
  /// Says what was actually found.
  Future<void> _restorePurchases() async {
    final l10n = AppLocalizations.of(context)!;
    AppSnackbar.info(context, l10n.restoringPurchases);
    try {
      final found =
          await ref.read(subscriptionProvider.notifier).restorePurchases();
      if (!mounted) return;
      if (found) {
        AppSnackbar.success(context, l10n.purchasesRestored);
        Navigator.pop(context);
      } else {
        AppSnackbar.info(context, l10n.noPurchasesFound);
      }
    } on PurchaseCheckFailed {
      if (mounted) AppSnackbar.error(context, l10n.errorNetwork);
    } catch (_) {
      if (mounted) AppSnackbar.error(context, l10n.restoreFailed);
    }
  }

  Future<void> _handlePurchase(AuthState authState) async {
    if (!authState.isSignedIn) {
      _showSignInForPurchase();
      return;
    }

    if (!supportsRevenueCatSdk) {
      await _handleWebPurchase(authState);
      return;
    }

    final l10n = AppLocalizations.of(context)!;
    setState(() => _purchasing = true);

    try {
      const productId = RCConfig.premiumLifetimeId;

      final service = RevenueCatService.instance;
      final offerings = await service.getOfferings();

      if (offerings == null) {
        if (mounted) AppSnackbar.info(context, l10n.unableToLoadProducts);
        return;
      }

      final current = offerings.current;
      if (current == null) {
        if (mounted) AppSnackbar.info(context, l10n.noOfferingsAvailable);
        return;
      }

      final packages = current.availablePackages;
      const targetType = PackageType.lifetime;

      var matchIdx = packages.indexWhere((p) => p.packageType == targetType);
      if (matchIdx < 0) {
        matchIdx = packages.indexWhere((p) => p.storeProduct.identifier == productId);
      }

      if (matchIdx >= 0) {
        // Null: the user closed the store sheet. Stay here, say nothing.
        final bought = await service.purchasePackage(packages[matchIdx]);
        if (bought == null) return;
        await ref.read(subscriptionProvider.notifier).refreshStatus();
        if (!mounted) return;
        if (ref.read(subscriptionProvider).isPaid) {
          // Brief success then dismiss
          AppSnackbar.success(context, l10n.paywallPurchaseSuccess);
          await Future.delayed(const Duration(milliseconds: 800));
          if (mounted) Navigator.pop(context);
        } else {
          // Went through but not confirmed yet (a pending payment).
          AppSnackbar.info(context, l10n.paywallPurchasePending);
        }
      } else {
        final done = await ref.read(subscriptionProvider.notifier).presentPaywall();
        if (done && mounted) Navigator.pop(context);
      }
    } catch (e) {
      debugPrint('[Paywall] purchase: $e');
      if (!mounted) return;
      final kind = RevenueCatService.errorKind(e);
      if (kind == StoreError.pending) {
        AppSnackbar.info(context, l10n.paywallPurchasePending);
      } else {
        AppSnackbar.error(context, storeErrorText(l10n, kind));
      }
    } finally {
      if (mounted) setState(() => _purchasing = false);
    }
  }

  Future<void> _handleWebPurchase(AuthState authState) async {
    // Single plan → the premium (index 0) Stripe checkout link.
    var webLink = RCConfig.webPurchaseLinkForPlan(0);
    if (webLink.isEmpty) {
      if (mounted) _showWebPurchaseUnavailable();
      return;
    }

    final userId = authState.user?.id;
    if (userId != null) {
      // Stripe Payment Links pass client_reference_id through to the webhook
      // so the backend can match the purchase to the logged-in user.
      final separator = webLink.contains('?') ? '&' : '?';
      webLink = '$webLink${separator}client_reference_id=$userId';
    }

    final uri = Uri.tryParse(webLink);
    if (uri != null && await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
      _checkoutPending = true;
      if (mounted) _showWebPurchaseRefreshDialog();
    } else if (mounted) {
      _showWebPurchaseUnavailable();
    }
  }

  void _showWebPurchaseRefreshDialog() {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context)!;
    showDialog(
      context: context,
      builder: (ctx) {
        _checkoutDialogContext = ctx;
        return AlertDialog(
          icon: Icon(Icons.open_in_new, size: 40, color: theme.accentText),
          title: Text(l10n.paywallCompleteYourPurchase),
          content: Text(l10n.paywallCheckoutOpened),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: Text(l10n.actionCancel)),
            FilledButton.icon(
              onPressed: () {
                Navigator.pop(ctx);
                _checkWebPurchase();
              },
              icon: const Icon(Icons.refresh),
              label: Text(l10n.paywallRefresh),
            ),
          ],
        );
      },
    ).whenComplete(() => _checkoutDialogContext = null);
  }

  /// Re-read the account after a browser checkout. [silent] is the automatic
  /// check when the app regains focus: it only speaks up when the purchase is
  /// there.
  Future<void> _checkWebPurchase({bool silent = false}) async {
    if (_checkingPurchase) return;
    _checkingPurchase = true;
    try {
      final checked =
          await ref.read(subscriptionProvider.notifier).refreshStatus();
      if (!mounted) return;
      final l10n = AppLocalizations.of(context)!;
      if (ref.read(subscriptionProvider).tier != SubscriptionTier.free) {
        _checkoutPending = false;
        final dialog = _checkoutDialogContext;
        if (dialog != null && dialog.mounted) Navigator.pop(dialog);
        AppSnackbar.success(context, l10n.paywallPurchaseSuccess);
        Navigator.pop(context);
      } else if (!silent) {
        AppSnackbar.info(context,
            checked ? l10n.paywallPurchaseNotDetected : l10n.errorNetwork);
      }
    } finally {
      _checkingPurchase = false;
    }
  }

  void _showWebPurchaseUnavailable() {
    final l10n = AppLocalizations.of(context)!;
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        icon: Icon(Icons.info_outline, size: 40, color: Theme.of(ctx).accentText),
        title: Text(l10n.paywallWebComingSoon),
        content: Text(l10n.paywallWebComingSoonDesc),
        actions: [
          FilledButton(onPressed: () => Navigator.pop(ctx), child: Text(l10n.actionOk)),
        ],
      ),
    );
  }

  void _showSignInForPurchase() {
    final authNotifier = ref.read(authProvider.notifier);
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context)!;

    Responsive.showAdaptiveSheet(
      context,
      builder: (ctx) => Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SheetHandle(top: 0),
            const SizedBox(height: 24),
            Icon(Icons.account_circle, size: 48, color: theme.accentText),
            const SizedBox(height: 16),
            Text(l10n.signInToContinue, style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Text(l10n.signInForPurchaseDesc,
                style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                textAlign: TextAlign.center),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: () async { Navigator.pop(ctx); await authNotifier.signInWithGoogle(); },
                icon: const Text('G', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                label: Text(l10n.continueWithGoogle),
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
              ),
            ),
            if (isAppleSignInAvailable) ...[
              const SizedBox(height: 10),
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: () async { Navigator.pop(ctx); await authNotifier.signInWithApple(); },
                  icon: const Icon(Icons.apple, size: 22),
                  label: Text(l10n.continueWithApple),
                  style: FilledButton.styleFrom(
                    backgroundColor: theme.brightness == Brightness.dark ? Colors.white : Colors.black,
                    foregroundColor: theme.brightness == Brightness.dark ? Colors.black : Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                ),
              ),
            ],
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }
}

/// What to tell someone whose purchase did not go through.
String storeErrorText(AppLocalizations l10n, StoreError kind) => switch (kind) {
      StoreError.pending => l10n.paywallPurchasePending,
      StoreError.network => l10n.errorNetwork,
      StoreError.notAllowed => l10n.purchaseNotAllowed,
      StoreError.unavailable => l10n.purchaseUnavailable,
      StoreError.otherAccount => l10n.purchaseOtherAccount,
      StoreError.busy => l10n.purchaseBusy,
      StoreError.other => l10n.purchaseDidNotGoThrough,
    };

/// Three of the recipes everyone starts with, side by side.
class _PhotoStrip extends StatelessWidget {
  const _PhotoStrip();

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: ClipRRect(
        borderRadius: const BorderRadius.all(Radius.circular(20)),
        child: SizedBox(
          height: 130,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final (i, name) in const ['tuscan_shrimp', 'street_tacos', 'butter_chicken'].indexed) ...[
                if (i > 0) const SizedBox(width: 6),
                Expanded(
                  child: Image.asset(
                    'assets/images/default_recipes/$name.png',
                    fit: BoxFit.cover,
                    cacheHeight: 390,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
