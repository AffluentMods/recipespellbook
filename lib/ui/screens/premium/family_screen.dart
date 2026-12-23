import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../l10n/app_localizations.dart';
import '../../../providers/auth_provider.dart';
import '../../../providers/pantry_cooking_provider.dart';
import '../../../services/auth_service.dart';
import '../../../services/family_service.dart';
import '../../../services/pantry_sync.dart';
import '../../../utils/responsive_utils.dart';
import '../../widgets/app_snackbar.dart';
import '../../widgets/family_invite_sheet.dart';
import '../../widgets/join_with_link_dialog.dart';
import '../../widgets/person_avatar.dart';
import '../../widgets/sign_in_prompt.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/tokens.dart';
import '../../widgets/app_controls.dart';

/// Full-screen family management page.
/// Shows either "Create / Join" if not in a family, or family details + members.
class FamilyScreen extends ConsumerStatefulWidget {
  const FamilyScreen({super.key});

  @override
  ConsumerState<FamilyScreen> createState() => _FamilyScreenState();
}

class _FamilyScreenState extends ConsumerState<FamilyScreen> {
  final _family = FamilyService.instance;
  FamilyInfo? _info;
  bool _loading = true;

  /// It is not known whether there is a family.
  bool _loadFailed = false;
  bool _pantryBusy = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    final result = await _family.loadFamily();
    if (!mounted) return;
    setState(() {
      _info = result.family;
      _loadFailed = result.failed && AuthService.instance.isSignedIn;
      _loading = false;
    });
  }

  /// Shows how the family stands after [action], and how it went.
  Future<void> _finish(Future<bool> action, {String? success, required String failure}) async {
    final ok = await action;
    if (!mounted) return;
    await _load();
    if (!mounted) return;
    if (!ok) {
      AppSnackbar.error(context, failure);
    } else if (success != null) {
      AppSnackbar.success(context, success);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      backgroundColor: context.appColors.surface,
      appBar: touchAppBar(context, l10n.familySharing),
      bottomNavigationBar: _loading || _loadFailed || _info != null ? null : _noFamilyBar(l10n),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _info == null
          ? (_loadFailed ? _buildLoadFailed() : _buildNoFamily(theme))
          : _buildFamilyView(theme),
    );
  }

  Widget _buildLoadFailed() {
    final l10n = AppLocalizations.of(context)!;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(Space.xxl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              l10n.familyLoadFailed,
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 16, height: 1.4, color: context.appColors.textSecondary),
            ),
            const SizedBox(height: Space.lg),
            FilledButton.tonal(onPressed: _load, child: Text(l10n.actionRetry)),
          ],
        ),
      ),
    );
  }

  // ════════════════════════════════════════════
  //  SHARED PANTRY
  // ════════════════════════════════════════════

  /// "Share my pantry with the family": everyone who turns it on uses one
  /// pantry. Lists who does.
  Widget _buildPantryCard(FamilyInfo info, String? myUserId) {
    final l10n = AppLocalizations.of(context)!;
    final me = info.members.where((m) => m.userId == myUserId).firstOrNull;
    final sharing = [
      for (final m in info.members)
        if (m.sharePantry) m.userId == myUserId ? l10n.familyYou : m.displayName,
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TouchGroup(
          margin: EdgeInsets.zero,
          children: [
            TouchSwitchRow(
              label: l10n.familyPantrySwitch,
              detail: l10n.familyPantryHint,
              value: me?.sharePantry ?? false,
              onChanged: _pantryBusy || me == null ? null : _setPantrySharing,
            ),
          ],
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(Space.xs, Space.sm, Space.xs, 0),
          child: Text(
            sharing.isEmpty ? l10n.familyPantryNobody : l10n.familyPantrySharedBy(sharing.join(', ')),
            style: TextStyle(fontSize: 14, height: 1.35, color: context.appColors.textTertiary),
          ),
        ),
      ],
    );
  }

  Future<void> _setPantrySharing(bool shared) async {
    final l10n = AppLocalizations.of(context)!;
    final userId = AuthService.instance.currentUser?.id;
    if (userId == null) return;
    setState(() => _pantryBusy = true);
    try {
      final scope = await _family.setPantrySharing(shared);
      if (!mounted) return;
      if (scope == null) {
        AppSnackbar.error(context, l10n.familyPantryFailed);
        return;
      }
      // Merge this pantry with the one it uses now, keeping both.
      await PantrySync.switchedTo(userId, scope);
      try {
        await PantrySync.forAuth(AuthService.instance).run(userId);
      } catch (_) {
        // The next sync merges instead.
      }
      ref.invalidate(familyPantryInUseProvider);
      await _load();
      if (mounted) AppSnackbar.success(context, scope == 'family' ? l10n.familyPantryOn : l10n.familyPantryOff);
    } finally {
      if (mounted) setState(() => _pantryBusy = false);
    }
  }

  // ════════════════════════════════════════════
  //  NO FAMILY: create or join
  // ════════════════════════════════════════════

  Widget _buildNoFamily(ThemeData theme) {
    final l10n = AppLocalizations.of(context)!;
    final c = context.appColors;
    return Responsive.constrainScrollable(
      maxWidth: 560,
      minHorizontal: 0,
      builder: (_, pad) => ListView(
        padding: pad + const EdgeInsets.fromLTRB(Space.xl, Space.xs, Space.xl, Space.xl),
        children: [
          ExcludeSemantics(
            child: ClipRRect(
              borderRadius: const BorderRadius.all(Radius.circular(20)),
              child: Image.asset(
                'assets/images/default_recipes/stuffed_peppers.png',
                height: 200,
                width: double.infinity,
                fit: BoxFit.cover,
              ),
            ),
          ),
          const SizedBox(height: Space.lg + 2),
          Text(
            l10n.familyHeadline,
            style: theme.textTheme.headlineSmall?.copyWith(
              fontSize: 26,
              height: 1.2,
              fontWeight: FontWeight.w600,
              color: c.textPrimary,
            ),
          ),
          const SizedBox(height: Space.xs + 2),
          Text(l10n.familyPitch, style: TextStyle(fontSize: 16, height: 1.4, color: c.textSecondary)),
          const SizedBox(height: Space.sm),
          for (final (icon, text) in [
            (Icons.menu_book_outlined, l10n.familyPitchCookbooks),
            (Icons.shopping_basket_outlined, l10n.familyPitchList),
            (Icons.calendar_today_outlined, l10n.familyPitchPlan),
          ])
            Padding(
              padding: const EdgeInsets.symmetric(vertical: Space.md),
              child: Row(
                children: [
                  Icon(icon, size: 23, color: c.accentText),
                  const SizedBox(width: Space.lg),
                  Expanded(
                    child: Text(
                      text,
                      style: TextStyle(fontSize: 16.5, fontWeight: FontWeight.w500, color: c.textPrimary),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  /// Both ways in, at the foot of the page.
  Widget _noFamilyBar(AppLocalizations l10n) {
    final c = context.appColors;
    final code = FilledButton(
      onPressed: _showJoinDialog,
      style: FilledButton.styleFrom(
        minimumSize: const Size(0, 52),
        maximumSize: Size.infinite,
        elevation: 0,
        backgroundColor: c.fill,
        foregroundColor: c.textPrimary,
      ),
      child: Text(l10n.familyHaveCode, textAlign: TextAlign.center),
    );
    final start = FilledButton(
      onPressed: _showCreateDialog,
      style: FilledButton.styleFrom(minimumSize: const Size(0, 52), maximumSize: Size.infinite),
      child: Text(l10n.familyStart, textAlign: TextAlign.center),
    );
    return DecoratedBox(
      decoration: BoxDecoration(
        color: c.surface,
        border: Border(top: BorderSide(color: c.hairline)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(Space.xl, Space.md, Space.xl, Space.md),
          child: Center(
            heightFactor: 1,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 520),
              child: Row(
                children: [
                  Expanded(child: code),
                  const SizedBox(width: Space.md),
                  Expanded(child: start),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  // ════════════════════════════════════════════
  //  FAMILY VIEW: members, invite, settings
  // ════════════════════════════════════════════

  Widget _buildFamilyView(ThemeData theme) {
    final l10n = AppLocalizations.of(context)!;
    final c = context.appColors;
    final info = _info!;
    final myUserId = AuthService.instance.currentUser?.id;
    final others = myUserId == null ? info.members : info.otherMembers(myUserId);
    final seatsLeft = info.maxMembers - info.members.length;
    return RefreshIndicator(
      onRefresh: _load,
      // A settings-width column on desktop; the list still scrolls edge to edge.
      child: Responsive.constrainScrollable(
        maxWidth: Responsive.desktopCap(context, Responsive.settingsListMaxWidth),
        minHorizontal: 0,
        builder: (_, pad) => ListView(
        padding: pad + const EdgeInsets.fromLTRB(Space.lg, Space.xs, Space.lg, Space.huge),
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: Space.xs),
            child: Text(
              info.name,
              style: theme.textTheme.headlineSmall?.copyWith(
                fontSize: 26,
                height: 1.2,
                fontWeight: FontWeight.w600,
                color: c.textPrimary,
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(Space.xs, Space.xs, Space.xs, Space.lg),
            child: Text(
              info.isFull
                  ? l10n.familyMembersCount(info.members.length, info.maxMembers)
                  : '${l10n.familyMembersCount(info.members.length, info.maxMembers)}, ${l10n.familySeatsLeft(seatsLeft)}',
              style: TextStyle(fontSize: 15, color: c.textSecondary),
            ),
          ),

          // ── Invite ── (when full: explain instead)
          if (info.isFull)
            _card([
              Text(l10n.familyFullTitle, style: _cardTitle(c)),
              const SizedBox(height: Space.xs),
              Text(
                info.isOwner
                    ? l10n.familyFullOwnerBody(info.maxMembers)
                    : l10n.familyFullMemberBody(info.maxMembers),
                style: TextStyle(fontSize: 15, height: 1.4, color: c.textSecondary),
              ),
              if (info.isOwner)
                TextButton(onPressed: () => context.push('/upgrade'), child: Text(l10n.upgrade)),
            ])
          else
            _card([
              Text(l10n.familyInvite, style: _cardTitle(c)),
              if (others.isEmpty) ...[
                const SizedBox(height: Space.xs),
                Text(l10n.familyAloneHint, style: TextStyle(fontSize: 15, height: 1.4, color: c.textSecondary)),
              ],
              const SizedBox(height: Space.md),
              // The obvious way in: QR code, link, copy and share in one sheet.
              FilledButton(
                onPressed: () => showFamilyInviteSheet(context, info),
                style: FilledButton.styleFrom(
                  minimumSize: const Size(double.infinity, 52),
                  maximumSize: Size.infinite,
                ),
                child: Text(l10n.familyInviteMember),
              ),
              const SizedBox(height: Space.sm),
              Row(
                children: [
                  Expanded(
                    child: Text(l10n.familyInviteCode, style: TextStyle(fontSize: 15, color: c.textSecondary)),
                  ),
                  // Never cut off: with large text it shrinks to fit.
                  ConstrainedBox(
                    constraints: BoxConstraints(maxWidth: MediaQuery.sizeOf(context).width * 0.45),
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        info.inviteCode,
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 2,
                          fontFamily: 'monospace',
                          color: c.textPrimary,
                        ),
                      ),
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.copy_rounded, size: 20),
                    tooltip: MaterialLocalizations.of(context).copyButtonLabel,
                    onPressed: () {
                      Clipboard.setData(ClipboardData(text: info.inviteCode));
                      AppSnackbar.success(context, l10n.familyCodeCopied);
                    },
                  ),
                ],
              ),
              // Lined up with the words above: a text button pads its label.
              Transform.translate(
                offset: const Offset(-Space.md, 0),
                child: Wrap(
                children: [
                  TextButton(
                    onPressed: () {
                      Clipboard.setData(ClipboardData(text: info.shareLink));
                      AppSnackbar.success(context, l10n.familyLinkCopied);
                    },
                    child: Text(l10n.familyCopyLink),
                  ),
                  if (info.isOwner)
                    TextButton(
                      onPressed: () => _finish(
                        _family.regenerateInviteCode().then((code) => code != null),
                        success: l10n.familyNewCodeGenerated,
                        failure: l10n.familyActionFailed,
                      ),
                      child: Text(l10n.familyRegenerateCode),
                    ),
                ],
              ),
              ),
            ]),

          // ── Members ──
          GroupLabel(
            l10n.familyMembers,
            large: true,
            padding: const EdgeInsets.fromLTRB(Space.xs, Space.xxl, Space.xs, Space.sm + 2),
          ),
          TouchGroup(
            margin: EdgeInsets.zero,
            children: [for (final member in info.members) _memberRow(info, member, myUserId)],
          ),
          const SizedBox(height: Space.lg),

          // ── Shared pantry ──
          _buildPantryCard(info, myUserId),
          const SizedBox(height: Space.lg),

          TouchGroup(
            margin: EdgeInsets.zero,
            children: [
              if (info.isOwner)
                TouchRow(title: l10n.familyRename, chevron: false, onTap: _showRenameDialog),
              TouchRow(
                title: info.isOwner ? l10n.familyDelete : l10n.familyLeave,
                destructive: true,
                chevron: false,
                onTap: info.isOwner ? _confirmDelete : _confirmLeave,
              ),
            ],
          ),
        ],
      ),
      ),
    );
  }

  TextStyle _cardTitle(AppColors c) =>
      TextStyle(fontSize: 17, fontWeight: FontWeight.w600, color: c.textPrimary);

  Widget _card(List<Widget> children) => Material(
        color: context.appColors.card,
        borderRadius: Radii.cardAll,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(Space.lg, Space.lg, Space.lg, Space.md),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: children),
        ),
      );

  Widget _memberRow(FamilyInfo info, FamilyMemberInfo member, String? myUserId) {
    final l10n = AppLocalizations.of(context)!;
    final c = context.appColors;
    final removable =
        info.isAdmin && !member.isOwner && member.userId != myUserId && member.userId != _family.currentFamily?.ownerId;
    final email = member.email ?? '';
    return Padding(
      padding: const EdgeInsets.fromLTRB(Space.lg, Space.sm + 2, Space.sm, Space.sm + 2),
      child: Row(
        children: [
          PersonAvatar(
            avatarUrl: member.avatarUrl,
            name: member.displayName,
            radius: 20,
            backgroundColor: c.selectedFill,
            foregroundColor: c.accentText,
          ),
          const SizedBox(width: Space.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  member.userId == myUserId ? '${member.displayName} (${l10n.familyYou})' : member.displayName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500, color: c.textPrimary),
                ),
                if (member.isOwner || email.isNotEmpty)
                  Text(
                    [if (member.isOwner) l10n.familyOwnerWord, if (email.isNotEmpty) email].join(', '),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontSize: 14, color: c.textTertiary),
                  ),
              ],
            ),
          ),
          if (removable)
            TextButton(
              onPressed: () => _confirmKick(member),
              style: TextButton.styleFrom(foregroundColor: c.destructive),
              child: Text(l10n.actionRemove),
            ),
        ],
      ),
    );
  }

  // ════════════════════════════════════════════
  //  DIALOGS
  // ════════════════════════════════════════════

  /// Make sure there's a live session before creating / joining; signs the
  /// user in (and carries on) when there isn't one.
  Future<bool> _ensureSignedIn() async {
    if (AuthService.instance.isSignedIn) return true;
    final l10n = AppLocalizations.of(context)!;
    return promptSignIn(context, ref, message: l10n.familySignInToUse, icon: Icons.family_restroom);
  }

  Future<void> _showCreateDialog() async {
    if (!await _ensureSignedIn() || !mounted) return;
    final l10n = AppLocalizations.of(context)!;
    final controller = TextEditingController();
    final name = await showDialog<String>(context: context, builder: (ctx) => AlertDialog(
      title: Text(l10n.familyCreateTitle),
      content: TextField(
        controller: controller,
        decoration: InputDecoration(hintText: l10n.familyNameHint, border: const OutlineInputBorder()),
        autofocus: true,
        textCapitalization: TextCapitalization.words,
        onSubmitted: (v) { if (v.trim().isNotEmpty) Navigator.pop(ctx, v.trim()); },
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(ctx), child: Text(l10n.actionCancel)),
        FilledButton(onPressed: () {
          final name = controller.text.trim();
          if (name.isEmpty) return;
          Navigator.pop(ctx, name);
        }, child: Text(l10n.actionCreate)),
      ],
    ));
    if (name == null || !mounted) return;
    await _createFamily(name);
  }

  Future<void> _createFamily(String name, {bool retried = false}) async {
    final l10n = AppLocalizations.of(context)!;
    final result = await _family.createFamily(name);
    if (!mounted) return;
    if (result.success) {
      await _load();
      if (mounted) AppSnackbar.success(context, l10n.familyCreated);
      return;
    }
    switch (result.error) {
      case InviteErrorKind.signedOut || InviteErrorKind.sessionExpired when !retried:
        // Dead session: sign in again, then finish creating.
        if (result.error == InviteErrorKind.sessionExpired) {
          await ref.read(authProvider.notifier).signOut();
          if (!mounted) return;
          AppSnackbar.info(context, l10n.inviteErrorSessionExpired);
        }
        if (await _ensureSignedIn() && mounted) await _createFamily(name, retried: true);
      case InviteErrorKind.subscriptionRequired:
        AppSnackbar.errorWithAction(
          context,
          l10n.familyErrorSubscription,
          actionLabel: l10n.upgrade,
          onAction: () => context.push('/upgrade'),
        );
      case InviteErrorKind.alreadyInFamily:
        AppSnackbar.error(context, l10n.familyErrorAlreadyInFamily);
        await _load();
      case InviteErrorKind.network:
        AppSnackbar.error(context, l10n.inviteErrorNetwork);
      default:
        AppSnackbar.error(context, l10n.familyCreateFailed);
    }
  }

  /// Join with a pasted invite link or a typed code. Opens the family-invite
  /// screen, which confirms and joins (and explains full / invalid invites).
  Future<void> _showJoinDialog() async {
    if (!await _ensureSignedIn() || !mounted) return;
    await showJoinWithLinkDialog(context, purpose: JoinLinkPurpose.family);
    if (mounted) await _load();
  }

  void _showRenameDialog() {
    final l10n = AppLocalizations.of(context)!;
    final controller = TextEditingController(text: _info?.name);
    showDialog(context: context, builder: (ctx) => AlertDialog(
      title: Text(l10n.familyRename),
      content: TextField(
        controller: controller,
        decoration: const InputDecoration(border: OutlineInputBorder()),
        autofocus: true,
        textCapitalization: TextCapitalization.words,
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(ctx), child: Text(l10n.actionCancel)),
        FilledButton(onPressed: () async {
          final name = controller.text.trim();
          if (name.isEmpty) return;
          Navigator.pop(ctx);
          await _finish(_family.updateName(name), failure: l10n.familyActionFailed);
        }, child: Text(l10n.actionSave)),
      ],
    ));
  }

  void _confirmKick(FamilyMemberInfo member) {
    final l10n = AppLocalizations.of(context)!;
    showDialog(context: context, builder: (ctx) => AlertDialog(
      title: Text(l10n.familyRemoveMember),
      content: SingleChildScrollView(child: Text(l10n.familyRemoveEnds(member.displayName))),
      actions: [
        TextButton(onPressed: () => Navigator.pop(ctx), child: Text(l10n.actionCancel)),
        FilledButton(
          onPressed: () async {
            Navigator.pop(ctx);
            await _finish(_family.removeMember(member.userId),
                success: l10n.familyMemberRemoved(member.displayName), failure: l10n.familyActionFailed);
          },
          style: FilledButton.styleFrom(backgroundColor: Theme.of(context).colorScheme.error),
          child: Text(l10n.actionRemove),
        ),
      ],
    ));
  }

  void _confirmLeave() {
    final l10n = AppLocalizations.of(context)!;
    showDialog(context: context, builder: (ctx) => AlertDialog(
      title: Text(l10n.familyLeave),
      content: SingleChildScrollView(child: Text(l10n.familyLeaveEnds)),
      actions: [
        TextButton(onPressed: () => Navigator.pop(ctx), child: Text(l10n.actionCancel)),
        FilledButton(
          onPressed: () async {
            Navigator.pop(ctx);
            await _finish(_family.leaveFamily(), success: l10n.familyLeft, failure: l10n.familyActionFailed);
          },
          style: FilledButton.styleFrom(backgroundColor: Theme.of(context).colorScheme.error),
          child: Text(l10n.familyLeaveAction),
        ),
      ],
    ));
  }

  void _confirmDelete() {
    final l10n = AppLocalizations.of(context)!;
    showDialog(context: context, builder: (ctx) => AlertDialog(
      title: Text(l10n.familyDelete),
      content: SingleChildScrollView(child: Text(l10n.familyDeleteEnds)),
      actions: [
        TextButton(onPressed: () => Navigator.pop(ctx), child: Text(l10n.actionCancel)),
        FilledButton(
          onPressed: () async {
            Navigator.pop(ctx);
            await _finish(_family.deleteFamily(), success: l10n.familyDeleted, failure: l10n.familyActionFailed);
          },
          style: FilledButton.styleFrom(backgroundColor: Theme.of(context).colorScheme.error),
          child: Text(l10n.actionDelete),
        ),
      ],
    ));
  }
}