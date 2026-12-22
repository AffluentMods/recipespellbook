import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart' show DateFormat;

import '../../l10n/app_localizations.dart';
import '../../models/recipe_extras.dart';
import '../../providers/database_provider.dart';
import '../../services/cooking_log_service.dart';
import '../../theme/app_colors.dart';
import '../../theme/tokens.dart';
import '../../utils/responsive_utils.dart';
import 'app_controls.dart';
import 'app_snackbar.dart';
import 'sheet_chrome.dart';

/// The day a recipe was cooked, in the app's language; the year only when it
/// is not this one.
String cookedOnDate(BuildContext context, DateTime at) {
  final day = at.toLocal();
  final locale = Localizations.localeOf(context).toString();
  return (day.year == DateTime.now().year ? DateFormat.MMMMd(locale) : DateFormat.yMMMMd(locale)).format(day);
}

/// Asks for a note (and, for an entry already in the log, its day). Null when
/// it was dismissed.
Future<({String note, DateTime at})?> showCookEntryDialog(
  BuildContext context, {
  required String title,
  required String dismissLabel,
  String? body,
  String note = '',
  required DateTime at,
  bool dateEditable = false,
}) =>
    showDialog<({String note, DateTime at})>(
      context: context,
      builder: (_) => _CookEntryDialog(
        title: title,
        dismissLabel: dismissLabel,
        body: body,
        note: note,
        at: at,
        dateEditable: dateEditable,
      ),
    );

class _CookEntryDialog extends StatefulWidget {
  const _CookEntryDialog({
    required this.title,
    required this.dismissLabel,
    required this.body,
    required this.note,
    required this.at,
    required this.dateEditable,
  });

  final String title;
  final String dismissLabel;
  final String? body;
  final String note;
  final DateTime at;
  final bool dateEditable;

  @override
  State<_CookEntryDialog> createState() => _CookEntryDialogState();
}

class _CookEntryDialogState extends State<_CookEntryDialog> {
  late final _note = TextEditingController(text: widget.note);
  late DateTime _at = widget.at.toLocal();

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final first = DateTime(2000);
    final day = await showDatePicker(
      context: context,
      initialDate: _at.isAfter(now) ? now : (_at.isBefore(first) ? first : _at),
      firstDate: first,
      lastDate: now,
    );
    if (day == null || !mounted) return;
    // The time of day stays: it keeps entries of one day in order.
    setState(() => _at = DateTime(day.year, day.month, day.day, _at.hour, _at.minute, _at.second));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return AlertDialog(
      title: Text(widget.title),
      scrollable: true,
      content: SizedBox(
        width: 360,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (widget.body != null) ...[
              Text(widget.body!),
              const SizedBox(height: Space.lg),
            ],
            if (widget.dateEditable) ...[
              OutlinedButton.icon(
                onPressed: _pickDate,
                icon: const Icon(Icons.calendar_today_outlined, size: 18),
                label: Text(l10n.cookLogDate(cookedOnDate(context, _at))),
              ),
              const SizedBox(height: Space.lg),
            ],
            TextField(
              controller: _note,
              minLines: 1,
              maxLines: 4,
              textCapitalization: TextCapitalization.sentences,
              decoration: InputDecoration(labelText: l10n.cookLogNote, hintText: l10n.cookLogNoteHint),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: Text(widget.dismissLabel)),
        FilledButton(
          onPressed: () => Navigator.pop(context, (note: _note.text, at: _at)),
          child: Text(l10n.actionSave),
        ),
      ],
    );
  }
}

/// "I cooked this": asks for a note and puts an entry in the log.
Future<void> addCookEntry(BuildContext context, WidgetRef ref, String recipeId) async {
  final l10n = AppLocalizations.of(context)!;
  final log = ref.read(cookingLogProvider);
  final entry = await showCookEntryDialog(
    context,
    title: l10n.communityICookedThis,
    dismissLabel: l10n.actionCancel,
    at: DateTime.now(),
    dateEditable: true,
  );
  if (entry == null) return;
  await log.add(recipeId, at: entry.at, note: entry.note);
  if (context.mounted) AppSnackbar.success(context, l10n.cookLogAdded);
}

/// "Cooked 4 times, last on 3 May": opens the list.
class CookedLine extends StatelessWidget {
  const CookedLine({super.key, required this.recipeId, required this.entries});

  final String recipeId;
  final List<CookEntry> entries;

  @override
  Widget build(BuildContext context) {
    if (entries.isEmpty) return const SizedBox.shrink();
    final c = context.appColors;
    final last = entries.reduce((a, b) => a.at.isAfter(b.at) ? a : b);
    final text = AppLocalizations.of(context)!.cookLogSummary(entries.length, cookedOnDate(context, last.at));
    return Clickable(
      onTap: () => showCookingLog(context, recipeId),
      builder: (context, hovered) => ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 44),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.restaurant_rounded, size: 17, color: c.textTertiary),
            const SizedBox(width: Space.sm),
            Flexible(
              child: Text(
                text,
                style: TextStyle(
                  fontSize: 14.5,
                  color: hovered ? c.textPrimary : c.textSecondary,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
            Icon(Icons.chevron_right_rounded, size: 20, color: c.textTertiary),
          ],
        ),
      ),
    );
  }
}

Future<void> showCookingLog(BuildContext context, String recipeId) => Responsive.showAdaptiveSheet<void>(
      context,
      builder: (_) => _CookingLogSheet(recipeId: recipeId),
    );

class _CookingLogSheet extends ConsumerStatefulWidget {
  const _CookingLogSheet({required this.recipeId});
  final String recipeId;

  @override
  ConsumerState<_CookingLogSheet> createState() => _CookingLogSheetState();
}

class _CookingLogSheetState extends ConsumerState<_CookingLogSheet> {
  List<CookEntry>? _entries;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final recipe = await ref.read(recipeDaoProvider).getRecipeById(widget.recipeId);
    if (!mounted) return;
    final entries = [...RecipeExtras.parse(recipe?.extrasJson).cookLog]..sort((a, b) => b.at.compareTo(a.at));
    setState(() => _entries = entries);
  }

  Future<void> _edit(CookEntry entry) async {
    final l10n = AppLocalizations.of(context)!;
    final changed = await showCookEntryDialog(
      context,
      title: l10n.cookLogTitle,
      dismissLabel: l10n.actionCancel,
      note: entry.note ?? '',
      at: entry.at,
      dateEditable: true,
    );
    if (changed == null || !mounted) return;
    await ref
        .read(cookingLogProvider)
        .update(widget.recipeId, CookEntry(id: entry.id, at: changed.at, note: changed.note));
  }

  Future<void> _delete(CookEntry entry) async {
    final l10n = AppLocalizations.of(context)!;
    final sure = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.cookLogDate(cookedOnDate(context, entry.at))),
        content: Text(l10n.cookLogDeleteConfirm),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(l10n.actionCancel)),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: ctx.appColors.destructive, foregroundColor: Colors.white),
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(l10n.actionDelete),
          ),
        ],
      ),
    );
    if (sure != true || !mounted) return;
    await ref.read(cookingLogProvider).remove(widget.recipeId, entry.id);
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(cookingLogRevisionProvider, (_, _) => _load());
    final l10n = AppLocalizations.of(context)!;
    final c = context.appColors;
    final entries = _entries;
    return Material(
      color: c.surface,
      borderRadius: SheetPresentation.surfaceRadius(context),
      child: SafeArea(
        top: false,
        child: ConstrainedBox(
          constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(context).height * 0.8),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SheetHandle(top: 8, bottom: 8),
              Padding(
                padding: const EdgeInsets.fromLTRB(Space.xl, Space.sm, Space.xl, Space.sm),
                child: Text(
                  l10n.cookLogTitle,
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(color: c.textPrimary),
                ),
              ),
              if (entries != null)
                Flexible(
                  child: ListView(
                    shrinkWrap: true,
                    padding: const EdgeInsets.symmetric(horizontal: Space.xl),
                    children: [
                      for (final e in entries)
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: Space.xs),
                          child: Row(
                            children: [
                              Expanded(
                                child: MergeSemantics(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        cookedOnDate(context, e.at),
                                        style: TextStyle(
                                            fontSize: 16, fontWeight: FontWeight.w600, color: c.textPrimary),
                                      ),
                                      if ((e.note ?? '').isNotEmpty)
                                        Text(e.note!, style: TextStyle(fontSize: 15, color: c.textSecondary)),
                                    ],
                                  ),
                                ),
                              ),
                              IconButton(
                                icon: const Icon(Icons.edit_outlined, size: 20),
                                tooltip: l10n.actionEdit,
                                onPressed: () => _edit(e),
                              ),
                              IconButton(
                                icon: const Icon(Icons.delete_outline, size: 20),
                                tooltip: l10n.actionDelete,
                                onPressed: () => _delete(e),
                              ),
                            ],
                          ),
                        ),
                    ],
                  ),
                ),
              Padding(
                padding: const EdgeInsets.fromLTRB(Space.xl, Space.md, Space.xl, Space.lg),
                child: Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: QuietPill(
                    icon: Icons.add,
                    label: l10n.communityICookedThis,
                    onPressed: () => addCookEntry(context, ref, widget.recipeId),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
