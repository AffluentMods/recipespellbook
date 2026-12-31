import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../l10n/app_localizations.dart';
import '../../services/cookbook_pdf_service.dart';
import '../../theme/app_colors.dart';
import '../../theme/tokens.dart';
import '../../utils/responsive_utils.dart';
import 'sheet_chrome.dart';

/// SharedPreferences keys for single-recipe print options.
const String kRecipePrintIncludePhotoKey = 'recipe_print_include_photo';
const String kRecipePrintPaperKey = 'recipe_print_paper';

/// User-selected options for printing or exporting a single recipe PDF.
class RecipePrintOptions {
  final bool includePhoto;
  final CookbookPdfPaper paper;

  const RecipePrintOptions({
    required this.includePhoto,
    required this.paper,
  });

  /// Restores saved print preferences, falling back to `includePhoto: true` and
  /// regional paper size (`Letter` or `A4`) when unset.
  static Future<RecipePrintOptions> load({
    SharedPreferences? prefs,
    String? countryCode,
  }) async {
    final store = prefs ?? await SharedPreferences.getInstance();
    final includePhoto = store.getBool(kRecipePrintIncludePhotoKey) ?? true;
    final savedPaper = store.getString(kRecipePrintPaperKey);
    final paper = switch (savedPaper) {
      'letter' => CookbookPdfPaper.letter,
      'a4' => CookbookPdfPaper.a4,
      _ => CookbookPdfPaper.forCountry(
          countryCode ?? WidgetsBinding.instance.platformDispatcher.locale.countryCode,
        ),
    };
    return RecipePrintOptions(includePhoto: includePhoto, paper: paper);
  }

  /// Persists these print choices to [SharedPreferences].
  Future<void> save({SharedPreferences? prefs}) async {
    final store = prefs ?? await SharedPreferences.getInstance();
    await store.setBool(kRecipePrintIncludePhotoKey, includePhoto);
    await store.setString(
      kRecipePrintPaperKey,
      paper == CookbookPdfPaper.letter ? 'letter' : 'a4',
    );
  }

  @override
  bool operator ==(Object other) =>
      other is RecipePrintOptions &&
      other.includePhoto == includePhoto &&
      other.paper == paper;

  @override
  int get hashCode => Object.hash(includePhoto, paper);
}

/// Opens the single-recipe Print Options sheet/dialog and returns the chosen
/// [RecipePrintOptions], or null if the user cancelled.
Future<RecipePrintOptions?> showRecipePrintOptionsSheet(
  BuildContext context, {
  String? actionLabel,
  IconData actionIcon = Icons.print_outlined,
  String? recipeTitle,
  String? countryCode,
}) {
  return Responsive.showAdaptiveSheet<RecipePrintOptions>(
    context,
    desktopMaxWidth: 460,
    desktopMaxHeight: 520,
    builder: (_) => RecipePrintSheet(
      actionLabel: actionLabel,
      actionIcon: actionIcon,
      recipeTitle: recipeTitle,
      countryCode: countryCode,
    ),
  );
}

/// Adaptive sheet/dialog for choosing single-recipe PDF photo and paper options.
class RecipePrintSheet extends StatefulWidget {
  final String? actionLabel;
  final IconData actionIcon;
  final String? recipeTitle;
  final String? countryCode;

  const RecipePrintSheet({
    super.key,
    this.actionLabel,
    this.actionIcon = Icons.print_outlined,
    this.recipeTitle,
    this.countryCode,
  });

  @override
  State<RecipePrintSheet> createState() => _RecipePrintSheetState();
}

class _RecipePrintSheetState extends State<RecipePrintSheet> {
  bool _includePhoto = true;
  late CookbookPdfPaper _paper;
  late final Future<RecipePrintOptions> _prefsFuture;
  bool _userEditedPhoto = false;
  bool _userEditedPaper = false;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _paper = CookbookPdfPaper.forCountry(
      widget.countryCode ??
          WidgetsBinding.instance.platformDispatcher.locale.countryCode,
    );
    _prefsFuture = RecipePrintOptions.load(countryCode: widget.countryCode);
    _restorePrefs();
  }

  Future<void> _restorePrefs() async {
    final loaded = await _prefsFuture;
    if (!mounted) return;
    setState(() {
      if (!_userEditedPhoto) _includePhoto = loaded.includePhoto;
      if (!_userEditedPaper) _paper = loaded.paper;
    });
  }

  Future<void> _confirm() async {
    if (_saving) return;
    setState(() => _saving = true);
    final loaded = await _prefsFuture;
    final options = RecipePrintOptions(
      includePhoto: _userEditedPhoto ? _includePhoto : loaded.includePhoto,
      paper: _userEditedPaper ? _paper : loaded.paper,
    );
    await options.save();
    if (mounted) {
      Navigator.of(context).pop(options);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final c = context.appColors;
    final l10n = AppLocalizations.of(context)!;
    final label = widget.actionLabel ?? l10n.printRecipe;

    return SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SheetTitle(label, subtitle: widget.recipeTitle),
          Flexible(
            child: ListView(
              shrinkWrap: true,
              padding: const EdgeInsets.only(bottom: Space.md),
              children: [
                SwitchListTile(
                  contentPadding: const EdgeInsets.symmetric(horizontal: Space.xl),
                  title: Text(l10n.recipePrintIncludePhoto),
                  subtitle: Text(l10n.recipePrintPhotoHint),
                  value: _includePhoto,
                  onChanged: _saving
                      ? null
                      : (value) => setState(() {
                            _userEditedPhoto = true;
                            _includePhoto = value;
                          }),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                    Space.xl,
                    Space.md,
                    Space.xl,
                    Space.sm,
                  ),
                  child: Text(
                    l10n.cookbookPdfPageSize,
                    style: theme.textTheme.bodyLarge?.copyWith(color: c.textPrimary),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: Space.xl),
                  child: SegmentedButton<CookbookPdfPaper>(
                    showSelectedIcon: false,
                    segments: [
                      ButtonSegment(
                        value: CookbookPdfPaper.letter,
                        label: Text(l10n.cookbookPdfLetter),
                      ),
                      ButtonSegment(
                        value: CookbookPdfPaper.a4,
                        label: Text(l10n.cookbookPdfA4),
                      ),
                    ],
                    selected: {_paper},
                    onSelectionChanged: _saving
                        ? null
                        : (selection) => setState(() {
                              _userEditedPaper = true;
                              _paper = selection.first;
                            }),
                  ),
                ),
              ],
            ),
          ),
          Divider(height: 1, color: c.hairline),
          Padding(
            padding: const EdgeInsets.fromLTRB(
              Space.lg,
              Space.md,
              Space.lg,
              Space.lg,
            ),
            child: Align(
              alignment: Alignment.centerRight,
              child: Wrap(
                alignment: WrapAlignment.end,
                spacing: Space.sm,
                runSpacing: Space.sm,
                children: [
                  TextButton(
                    onPressed: _saving ? null : () => Navigator.of(context).pop(),
                    child: Text(l10n.actionCancel),
                  ),
                  FilledButton.icon(
                    onPressed: _saving ? null : _confirm,
                    icon: Icon(widget.actionIcon, size: 18),
                    label: Text(label),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
