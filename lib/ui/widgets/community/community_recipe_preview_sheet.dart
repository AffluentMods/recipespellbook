import 'package:flutter/material.dart';

import '../../../l10n/app_localizations.dart';
import '../../../services/community_service.dart';
import '../../../theme/app_colors.dart';
import '../../../utils/duration_format.dart';
import '../../../utils/recipe_title.dart';
import 'community_media.dart';
import 'meta_line.dart';
import '../sheet_chrome.dart';
import '../../../utils/responsive_utils.dart';

/// The Community recipe preview: a bottom sheet at 70% height, draggable to
/// full (community handoff, preview sheet). The full title always fits and
/// the ingredient list fades instead of cutting an item mid-row. The photo,
/// the recipe's text and a full-width "View full recipe" button all open the
/// whole recipe; View cookbook and Save recipe sit side by side below it.
///
/// The sheet closes itself before [onViewCookbook], [onExpandRecipe] and
/// [onOpenAuthor] run,
/// and hands [onSaveRecipe] a way to close it. Callers must not pop it with
/// their own context: on a phone the sheet sits on the root navigator while
/// the Community page sits in the shell, so that pop removes the page and
/// leaves a black screen.
Future<void> showCommunityRecipePreview(
  BuildContext context, {
  required CommunityRecipeFeedItem recipe,
  required Future<bool> Function(VoidCallback closePreview) onSaveRecipe,
  VoidCallback? onViewCookbook,
  VoidCallback? onExpandRecipe,
  VoidCallback? onOpenAuthor,
  bool alreadySaved = false,
}) {
  return Responsive.showAdaptiveSheet(
    context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (ctx) => _PreviewSheet(
      recipe: recipe,
      onSaveRecipe: onSaveRecipe,
      onViewCookbook: onViewCookbook,
      onExpandRecipe: onExpandRecipe,
      onOpenAuthor: onOpenAuthor,
      alreadySaved: alreadySaved,
    ),
  );
}

class _PreviewSheet extends StatefulWidget {
  final CommunityRecipeFeedItem recipe;
  final Future<bool> Function(VoidCallback closePreview) onSaveRecipe;
  final VoidCallback? onViewCookbook;
  final VoidCallback? onExpandRecipe;

  /// Opens the author's page: where the byline of a recipe published on its
  /// own leads.
  final VoidCallback? onOpenAuthor;
  final bool alreadySaved;

  const _PreviewSheet({
    required this.recipe,
    required this.onSaveRecipe,
    this.onViewCookbook,
    this.onExpandRecipe,
    this.onOpenAuthor,
    required this.alreadySaved,
  });

  @override
  State<_PreviewSheet> createState() => _PreviewSheetState();
}

class _PreviewSheetState extends State<_PreviewSheet> {
  late bool _saved = widget.alreadySaved;
  bool _saving = false;

  Future<void> _save() async {
    if (_saved || _saving) return;
    setState(() => _saving = true);
    final ok = await widget.onSaveRecipe(_close);
    if (!mounted) return;
    setState(() {
      _saving = false;
      if (ok) _saved = true;
    });
  }

  void _close() {
    if (mounted) Navigator.of(context).pop();
  }

  VoidCallback? _closeThen(VoidCallback? next) => next == null
      ? null
      : () {
          _close();
          next();
        };

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final l10n = AppLocalizations.of(context)!;
    final recipe = widget.recipe;
    final display = normalizeTitle(recipe.title, extractQualifier: true);

    final prep = formatDurationMinutes(l10n, recipe.prepTimeMinutes);
    final cook = formatDurationMinutes(l10n, recipe.cookTimeMinutes);
    final servingsInt = int.tryParse(recipe.servings ?? '');
    final openRecipe = _closeThen(widget.onExpandRecipe);

    // Title, byline, meta line and ingredients. Tapping any of it opens the
    // full recipe (the byline keeps opening the cookbook).
    Widget details = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          display.title,
          style: TextStyle(
            fontSize: 19,
            height: 1.25,
            fontWeight: FontWeight.w600,
            color: colors.textPrimary,
          ),
        ),
        if (display.qualifier != null)
          Padding(
            padding: const EdgeInsets.only(top: 2),
            child: Text(
              display.qualifier!,
              style: TextStyle(fontSize: 12, color: colors.textTertiary),
            ),
          ),
        const SizedBox(height: 10),
        _bylineRow(context),
        const SizedBox(height: 10),
        MetaLine([
          MetaSeg.maybe(prep == null ? null : l10n.durationPrep(prep)),
          MetaSeg.maybe(cook == null ? null : l10n.durationCook(cook)),
          if (servingsInt != null && servingsInt > 0)
            MetaSeg(l10n.countServings(servingsInt)),
          MetaSeg.maybe(countOrNull(
              recipe.ingredients.length, l10n.countIngredients)),
        ]),
        const SizedBox(height: 12),
        _FadingIngredientList(ingredients: recipe.ingredients),
      ],
    );
    if (openRecipe != null) {
      details = Semantics(
        container: true,
        button: true,
        onTapHint: l10n.communityPreviewViewFullRecipe,
        onTap: openRecipe,
        child: InkWell(
          key: const ValueKey('preview-recipe-details'),
          onTap: openRecipe,
          excludeFromSemantics: true,
          borderRadius: BorderRadius.circular(8),
          child: details,
        ),
      );
    }

    final saveButton = _saved
        ? OutlinedButton.icon(
            onPressed: null,
            style: OutlinedButton.styleFrom(
              minimumSize: const Size(0, 48),
              disabledForegroundColor: colors.textSecondary,
            ),
            icon: const Icon(Icons.check, size: 18),
            label: Text(l10n.previewSavedRecipe),
          )
        : _SaveButton(
            // Second to "View full recipe" when that is shown.
            tonal: openRecipe != null,
            saving: _saving,
            onPressed: _saving ? null : _save,
            label: l10n.communitySaveRecipe,
          );

    return AdaptiveDraggableSheet(
      initialChildSize: 0.7,
      minChildSize: 0.45,
      maxChildSize: 0.95,
      expand: false,
      builder: (ctx, scrollController) => Container(
        decoration: BoxDecoration(
          color: colors.surfaceRaised,
          borderRadius: SheetPresentation.surfaceRadius(ctx),
          border: Border(
            top: BorderSide(color: colors.outline.withValues(alpha: 0.35)),
          ),
        ),
        child: Material(type: MaterialType.transparency, child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.only(top: 10, bottom: 14),
              child: const SheetHandle(top: 0),
            ),
            Expanded(
              child: ListView(
                controller: scrollController,
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                children: [
                  // The title under it opens the recipe too, and is read out.
                  GestureDetector(
                    onTap: openRecipe,
                    excludeFromSemantics: true,
                    child: CommunityMedia(
                      publicationId: recipe.cookbook.id,
                      imagePath: recipe.imagePath,
                      aspectRatio: CommunityMedia.bannerRatio,
                      borderRadius: BorderRadius.circular(12),
                      memCacheWidth: 1200,
                    ),
                  ),
                  const SizedBox(height: 12),
                  details,
                ],
              ),
            ),
            // Actions: "View full recipe" across the width, then View
            // cookbook and Save recipe side by side (fits a narrow phone).
            SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 6, 16, 12),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (openRecipe != null) ...[
                      FilledButton.icon(
                        onPressed: openRecipe,
                        style: FilledButton.styleFrom(
                          minimumSize: const Size(0, 48),
                        ),
                        icon: const Icon(Icons.menu_book_outlined, size: 18),
                        label: Text(l10n.communityPreviewViewFullRecipe),
                      ),
                      const SizedBox(height: 8),
                    ],
                    Row(
                      children: [
                        if (widget.onViewCookbook != null) ...[
                          Expanded(
                            child: OutlinedButton(
                              onPressed: _closeThen(widget.onViewCookbook),
                              style: OutlinedButton.styleFrom(
                                minimumSize: const Size(0, 48),
                              ),
                              child: Text(
                                l10n.communityViewCookbook,
                                textAlign: TextAlign.center,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                        ],
                        Expanded(child: saveButton),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        )),
      ),
    );
  }

  Widget _bylineRow(BuildContext context) {
    final colors = context.appColors;
    final l10n = AppLocalizations.of(context)!;
    final recipe = widget.recipe;
    final single = recipe.cookbook.isSingleRecipe;
    final onTap = _closeThen(widget.onViewCookbook ?? widget.onOpenAuthor);

    final row = Row(
      children: [
        Container(
          width: 22,
          height: 22,
          decoration: const BoxDecoration(
            borderRadius: BorderRadius.all(Radius.circular(6)),
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Color(0xFFE8C88E), Color(0xFFB87A3C)],
            ),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text.rich(
            TextSpan(
              children: [
                if (!single)
                  TextSpan(
                    text: recipe.cookbook.title,
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      color: colors.textPrimary,
                    ),
                  ),
                TextSpan(
                  text: single
                      ? l10n.bylineByAuthor(recipe.cookbook.publisherName)
                      : ' ${l10n.bylineByAuthor(recipe.cookbook.publisherName)}',
                ),
              ],
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(fontSize: 13, color: colors.textSecondary),
          ),
        ),
        if (onTap != null)
          Icon(Icons.chevron_right, size: 18, color: colors.textTertiary),
      ],
    );

    if (onTap == null) return row;
    // An ink response of its own inside the recipe's: pressing it lights
    // only the byline and opens the cookbook (or the author), not the recipe.
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(6),
      child: row,
    );
  }
}

/// Save recipe: filled when it is the sheet's main action, tonal when it sits
/// under "View full recipe".
class _SaveButton extends StatelessWidget {
  final bool tonal;
  final bool saving;
  final VoidCallback? onPressed;
  final String label;

  const _SaveButton({
    required this.tonal,
    required this.saving,
    required this.onPressed,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    final style = FilledButton.styleFrom(minimumSize: const Size(0, 48));
    final icon = saving
        ? const SizedBox(
            width: 18,
            height: 18,
            child: CircularProgressIndicator(strokeWidth: 2),
          )
        : const Icon(Icons.bookmark_outline, size: 18);
    final text = Text(label, textAlign: TextAlign.center);
    return tonal
        ? FilledButton.tonalIcon(
            onPressed: onPressed,
            style: style,
            icon: icon,
            label: text,
          )
        : FilledButton.icon(
            onPressed: onPressed,
            style: style,
            icon: icon,
            label: text,
          );
  }
}

/// Ingredient preview capped at 132px with a bottom fade — signals there is
/// more without cutting an item on a hard edge. Quantities bolded.
class _FadingIngredientList extends StatelessWidget {
  final List<CommunityIngredient> ingredients;
  const _FadingIngredientList({required this.ingredients});

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    if (ingredients.isEmpty) return const SizedBox.shrink();

    return ClipRect(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxHeight: 132),
        child: ShaderMask(
          shaderCallback: (bounds) => const LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Colors.white, Colors.white, Colors.transparent],
            stops: [0.0, 0.58, 1.0],
          ).createShader(bounds),
          blendMode: BlendMode.dstIn,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              for (final ing in ingredients.take(8))
                Padding(
                  padding: const EdgeInsets.only(bottom: 7),
                  child: Text.rich(
                    TextSpan(
                      children: [
                        if (_amount(ing).isNotEmpty)
                          TextSpan(
                            text: '${_amount(ing)} ',
                            style: TextStyle(
                              fontWeight: FontWeight.w600,
                              color: colors.textPrimary,
                            ),
                          ),
                        TextSpan(text: ing.name),
                      ],
                    ),
                    style: TextStyle(
                      fontSize: 14,
                      height: 1.4,
                      color: colors.textSecondary,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  static String _amount(CommunityIngredient ing) {
    final a = ing.amount?.trim() ?? '';
    final u = ing.unit?.trim() ?? '';
    if (a.isEmpty) return '';
    return u.isEmpty ? a : '$a $u';
  }
}
