import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:share_plus/share_plus.dart';
import '../../utils/share_origin.dart';

import '../../providers/database_provider.dart';
import '../../providers/subscription_provider.dart';
import '../../services/auth_service.dart';
import '../../services/share_snapshot.dart';
import '../../services/family_service.dart';
import '../../services/collab_service.dart';
import '../../services/revenuecat_service.dart';
import '../../l10n/app_localizations.dart';
import 'app_snackbar.dart';
import 'person_avatar.dart';
import 'share_link_dialogs.dart';
import '../../utils/responsive_utils.dart';
import 'sheet_chrome.dart';
import '../../theme/app_colors.dart';

// ════════════════════════════════════════════
//  Permission labels
// ════════════════════════════════════════════

// (value, label, description) — Google-Docs-style permission levels.
List<(String, String, String)> _cookbookPerms(AppLocalizations l10n) => [
  ('edit', l10n.familySheetPermCanEdit, l10n.familySheetPermCanEditDesc),
  ('read', l10n.familySheetPermViewOnly, l10n.familySheetPermViewOnlyDesc),
];

List<(String, String, String)> _listPerms(AppLocalizations l10n) => [
  ('full', l10n.familySheetPermEditItems, l10n.familySheetPermEditItemsDesc),
  ('check', l10n.familySheetPermCheckItems, l10n.familySheetPermCheckItemsDesc),
  ('read', l10n.familySheetPermViewOnly, l10n.familySheetPermViewOnlyDesc),
];

/// Shows a share bottom sheet for a cookbook or shopping list.
///
/// Provides two modes:
///   1. One-Time Link — free, 24h expiry, snapshot download
///   2. Family Share — subscription, per-member permissions, real-time sync
void showResourceShareSheet(
    BuildContext context, {
      required String resourceType, // 'cookbook' | 'shopping_list'
      required String resourceId,
      required String resourceName,
      bool familyOnly = false,
    }) {
  Responsive.showAdaptiveSheet(
    context,
    useRootNavigator: true,
    builder: (ctx) => DraggableScrollableSheet(
      initialChildSize: familyOnly ? 0.5 : 0.6,
      minChildSize: 0.3,
      maxChildSize: 0.85,
      expand: false,
      builder: (ctx, scrollController) => _ResourceShareSheet(
        resourceType: resourceType,
        resourceId: resourceId,
        resourceName: resourceName,
        scrollController: scrollController,
        familyOnly: familyOnly,
      ),
    ),
  );
}

class _ResourceShareSheet extends ConsumerStatefulWidget {
  final String resourceType;
  final String resourceId;
  final String resourceName;
  final ScrollController scrollController;
  final bool familyOnly;

  const _ResourceShareSheet({
    required this.resourceType,
    required this.resourceId,
    required this.resourceName,
    required this.scrollController,
    this.familyOnly = false,
  });

  @override
  ConsumerState<_ResourceShareSheet> createState() => _ResourceShareSheetState();
}

class _ResourceShareSheetState extends ConsumerState<_ResourceShareSheet> {
  final _family = FamilyService.instance;
  final _auth = AuthService.instance;

  bool _loading = true;
  List<FamilyShareInfo> _existingShares = [];
  ShareLinkInfo? _activeLink;   // one-time "send a copy" link
  ShareLinkInfo? _collabLink;   // live collaboration invite link
  late String _collabPermission; // default permission for new collab links
  bool _creatingCollab = false;
  bool _creatingLink = false;   // one-time link being made (photos going up)
  bool _loadFailed = false;     // who has access is not known
  bool _busy = false;           // access being changed or ended
  bool _hasNotes = false;       // a recipe in the cookbook has own notes
  bool _includeNotes = false;

  /// The last live link was turned off here: the next one must be new.
  bool _linkEnded = false;

  /// The shared list's id, which sharing can move (see createCollabLink).
  late String _resourceId = widget.resourceId;

  bool get _isCookbook => widget.resourceType == 'cookbook';
  bool get _hasFamilyTier {
    // Sharing a shopping list is free; sharing a cookbook requires a paid plan.
    if (!_isCookbook) return true;
    final tier = ref.read(subscriptionProvider).tier;
    return tier.index >= SubscriptionTier.premium.index;
  }
  List<(String, String, String)> _permOptions(AppLocalizations l10n) => _isCookbook ? _cookbookPerms(l10n) : _listPerms(l10n);

  @override
  void initState() {
    super.initState();
    _collabPermission = _isCookbook ? 'edit' : 'full';
    _loadData();
  }

  Future<void> _loadData() async {
    // Load the people this resource is shared with and its live link. No
    // family required (a collaboration is just per-resource FamilyShare
    // grants created via link).
    List<FamilyShareInfo>? shares = [];
    List<ShareLinkInfo>? links = [];
    if (_auth.isSignedIn) {
      (shares, links) = await (
        _family.loadShares(widget.resourceType, _resourceId),
        _family.getMyShareLinks(),
      ).wait;
    }
    var hasNotes = false;
    if (_isCookbook && !widget.familyOnly) {
      final recipes = await ref.read(recipeDaoProvider).getRecipesForCookbook(_resourceId);
      hasNotes = recipes.any((r) => r.notes?.trim().isNotEmpty ?? false);
    }

    if (mounted) {
      setState(() {
        _loadFailed = shares == null || links == null;
        if (shares != null) _existingShares = shares;
        if (links != null) {
          final live = links.where((l) => l.isLive && l.isFor(widget.resourceType, _resourceId)).firstOrNull;
          _collabLink = live;
          final allowed = live?.permission;
          if (_permOptions(AppLocalizations.of(context)!).any((o) => o.$1 == allowed)) _collabPermission = allowed!;
        }
        _hasNotes = hasNotes;
        _loading = false;
      });
    }
  }

  /// Runs a change to who has access, then shows how things stand now.
  Future<void> _change(Future<bool> Function() action, {String? success, required String failure}) async {
    if (_busy) return;
    setState(() => _busy = true);
    final ok = await action();
    await _loadData();
    if (!mounted) return;
    setState(() => _busy = false);
    if (!ok) {
      AppSnackbar.error(context, failure);
    } else if (success != null) {
      AppSnackbar.success(context, success);
    }
  }

  Future<void> _removePerson(FamilyShareInfo share) async {
    final l10n = AppLocalizations.of(context)!;
    final name = share.sharedWithName ?? share.sharedWithEmail ?? l10n.shareUnknownMember;
    final sure = await confirmEndAccess(context,
        title: l10n.shareRemovePersonTitle(name), body: l10n.shareRemovePersonBody, action: l10n.actionRemove);
    if (!sure || !mounted) return;
    _linkEnded = true;
    await _change(() => _family.removePerson(share),
        success: l10n.sharePersonRemoved(name), failure: l10n.shareRemoveFailed);
  }

  Future<void> _stopSharing() async {
    final l10n = AppLocalizations.of(context)!;
    final sure = await confirmEndAccess(context,
        title: l10n.shareStopTitle(widget.resourceName), body: l10n.shareStopBody, action: l10n.shareStop);
    if (!sure || !mounted) return;
    _linkEnded = true;
    await _change(() => _family.stopSharing(widget.resourceType, _resourceId),
        success: l10n.shoppingSharingStopped, failure: l10n.shareStopFailed);
  }

  Future<void> _turnOffLiveLink() async {
    final off = await turnOffShareLink(context, _collabLink!);
    if (off && mounted) {
      setState(() {
        _collabLink = null;
        _linkEnded = true;
      });
    }
  }

  /// What people who join through the link may do. A link that is out
  /// already changes with it.
  Future<void> _setLinkPermission(String permission) async {
    final before = _collabPermission;
    if (permission == before && _collabLink?.permission != null) return;
    setState(() => _collabPermission = permission);
    if (_collabLink == null) return;
    final l10n = AppLocalizations.of(context)!;
    await _change(() async {
      final snapshot = _isCookbook ? null : await CollabService.instance.buildListSnapshot(_resourceId);
      final link =
          await _family.createCollabLink(widget.resourceType, _resourceId, permission, snapshot: snapshot);
      if (link == null && mounted) setState(() => _collabPermission = before);
      return link != null;
    }, failure: l10n.sharePermissionFailed);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context)!;

    return Column(
      children: [
        // ── Drag handle ──
        Center(
          child: const SheetHandle(top: 12, bottom: 8),
        ),

        // ── Header ──
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
          child: Row(children: [
            Icon(Icons.share, color: theme.accentText),
            const SizedBox(width: 12),
            Expanded(child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(_isCookbook ? l10n.shareCookbook : l10n.shareShoppingList,
                    style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
                Text(widget.resourceName,
                    style: TextStyle(color: theme.colorScheme.outline, fontSize: 13),
                    maxLines: 1, overflow: TextOverflow.ellipsis),
              ],
            )),
            IconButton(icon: const Icon(Icons.close), tooltip: MaterialLocalizations.of(context).closeButtonTooltip, onPressed: () => Navigator.pop(context)),
          ]),
        ),

        const Divider(height: 1),

        // ── Content ──
        Expanded(
          child: _loading
              ? const Center(child: CircularProgressIndicator())
              : ListView(
            controller: widget.scrollController,
            padding: const EdgeInsets.all(20),
            children: [
              // ━━━ LIVE COLLABORATION ━━━
              _SectionHeader(
                icon: Icons.groups_rounded,
                title: l10n.familySheetCollaborateLive,
                about: l10n.shareLiveExplained,
                // Reflect the permission the user has actually selected below,
                // so the copy never overstates access.
                subtitle: _isCookbook
                    ? (_collabPermission == 'read'
                        ? l10n.familySheetInviteViewCookbook
                        : l10n.familySheetInviteEditCookbook)
                    : switch (_collabPermission) {
                        'read' => l10n.shareLinkViewDesc,
                        'check' => l10n.shareLinkCheckDesc,
                        _ => l10n.shareLinkEditDesc,
                      },
              ),
              const SizedBox(height: 10),

              if (_isCookbook && !_hasFamilyTier) ...[
                _UpgradeCard(
                  message: l10n.familySheetCookbookNeedsPlan,
                  onUpgrade: () {
                    Navigator.pop(context);
                    context.push('/upgrade');
                  },
                ),
              ] else if (!_auth.isSignedIn) ...[
                _InfoCard(message: l10n.shareFamilySignIn, icon: Icons.login),
              ] else ...[
                if (_loadFailed) ...[
                  _InfoCard(message: l10n.shareLoadFailed, icon: Icons.cloud_off_rounded),
                  Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: TextButton(onPressed: _busy ? null : _loadData, child: Text(l10n.actionRetry)),
                  ),
                  const SizedBox(height: 8),
                ],
                // People with access (owner + everyone who joined). Each row
                // lets the owner change a member's permission or remove them.
                if (_existingShares.isNotEmpty) ...[
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Text(l10n.familySheetPeopleWithAccess, style: theme.textTheme.labelLarge?.copyWith(color: theme.colorScheme.outline)),
                  ),
                  ..._existingShares.map((share) => _ExistingShareTile(
                    share: share,
                    permOptions: _permOptions(l10n),
                    onPermissionChanged: (newPerm) => _change(
                      () => _family.updateSharePermission(share.id, newPerm),
                      failure: l10n.sharePermissionFailed,
                    ),
                    onRevoke: () => _removePerson(share),
                  )),
                  const SizedBox(height: 16),
                ],

                // Invite link + default permission.
                Text(l10n.familySheetInviteWithLink, style: theme.textTheme.labelLarge?.copyWith(color: theme.colorScheme.outline)),
                const SizedBox(height: 8),
                _PermissionDropdown(
                  value: _collabPermission,
                  options: _permOptions(l10n),
                  onChanged: _setLinkPermission,
                ),
                const SizedBox(height: 10),
                if (_collabLink != null)
                  _LinkCard(link: _collabLink!, onRevoke: _busy ? null : _turnOffLiveLink)
                else
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      onPressed: _creatingCollab ? null : _createCollabLink,
                      icon: _creatingCollab
                          ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2))
                          : const Icon(Icons.link_rounded, size: 18),
                      label: Text(l10n.familySheetCreateInviteLink),
                    ),
                  ),
                if (_collabLink != null || _existingShares.isNotEmpty)
                  Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: TextButton(
                      onPressed: _busy ? null : _stopSharing,
                      style: TextButton.styleFrom(foregroundColor: theme.colorScheme.error),
                      child: Text(l10n.shareStop),
                    ),
                  ),
              ],

              const SizedBox(height: 28),

              // ━━━ SEND A COPY (one-time snapshot) ━━━
              if (!widget.familyOnly) ...[
                _SectionHeader(
                  icon: Icons.content_copy_rounded,
                  title: l10n.familySheetSendCopy,
                  subtitle: l10n.shareCopyExplained,
                ),
                const SizedBox(height: 8),
                if (_activeLink != null) ...[
                  _LinkCard(link: _activeLink!, onRevoke: () async {
                    final off = await turnOffShareLink(context, _activeLink!);
                    if (off && mounted) setState(() => _activeLink = null);
                  }),
                ] else ...[
                  if (_hasNotes)
                    IncludeNotesSwitch(
                      value: _includeNotes,
                      onChanged: (v) => setState(() => _includeNotes = v),
                    ),
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      onPressed: _creatingLink ? null : _createOneTimeLink,
                      icon: _creatingLink
                          ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2))
                          : const Icon(Icons.add_link, size: 18),
                      label: Text(l10n.shareGenerateLink),
                    ),
                  ),
                ],
              ],
            ],
          ),
        ),
      ],
    );
  }

  // ────────────────────────────────────
  //  One-time link
  // ────────────────────────────────────

  Future<void> _createOneTimeLink() async {
    final l10n = AppLocalizations.of(context)!;
    if (!_auth.isSignedIn) {
      AppSnackbar.error(context, l10n.shareSignInRequired);
      return;
    }
    if (_creatingLink) return;
    setState(() => _creatingLink = true);

    // Both ship a self-contained snapshot, so the copy link works for free /
    // unsynced cookbooks and lists, and shows them as they are now.
    ShareLinkInfo? link;
    var tooLarge = false;
    var photosLeftOut = 0;
    try {
      if (_isCookbook) {
        final cookbook = await ref.read(cookbookDaoProvider).getCookbookById(_resourceId);
        if (cookbook != null) {
          final result = await createCookbookShareLink(ref.read(databaseProvider), cookbook,
              includeNotes: _includeNotes);
          link = result.link;
          tooLarge = result.tooLarge;
          photosLeftOut = result.photosLeftOut;
        }
      } else {
        final snapshot = await CollabService.instance.buildListSnapshot(_resourceId);
        link = await _family.createShareLink(widget.resourceType, _resourceId, snapshot: snapshot);
      }
    } catch (e) {
      debugPrint('[Share] one-time link: $e');
    }
    if (!mounted) return;
    setState(() => _creatingLink = false);
    if (link != null) {
      setState(() => _activeLink = link);
      if (photosLeftOut > 0) AppSnackbar.info(context, l10n.shareLinkPhotosLeftOut(photosLeftOut));
    } else {
      AppSnackbar.error(context, tooLarge ? l10n.shareCookbookTooLarge : l10n.shareCreateFailed);
    }
  }

  /// Create a LIVE collaboration invite link and copy it to the clipboard.
  Future<void> _createCollabLink() async {
    final l10n = AppLocalizations.of(context)!;
    if (!_auth.isSignedIn) {
      AppSnackbar.error(context, l10n.shareSignInRequired);
      return;
    }
    setState(() => _creatingCollab = true);
    final snapshot = _isCookbook
        ? null
        : await CollabService.instance.buildListSnapshot(_resourceId);
    final link = await _family.createCollabLink(
        widget.resourceType, _resourceId, _collabPermission,
        snapshot: snapshot, rotate: _linkEnded);
    if (!mounted) return;
    if (link == null) {
      setState(() => _creatingCollab = false);
      AppSnackbar.error(context, l10n.shareCreateFailed);
      return;
    }
    // Start syncing this list right away so the owner's edits propagate.
    // The owner always has full rights — _collabPermission is what INVITEES
    // get; using it here locked the owner out of their own list (e.g. a
    // "check only" link made the owner check-only until the next pull).
    // A shared list can have moved to an id of its own (see createCollabLink).
    if (link.resourceId.isNotEmpty) _resourceId = link.resourceId;
    if (!_isCookbook) await CollabService.instance.markCollab(_resourceId, 'full');
    if (!mounted) return;
    setState(() {
      _collabLink = link;
      _linkEnded = false;
      _creatingCollab = false;
    });
    await _loadData(); // the owner now appears in "People with access"
    if (!mounted) return;
    Clipboard.setData(ClipboardData(text: link.url));
    AppSnackbar.success(context, l10n.familySheetInviteCopied);
  }
}

// ════════════════════════════════════════════
//  SUB-WIDGETS
// ════════════════════════════════════════════

class _SectionHeader extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;

  /// How it works, in plain words.
  final String? about;

  const _SectionHeader({required this.icon, required this.title, required this.subtitle, this.about});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 20, color: theme.accentText),
        const SizedBox(width: 10),
        Expanded(child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600)),
            if (about != null)
              Text(about!, style: TextStyle(fontSize: 13, height: 1.35, color: theme.colorScheme.outline)),
            Text(subtitle, style: TextStyle(fontSize: 13, height: 1.35, color: theme.colorScheme.outline)),
          ],
        )),
      ],
    );
  }
}

class _InfoCard extends StatelessWidget {
  final String message;
  final IconData icon;

  const _InfoCard({required this.message, required this.icon});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.4),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(children: [
        Icon(icon, size: 20, color: theme.colorScheme.outline),
        const SizedBox(width: 12),
        Expanded(child: Text(message, style: TextStyle(color: theme.colorScheme.outline, fontSize: 13))),
      ]),
    );
  }
}

class _UpgradeCard extends StatelessWidget {
  final String message;
  final VoidCallback onUpgrade;

  const _UpgradeCard({required this.message, required this.onUpgrade});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context)!;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.3)),
      ),
      child: Column(
        children: [
          Row(children: [
            Icon(Icons.star, size: 20, color: Theme.of(context).accentText),
            const SizedBox(width: 12),
            Expanded(child: Text(message, style: TextStyle(color: theme.colorScheme.onSurface, fontSize: 13))),
          ]),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              onPressed: onUpgrade,
              icon: const Icon(Icons.star, size: 16),
              label: Text(l10n.shareUpgrade),
            ),
          ),
        ],
      ),
    );
  }
}

class _LinkCard extends StatelessWidget {
  final ShareLinkInfo link;
  final VoidCallback? onRevoke;

  const _LinkCard({required this.link, this.onRevoke});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context)!;
    final collab = link.isLive;

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: theme.colorScheme.primaryContainer.withValues(alpha: 0.3),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: theme.colorScheme.primary.withValues(alpha: 0.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(children: [
            Expanded(
              child: Text(link.url, style: const TextStyle(fontSize: 13, fontFamily: 'monospace'),
                  maxLines: 1, overflow: TextOverflow.ellipsis),
            ),
            IconButton(
              icon: const Icon(Icons.copy, size: 18),
              tooltip: l10n.actionCopy,
              onPressed: () {
                Clipboard.setData(ClipboardData(text: link.url));
                AppSnackbar.success(context, l10n.shareLinkCopied);
              },
              visualDensity: VisualDensity.compact,
            ),
          ]),
          const SizedBox(height: 4),
          Row(children: [
            Icon(collab ? Icons.groups_rounded : Icons.timer_outlined, size: 14, color: theme.colorScheme.outline),
            const SizedBox(width: 4),
            Expanded(
              child: Text(
                collab ? l10n.familySheetAnyoneCanJoin : l10n.shareHoursLeft(shareHoursLeft(link)),
                style: TextStyle(fontSize: 12, color: theme.colorScheme.outline),
              ),
            ),
          ]),
          Wrap(children: [
            TextButton.icon(
              onPressed: () {
                SharePlus.instance.share(ShareParams(
                  text: link.url,
                  subject: l10n.shareFromApp,
                  sharePositionOrigin: shareOrigin(context),
                ));
              },
              icon: const Icon(Icons.share, size: 14),
              label: Text(l10n.actionShare, style: const TextStyle(fontSize: 12)),
              style: TextButton.styleFrom(visualDensity: VisualDensity.compact),
            ),
            TextButton(
                onPressed: onRevoke,
                style: TextButton.styleFrom(
                  foregroundColor: theme.colorScheme.error,
                  visualDensity: VisualDensity.compact,
                ),
                child: Text(l10n.shareTurnOff, style: const TextStyle(fontSize: 12)),
              ),
          ]),
        ],
      ),
    );
  }
}

/// Dropdown to pick a share permission (Edit / Check / View) with descriptions.
class _PermissionDropdown extends StatelessWidget {
  final String value;
  final List<(String, String, String)> options;
  final ValueChanged<String> onChanged;
  const _PermissionDropdown({required this.value, required this.options, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final current = options.firstWhere((o) => o.$1 == value, orElse: () => options.first);
    return Container(
      decoration: BoxDecoration(
        border: Border.all(color: theme.colorScheme.outlineVariant),
        borderRadius: BorderRadius.circular(12),
      ),
      child: PopupMenuButton<String>(
        onSelected: onChanged,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        itemBuilder: (ctx) => options
            .map((o) => PopupMenuItem<String>(
                  value: o.$1,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(o.$2, style: const TextStyle(fontWeight: FontWeight.w600)),
                      Text(o.$3, style: TextStyle(fontSize: 11, color: theme.colorScheme.outline)),
                    ],
                  ),
                ))
            .toList(),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          child: Row(children: [
            Icon(Icons.lock_open_rounded, size: 18, color: theme.accentText),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(current.$2, style: const TextStyle(fontWeight: FontWeight.w600)),
                  Text(current.$3, style: TextStyle(fontSize: 11, color: theme.colorScheme.outline)),
                ],
              ),
            ),
            const Icon(Icons.arrow_drop_down),
          ]),
        ),
      ),
    );
  }
}

/// Tile for an existing share — shows permission and allows edit/revoke.
class _ExistingShareTile extends StatelessWidget {
  final FamilyShareInfo share;
  final List<(String, String, String)> permOptions;
  final void Function(String) onPermissionChanged;
  final VoidCallback onRevoke;

  const _ExistingShareTile({
    required this.share, required this.permOptions,
    required this.onPermissionChanged, required this.onRevoke,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context)!;
    final currentPerm = permOptions.firstWhere((p) => p.$1 == share.permission, orElse: () => permOptions.first);

    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: PersonAvatar(avatarUrl: share.sharedWithAvatarUrl, name: share.sharedWithName ?? share.sharedWithEmail ?? ''),
      title: Text(share.sharedWithName ?? share.sharedWithEmail ?? l10n.shareUnknownMember, style: const TextStyle(fontSize: 14)),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Permission dropdown
          PopupMenuButton<String>(
            onSelected: onPermissionChanged,
            itemBuilder: (ctx) => permOptions.map((p) => PopupMenuItem(
              value: p.$1,
              child: Row(children: [
                if (p.$1 == share.permission) Icon(Icons.check, size: 16, color: theme.accentText) else const SizedBox(width: 16),
                const SizedBox(width: 8),
                Text(p.$2, style: const TextStyle(fontSize: 13)),
              ]),
            )).toList(),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: theme.colorScheme.primaryContainer.withValues(alpha: 0.5),
                borderRadius: BorderRadius.circular(6),
              ),
              child: Row(mainAxisSize: MainAxisSize.min, children: [
                Text(currentPerm.$2, style: TextStyle(fontSize: 11, color: theme.accentText, fontWeight: FontWeight.w600)),
                Icon(Icons.arrow_drop_down, size: 16, color: theme.accentText),
              ]),
            ),
          ),
          // Revoke button
          IconButton(
            icon: Icon(Icons.remove_circle_outline, size: 18, color: theme.colorScheme.error),
            visualDensity: VisualDensity.compact,
            onPressed: onRevoke,
            tooltip: l10n.actionRemove,
          ),
        ],
      ),
    );
  }
}