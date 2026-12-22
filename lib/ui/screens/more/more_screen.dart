import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:share_plus/share_plus.dart';
import '../../../utils/share_origin.dart';

import '../../../l10n/app_localizations.dart';
import '../../../providers/auth_provider.dart';
import '../../../providers/cookbook_provider.dart';
import '../../../providers/subscription_provider.dart';
import '../../../router/router.dart';
import '../../../services/auth_service.dart';
import '../../../services/community_service.dart';
import '../../../services/feature_gate.dart' show SubscriptionTierL10n;
import '../../../services/revenuecat_service.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/tokens.dart';
import '../../../utils/avatar_url.dart';
import '../../../utils/responsive_utils.dart';
import '../../../utils/friendly_error.dart';
import '../../widgets/app_controls.dart';
import '../../widgets/join_with_link_dialog.dart';
import '../../widgets/new_recipe_dialog.dart';
import '../../widgets/sheet_chrome.dart';
import '../book_scan/book_scan_entry.dart';
import '../settings/pantry_screen.dart';

/// The phone / tablet "More" tab: who you are, four shortcuts, the ways to
/// get recipes in, sharing and help. Settings is the gear beside the name.
class MoreScreen extends ConsumerWidget {
  const MoreScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final c = context.appColors;
    final sub = ref.watch(subscriptionProvider);

    return Scaffold(
      backgroundColor: c.surface,
      body: Responsive.constrainScrollable(
        maxWidth: Responsive.settingsListMaxWidth,
        minHorizontal: 0,
        builder: (context, padding) => ListView(
          padding: padding.copyWith(
            top: MediaQuery.paddingOf(context).top + Space.sm,
            bottom: Space.huge,
          ),
          children: [
            const _ProfileHeader(),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: Space.lg),
              child: Column(
                children: [
                  _ShortcutPair(
                    _Shortcut(
                      icon: Icons.menu_book_outlined,
                      label: l10n.navCookbooks,
                      onTap: () => context.push('/cookbooks'),
                    ),
                    _Shortcut(
                      icon: Icons.favorite_border_rounded,
                      label: l10n.favoritesTitle,
                      onTap: () => context.push('/recipes/favorites'),
                    ),
                  ),
                  const SizedBox(height: 10),
                  _ShortcutPair(
                    _Shortcut(
                      icon: Icons.kitchen_outlined,
                      label: l10n.myPantry,
                      onTap: () => Navigator.of(context).push(
                        MaterialPageRoute(builder: (_) => const PantryScreen()),
                      ),
                    ),
                    _Shortcut(
                      icon: Icons.swap_horiz_rounded,
                      label: l10n.substitutionsShort,
                      onTap: () => context.push('/substitutions'),
                    ),
                  ),
                ],
              ),
            ),

            TouchGroupLabel(l10n.moreBringIn),
            TouchGroup(
              children: [
                TouchRow(
                  icon: Icons.download_rounded,
                  title: l10n.importRecipe,
                  onTap: () => showImportDialog(context, _cookbookId(ref)),
                ),
                if (supportsBookScan)
                  TouchRow(
                    icon: Icons.document_scanner_outlined,
                    title: l10n.bookScanAction,
                    onTap: () => startBookScan(context, cookbookId: _cookbookId(ref)),
                  ),
                TouchRow(
                  icon: Icons.qr_code_scanner_rounded,
                  title: l10n.isbnAddFromBarcode,
                  onTap: () => context.push('/cookbooks/add-book'),
                ),
              ],
            ),

            TouchGroupLabel(l10n.moreSharingHelp),
            TouchGroup(
              children: [
                TouchRow(
                  icon: Icons.people_outline_rounded,
                  title: l10n.settingsFamily,
                  onTap: () => context.push('/settings/family'),
                ),
                TouchRow(
                  icon: Icons.group_add_outlined,
                  title: l10n.joinLinkMenuLabel,
                  onTap: () => showJoinWithLinkDialog(context),
                ),
                TouchRow(
                  icon: Icons.ios_share_rounded,
                  title: l10n.inviteFriends,
                  onTap: () => SharePlus.instance.share(
                    ShareParams(
                      text: l10n.menuShareMessage,
                      subject: l10n.appTitle,
                      sharePositionOrigin: shareOrigin(context),
                    ),
                  ),
                ),
                TouchRow(
                  icon: Icons.help_outline_rounded,
                  title: l10n.menuHelpSupport,
                  onTap: () => context.push('/help'),
                ),
              ],
            ),

            const SizedBox(height: Space.lg),
            if (sub.isPro)
              _PlanRow(status: sub)
            else
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: Space.lg),
                child: FilledButton(
                  onPressed: () => rootNavigatorKey.currentContext?.push('/upgrade'),
                  style: FilledButton.styleFrom(
                    minimumSize: const Size(double.infinity, 52),
                    maximumSize: Size.infinite,
                    shape: const StadiumBorder(),
                    elevation: 0,
                    backgroundColor: c.fill,
                    foregroundColor: c.textPrimary,
                    textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                  ),
                  child: Text(l10n.getPremium),
                ),
              ),
          ],
        ),
      ),
    );
  }

  static String _cookbookId(WidgetRef ref) =>
      ref.read(selectedCookbookProvider).valueOrNull?.id ?? 'starter';
}

/// Two shortcuts side by side, as tall as the taller one.
class _ShortcutPair extends StatelessWidget {
  final Widget first;
  final Widget second;
  const _ShortcutPair(this.first, this.second);

  @override
  Widget build(BuildContext context) => IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(child: first),
            const SizedBox(width: 10),
            Expanded(child: second),
          ],
        ),
      );
}

class _Shortcut extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  const _Shortcut({required this.icon, required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final c = context.appColors;
    return Semantics(
      button: true,
      child: Material(
        color: c.card,
        borderRadius: Radii.cardAll,
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: Space.lg, vertical: 14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(icon, size: 24, color: c.accentText),
                const SizedBox(height: 6),
                Text(
                  label,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: c.textPrimary),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ── Profile ──

class _ProfileHeader extends ConsumerWidget {
  const _ProfileHeader();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final c = context.appColors;
    final t = Theme.of(context);
    final auth = ref.watch(authProvider);
    final sub = ref.watch(subscriptionProvider);
    final user = auth.user;
    final signedIn = auth.isSignedIn && user != null;

    final nameStyle = t.textTheme.headlineSmall?.copyWith(
      fontSize: 22,
      fontWeight: FontWeight.w600,
      letterSpacing: -0.3,
      height: 1.15,
      color: c.textPrimary,
    );

    final picture = signedIn ? avatarImage(user.avatarUrl) : null;
    final hasAvatar = picture != null;
    final avatar = CircleAvatar(
      radius: 24,
      backgroundColor: c.selectedFill,
      backgroundImage: picture,
      onBackgroundImageError: hasAvatar ? (_, _) {} : null,
      child: hasAvatar
          ? null
          : (signedIn && user.displayName.isNotEmpty
                ? Text(
                    user.displayName[0].toUpperCase(),
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w700,
                      color: c.accentText,
                    ),
                  )
                : Icon(
                    Icons.person_outline_rounded,
                    size: 28,
                    color: c.accentText,
                  )),
    );

    final tierLabel = switch (sub.tier) {
      SubscriptionTier.free => l10n.tierFreeName,
      SubscriptionTier.premium => l10n.tierPremiumName,
      SubscriptionTier.family => l10n.familySharing,
    };

    return Padding(
      padding: const EdgeInsets.fromLTRB(
        Space.lg,
        Space.sm,
        Space.lg,
        Space.lg,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Material(
            color: Colors.transparent,
            borderRadius: Radii.lgAll,
            child: InkWell(
              borderRadius: Radii.lgAll,
              onTap: auth.isLoading
                  ? null
                  : () => context.push('/settings/account'),
              highlightColor: c.pressedFill,
              splashColor: c.pressedFill,
              child: Padding(
                padding: const EdgeInsets.all(Space.sm),
                child: Row(
                  children: [
                    avatar,
                    const SizedBox(width: Space.lg),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            auth.isLoading
                                ? l10n.menuSigningIn
                                : (signedIn
                                      ? user.displayName
                                      : l10n.menuDrawerGuest),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: nameStyle,
                          ),
                          const SizedBox(height: 3),
                          Text(
                            signedIn
                                ? l10n.planLabel(tierLabel)
                                : l10n.menuSignInSync,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 14,
                              color: c.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
              ),
              IconButton(
                onPressed: () => context.push('/settings'),
                icon: const Icon(Icons.settings_outlined),
                iconSize: 26,
                color: c.textPrimary,
                tooltip: l10n.settingsTitle,
              ),
            ],
          ),
          if (!signedIn && !auth.isLoading) ...[
            const SizedBox(height: Space.md),
            _SignInButtons(),
          ],
          if (signedIn) const _CommunityStats(),
        ],
      ),
    );
  }
}

class _SignInButtons extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final c = context.appColors;
    final auth = ref.read(authProvider.notifier);
    final dark = Theme.of(context).brightness == Brightness.dark;
    final shape = RoundedRectangleBorder(borderRadius: Radii.lgAll);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        OutlinedButton(
          onPressed: auth.signInWithGoogle,
          style: OutlinedButton.styleFrom(
            foregroundColor: c.textPrimary,
            side: BorderSide(color: c.textPrimary.withValues(alpha: 0.18)),
            minimumSize: const Size.fromHeight(46),
            maximumSize: Size.infinite,
            shape: shape,
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Text(
                'G',
                style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
              ),
              const SizedBox(width: Space.md),
              Flexible(
                child: Text(
                  l10n.continueWithGoogle,
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
              ),
            ],
          ),
        ),
        if (isAppleSignInAvailable) ...[
          const SizedBox(height: Space.sm),
          // Apple's sign-in button follows Apple's black / white rule, not
          // the app palette.
          FilledButton.icon(
            onPressed: auth.signInWithApple,
            icon: const Icon(Icons.apple, size: 20),
            label: Text(l10n.continueWithApple, textAlign: TextAlign.center),
            style: FilledButton.styleFrom(
              backgroundColor: dark ? Colors.white : Colors.black,
              foregroundColor: dark ? Colors.black : Colors.white,
              minimumSize: const Size.fromHeight(46),
              maximumSize: Size.infinite,
              shape: shape,
            ),
          ),
        ],
      ],
    );
  }
}

/// Followers / following / downloads, once the user has published anything.
/// Fetched from the community API; cached for the session so returning to the
/// tab doesn't flash.
class _CommunityStats extends StatefulWidget {
  const _CommunityStats();

  @override
  State<_CommunityStats> createState() => _CommunityStatsState();
}

class _CommunityStatsState extends State<_CommunityStats> {
  static ({int followers, int following, int downloads})? _cache;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final userId = AuthService.instance.currentUser?.id;
      if (userId == null) return;
      final service = CommunityService.instance;
      final pubs = await service.getMyPublications();
      final profile = await service.getCreatorProfile(userId);
      if (pubs.isEmpty && (profile == null || profile.followerCount == 0)) {
        return;
      }
      final downloads = pubs.fold<int>(0, (a, p) => a + p.downloadCount);
      _cache = (
        followers: profile?.followerCount ?? 0,
        following: profile?.followingCount ?? 0,
        downloads: downloads,
      );
      if (mounted) setState(() {});
    } catch (e) {
      logError('More', e);
    }
  }

  @override
  Widget build(BuildContext context) {
    final stats = _cache;
    if (stats == null) return const SizedBox.shrink();
    final c = context.appColors;
    final l10n = AppLocalizations.of(context)!;
    Widget stat(int value, String label) => Expanded(
      child: Column(
        children: [
          Text(
            MaterialLocalizations.of(context).formatDecimal(value),
            style: TextStyle(
              fontFamily: 'Fraunces',
              fontSize: 20,
              fontWeight: FontWeight.w600,
              color: c.textPrimary,
            ),
          ),
          Text(label, style: TextStyle(fontSize: 12, color: c.textTertiary)),
        ],
      ),
    );
    return Padding(
      padding: const EdgeInsets.only(top: Space.md),
      child: Material(
        color: c.card,
        borderRadius: Radii.cardAll,
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => context.go('/community'),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: Space.md),
            child: Row(
              children: [
                stat(stats.followers, l10n.followers),
                stat(stats.following, l10n.followingLabel),
                stat(stats.downloads, l10n.menuDrawerDownloads),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ── Plan ──

class _PlanRow extends ConsumerWidget {
  final SubscriptionStatus status;
  const _PlanRow({required this.status});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final c = context.appColors;
    return TouchGroup(
      children: [
        TouchRow(
          icon: Icons.workspace_premium_outlined,
          iconColor: c.accentText,
          title: status.tier.localizedName(l10n),
          subtitle: l10n.manageSubscription,
          chevron: false,
          onTap: () => showSubscriptionSheet(context, ref, status),
        ),
      ],
    );
  }
}

/// The current plan with a "Manage subscription" action (App Store / Play
/// customer centre).
void showSubscriptionSheet(
  BuildContext context,
  WidgetRef ref,
  SubscriptionStatus status,
) {
  final l10n = AppLocalizations.of(context)!;
  final sub = ref.read(subscriptionProvider.notifier);
  String fmt(DateTime? d) => d == null ? '' : MaterialLocalizations.of(context).formatMediumDate(d);
  Responsive.showAdaptiveSheet(
    context,
    builder: (ctx) {
      final c = ctx.appColors;
      final t = Theme.of(ctx);
      return SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(
            Space.xxl,
            0,
            Space.xxl,
            Space.xxl,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const SheetHandle(top: Space.md, bottom: Space.xl),
              Icon(Icons.workspace_premium_rounded, size: 40, color: c.accentText),
              const SizedBox(height: Space.md),
              Text(
                l10n.affluentLabsPro,
                style: t.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: Space.xs),
              Text(
                status.tier.localizedName(l10n),
                style: TextStyle(color: c.textTertiary),
              ),
              const SizedBox(height: Space.md),
              if (status.isCancelled)
                Padding(
                  padding: const EdgeInsets.only(bottom: Space.md),
                  child: Text(
                    l10n.cancelledAccessUntil(fmt(status.expirationDate)),
                    textAlign: TextAlign.center,
                    style: TextStyle(color: c.destructive),
                  ),
                ),
              if (status.tier == SubscriptionTier.premium)
                Text(
                  l10n.lifetimeNeverExpires,
                  style: TextStyle(
                    color: c.accentText,
                    fontWeight: FontWeight.w500,
                  ),
                )
              else if (status.expirationDate != null && !status.isCancelled)
                Text(
                  l10n.renewsDate(fmt(status.expirationDate)),
                  style: TextStyle(color: c.textTertiary),
                ),
              const SizedBox(height: Space.xxl),
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: () {
                    Navigator.pop(ctx);
                    sub.presentCustomerCenter();
                  },
                  icon: const Icon(Icons.credit_card),
                  label: Text(l10n.manageSubscription),
                  style: FilledButton.styleFrom(
                    minimumSize: const Size.fromHeight(48),
                    maximumSize: Size.infinite,
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    },
  );
}
