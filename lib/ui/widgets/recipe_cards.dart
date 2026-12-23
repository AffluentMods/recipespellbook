import 'package:flutter/material.dart';

import '../../database/database.dart';
import '../../l10n/app_localizations.dart';
import '../../theme/app_colors.dart';
import '../../theme/tokens.dart';
import '../../utils/duration_format.dart';
import '../../utils/recipe_title.dart';
import '../../utils/text_scale.dart';
import 'allergy_banner.dart' show AllergyMark;
import 'app_context_menu.dart';
import 'app_controls.dart' show Clickable;
import 'recipe_image.dart';
import 'tap_area.dart';

/// "4 servings" for a bare count or range; "8 slices" keeps its own unit.
/// Null when the recipe doesn't say.
String? servingsLabel(AppLocalizations l10n, String? servings) {
  final v = servings?.trim() ?? '';
  if (v.isEmpty) return null;
  return RegExp(r'[^\d\s.,/~\-–]').hasMatch(v) ? v : '$v ${l10n.servingsUnit}';
}

/// "25 min, 4 servings": the one-line recipe summary used on cards/rows.
String recipeMetaLine(AppLocalizations l10n, Recipe recipe) {
  final parts = <String>[
    if (formatTotalDuration(l10n, recipe.prepTimeMinutes, recipe.cookTimeMinutes)
        case final t?)
      t,
    ?servingsLabel(l10n, recipe.servings),
  ];
  return parts.join(', ');
}

/// Picture-first recipe card for pointer UIs (library grids, the desktop home
/// dashboard). A rounded photo at a fixed aspect, then title and a quiet meta
/// line straight on the page: no box around them, and no text over the photo,
/// so titles stay legible in every palette.
///
/// Hover lifts the card and reveals the favourite toggle; right-click opens
/// [contextItems]; [selected] (multi-select) and [active] (open in the detail
/// pane) use the accent ring.
class RecipeGridCard extends StatelessWidget {
  final Recipe recipe;
  final VoidCallback onTap;
  final VoidCallback? onToggleFavorite;
  final List<ContextMenuItem> contextItems;
  final bool selected;
  final bool active;
  final bool selecting;
  final double imageAspectRatio;

  /// Small marker over the photo's top-left corner (e.g. why a recipe is in
  /// a "jump back in" row: pinned / planned).
  final Widget? badge;

  /// Long-press (touch): enter multi-select, context actions…
  final VoidCallback? onLongPress;

  const RecipeGridCard({
    super.key,
    required this.recipe,
    required this.onTap,
    this.onToggleFavorite,
    this.contextItems = const [],
    this.selected = false,
    this.active = false,
    this.selecting = false,
    this.imageAspectRatio = 4 / 3,
    this.badge,
    this.onLongPress,
  });

  /// Height of the text block under the image: room for a two-line title and
  /// the meta line, so every card in a row lines up. Grows with the text.
  static double textBlockHeight(BuildContext context) => 13 + scaledHeight(context, 56);

  /// Height of a whole card [width] wide with a 4:3 photo.
  static double heightFor(BuildContext context, double width) =>
      width * 3 / 4 + textBlockHeight(context) + 2;

  @override
  Widget build(BuildContext context) => ContextMenuRegion(
        items: contextItems,
        child: Clickable(
          onTap: onTap,
          onLongPress: onLongPress,
          focusRadius: Radii.photoAll,
          builder: _card,
        ),
      );

  Widget _card(BuildContext context, bool hovered) {
    final c = context.appColors;
    final l10n = AppLocalizations.of(context)!;
    final meta = recipeMetaLine(l10n, recipe);
    final ring = selected || active;

    final image = AspectRatio(
      aspectRatio: imageAspectRatio,
      child: Stack(
        fit: StackFit.expand,
        children: [
          ColoredBox(
            color: c.surfaceHigh,
            child: RecipeImage.medium(
              imagePath: recipe.imagePath,
              recipeId: recipe.id,
              recipeName: recipe.title,
              course: recipe.courseId,
              category: recipe.categoryId,
            ),
          ),
          // Favourite: always visible when set, toggle revealed on hover.
          if (!selecting &&
              onToggleFavorite != null &&
              (recipe.isFavorite || hovered))
            Positioned(
              // One more than the badges, so a finger's worth fits on the card.
              top: Space.sm + 1,
              right: Space.sm + 1,
              child: _ImageIconButton(
                icon: recipe.isFavorite ? Icons.favorite_rounded : Icons.favorite_border_rounded,
                color: recipe.isFavorite ? c.favorite : null,
                tooltip: recipe.isFavorite ? l10n.recipeUnfavorite : l10n.recipeFavorite,
                onTap: onToggleFavorite!,
              ),
            ),
          if (selecting)
            Positioned(
              top: Space.sm,
              left: Space.sm,
              child: _SelectionDot(selected: selected, size: 26),
            )
          else if (badge != null)
            Positioned(top: Space.sm, left: Space.sm, child: badge!),
          Positioned(
            bottom: Space.sm,
            left: Space.sm,
            child: AllergyMark(recipeId: recipe.id, onPhoto: true),
          ),
        ],
      ),
    );

    final card = AnimatedContainer(
      duration: Motion.fast,
      curve: Motion.standard,
      transform: Matrix4.translationValues(0, hovered ? -2 : 0, 0),
      child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            AnimatedContainer(
              duration: Motion.fast,
              decoration: BoxDecoration(
                borderRadius: Radii.photoAll,
                boxShadow: [
                  if (hovered)
                    BoxShadow(
                      color: Theme.of(context).colorScheme.shadow.withValues(alpha: 0.16),
                      blurRadius: 18,
                      offset: const Offset(0, 8),
                    ),
                ],
              ),
              foregroundDecoration: ring
                  ? BoxDecoration(
                      borderRadius: Radii.photoAll,
                      border: Border.all(color: c.accent, width: 3),
                    )
                  : null,
              child: ClipRRect(borderRadius: Radii.photoAll, child: image),
            ),
            SizedBox(
              height: textBlockHeight(context),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(2, Space.sm, 2, 0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _ClampedTitle(
                        normalizeTitle(recipe.title).title,
                        style: TextStyle(
                          fontSize: 15.5,
                          height: 1.25,
                          fontWeight: FontWeight.w600,
                          color: c.textPrimary,
                        ),
                      ),
                    if (meta.isNotEmpty) ...[
                      const SizedBox(height: 3),
                      Text(
                        meta,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(fontSize: 13.5, height: 1.2, color: c.textTertiary),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ],
        ),
    );

    return Semantics(selected: selected, child: card);
  }
}

/// A two-line title that offers the full text as a tooltip only when it is
/// actually cut off (as Finder does), instead of repeating visible text.
class _ClampedTitle extends StatelessWidget {
  final String text;
  final TextStyle style;
  const _ClampedTitle(this.text, {required this.style});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(builder: (context, constraints) {
      final label = Text(text, maxLines: 2, overflow: TextOverflow.ellipsis, style: style);
      final painter = TextPainter(
        text: TextSpan(text: text, style: style),
        maxLines: 2,
        textDirection: Directionality.of(context),
        textScaler: MediaQuery.textScalerOf(context),
      )..layout(maxWidth: constraints.maxWidth);
      final clipped = painter.didExceedMaxLines;
      painter.dispose();
      if (!clipped) return label;
      return Tooltip(
        message: text,
        waitDuration: const Duration(milliseconds: 700),
        child: label,
      );
    });
  }
}

/// Picture-first grid for pointer layouts. Tiles are capped at [maxTileWidth]
/// — wider windows get more columns, never bigger cards — and every card has
/// the same height, so rows line up.
class RecipeCardGrid extends StatelessWidget {
  final List<Recipe> recipes;
  final void Function(Recipe recipe) onTap;
  final void Function(Recipe recipe)? onToggleFavorite;
  final List<ContextMenuItem> Function(BuildContext context, Recipe recipe)? contextItemsBuilder;
  final bool selecting;
  final Set<String> selectedIds;
  final double maxTileWidth;
  final EdgeInsets padding;
  final String? storageKey;
  final void Function(Recipe recipe)? onLongPress;
  final double gap;
  final ScrollPhysics? physics;

  /// Take the height of the cards, for a grid inside another scroll view.
  final bool shrinkWrap;

  /// Optional marker over each card's photo (why it is in this list).
  final Widget? Function(Recipe recipe)? badgeBuilder;

  const RecipeCardGrid({
    super.key,
    required this.recipes,
    required this.onTap,
    this.onToggleFavorite,
    this.contextItemsBuilder,
    this.selecting = false,
    this.selectedIds = const {},
    this.maxTileWidth = 250,
    this.padding = const EdgeInsets.fromLTRB(Space.xxxl - 4, Space.xs, Space.xxxl - 4, 96),
    this.storageKey,
    this.onLongPress,
    this.gap = Space.lg,
    this.physics,
    this.shrinkWrap = false,
    this.badgeBuilder,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(builder: (context, constraints) {
      final avail = constraints.maxWidth - padding.horizontal;
      final columns = maxTileWidth >= avail
          ? 1
          : ((avail + gap) / (maxTileWidth + gap)).ceil().clamp(2, 12);
      final tileWidth = (avail - gap * (columns - 1)) / columns;
      final tileHeight = RecipeGridCard.heightFor(context, tileWidth);
      return GridView.builder(
        key: storageKey == null ? null : PageStorageKey(storageKey),
        physics: shrinkWrap ? const NeverScrollableScrollPhysics() : physics,
        shrinkWrap: shrinkWrap,
        padding: padding,
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: columns,
          mainAxisExtent: tileHeight,
          crossAxisSpacing: gap,
          mainAxisSpacing: gap + 4,
        ),
        itemCount: recipes.length,
        itemBuilder: (context, i) {
          final r = recipes[i];
          return RecipeGridCard(
            key: ValueKey(r.id),
            recipe: r,
            selecting: selecting,
            selected: selectedIds.contains(r.id),
            contextItems: contextItemsBuilder?.call(context, r) ?? const [],
            onTap: () => onTap(r),
            onLongPress: onLongPress == null ? null : () => onLongPress!(r),
            onToggleFavorite: onToggleFavorite == null ? null : () => onToggleFavorite!(r),
            badge: badgeBuilder?.call(r),
          );
        },
      );
    });
  }
}

/// Dense list row for a recipe (desktop master list, search results):
/// thumbnail, title, meta line, favourite mark. [active] = open in the detail
/// pane; [selected] = part of a multi-selection.
class RecipeListRow extends StatelessWidget {
  final Recipe recipe;
  final VoidCallback onTap;
  final List<ContextMenuItem> contextItems;
  final bool active;
  final bool selected;
  final bool selecting;
  final Widget? trailing;
  final VoidCallback? onLongPress;

  /// Finger-sized: a larger photo and text (phones and tablets).
  final bool large;

  const RecipeListRow({
    super.key,
    required this.recipe,
    required this.onTap,
    this.contextItems = const [],
    this.active = false,
    this.selected = false,
    this.selecting = false,
    this.trailing,
    this.onLongPress,
    this.large = false,
  });

  static const double height = 60;
  static const double largeHeight = 80;

  /// Row height for the text size in use.
  static double heightFor(BuildContext context, {bool large = false}) => large
      ? largeHeight - 62 + scaledHeight(context, 62)
      : height - 36 + scaledHeight(context, 36);

  @override
  Widget build(BuildContext context) {
    final c = context.appColors;
    final l10n = AppLocalizations.of(context)!;
    final meta = recipeMetaLine(l10n, recipe);
    final highlighted = active || selected;
    final photo = large ? 64.0 : 44.0;

    return ContextMenuRegion(
      items: contextItems,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: Space.sm, vertical: 1),
        child: Material(
          color: highlighted ? c.selectedFill : Colors.transparent,
          borderRadius: Radii.mdAll,
          child: InkWell(
            onTap: onTap,
            onLongPress: onLongPress,
            borderRadius: Radii.mdAll,
            hoverColor: c.hoverFill,
            highlightColor: c.pressedFill,
            splashFactory: NoSplash.splashFactory,
            child: SizedBox(
              height: heightFor(context, large: large),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: Space.sm),
                child: Row(
                  children: [
                    SizedBox(
                      width: photo,
                      height: photo,
                      child: Stack(
                        fit: StackFit.expand,
                        children: [
                          ClipRRect(
                            borderRadius: Radii.mdAll,
                            child: ColoredBox(
                              color: c.surfaceHigh,
                              child: RecipeImage.thumbnail(
                                imagePath: recipe.imagePath,
                                recipeId: recipe.id,
                                recipeName: recipe.title,
                                course: recipe.courseId,
                                category: recipe.categoryId,
                                height: photo,
                              ),
                            ),
                          ),
                          if (selecting)
                            Positioned(
                              top: -2,
                              left: -2,
                              child: _SelectionDot(selected: selected, size: 18),
                            ),
                        ],
                      ),
                    ),
                    SizedBox(width: large ? Space.md + 2 : Space.md),
                    Expanded(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            normalizeTitle(recipe.title).title,
                            maxLines: large ? 2 : 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: large ? 16 : 13.5,
                              height: large ? 1.25 : null,
                              fontWeight: active || large ? FontWeight.w600 : FontWeight.w500,
                              color: c.textPrimary,
                            ),
                          ),
                          if (meta.isNotEmpty) ...[
                            const SizedBox(height: 2),
                            Text(
                              meta,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(fontSize: large ? 14 : 12, color: c.textTertiary),
                            ),
                          ],
                        ],
                      ),
                    ),
                    AllergyMark(
                      recipeId: recipe.id,
                      size: large ? 18 : 15,
                      padding: const EdgeInsets.only(left: Space.sm),
                    ),
                    if (recipe.isFavorite)
                      Padding(
                        padding: const EdgeInsets.only(left: Space.sm),
                        child: Icon(Icons.favorite_rounded, size: large ? 18 : 14, color: c.favorite),
                      ),
                    if (trailing != null) trailing!,
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Round marker for [RecipeGridCard.badge]: an icon on a frosted surface
/// disc, legible over any photo.
class RecipeCardBadge extends StatelessWidget {
  final IconData icon;
  final String? tooltip;
  final Color? color;
  const RecipeCardBadge({super.key, required this.icon, this.tooltip, this.color});

  @override
  Widget build(BuildContext context) {
    final c = context.appColors;
    final disc = Container(
      width: 26,
      height: 26,
      decoration: BoxDecoration(
        color: c.surface.withValues(alpha: 0.9),
        shape: BoxShape.circle,
      ),
      child: Icon(icon, size: 14, color: color ?? c.textSecondary),
    );
    return tooltip == null ? disc : Tooltip(message: tooltip!, child: disc);
  }
}

class _SelectionDot extends StatelessWidget {
  final bool selected;
  final double size;
  const _SelectionDot({required this.selected, this.size = 22});

  @override
  Widget build(BuildContext context) {
    final c = context.appColors;
    return Semantics(
      selected: selected,
      child: AnimatedContainer(
        duration: Motion.fast,
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: selected ? c.accent : c.surface.withValues(alpha: 0.85),
          border: Border.all(color: selected ? c.accent : c.textPrimary.withValues(alpha: 0.35), width: 1.5),
        ),
        child: selected ? Icon(Icons.check_rounded, size: size * 0.7, color: c.onAccent) : null,
      ),
    );
  }
}

class _ImageIconButton extends StatelessWidget {
  final IconData icon;
  final Color? color;
  final String tooltip;
  final VoidCallback onTap;
  const _ImageIconButton({required this.icon, required this.tooltip, required this.onTap, this.color});

  @override
  Widget build(BuildContext context) {
    final c = context.appColors;
    return TapArea(
      child: Tooltip(
        message: tooltip,
        child: Material(
          color: c.surface.withValues(alpha: 0.88),
          shape: const CircleBorder(),
          child: InkWell(
            customBorder: const CircleBorder(),
            onTap: onTap,
            child: SizedBox(
              width: 30,
              height: 30,
              child: Icon(icon, size: 16, color: color ?? c.textSecondary),
            ),
          ),
        ),
      ),
    );
  }
}
