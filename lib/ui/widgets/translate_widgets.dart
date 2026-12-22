import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../database/database.dart';
import '../../l10n/app_localizations.dart';
import '../../providers/database_provider.dart';
import '../../services/recipe_translation_service.dart';
import '../../services/translation_original.dart';
import '../../theme/app_colors.dart';
import '../../theme/tokens.dart';
import 'app_snackbar.dart';

/// The plain line that says where the text goes, wherever a recipe can be
/// translated.
class TranslateNotice extends StatelessWidget {
  final EdgeInsetsGeometry padding;

  const TranslateNotice({super.key, this.padding = const EdgeInsets.fromLTRB(12, 6, 12, 0)});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: padding,
      child: Text(
        AppLocalizations.of(context)!.translateSentToGoogle,
        style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
      ),
    );
  }
}

/// The flag beside a language a recipe can be translated into. A picture and
/// not an emoji, because Windows shows a flag emoji as two letters. The name
/// is always next to it, so screen readers skip the flag.
class LanguageFlag extends StatelessWidget {
  final String? code;
  final double width;

  const LanguageFlag(this.code, {super.key, this.width = 30});

  @override
  Widget build(BuildContext context) {
    final lang = translationLanguageForCode(code);
    if (lang == null) return Icon(Icons.translate_rounded, size: width * 0.8);
    return Image.asset(
      'assets/images/flags/${lang.code}.png',
      width: width,
      height: width * 0.75,
      filterQuality: FilterQuality.medium,
      excludeFromSemantics: true,
    );
  }
}

/// Under the title of the list of languages: where the text goes, and for a
/// recipe with notes whether they go along.
class TranslateSheetOptions extends StatefulWidget {
  final bool hasNotes;
  final bool includeNotes;
  final ValueChanged<bool>? onIncludeNotes;

  const TranslateSheetOptions({super.key, this.hasNotes = false, this.includeNotes = false, this.onIncludeNotes});

  @override
  State<TranslateSheetOptions> createState() => _TranslateSheetOptionsState();
}

class _TranslateSheetOptionsState extends State<TranslateSheetOptions> {
  late bool _include = widget.includeNotes;

  @override
  Widget build(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          const TranslateNotice(padding: EdgeInsets.fromLTRB(20, 6, 20, 0)),
          if (widget.hasNotes)
            CheckboxListTile(
              value: _include,
              title: Text(AppLocalizations.of(context)!.translateIncludeNotes),
              contentPadding: const EdgeInsets.symmetric(horizontal: 20),
              dense: true,
              onChanged: (value) {
                setState(() => _include = value ?? false);
                widget.onIncludeNotes?.call(_include);
              },
            ),
        ],
      );
}

/// On a recipe a translation was saved over: says so, and gives the original
/// text back. Nothing on any other recipe.
class SavedTranslationBar extends ConsumerWidget {
  final Recipe recipe;
  final bool canEdit;
  final VoidCallback onRestored;

  const SavedTranslationBar({super.key, required this.recipe, required this.canEdit, required this.onRestored});

  Future<void> _restore(BuildContext context, WidgetRef ref) async {
    final l10n = AppLocalizations.of(context)!;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.backToOriginal),
        content: Text(l10n.backToOriginalMessage),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(l10n.actionCancel)),
          FilledButton(onPressed: () => Navigator.pop(ctx, true), child: Text(l10n.backToOriginal)),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) return;
    final db = ref.read(databaseProvider);
    final done = await TranslationOriginal.restore(db, recipe.id);
    await RecipeTranslationService.instance.invalidateForRecipe(recipe.id);
    onRestored();
    if (done && context.mounted) AppSnackbar.success(context, l10n.backToOriginalDone);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (!canEdit || !TranslationOriginal.isKept(recipe)) return const SizedBox.shrink();
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: theme.colorScheme.surfaceContainerLow,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: context.appColors.hairline),
        ),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 4, 4, 4),
          child: Row(
            children: [
              Icon(Icons.translate_rounded, size: 18, color: theme.colorScheme.onSurfaceVariant),
              const SizedBox(width: 10),
              Expanded(child: Text(l10n.savedTranslationNote, style: theme.textTheme.bodyMedium)),
              TextButton(onPressed: () => _restore(context, ref), child: Text(l10n.backToOriginal)),
            ],
          ),
        ),
      ),
    );
  }
}
