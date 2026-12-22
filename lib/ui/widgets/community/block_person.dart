import 'package:flutter/material.dart';

import '../../../l10n/app_localizations.dart';
import '../../../services/auth_service.dart';
import '../../../services/community_blocks.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/tokens.dart';
import '../app_snackbar.dart';

/// Asks before blocking [userId], blocks them, and says how it went. True
/// when they are blocked now (at least on this device).
Future<bool> confirmBlockPerson(
  BuildContext context, {
  required String userId,
  required String name,
  String? avatarUrl,
}) async {
  final l10n = AppLocalizations.of(context)!;
  if (!AuthService.instance.isSignedIn) {
    AppSnackbar.info(context, l10n.communitySignInToBlock);
    return false;
  }
  final sure = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Text(l10n.communityBlockTitle(name)),
      content: Text(l10n.communityBlockBody),
      actions: [
        TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(l10n.actionCancel)),
        FilledButton(
          onPressed: () => Navigator.pop(ctx, true),
          style: FilledButton.styleFrom(
            backgroundColor: ctx.appColors.destructive,
            foregroundColor: Theme.of(ctx).colorScheme.onError,
          ),
          child: Text(l10n.communityBlock),
        ),
      ],
    ),
  );
  if (sure != true) return false;
  final saved = await CommunityBlocks.instance.block(userId: userId, name: name, avatarUrl: avatarUrl);
  if (!context.mounted) return true;
  if (saved) {
    AppSnackbar.success(context, l10n.communityBlocked(name));
  } else {
    AppSnackbar.warning(context, l10n.communityBlockedHereOnly(name));
  }
  return true;
}

/// Unblocks [userId] and says how it went.
Future<bool> unblockPerson(BuildContext context, {required String userId, required String name}) async {
  final l10n = AppLocalizations.of(context)!;
  final done = await CommunityBlocks.instance.unblock(userId);
  if (!context.mounted) return done;
  if (done) {
    AppSnackbar.success(context, l10n.communityUnblocked(name));
  } else {
    AppSnackbar.error(context, l10n.communityUnblockFailed);
  }
  return done;
}

/// Stands in for a page of someone who is blocked.
class BlockedPersonPanel extends StatefulWidget {
  final String userId;
  final String name;
  final VoidCallback? onUnblocked;
  const BlockedPersonPanel({super.key, required this.userId, required this.name, this.onUnblocked});

  @override
  State<BlockedPersonPanel> createState() => _BlockedPersonPanelState();
}

class _BlockedPersonPanelState extends State<BlockedPersonPanel> {
  bool _busy = false;

  Future<void> _unblock() async {
    setState(() => _busy = true);
    final done = await unblockPerson(context, userId: widget.userId, name: widget.name);
    if (!mounted) return;
    setState(() => _busy = false);
    if (done) widget.onUnblocked?.call();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.appColors;
    final l10n = AppLocalizations.of(context)!;
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(Space.xxl),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 420),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.block_rounded, size: 44, color: c.textTertiary),
              const SizedBox(height: Space.lg),
              Text(
                l10n.communityYouBlocked(widget.name),
                textAlign: TextAlign.center,
                style: Theme.of(context)
                    .textTheme
                    .titleLarge
                    ?.copyWith(fontSize: 20, fontWeight: FontWeight.w600, color: c.textPrimary),
              ),
              const SizedBox(height: Space.sm),
              Text(
                l10n.communityYouBlockedBody,
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 15, height: 1.4, color: c.textSecondary),
              ),
              const SizedBox(height: Space.xl),
              FilledButton.tonal(
                onPressed: _busy ? null : _unblock,
                child: Text(l10n.communityUnblock),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
