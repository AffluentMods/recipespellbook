import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../utils/avatar_url.dart';
import '../../../l10n/app_localizations.dart';
import '../../../providers/auth_provider.dart';
import '../../../providers/subscription_provider.dart';
import '../../../providers/sync_provider.dart';
import '../../../services/auth_service.dart';
import '../../../services/community_service.dart';
import '../../../services/grocery_service.dart';
import '../../../services/image_service.dart';
import '../../../services/revenuecat_service.dart';
import '../../../services/sync_service.dart';
import '../../../utils/platform_utils.dart';
import '../../../utils/responsive_utils.dart';
import '../../../utils/app_text.dart';
import '../../widgets/sync_health_tile.dart';
import 'sync_status_screen.dart';
import '../../widgets/auth_error_message.dart';
import '../../widgets/sheet_chrome.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/tokens.dart';
import '../../widgets/app_controls.dart';
import '../../widgets/app_snackbar.dart';

// ════════════════════════════════════════════════════════════
//  ACCOUNT SCREEN: Dedicated full-screen account management
// ════════════════════════════════════════════════════════════

class AccountScreen extends ConsumerWidget {
  const AccountScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authProvider);
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      backgroundColor: context.appColors.surface,
      appBar: touchAppBar(context, l10n.accountTitle),
      body: authState.isSignedIn
          ? _SignedInBody(user: authState.user!)
          : _SignedOutBody(isLoading: authState.isLoading, error: authState.error),
    );
  }
}

// ════════════════════════════════════════════
//  SIGNED OUT: Sign-in flow
// ════════════════════════════════════════════

/// Restores purchases and says what came of it: found, nothing found, or
/// that it could not be checked (offline).
Future<void> _restorePurchases(BuildContext context, WidgetRef ref) async {
  final l10n = AppLocalizations.of(context)!;
  try {
    final found = await ref.read(subscriptionProvider.notifier).restorePurchases();
    if (!context.mounted) return;
    if (found) {
      AppSnackbar.success(context, l10n.purchasesRestored);
    } else {
      AppSnackbar.info(context, l10n.noPurchasesFound);
    }
  } on PurchaseCheckFailed {
    if (context.mounted) AppSnackbar.error(context, l10n.errorNetwork);
  } catch (_) {
    if (context.mounted) AppSnackbar.error(context, l10n.restoreFailed);
  }
}

class _SignedOutBody extends ConsumerWidget {
  final bool isLoading;
  final AuthError? error;
  const _SignedOutBody({required this.isLoading, this.error});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context)!;

    return Center(
      child: SingleChildScrollView(
        child: Container(
          constraints: const BoxConstraints(maxWidth: 400),
          padding: const EdgeInsets.symmetric(horizontal: 32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
            Text(
              l10n.signInToSync,
              style: theme.textTheme.headlineSmall?.copyWith(fontSize: 26, fontWeight: FontWeight.w600),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: Space.sm),
            Text(
              l10n.signInDescription,
              style: TextStyle(fontSize: 16, height: 1.4, color: context.appColors.textSecondary),
              textAlign: TextAlign.center,
            ),

            if (error != null) ...[
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(
                  color: theme.colorScheme.errorContainer,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Row(
                  children: [
                    Icon(Icons.error_outline, size: 18, color: theme.colorScheme.error),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        authErrorMessage(l10n, error!),
                        style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.error),
                      ),
                    ),
                    IconButton(
                      tooltip: l10n.actionClose,
                      onPressed: () => ref.read(authProvider.notifier).clearError(),
                      icon: Icon(Icons.close, size: 18, color: theme.colorScheme.error),
                    ),
                  ],
                ),
              ),
            ],

            const SizedBox(height: 28),

            // Google Sign-In
            SizedBox(
              width: double.infinity,
              child: OutlinedButton(
                onPressed: isLoading ? null : () => ref.read(authProvider.notifier).signInWithGoogle(),
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size(double.infinity, 52),
                  maximumSize: Size.infinite,
                  side: BorderSide(color: context.appColors.outline),
                  shape: const StadiumBorder(),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    if (isLoading)
                      const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2))
                    else
                      Text('G', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: theme.colorScheme.onSurface)),
                    const SizedBox(width: 10),
                    Flexible(child: Text(l10n.continueWithGoogle, style: TextStyle(fontWeight: FontWeight.w500, color: theme.colorScheme.onSurface))),
                  ],
                ),
              ),
            ),

            // Desktop: the sign-in waits for the browser. Let the user stop
            // waiting (closed tab, wrong account) instead of a long spinner.
            if (isLoading && isDesktop) ...[
              const SizedBox(height: 6),
              TextButton(
                onPressed: () => ref.read(authProvider.notifier).cancelSignIn(),
                child: Text(l10n.actionCancel),
              ),
            ],

            // Apple Sign-In
            if (supportsAppleSignIn) ...[
              const SizedBox(height: 10),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: isLoading ? null : () => ref.read(authProvider.notifier).signInWithApple(),
                  style: FilledButton.styleFrom(
                    backgroundColor: theme.brightness == Brightness.dark ? Colors.white : Colors.black,
                    foregroundColor: theme.brightness == Brightness.dark ? Colors.black : Colors.white,
                    minimumSize: const Size(double.infinity, 52),
                    maximumSize: Size.infinite,
                    shape: const StadiumBorder(),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.apple, size: 20),
                      const SizedBox(width: 10),
                      Flexible(child: Text(l10n.continueWithApple, style: const TextStyle(fontWeight: FontWeight.w500))),
                    ],
                  ),
                ),
              ),
            ],

            const SizedBox(height: 20),

            // Restore purchases
            TextButton(
              onPressed: isLoading ? null : () => _restorePurchases(context, ref),
              child: Text(l10n.restoreAPurchase),
            ),
          ],
          ),
        ),
      ),
    );
  }
}

// ════════════════════════════════════════════
//  SIGNED IN: Full account management
// ════════════════════════════════════════════

class _SignedInBody extends ConsumerWidget {
  final AuthUser user;
  const _SignedInBody({required this.user});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final status = ref.watch(subscriptionProvider);

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 600),
        child: ListView(
          padding: const EdgeInsets.fromLTRB(0, Space.sm, 0, Space.huge),
          children: [
            _ProfileHeader(user: user),
            _PlanCard(status: status),
            if (status.hasCloudSync) const _CloudSyncCard(),
            _CommunityRows(userId: user.id),
            if (kGroceryIntegrationsEnabled) const _IntegrationsCard(),
            const _SignOutRows(),
          ],
        ),
      ),
    );
  }
}

// ════════════════════════════════════════════
//  PROFILE HEADER
// ════════════════════════════════════════════

class _ProfileHeader extends ConsumerStatefulWidget {
  final AuthUser user;
  const _ProfileHeader({required this.user});

  @override
  ConsumerState<_ProfileHeader> createState() => _ProfileHeaderState();
}

class _ProfileHeaderState extends ConsumerState<_ProfileHeader> {
  bool _uploadingAvatar = false;

  Future<void> _pickAvatarFromLibrary() async {
    final l10n = AppLocalizations.of(context)!;
    if (_uploadingAvatar) return;
    setState(() => _uploadingAvatar = true);

    try {
      final result = await ImageService.instance.pickAndUploadFromGallery();
      if (result == null) {
        if (mounted) setState(() => _uploadingAvatar = false);
        return;
      }

      final avatarPath = result.path;
      final success = await ref.read(authProvider.notifier).updateProfile(avatarUrl: avatarPath);

      if (!mounted) return;
      if (success) {
        AppSnackbar.success(context, l10n.accountProfilePictureUpdated);
      } else {
        AppSnackbar.error(context, l10n.accountProfilePictureUpdateFailed);
      }
    } catch (e) {
      if (mounted) AppSnackbar.error(context, l10n.accountFailedToUploadImage);
    } finally {
      if (mounted) setState(() => _uploadingAvatar = false);
    }
  }

  Future<void> _removeAvatar() async {
    final l10n = AppLocalizations.of(context)!;
    setState(() => _uploadingAvatar = true);
    try {
      final success = await ref.read(authProvider.notifier).updateProfile(avatarUrl: '');
      if (!mounted) return;
      if (success) {
        AppSnackbar.success(context, l10n.accountProfilePictureUpdated);
      } else {
        AppSnackbar.error(context, l10n.accountProfilePictureUpdateFailed);
      }
    } catch (e) {
      if (mounted) AppSnackbar.error(context, l10n.accountFailedToUploadImage);
    } finally {
      if (mounted) setState(() => _uploadingAvatar = false);
    }
  }

  void _showAvatarSheet() {
    final l10n = AppLocalizations.of(context)!;
    final hasAvatar = widget.user.avatarUrl != null && widget.user.avatarUrl!.isNotEmpty;

    Responsive.showAdaptiveSheet(
      context,
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SheetHandle(),
            const SizedBox(height: Space.lg),
            TouchGroup(children: [
              TouchRow(
                icon: Icons.photo_library_outlined,
                title: l10n.chooseFromLibrary,
                chevron: false,
                onTap: () {
                  Navigator.pop(ctx);
                  _pickAvatarFromLibrary();
                },
              ),
              if (hasAvatar)
                TouchRow(
                  icon: Icons.delete_outline_rounded,
                  title: l10n.removePhoto,
                  destructive: true,
                  chevron: false,
                  onTap: () {
                    Navigator.pop(ctx);
                    _removeAvatar();
                  },
                ),
            ]),
            const SizedBox(height: Space.xl),
          ],
        ),
      ),
    );
  }

  void _showEditNameSheet() {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final controller = TextEditingController(text: widget.user.name ?? '');
    final validCharsRegex = RegExp(r'^[\p{L}\p{N}\s.,\-_!?]+$', unicode: true);

    Responsive.showAdaptiveSheet(
      context,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setSheetState) {
            final text = controller.text.trim();
            final tooShort = text.isNotEmpty && text.length < 2;
            final hasInvalidChars = text.isNotEmpty && !validCharsRegex.hasMatch(text);
            final isValid = text.isNotEmpty && text.length >= 2 && !hasInvalidChars;

            String? errorText;
            if (hasInvalidChars) {
              errorText = l10n.nameContainsUnsupported;
            } else if (tooShort) {
              errorText = l10n.nameTooShort;
            }

            return SafeArea(
              child: Padding(
                padding: EdgeInsets.only(
                  left: 20, right: 20, top: 8, bottom: MediaQuery.of(ctx).viewInsets.bottom + 16,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Drag handle
                    Center(
                      child: const SheetHandle(top: 0),
                    ),
                    const SizedBox(height: 20),
                    Text(l10n.editDisplayName, style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w600)),
                    const SizedBox(height: 16),
                    Text(l10n.displayName, style: theme.textTheme.labelLarge),
                    const SizedBox(height: 6),
                    TextField(
                      controller: controller,
                      maxLength: 30,
                      autofocus: true,
                      decoration: InputDecoration(
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                        errorText: errorText,
                        counterText: '${controller.text.length}/30',
                      ),
                      onChanged: (_) => setSheetState(() {}),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      l10n.displayNameHelper,
                      style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.outline),
                    ),
                    const SizedBox(height: 20),
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton(
                        onPressed: isValid
                            ? () async {
                                final name = controller.text.trim();
                                Navigator.pop(ctx);
                                String? cooldownError;
                                final success = await ref.read(authProvider.notifier).updateProfile(
                                  name: name,
                                  errorCallback: (statusCode, body) {
                                    if (statusCode == 429 && body['error'] == 'name_cooldown') {
                                      final nextChangeAt = body['nextChangeAt'] as String?;
                                      if (nextChangeAt != null) {
                                        final date = DateTime.tryParse(nextChangeAt);
                                        if (date != null) {
                                          final formatted = MaterialLocalizations.of(context).formatMediumDate(date.toLocal());
                                          cooldownError = l10n.nameCooldownMessage(formatted);
                                        }
                                      }
                                      cooldownError ??= l10n.nameCooldownMessage('soon');
                                    } else if (statusCode == 400) {
                                      cooldownError = body['error']?.toString() ?? l10n.accountProfileUpdateFailed;
                                    }
                                  },
                                );
                                if (mounted) {
                                  if (success) {
                                    AppSnackbar.success(context, l10n.accountProfileUpdated);
                                  } else if (cooldownError != null) {
                                    AppSnackbar.warning(context, cooldownError!);
                                  } else {
                                    AppSnackbar.error(context, l10n.accountProfileUpdateFailed);
                                  }
                                }
                              }
                            : null,
                        style: FilledButton.styleFrom(
                          minimumSize: const Size(double.infinity, 52),
                          maximumSize: Size.infinite,
                        ),
                        child: Text(l10n.saveName),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final user = widget.user;

    final c = context.appColors;
    final l10n = AppLocalizations.of(context)!;
    const size = 68.0;

    return Padding(
      padding: const EdgeInsets.fromLTRB(Space.xl, Space.sm, Space.sm, Space.xl),
      child: Row(
        children: [
          Tooltip(
            message: l10n.editChangePhoto,
            child: InkWell(
              customBorder: const CircleBorder(),
              onTap: _uploadingAvatar ? null : _showAvatarSheet,
              child: Container(
                width: size,
                height: size,
                decoration: BoxDecoration(shape: BoxShape.circle, color: c.selectedFill),
                child: _uploadingAvatar
                    ? const Center(child: SizedBox(width: 26, height: 26, child: CircularProgressIndicator(strokeWidth: 2.5)))
                    : resolveAvatarUrlOrNull(user.avatarUrl) != null
                        ? ClipOval(
                            child: Image.network(
                              resolveAvatarUrl(user.avatarUrl!),
                              width: size,
                              height: size,
                              fit: BoxFit.cover,
                              cacheWidth: 204, // sharp on 3x screens
                              cacheHeight: 204,
                              errorBuilder: (_, _, _) => _avatarFallback(theme, user),
                            ),
                          )
                        : _avatarFallback(theme, user),
              ),
            ),
          ),
          const SizedBox(width: Space.lg),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  user.displayName,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontSize: 23,
                    height: 1.2,
                    fontWeight: FontWeight.w600,
                    color: c.textPrimary,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  user.email,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(fontSize: 14.5, color: c.textTertiary),
                ),
              ],
            ),
          ),
          TextButton(onPressed: _showEditNameSheet, child: Text(l10n.actionEdit)),
        ],
      ),
    );
  }

  Widget _avatarFallback(ThemeData theme, AuthUser user) {
    final initial = user.displayName.isNotEmpty ? user.displayName[0].toUpperCase() : '?';
    return Center(
      child: Text(
        initial,
        style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: theme.accentText),
      ),
    );
  }
}

// ════════════════════════════════════════════
//  PLAN
// ════════════════════════════════════════════

/// What you have, in one card: the plan's name, what it does, and either the
/// way to Premium or when it renews.
class _PlanCard extends ConsumerWidget {
  final SubscriptionStatus status;
  const _PlanCard({required this.status});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context)!;
    final c = context.appColors;
    final expires = status.expirationDate;
    final date = expires == null ? null : MaterialLocalizations.of(context).formatMediumDate(expires.toLocal());
    final family = status.tier == SubscriptionTier.family;

    final String title;
    final String body;
    if (!status.isPro) {
      title = l10n.planLabel(l10n.tierFreeName);
      body = l10n.premiumPitch;
    } else {
      title = l10n.planLabel(family ? l10n.paywallPlanFamily : l10n.tierPremiumName);
      body = family ? l10n.sharedWithMembers : l10n.cloudSyncEnabled;
    }
    final note = !status.isPro
        ? null
        : status.isCancelled && date != null
            ? '${l10n.cancelled}, ${l10n.accessUntil} $date'
            : status.tier == SubscriptionTier.premium
                ? l10n.lifetimeNeverExpires
                : date == null
                    ? null
                    : '${l10n.renews}: $date';

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: Space.lg),
      child: Material(
        color: c.card,
        borderRadius: Radii.cardAll,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(Space.lg + 2, Space.lg + 2, Space.lg + 2, Space.sm),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: theme.textTheme.titleLarge?.copyWith(
                  fontSize: 20,
                  fontWeight: FontWeight.w600,
                  color: c.textPrimary,
                ),
              ),
              const SizedBox(height: Space.xs),
              Text(body, style: TextStyle(fontSize: 15, height: 1.4, color: c.textSecondary)),
              if (note != null) ...[
                const SizedBox(height: Space.xs),
                Text(
                  note,
                  style: TextStyle(
                    fontSize: 15,
                    height: 1.4,
                    color: status.isCancelled ? c.destructive : c.textSecondary,
                  ),
                ),
              ],
              if (!status.isPro) ...[
                const SizedBox(height: Space.lg),
                FilledButton(
                  onPressed: () => context.push('/upgrade'),
                  style: FilledButton.styleFrom(
                    minimumSize: const Size(double.infinity, 52),
                    maximumSize: Size.infinite,
                  ),
                  child: Text(l10n.getPremium),
                ),
              ],
              const SizedBox(height: Space.xs),
              Center(
                child: TextButton(
                  onPressed: () => _restorePurchases(context, ref),
                  child: Text(l10n.restoreAPurchase),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ════════════════════════════════════════════
//  COMMUNITY
// ════════════════════════════════════════════

/// Your publications with all their saves, and how many people follow you.
class _CommunityRows extends StatefulWidget {
  final String userId;
  const _CommunityRows({required this.userId});

  @override
  State<_CommunityRows> createState() => _CommunityRowsState();
}

class _CommunityRowsState extends State<_CommunityRows> {
  int? _published;
  int _saves = 0;
  int? _followers;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final service = CommunityService.instance;
    try {
      final pubs = await service.fetchMyPublications();
      if (!mounted || pubs == null) return;
      setState(() {
        _published = pubs.length;
        _saves = pubs.fold(0, (sum, p) => sum + p.downloadCount);
      });
      if (pubs.isEmpty) return;
      final profile = await service.getCreatorProfile(widget.userId);
      if (mounted && profile != null) setState(() => _followers = profile.followerCount);
    } catch (_) {
      // Offline: the rows still open their pages, without the numbers.
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final published = _published;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TouchGroupLabel(l10n.communitySection),
        TouchGroup(children: [
          TouchRow(
            title: l10n.communityMyPublications,
            subtitle: published == null
                ? null
                : published == 0
                    ? l10n.communityNoPublicationsYet
                    : l10n.countSaves(_saves),
            onTap: () => context.push('/community/my-publications'),
          ),
          if (_followers != null)
            TouchRow(
              title: l10n.accountFollowersRow,
              value: MaterialLocalizations.of(context).formatDecimal(_followers!),
              onTap: () => context.push('/community/creator/${widget.userId}'),
            ),
          TouchRow(
            title: l10n.blockedPeople,
            onTap: () => context.push('/settings/account/blocked'),
          ),
          TouchRow(
            title: l10n.myShareLinks,
            onTap: () => context.push('/settings/account/links'),
          ),
        ]),
      ],
    );
  }
}

// ════════════════════════════════════════════
//  CLOUD SYNC CARD
// ════════════════════════════════════════════

class _CloudSyncCard extends ConsumerStatefulWidget {
  const _CloudSyncCard();

  @override
  ConsumerState<_CloudSyncCard> createState() => _CloudSyncCardState();
}

class _CloudSyncCardState extends ConsumerState<_CloudSyncCard> {
  bool _syncing = false;

  Future<void> _doSync() async {
    if (_syncing) return;
    setState(() => _syncing = true);
    // Through the provider, so that what the sidebar and this card show
    // follows the outcome.
    final result = await ref.read(syncProvider.notifier).sync();
    if (!mounted) return;
    setState(() => _syncing = false);
    final l10n = AppLocalizations.of(context)!;
    if (result.success) {
      AppSnackbar.success(context, l10n.syncSuccess(result.pushedCount, result.pulledCount));
    } else if (result.notEntitled) {
      AppSnackbar.error(context, l10n.syncNotInPlan);
    } else {
      // The result's error is English for the log: say it in the user's
      // language, telling a missing connection apart.
      AppSnackbar.error(context, result.offline ? l10n.errorNetworkMessage : l10n.syncFailed);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    // A background sync that failed for a reason that does not go away by
    // itself (see SyncNotifier) shows here too: phones have no sidebar.
    final sync = ref.watch(syncProvider);
    final failed = !_syncing && sync.hasError;
    final warn = failed || (!_syncing && SyncService.instance.photosStuck);

    final c = context.appColors;
    return Padding(
      padding: const EdgeInsets.only(top: Space.md),
      child: TouchGroup(children: [
        TouchRow(
          title: l10n.accountCloudSync,
          subtitle: _syncing
              ? l10n.syncing
              : failed
                  ? (sync.notEntitled ? l10n.syncNotInPlan : l10n.syncFailed)
                  : l10n.syncDescription,
          trailing: _syncing
              ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2))
              : TextButton(onPressed: _doSync, child: Text(l10n.accountSyncNow)),
        ),
        // In full, however long: it says which photos and what to do.
        if (warn && !failed)
          Padding(
            padding: const EdgeInsets.fromLTRB(Space.lg, Space.md, Space.lg, Space.md),
            child: Text(
              l10n.syncPhotosStuckDetail,
              style: TextStyle(fontSize: 14, height: 1.4, color: c.destructive),
            ),
          ),
        // Shared cookbooks, shared lists and the pantry can fail on their own.
        if (!_syncing) const SyncHealthTiles(),
        TouchRow(
          title: l10n.syncStatusTitle,
          subtitle: l10n.syncStatusDetail,
          onTap: () => context.push(syncStatusPath),
        ),
      ]),
    );
  }
}

// ════════════════════════════════════════════
//  INTEGRATIONS CARD
// ════════════════════════════════════════════

class _IntegrationsCard extends ConsumerStatefulWidget {
  const _IntegrationsCard();

  @override
  ConsumerState<_IntegrationsCard> createState() => _IntegrationsCardState();
}

class _IntegrationsCardState extends ConsumerState<_IntegrationsCard> {
  bool _krogerConfigured = false;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _checkStatus();
  }

  Future<void> _checkStatus() async {
    final kr = await GroceryService.isConfigured(GroceryProvider.kroger);
    if (mounted) {
      setState(() {
        _krogerConfigured = kr;
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context)!;

    return _CardSection(
      title: l10n.integrationsSection,
      children: [
        // Kroger (grocery integrations disabled for now — see kGroceryIntegrationsEnabled)
        if (kGroceryIntegrationsEnabled)
          ListTile(
            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 2),
            leading: Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: const Color(0xFF0068B5).withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Center(child: Text('\u{1F3EA}', style: TextStyle(fontSize: 18))),
            ),
            title: Text(l10n.kroger, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w500)),
          subtitle: Text(
            _loading
                ? l10n.integrationsChecking
                : _krogerConfigured
                    ? l10n.integrationsConnectedManage
                    : l10n.integrationsTapToSignIn,
            style: TextStyle(
              fontSize: 13,
              color: _krogerConfigured ? const Color(0xFF43B02A) : theme.colorScheme.outline,
            ),
          ),
          trailing: _krogerConfigured
              ? const Icon(Icons.check_circle, color: Color(0xFF43B02A), size: 20)
              : Icon(Icons.chevron_right, size: 20, color: theme.colorScheme.outline.withValues(alpha: 0.5)),
          onTap: () => _showKrogerOptions(context),
        ),
      ],
    );
  }

  void _showKrogerOptions(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    Responsive.showAdaptiveSheet(
      context,
      builder: (ctx) => SafeArea(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(children: [
              const Text('\u{1F3EA}', style: TextStyle(fontSize: 24)),
              const SizedBox(width: 12),
              Text(l10n.kroger, style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
              if (_krogerConfigured) ...[
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: const Color(0xFF43B02A).withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(l10n.connected,
                      style: const TextStyle(color: Color(0xFF43B02A), fontSize: 11, fontWeight: FontWeight.w600)),
                ),
              ],
            ]),
          ),
          if (!_krogerConfigured)
            ListTile(
              leading: const Icon(Icons.login),
              title: Text(l10n.signInToKroger),
              subtitle: Text(l10n.connectToAddItems),
              onTap: () async {
                Navigator.pop(ctx);
                await GroceryService.krogerStartOAuthLogin();
              },
            ),
          ListTile(
            leading: const Icon(Icons.location_on_outlined),
            title: Text(l10n.setPreferredStore),
            subtitle: Text(l10n.searchByZipCode),
            onTap: () {
              Navigator.pop(ctx);
              _showKrogerLocationDialog(context);
            },
          ),
          if (_krogerConfigured)
            ListTile(
              leading: Icon(Icons.link_off, color: theme.colorScheme.error),
              title: Text(l10n.disconnect, style: TextStyle(color: theme.colorScheme.error)),
              onTap: () async {
                Navigator.pop(ctx);
                await GroceryService.disconnect(GroceryProvider.kroger);
                _checkStatus();
              },
            ),
          const SizedBox(height: 16),
        ]),
      ),
    );
  }

  void _showKrogerLocationDialog(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final controller = TextEditingController();
    final theme = Theme.of(context);
    showDialog(
      context: context,
      builder: (ctx) {
        List<Map<String, dynamic>> results = [];
        bool searching = false;
        return StatefulBuilder(
          builder: (ctx, ss) => AlertDialog(
            title: Text(l10n.findYourKrogerStore),
            content: Column(mainAxisSize: MainAxisSize.min, children: [
              TextField(
                controller: controller,
                decoration: InputDecoration(
                  hintText: l10n.enterZipCode,
                  border: const OutlineInputBorder(),
                  suffixIcon: IconButton(
                    icon: searching
                        ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2))
                        : const Icon(Icons.search),
                    tooltip: l10n.searchTitle,
                    onPressed: () async {
                      final zip = controller.text.trim();
                      if (zip.isEmpty) return;
                      ss(() => searching = true);
                      final locs = await GroceryService.krogerSearchLocations(zip);
                      ss(() {
                        results = locs;
                        searching = false;
                      });
                    },
                  ),
                ),
                keyboardType: TextInputType.number,
              ),
              if (results.isNotEmpty) ...[
                const SizedBox(height: 12),
                ConstrainedBox(
                  constraints: const BoxConstraints(maxHeight: 200),
                  child: ListView.builder(
                    shrinkWrap: true,
                    itemCount: results.length,
                    itemBuilder: (_, i) {
                      final loc = results[i];
                      return ListTile(
                        dense: true,
                        title: Text(loc['name'] ?? l10n.accountStoreFallback),
                        subtitle: Text(
                          '${loc['address'] ?? ''}, ${loc['city'] ?? ''} ${loc['state'] ?? ''}',
                          style: theme.textTheme.bodySmall,
                        ),
                        onTap: () async {
                          final id = loc['id']?.toString();
                          if (id != null) await GroceryService.setKrogerLocation(id);
                          if (ctx.mounted) Navigator.pop(ctx);
                          if (context.mounted) AppSnackbar.success(context, l10n.storeSet(loc['name'] ?? 'Kroger'));
                        },
                      );
                    },
                  ),
                ),
              ],
            ]),
            actions: [TextButton(onPressed: () => Navigator.pop(ctx), child: Text(l10n.actionClose))],
          ),
        );
      },
    );
  }
}

// ════════════════════════════════════════════
//  SIGN OUT, DELETE ACCOUNT
// ════════════════════════════════════════════

class _SignOutRows extends ConsumerWidget {
  const _SignOutRows();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    return Padding(
      padding: const EdgeInsets.only(top: Space.md + 2),
      child: TouchGroup(children: [
        // Sign out (no confirmation). Stay on this page: it switches to the
        // signed-out view. Popping it left a blank window on desktop, where
        // it is the only page (sidebar) or the settings pane's root.
        TouchRow(
          title: l10n.signOut,
          chevron: false,
          onTap: () => ref.read(authProvider.notifier).signOut(),
        ),
        TouchRow(
          title: l10n.signOutEverywhere,
          chevron: false,
          onTap: () => _signOutEverywhere(context, ref),
        ),
        // Asks for DELETE to be typed first.
        TouchRow(
          title: l10n.deleteAccount,
          destructive: true,
          chevron: false,
          onTap: () => _confirmDeleteAccount(context, ref),
        ),
      ]),
    );
  }

  Future<void> _signOutEverywhere(BuildContext context, WidgetRef ref) async {
    final l10n = AppLocalizations.of(context)!;
    final sure = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.signOutEverywhere),
        content: Text(l10n.signOutEverywhereBody),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: Text(l10n.actionCancel)),
          FilledButton(onPressed: () => Navigator.pop(ctx, true), child: Text(l10n.signOutEverywhere)),
        ],
      ),
    );
    if (sure != true) return;
    final done = await ref.read(authProvider.notifier).signOutEverywhere();
    if (!context.mounted) return;
    done
        ? AppSnackbar.success(context, l10n.signOutEverywhereDone)
        : AppSnackbar.error(context, l10n.signOutEverywhereFailed);
  }

  void _confirmDeleteAccount(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final controller = TextEditingController();

    showDialog(
      context: context,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setDialogState) {
            final canDelete = isDeleteWord(l10n, controller.text);
            return AlertDialog(
              icon: Icon(Icons.warning_amber_rounded, color: theme.colorScheme.error, size: 32),
              title: Text(l10n.deleteAccountTitle),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(l10n.deleteAccountWarning, style: theme.textTheme.bodyMedium),
                  const SizedBox(height: 16),
                  Text(l10n.typeDeleteToConfirmAccount, style: theme.textTheme.labelLarge),
                  const SizedBox(height: 8),
                  TextField(
                    controller: controller,
                    decoration: InputDecoration(
                      hintText: l10n.typeDeleteHint,
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                    ),
                    onChanged: (_) => setDialogState(() {}),
                  ),
                ],
              ),
              actions: [
                TextButton(onPressed: () => Navigator.pop(ctx), child: Text(l10n.actionCancel)),
                FilledButton(
                  style: FilledButton.styleFrom(backgroundColor: theme.colorScheme.error),
                  onPressed: canDelete
                      ? () async {
                          Navigator.pop(ctx);
                          final success = await ref.read(authProvider.notifier).deleteAccount();
                          // On success the page switches to the signed-out
                          // view (no pop, as for sign out).
                          if (!success && context.mounted) {
                            AppSnackbar.info(context, l10n.deleteAccountFailed);
                          }
                        }
                      : null,
                  child: Text(l10n.deleteForever),
                ),
              ],
            );
          },
        );
      },
    );
  }
}

// ════════════════════════════════════════════
//  CARD SECTION (reusable wrapper)
// ════════════════════════════════════════════

class _CardSection extends StatelessWidget {
  final String title;
  final List<Widget> children;
  const _CardSection({required this.title, required this.children});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [TouchGroupLabel(title), TouchGroup(children: children)],
    );
  }
}
