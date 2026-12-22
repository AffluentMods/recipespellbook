import 'package:flutter/material.dart';

import '../../../l10n/app_localizations.dart';
import '../../../services/auth_service.dart';
import '../../../services/community_blocks.dart';
import '../../../services/community_service.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/tokens.dart';
import '../../../utils/responsive_utils.dart';
import '../app_snackbar.dart';
import '../sheet_chrome.dart';
import 'block_person.dart';

/// Longest note the server takes with a report.
const kReportNoteLength = 500;

/// Reports a cookbook or a single recipe someone published. True when the
/// person who published it was blocked right after.
Future<bool> reportPublication(
  BuildContext context, {
  required String publicationId,
  required String publisherId,
  required String publisherName,
  String? publisherAvatarUrl,
  bool singleRecipe = false,
}) async {
  final l10n = AppLocalizations.of(context)!;
  if (!_canReport(context, publisherId, l10n.communityCannotReportOwn)) return false;
  final choice = await _askReason(
    context,
    title: singleRecipe ? l10n.communityReportRecipeTitle : l10n.communityReportTitle,
    reasons: [
      ('spam', l10n.communityReportSpam),
      ('inappropriate', l10n.communityReportInappropriate),
      ('stolen', l10n.communityReportStolen),
      ('other', l10n.communityReportOther),
    ],
  );
  if (choice == null) return false;
  final sent = await CommunityService.instance.report(publicationId, choice.reason, note: choice.note);
  if (!context.mounted) return false;
  if (!sent) {
    AppSnackbar.error(context, l10n.communityReportFailed);
    return false;
  }
  return _offerBlock(context, publisherId, publisherName, publisherAvatarUrl);
}

/// Reports an account. True when it was blocked right after.
Future<bool> reportPerson(
  BuildContext context, {
  required String userId,
  required String name,
  String? avatarUrl,
}) async {
  final l10n = AppLocalizations.of(context)!;
  if (!_canReport(context, userId, l10n.cannotReportSelf)) return false;
  final choice = await _askReason(
    context,
    title: l10n.reportAccountTitle,
    reasons: [
      ('spam', l10n.reportSpam),
      ('inappropriate', l10n.reportInappropriate),
      ('stolen', l10n.reportStolen),
      ('harassment', l10n.reportHarassment),
      ('other', l10n.reportOther),
    ],
  );
  if (choice == null) return false;
  final result = await CommunityService.instance.reportAccount(userId, choice.reason, note: choice.note);
  if (!context.mounted) return false;
  if (result.success) return _offerBlock(context, userId, name, avatarUrl);
  if (result.error == 'Already reported recently') {
    AppSnackbar.info(context, l10n.alreadyReportedRecently);
  } else if (result.error == 'Cannot report yourself') {
    AppSnackbar.info(context, l10n.cannotReportSelf);
  } else {
    // The server's own text is English: say it in the user's language.
    AppSnackbar.error(context, l10n.communityReportFailed);
  }
  return false;
}

/// Reporting needs an account, and nobody reports themselves.
bool _canReport(BuildContext context, String userId, String ownMessage) {
  final l10n = AppLocalizations.of(context)!;
  if (!AuthService.instance.isSignedIn) {
    AppSnackbar.info(context, l10n.communitySignInToReport);
    return false;
  }
  if (AuthService.instance.currentUser?.id == userId) {
    AppSnackbar.info(context, ownMessage);
    return false;
  }
  return true;
}

/// The report went through: thanks, and the way to not see them again.
Future<bool> _offerBlock(BuildContext context, String userId, String name, String? avatarUrl) async {
  final l10n = AppLocalizations.of(context)!;
  if (userId.isEmpty || CommunityBlocks.instance.isBlocked(userId)) {
    AppSnackbar.success(context, l10n.reportSubmitted);
    return false;
  }
  final block = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Text(l10n.communityReportSentTitle),
      content: Text(l10n.communityReportSentBody(name)),
      actions: [
        TextButton(onPressed: () => Navigator.pop(ctx, true), child: Text(l10n.communityBlockPerson(name))),
        FilledButton(onPressed: () => Navigator.pop(ctx, false), child: Text(l10n.actionDone)),
      ],
    ),
  );
  if (block != true || !context.mounted) return false;
  return confirmBlockPerson(context, userId: userId, name: name, avatarUrl: avatarUrl);
}

Future<({String reason, String? note})?> _askReason(
  BuildContext context, {
  required String title,
  required List<(String, String)> reasons,
}) =>
    Responsive.showAdaptiveSheet<({String reason, String? note})>(
      context,
      isScrollControlled: true,
      builder: (_) => _ReportForm(title: title, reasons: reasons),
    );

class _ReportForm extends StatefulWidget {
  final String title;
  final List<(String, String)> reasons;
  const _ReportForm({required this.title, required this.reasons});

  @override
  State<_ReportForm> createState() => _ReportFormState();
}

class _ReportFormState extends State<_ReportForm> {
  final _note = TextEditingController();
  String? _reason;

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.appColors;
    final l10n = AppLocalizations.of(context)!;
    return SafeArea(
      child: SingleChildScrollView(
        padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom + Space.lg),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SheetHandle(),
            Padding(
              padding: const EdgeInsets.fromLTRB(Space.xl, Space.sm, Space.xl, Space.sm),
              child: Text(
                widget.title,
                style: Theme.of(context)
                    .textTheme
                    .titleLarge
                    ?.copyWith(fontSize: 20, fontWeight: FontWeight.w600, color: c.textPrimary),
              ),
            ),
            RadioGroup<String>(
              groupValue: _reason,
              onChanged: (v) => setState(() => _reason = v),
              child: Column(
                children: [
                  for (final (value, label) in widget.reasons)
                    RadioListTile<String>(
                      value: value,
                      title: Text(label, style: const TextStyle(fontSize: 16)),
                      contentPadding: const EdgeInsets.symmetric(horizontal: Space.md),
                    ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(Space.xl, Space.sm, Space.xl, 0),
              child: TextField(
                controller: _note,
                maxLength: kReportNoteLength,
                minLines: 2,
                maxLines: 5,
                textCapitalization: TextCapitalization.sentences,
                decoration: InputDecoration(
                  labelText: l10n.communityReportNote,
                  helperText: l10n.communityReportNoteHint,
                  helperMaxLines: 3,
                  alignLabelWithHint: true,
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(Space.xl, Space.md, Space.xl, 0),
              child: FilledButton(
                onPressed: _reason == null
                    ? null
                    : () {
                        final note = _note.text.trim();
                        Navigator.pop(context, (reason: _reason!, note: note.isEmpty ? null : note));
                      },
                style: FilledButton.styleFrom(
                  minimumSize: const Size(double.infinity, 52),
                  maximumSize: Size.infinite,
                ),
                child: Text(l10n.communityReportSend),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
