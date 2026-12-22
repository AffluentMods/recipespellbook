import 'package:flutter/material.dart';
import '../../../data/ingredient_substitutions.dart';
import '../../../data/substitution_catalog.dart';
import '../../../l10n/app_localizations.dart';
import '../../../utils/responsive_utils.dart';
import '../../widgets/sheet_chrome.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/tokens.dart';
import '../../widgets/app_controls.dart';

/// Standalone ingredient substitutions screen
/// Accessible from drawer menu and from long-pressing ingredients in recipes
class IngredientSubstitutionsScreen extends StatefulWidget {
  /// If provided, auto-searches this ingredient on open
  final String? initialSearch;

  const IngredientSubstitutionsScreen({super.key, this.initialSearch});

  @override
  State<IngredientSubstitutionsScreen> createState() => _IngredientSubstitutionsScreenState();
}

class _IngredientSubstitutionsScreenState extends State<IngredientSubstitutionsScreen> {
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
    if (!mounted || Localizations.localeOf(context).languageCode != language) return;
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
    final results = catalog == null
        ? const <IngredientSubEntry>[]
        : category == null
            ? catalog.search(_searchController.text)
            : catalog.entries.where((e) => e.category == category).toList();

    return Scaffold(
      backgroundColor: c.surface,
      appBar: touchAppBar(context, l10n.substitutionsShort),
      body: Responsive.constrainWidth(context, maxWidth: Responsive.settingsListMaxWidth, child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(Space.lg, Space.xs, Space.lg, Space.md),
            child: TouchSearchField(
              controller: _searchController,
              hintText: l10n.ingredientSubstitutionsSearch,
              onChanged: _onSearch,
            ),
          ),

          // Kinds of ingredient (only when not searching)
          if (catalog != null && _searchController.text.isEmpty)
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.fromLTRB(Space.lg, 0, Space.lg, Space.md),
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
                          Text(
                            l10n.ingredientSubstitutionsNoResults,
                            textAlign: TextAlign.center,
                            style: TextStyle(fontSize: 17, fontWeight: FontWeight.w600, color: c.textPrimary),
                          ),
                          const SizedBox(height: Space.xs),
                          Text(
                            l10n.ingredientSubstitutionsTryDifferent,
                            textAlign: TextAlign.center,
                            style: TextStyle(fontSize: 15, color: c.textSecondary),
                          ),
                        ],
                      ),
                    ),
                  )
                : ListView.separated(
                    padding: const EdgeInsets.fromLTRB(Space.lg, 0, Space.lg, Space.huge),
                    itemCount: results.length,
                    separatorBuilder: (_, _) => const SizedBox(height: Space.md),
                    itemBuilder: (context, index) {
                      final entry = results[index];
                      return _SubstitutionCard(key: ValueKey(entry.ingredient), entry: entry);
                    },
                  ),
          ),
        ],
      )),
    );
  }
}

/// One ingredient with its best swap in plain sight; a tap shows the others
/// and the notes.
class _SubstitutionCard extends StatefulWidget {
  final IngredientSubEntry entry;

  const _SubstitutionCard({super.key, required this.entry});

  @override
  State<_SubstitutionCard> createState() => _SubstitutionCardState();
}

class _SubstitutionCardState extends State<_SubstitutionCard> {
  bool _open = false;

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
            padding: const EdgeInsets.fromLTRB(Space.lg, Space.md + 2, Space.md, Space.md + 2),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        widget.entry.ingredient,
                        style: TextStyle(fontSize: 17, fontWeight: FontWeight.w600, color: c.textPrimary),
                      ),
                    ),
                    Icon(
                      _open ? Icons.expand_less_rounded : Icons.expand_more_rounded,
                      size: 22,
                      color: c.textTertiary,
                    ),
                  ],
                ),
                if (!_open) ...[
                  const SizedBox(height: 2),
                  Text(
                    '${best.name}, ${best.ratio}',
                    style: TextStyle(fontSize: 15, height: 1.35, color: c.textSecondary),
                  ),
                  if (subs.length > 1)
                    Text(
                      l10n.substitutionsMore(subs.length - 1),
                      style: TextStyle(fontSize: 14, height: 1.4, color: c.textTertiary),
                    ),
                ] else
                  for (final sub in subs) _SubstituteRow(sub: sub),
              ],
            ),
          ),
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

  const _SubstituteRow({required this.sub});

  @override
  Widget build(BuildContext context) {
    final c = context.appColors;
    return Padding(
      padding: const EdgeInsets.only(top: Space.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            sub.name,
            style: TextStyle(fontSize: 16, height: 1.3, fontWeight: FontWeight.w600, color: c.textPrimary),
          ),
          Text(sub.ratio, style: TextStyle(fontSize: 15, height: 1.4, color: c.textPrimary)),
          if (sub.notes.isNotEmpty)
            Text(sub.notes, style: TextStyle(fontSize: 14.5, height: 1.4, color: c.textTertiary)),
        ],
      ),
    );
  }
}

// ============================================================
// INLINE BOTTOM SHEET for recipe ingredient long-press
// ============================================================

/// Shows substitution info as a bottom sheet when user long-presses an ingredient
Future<void> showIngredientSubsSheet(BuildContext context, String ingredientName) async {
  final catalog = await SubstitutionCatalog.load(Localizations.localeOf(context).languageCode);
  if (!context.mounted) return;
  final entry = catalog.find(ingredientName);
  final theme = Theme.of(context);
  final l10n = AppLocalizations.of(context)!;

  Responsive.showAdaptiveSheet(
    context,
    builder: (ctx) => DraggableScrollableSheet(
      initialChildSize: entry != null ? 0.5 : 0.3,
      maxChildSize: 0.85,
      minChildSize: 0.2,
      builder: (_, controller) => Container(
        decoration: BoxDecoration(
          color: theme.colorScheme.surface,
          borderRadius: SheetPresentation.surfaceRadius(ctx),
        ),
        child: Material(type: MaterialType.transparency, child: Column(
          children: [
            // Handle
            const SheetHandle(top: 12),
            // Header
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      l10n.ingredientSubstitutesFor(ingredientName),
                      style: theme.textTheme.titleLarge?.copyWith(fontSize: 20, fontWeight: FontWeight.w600),
                    ),
                  ),
                ],
              ),
            ),
            // Content
            Expanded(
              child: entry != null
                  ? ListView(
                controller: controller,
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
                children: entry.substitutes.map((sub) => _SubstituteRow(sub: sub)).toList(),
              )
                  : Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  children: [
                    Icon(Icons.info_outline, size: 40, color: theme.colorScheme.outline),
                    const SizedBox(height: 12),
                    Text(
                      l10n.ingredientSubstitutionsNotFound(ingredientName),
                      style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.outline),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 16),
                    OutlinedButton.icon(
                      onPressed: () {
                        Navigator.pop(ctx);
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => IngredientSubstitutionsScreen(initialSearch: ingredientName),
                          ),
                        );
                      },
                      icon: const Icon(Icons.search, size: 18),
                      label: Text(l10n.ingredientSubstitutionsSearchAll),
                    ),
                  ],
                ),
              ),
            ),
          ],
        )),
      ),
    ),
  );
}