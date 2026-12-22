import 'package:flutter/material.dart';

import '../../l10n/app_localizations.dart';
import '../../services/family_service.dart';
import '../../theme/app_colors.dart';
import '../../theme/tokens.dart';
import 'app_snackbar.dart';

/// Says what a one-time link is before it is made and, when there are own
/// notes to speak of ([hasNotes]), asks whether they go along (no, unless
/// turned on). Returns whether to include them, or null when called off.
Future<bool?> askOneTimeLink(BuildContext context, {required bool hasNotes}) {
  var includeNotes = false;
  return showDialog<bool>(
    context: context,
    builder: (ctx) {
      final l10n = AppLocalizations.of(ctx)!;
      return StatefulBuilder(
        builder: (ctx, setState) => AlertDialog(
          title: Text(l10n.oneTimeLink),
          content: SizedBox(
            width: 400,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(l10n.shareCopyExplained),
                  if (hasNotes) ...[
                    const SizedBox(height: Space.md),
                    IncludeNotesSwitch(value: includeNotes, onChanged: (v) => setState(() => includeNotes = v)),
                  ],
                ],
              ),
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: Text(l10n.actionCancel)),
            FilledButton(onPressed: () => Navigator.pop(ctx, includeNotes), child: Text(l10n.shareGenerateLink)),
          ],
        ),
      );
    },
  );
}

/// "Include my notes" for a one-time link.
class IncludeNotesSwitch extends StatelessWidget {
  final bool value;
  final ValueChanged<bool> onChanged;
  const IncludeNotesSwitch({super.key, required this.value, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return SwitchListTile(
      contentPadding: EdgeInsets.zero,
      value: value,
      onChanged: onChanged,
      title: Text(l10n.communityPublishIncludeNotes),
      subtitle: Text(l10n.shareNotesHint),
    );
  }
}

/// Asks before something that takes access away.
Future<bool> confirmEndAccess(
  BuildContext context, {
  required String title,
  required String body,
  required String action,
}) async {
  final l10n = AppLocalizations.of(context)!;
  final sure = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Text(title),
      content: SingleChildScrollView(child: Text(body)),
      actions: [
        TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(l10n.actionCancel)),
        FilledButton(
          onPressed: () => Navigator.pop(ctx, true),
          style: FilledButton.styleFrom(
            backgroundColor: ctx.appColors.destructive,
            foregroundColor: Theme.of(ctx).colorScheme.onError,
          ),
          child: Text(action),
        ),
      ],
    ),
  );
  return sure == true;
}

/// Turns [link] off and says how it went. True when it is off.
Future<bool> turnOffShareLink(BuildContext context, ShareLinkInfo link) async {
  final l10n = AppLocalizations.of(context)!;
  final off = await FamilyService.instance.revokeShareLink(link.code);
  if (!context.mounted) return off;
  if (off) {
    AppSnackbar.success(context, link.isLive ? l10n.shareLiveLinkOff : l10n.shareCopyLinkOff);
  } else {
    AppSnackbar.error(context, l10n.shareTurnOffFailed);
  }
  return off;
}

/// The time a one-time link still has, in whole hours (at least one).
int shareHoursLeft(ShareLinkInfo link) {
  final minutes = link.expiresAt.difference(DateTime.now()).inMinutes;
  return minutes <= 60 ? 1 : (minutes / 60).ceil();
}
