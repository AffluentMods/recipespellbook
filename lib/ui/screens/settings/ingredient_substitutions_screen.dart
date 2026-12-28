import 'package:flutter/material.dart';
import '../../../data/ingredient_images.dart';
import '../../../data/ingredient_substitutions.dart';
import '../../../data/substitution_catalog.dart';
import '../../../l10n/app_localizations.dart';
import '../../../utils/responsive_utils.dart';
import '../../widgets/sheet_chrome.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/tokens.dart';
import '../../widgets/app_controls.dart';

/// Standalone ingredient substitutions screen.
/// Accessible from the More menu and from long-pressing ingredients in recipes.
class IngredientSubstitutionsScreen extends StatefulWidget {
  /// If provided, auto-searches this ingredient on open.
  final String? initialSearch;

  const IngredientSubstitutionsScreen({super.key, this.initialSearch});

  @override
  State<IngredientSubstitutionsScreen> createState() =>
      _IngredientSubstitutionsScreenState();
}

class _IngredientSubstitutionsScreenState
    extends State<IngredientSubstitutionsScreen> {
  final _searchController = TextEditingController();
  SubstitutionCatalog? _catalog;
  String? _selectedCategory;

  @override
  void initState() {
    super.initState();
    if (widget.initialSearch != null && widget.initialSearch!.isNotEmpty) {
      _searchController.text = widget.initialSearch!;
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final language = Localizations.localeOf(context).languageCode;
    if (_catalog?.languageCode == language) return;
    _catalog = SubstitutionCatalog.cached(language);
    if (_catalog == null) _load(language);
  }

  Future<void> _load(String language) async {
    final catalog = await SubstitutionCatalog.load(language);
    if (!mounted || Localizations.localeOf(context).languageCode != language) {
      return;
    }
    setState(() => _catalog = catalog);
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _onSearch(String query) {
    setState(() => _selectedCategory = null);
  }

  void _onCategoryTap(String? category) {
    setState(() {
      _selectedCategory = category;
      _searchController.clear();
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final c = context.appColors;
    final catalog = _catalog;
    final category = _selectedCategory;
    final query = _searchController.text.trim();
    final results = catalog == null
        ? const <IngredientSubEntry>[]
        : category == null
            ? catalog.search(query)
            : catalog.entries.where((e) => e.category == category).toList();
    final showCategoryLabel = query.isNotEmpty;

    return Scaffold(
      backgroundColor: c.surface,
      appBar: touchAppBar(context, l10n.substitutionsShort),
      body: Responsive.constrainWidth(
        context,
        maxWidth: Responsive.settingsListMaxWidth,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(
                Space.lg,
                Space.xs,
                Space.lg,
                Space.md,
              ),
              child: TouchSearchField(
                controller: _searchController,
                hintText: l10n.ingredientSubstitutionsSearch,
                onChanged: _onSearch,
              ),
            ),

            // Category filter strip (hidden while actively searching)
            if (catalog != null && query.isEmpty)
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.fromLTRB(
                  Space.lg,
                  0,
                  Space.lg,
                  Space.md,
                ),
                child: Row(
                  children: [
                    TouchChip(
                      label: l10n.substitutionsAll,
                      selected: _selectedCategory == null,
                      onTap: () => _onCategoryTap(null),
                    ),
                    for (final cat in subsCategories) ...[
                      const SizedBox(width: Space.sm),
                      TouchChip(
                        label: catalog.categoryName(cat),
                        selected: _selectedCategory == cat,
                        onTap: () => _onCategoryTap(cat),
                      ),
                    ],
                  ],
                ),
              ),

            Expanded(
              child: catalog == null
                  ? const SizedBox.shrink()
                  : results.isEmpty
                      ? Center(
                          child: Padding(
                            padding: const EdgeInsets.all(Space.xxl),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Container(
                                  width: 52,
                                  height: 52,
                                  alignment: Alignment.center,
                                  decoration: BoxDecoration(
                                    color: c.fill,
                                    shape: BoxShape.circle,
                                  ),
                                  child: Icon(
                                    Icons.search_off_rounded,
                                    size: 24,
                                    color: c.textTertiary,
                                  ),
                                ),
                                const SizedBox(height: Space.md),
                                Text(
                                  l10n.ingredientSubstitutionsNoResults,
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    fontSize: 17,
                                    fontWeight: FontWeight.w600,
                                    color: c.textPrimary,
                                  ),
                                ),
                                const SizedBox(height: Space.xs),
                                Text(
                                  l10n.ingredientSubstitutionsTryDifferent,
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    fontSize: 15,
                                    height: 1.4,
                                    color: c.textSecondary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        )
                      : ListView.separated(
                          padding: const EdgeInsets.fromLTRB(
                            Space.lg,
                            Space.xs,
                            Space.lg,
                            Space.huge,
                          ),
                          itemCount: results.length,
                          separatorBuilder: (_, _) =>
                              const SizedBox(height: Space.md),
                          itemBuilder: (context, index) {
                            final entry = results[index];
                            final emoji = IngredientImages.getEmoji(
                              catalog.englishIngredientFor(entry),
                            );
                            return _SubstitutionCard(
                              key: ValueKey(entry.ingredient),
                              entry: entry,
                              emoji: emoji,
                              categoryLabel: showCategoryLabel
                                  ? catalog.categoryName(entry.category)
                                  : null,
                              initiallyOpen: query.isNotEmpty && results.length <= 2,
                            );
                          },
                        ),
            ),
          ],
        ),
      ),
    );
  }
}

/// One ingredient card with its emoji, category cue, and best swap at a glance.
/// Tapping expands smoothly to reveal all alternatives, ratios, and notes.
class _SubstitutionCard extends StatefulWidget {
  final IngredientSubEntry entry;
  final String emoji;
  final String? categoryLabel;
  final bool initiallyOpen;

  const _SubstitutionCard({
    super.key,
    required this.entry,
    required this.emoji,
    this.categoryLabel,
    this.initiallyOpen = false,
  });

  @override
  State<_SubstitutionCard> createState() => _SubstitutionCardState();
}

class _SubstitutionCardState extends State<_SubstitutionCard> {
  late bool _open = widget.initiallyOpen;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final c = context.appColors;
    final subs = widget.entry.substitutes;
    final best = subs.first;

    return Material(
      color: c.card,
      borderRadius: Radii.cardAll,
      clipBehavior: Clip.antiAlias,
      child: Semantics(
        expanded: _open,
        child: InkWell(
          onTap: () => setState(() => _open = !_open),
          hoverColor: c.hoverFill,
          highlightColor: c.pressedFill,
          splashColor: c.pressedFill,
          child: Padding(
            padding: const EdgeInsets.all(Space.lg),
            child: AnimatedSize(
              duration: Motion.base,
              curve: Motion.standard,
              alignment: Alignment.topCenter,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      ExcludeSemantics(
                        child: Container(
                          width: 40,
                          height: 40,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: c.fill,
                            borderRadius: Radii.lgAll,
                          ),
                          child: Text(
                            widget.emoji,
                            style: const TextStyle(fontSize: 20),
                          ),
                        ),
                      ),
                      const SizedBox(width: Space.md),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              widget.entry.ingredient,
                              style: TextStyle(
                                fontSize: 16.5,
                                height: 1.25,
                                fontWeight: FontWeight.w600,
                                color: c.textPrimary,
                              ),
                            ),
                            if (widget.categoryLabel != null)
                              Padding(
                                padding: const EdgeInsets.only(top: Space.xxs),
                                child: Text(
                                  widget.categoryLabel!,
                                  style: TextStyle(
                                    fontSize: 12.5,
                                    height: 1.3,
                                    color: c.textTertiary,
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                      const SizedBox(width: Space.sm),
                      AnimatedRotation(
                        turns: _open ? 0.5 : 0.0,
                        duration: Motion.base,
                        curve: Motion.standard,
                        child: Icon(
                          Icons.expand_more_rounded,
                          size: 22,
                          color: c.textTertiary,
                        ),
                      ),
                    ],
                  ),
                  if (!_open) ...[
                    const SizedBox(height: Space.md),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: Space.md,
                        vertical: Space.sm + 2,
                      ),
                      decoration: BoxDecoration(
                        color: c.surface,
                        borderRadius: Radii.lgAll,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Wrap(
                            spacing: Space.sm,
                            runSpacing: Space.xs,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            children: [
                              Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    Icons.swap_horiz_rounded,
                                    size: 16,
                                    color: c.accentText,
                                  ),
                                  const SizedBox(width: Space.xs + 2),
                                  Flexible(
                                    child: Text(
                                      best.name,
                                      style: TextStyle(
                                        fontSize: 15,
                                        height: 1.3,
                                        fontWeight: FontWeight.w600,
                                        color: c.textPrimary,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              _RatioPill(ratio: best.ratio, primary: true),
                            ],
                          ),
                          if (subs.length > 1)
                            Padding(
                              padding: const EdgeInsets.only(top: Space.xs + 2),
                              child: Text(
                                l10n.substitutionsMore(subs.length - 1),
                                style: TextStyle(
                                  fontSize: 13,
                                  height: 1.35,
                                  color: c.textTertiary,
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ] else ...[
                    const SizedBox(height: Space.md),
                    Divider(height: 1, thickness: 1, color: c.hairline),
                    for (var i = 0; i < subs.length; i++) ...[
                      if (i > 0)
                        Divider(height: 1, thickness: 1, color: c.hairline),
                      _SubstituteRow(sub: subs[i], primary: i == 0),
                    ],
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Compact pill displaying a substitution conversion ratio (e.g. "1:1").
class _RatioPill extends StatelessWidget {
  final String ratio;
  final bool primary;

  const _RatioPill({required this.ratio, this.primary = false});

  @override
  Widget build(BuildContext context) {
    final c = context.appColors;
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: Space.sm + 2,
        vertical: Space.xs,
      ),
      decoration: BoxDecoration(
        color: primary ? c.selectedFill : c.fill,
        borderRadius: Radii.smAll,
      ),
      child: Text(
        ratio,
        style: TextStyle(
          fontSize: 13,
          height: 1.25,
          fontWeight: FontWeight.w600,
          color: primary ? c.accentText : c.textSecondary,
        ),
      ),
    );
  }
}

// ============================================================
// SUBSTITUTE ROW
// ============================================================

class _SubstituteRow extends StatelessWidget {
  final IngredientSub sub;
  final bool primary;

  const _SubstituteRow({required this.sub, this.primary = false});

  @override
  Widget build(BuildContext context) {
    final c = context.appColors;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: Space.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: Space.sm,
            runSpacing: Space.xs,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(
                sub.name,
                style: TextStyle(
                  fontSize: 15.5,
                  height: 1.3,
                  fontWeight: FontWeight.w600,
                  color: c.textPrimary,
                ),
              ),
              _RatioPill(ratio: sub.ratio, primary: primary),
            ],
          ),
          if (sub.notes.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: Space.xs + 2),
              child: Text(
                sub.notes,
                style: TextStyle(
                  fontSize: 14,
                  height: 1.45,
                  color: c.textSecondary,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

// ============================================================
// INLINE BOTTOM SHEET for recipe ingredient long-press
// ============================================================

/// Shows substitution info as a bottom sheet when user long-presses an ingredient.
Future<void> showIngredientSubsSheet(
  BuildContext context,
  String ingredientName,
) async {
  final catalog = await SubstitutionCatalog.load(
    Localizations.localeOf(context).languageCode,
  );
  if (!context.mounted) return;
  final entry = catalog.find(ingredientName);
  final l10n = AppLocalizations.of(context)!;
  final emoji = IngredientImages.getEmoji(
    entry != null ? catalog.englishIngredientFor(entry) : ingredientName,
  );

  Responsive.showAdaptiveSheet(
    context,
    builder: (ctx) {
      final c = ctx.appColors;
      return DraggableScrollableSheet(
        initialChildSize: entry != null ? 0.55 : 0.36,
        maxChildSize: 0.85,
        minChildSize: 0.25,
        builder: (_, controller) => Container(
          decoration: BoxDecoration(
            color: c.surface,
            borderRadius: SheetPresentation.surfaceRadius(ctx),
          ),
          child: Material(
            type: MaterialType.transparency,
            child: Column(
              children: [
                const SheetHandle(),
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                    Space.xl,
                    Space.md,
                    Space.xl,
                    Space.md,
                  ),
                  child: Row(
                    children: [
                      ExcludeSemantics(
                        child: Container(
                          width: 38,
                          height: 38,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: c.fill,
                            borderRadius: Radii.lgAll,
                          ),
                          child: Text(
                            emoji,
                            style: const TextStyle(fontSize: 20),
                          ),
                        ),
                      ),
                      const SizedBox(width: Space.md),
                      Expanded(
                        child: Text(
                          l10n.ingredientSubstitutesFor(ingredientName),
                          style: TextStyle(
                            fontSize: 18,
                            height: 1.25,
                            fontWeight: FontWeight.w600,
                            color: c.textPrimary,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: entry != null
                      ? ListView(
                          controller: controller,
                          padding: const EdgeInsets.fromLTRB(
                            Space.lg,
                            Space.xs,
                            Space.lg,
                            Space.xxl,
                          ),
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: Space.lg,
                                vertical: Space.xs,
                              ),
                              decoration: BoxDecoration(
                                color: c.card,
                                borderRadius: Radii.cardAll,
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  for (var i = 0;
                                      i < entry.substitutes.length;
                                      i++) ...[
                                    if (i > 0)
                                      Divider(
                                        height: 1,
                                        thickness: 1,
                                        color: c.hairline,
                                      ),
                                    _SubstituteRow(
                                      sub: entry.substitutes[i],
                                      primary: i == 0,
                                    ),
                                  ],
                                ],
                              ),
                            ),
                          ],
                        )
                      : Padding(
                          padding: const EdgeInsets.all(Space.xl),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Container(
                                width: 48,
                                height: 48,
                                alignment: Alignment.center,
                                decoration: BoxDecoration(
                                  color: c.fill,
                                  shape: BoxShape.circle,
                                ),
                                child: Icon(
                                  Icons.search_off_rounded,
                                  size: 22,
                                  color: c.textTertiary,
                                ),
                              ),
                              const SizedBox(height: Space.md),
                              Text(
                                l10n.ingredientSubstitutionsNotFound(
                                  ingredientName,
                                ),
                                style: TextStyle(
                                  fontSize: 15,
                                  height: 1.4,
                                  color: c.textSecondary,
                                ),
                                textAlign: TextAlign.center,
                              ),
                              const SizedBox(height: Space.lg),
                              OutlinedButton.icon(
                                onPressed: () {
                                  Navigator.pop(ctx);
                                  Navigator.of(context).push(
                                    MaterialPageRoute(
                                      builder: (_) =>
                                          IngredientSubstitutionsScreen(
                                        initialSearch: ingredientName,
                                      ),
                                    ),
                                  );
                                },
                                icon: const Icon(Icons.search_rounded, size: 18),
                                label: Text(
                                  l10n.ingredientSubstitutionsSearchAll,
                                ),
                              ),
                            ],
                          ),
                        ),
                ),
              ],
            ),
          ),
        ),
      );
    },
  );
}
