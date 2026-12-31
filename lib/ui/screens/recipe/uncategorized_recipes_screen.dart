import 'package:drift/drift.dart' hide Column;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:recipespellbook/l10n/app_localizations.dart';
import '../../../data/course_category_data.dart' as taxonomy;
import '../../../database/database.dart';
import '../../../providers/cookbook_provider.dart';
import '../../../providers/database_provider.dart';
import '../../../providers/recipe_pairs_provider.dart';
import '../../../providers/recipe_taxonomy_provider.dart';
import '../../../utils/recipe_taxonomy.dart';
import '../../../utils/taxonomy_translator.dart';
import '../../widgets/app_snackbar.dart';
import '../../widgets/recipe_image.dart';
import '../../../utils/responsive_utils.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/tokens.dart';
import '../../../utils/category_suggestions.dart';
import '../../widgets/app_controls.dart';
import '../../widgets/recipe_cards.dart' show recipeMetaLine;
import '../../widgets/taxonomy_picker_sheet.dart';
import '../../widgets/version_switch.dart';

class UncategorizedRecipesScreen extends ConsumerStatefulWidget {
  const UncategorizedRecipesScreen({super.key});

  @override
  ConsumerState<UncategorizedRecipesScreen> createState() =>
      _UncategorizedRecipesScreenState();
}

class _UncategorizedRecipesScreenState
    extends ConsumerState<UncategorizedRecipesScreen> {
  // ── Selection state ──
  bool _isSelecting = false;
  final Set<String> _selectedIds = {};

  void _toggleSelection(String id) {
    setState(() {
      if (_selectedIds.contains(id)) {
        _selectedIds.remove(id);
        if (_selectedIds.isEmpty) _isSelecting = false;
      } else {
        _selectedIds.add(id);
      }
    });
  }

  void _enterSelection(String id) {
    setState(() {
      _isSelecting = true;
      _selectedIds.add(id);
    });
  }

  void _exitSelection() {
    setState(() {
      _isSelecting = false;
      _selectedIds.clear();
    });
  }

  void _selectAll(List<Recipe> recipes) {
    setState(() {
      _selectedIds.addAll(recipes.map((r) => r.id));
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context)!;
    final cookbookId = ref.watch(selectedCookbookIdProvider) ?? 'starter';
    final recipeDao = ref.watch(recipeDaoProvider);

    final uri = GoRouterState.of(context).uri;
    final type = uri.queryParameters['type'] ?? 'category';
    final isCourse = type == 'course';
    final rule = RecipeTaxonomy(
      courses: ref.watch(customCoursesProvider(cookbookId)).valueOrNull ?? const [],
      categories: ref.watch(customCategoriesProvider(cookbookId)).valueOrNull ?? const [],
    );

    return Scaffold(
      backgroundColor: context.appColors.surface,
      appBar: _isSelecting
          ? AppBar(
        leading: IconButton(
          icon: const Icon(Icons.close),
                tooltip: AppLocalizations.of(context)!.selectionClear,
          onPressed: _exitSelection,
        ),
        titleSpacing: 0,
        title: TouchPageTitle(l10n.selectedCount(_selectedIds.length)),
      )
          : AppBar(
        backgroundColor: context.appColors.surface,
        centerTitle: false,
        titleSpacing: Navigator.of(context).canPop() ? 0 : Space.xl,
        title: TouchPageTitle(isCourse ? l10n.noCourseAssigned : l10n.uncategorized),
      ),
      body: Responsive.constrainWidth(context, child: StreamBuilder<List<Recipe>>(
        stream: recipeDao.watchRecipesForCookbook(cookbookId),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          final allRecipes = snapshot.data ?? [];

          // The rule Browse counts with: no course, or no category.
          final uncategorized = [
            for (final r in allRecipes)
              if (isCourse ? rule.courseOf(r) == null : rule.categoriesOf(r).isEmpty) r,
          ];

          if (uncategorized.isEmpty) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(32),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.check_circle_outline,
                        size: 64, color: theme.accentText),
                    const SizedBox(height: 16),
                    Text(
                      isCourse
                          ? l10n.allRecipesHaveCourse
                          : l10n.allRecipesCategorized,
                      style: theme.textTheme.titleMedium,
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      l10n.greatJobOrganizing,
                      style: theme.textTheme.bodyMedium
                          ?.copyWith(color: theme.colorScheme.outline),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            );
          }

          return Column(
            children: [
              // Selection AppBar "Select All" wiring
              if (_isSelecting)
                Material(
                  color: theme.colorScheme.surfaceContainerHighest,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 4),
                    child: Row(
                      children: [
                        Text(
                          AppLocalizations.of(context)!.selectedOfTotal(_selectedIds.length, uncategorized.length),
                          style: theme.textTheme.bodySmall
                              ?.copyWith(color: theme.colorScheme.outline),
                        ),
                        const Spacer(),
                        TextButton(
                          onPressed: () => _selectAll(uncategorized),
                          child: Text(l10n.selectAll),
                        ),
                      ],
                    ),
                  ),
                ),

              // List
              Expanded(
                child: ListView.builder(
                  padding: const EdgeInsets.fromLTRB(Space.xl, Space.xs, Space.xl, Space.xxxl),
                  itemCount: uncategorized.length + 1,
                  itemBuilder: (context, index) {
                    if (index == 0) {
                      return Padding(
                        padding: const EdgeInsets.only(bottom: Space.md),
                        child: Text(
                          l10n.uncategorizedHint,
                          style: TextStyle(fontSize: 15, color: context.appColors.textSecondary),
                        ),
                      );
                    }
                    final recipe = uncategorized[index - 1];
                    final isSelected = _selectedIds.contains(recipe.id);

                    return _RecipeListTile(
                      recipe: recipe,
                      isCourse: isCourse,
                      isSelecting: _isSelecting,
                      isSelected: isSelected,
                      onFile: (id) => _file(recipe, id, isCourse: isCourse),
                      onOther: () => _pickFor(recipe, isCourse: isCourse),
                      onTap: () {
                        if (_isSelecting) {
                          _toggleSelection(recipe.id);
                        } else {
                          context.push('/recipe/${recipe.id}');
                        }
                      },
                      onLongPress: () {
                        if (!_isSelecting) {
                          _enterSelection(recipe.id);
                        }
                      },
                    );
                  },
                ),
              ),

              // Bottom action bar
              if (_isSelecting && _selectedIds.isNotEmpty)
                _BulkActionBar(
                  selectedCount: _selectedIds.length,
                  isCourse: isCourse,
                  onDelete: () =>
                      _bulkDelete(context, ref, uncategorized),
                  onSetCourse: () => _bulkSet(course: true),
                  onSetCategory: () => _bulkSet(course: false),
                  onFavorite: () => _bulkFavorite(ref),
                ),
            ],
          );
        },
      )),
    );
  }

  // ── Bulk actions ──

  Future<void> _bulkDelete(
      BuildContext context, WidgetRef ref, List<Recipe> allRecipes) async {
    final l10n = AppLocalizations.of(context)!;
    final count = _selectedIds.length;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        icon: Icon(Icons.delete_outline, size: 32, color: ctx.appColors.destructive),
        title: Text(l10n.deleteRecipesConfirm(count)),
        content: Text(l10n.deleteRecipesTrashMessage),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: Text(l10n.actionCancel)),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: FilledButton.styleFrom(backgroundColor: ctx.appColors.destructive),
            child: Text(l10n.actionDelete),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    final dao = ref.read(recipeDaoProvider);
    final ids = _selectedIds.toList();
    for (final id in ids) {
      await dao.moveToTrash(id);
    }

    if (mounted) {
      AppSnackbar.successWithAction(
        this.context,
        l10n.countRecipesMovedToTrash(count),
        actionLabel: l10n.actionUndo,
        duration: const Duration(seconds: 6),
        onAction: () async {
          for (final id in ids) {
            await dao.restoreRecipe(id);
          }
        },
      );
      _exitSelection();
    }
  }

  /// Files one recipe, with a way back.
  Future<void> _file(Recipe recipe, String id, {required bool isCourse}) async {
    final l10n = AppLocalizations.of(context)!;
    final dao = ref.read(recipeDaoProvider);
    RecipesCompanion fields(String? value) =>
        isCourse ? RecipesCompanion(courseId: Value(value)) : RecipesCompanion(categoryId: Value(value));
    final before = isCourse ? recipe.courseId : recipe.categoryId;
    await dao.updateRecipeFields(recipe.id, fields(id));
    if (!mounted) return;
    AppSnackbar.successWithAction(
      context,
      isCourse ? l10n.courseSetForRecipes(1) : l10n.categorySetForCount(1),
      actionLabel: l10n.actionUndo,
      onAction: () => dao.updateRecipeFields(recipe.id, fields(before)),
    );
  }

  Future<void> _pickFor(Recipe recipe, {required bool isCourse}) async {
    final id = await _pick(course: isCourse);
    if (id != null && mounted) await _file(recipe, id, isCourse: isCourse);
  }

  /// The full list of courses or categories, the user's own ones last.
  Future<String?> _pick({required bool course}) => showTaxonomyPicker(
        context,
        dao: ref.read(customTaxonomyDaoProvider),
        cookbookId: ref.read(selectedCookbookIdProvider) ?? 'starter',
        course: course,
      );

  Future<void> _bulkSet({required bool course}) async {
    final l10n = AppLocalizations.of(context)!;
    final selected = await _pick(course: course);
    if (selected == null) return;

    final dao = ref.read(recipeDaoProvider);
    final ids = _selectedIds.toList();
    for (final id in ids) {
      await dao.updateRecipeFields(
        id,
        course ? RecipesCompanion(courseId: Value(selected)) : RecipesCompanion(categoryId: Value(selected)),
      );
    }

    if (mounted) {
      AppSnackbar.info(
        context,
        course ? l10n.courseSetForRecipes(ids.length) : l10n.categorySetForCount(ids.length),
      );
      _exitSelection();
    }
  }

  Future<void> _bulkFavorite(WidgetRef ref) async {
    final l10n = AppLocalizations.of(context)!;
    final dao = ref.read(recipeDaoProvider);
    for (final id in _selectedIds) {
      await dao.toggleFavorite(id, true);
    }
    if (mounted) {
      final count = _selectedIds.length;
      AppSnackbar.info(context, l10n.recipesFavorited(count));
      _exitSelection();
    }
  }
}

// ── Recipe tile with proper images + selection ──

class _RecipeListTile extends ConsumerWidget {
  final Recipe recipe;
  final bool isCourse;
  final bool isSelecting;
  final bool isSelected;
  final VoidCallback onTap;
  final VoidCallback onLongPress;

  /// A suggestion was tapped, with its course or category id.
  final ValueChanged<String> onFile;

  /// "Other": pick from the whole list.
  final VoidCallback onOther;

  const _RecipeListTile({
    required this.recipe,
    required this.isCourse,
    required this.isSelecting,
    required this.isSelected,
    required this.onTap,
    required this.onLongPress,
    required this.onFile,
    required this.onOther,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.appColors;
    final l10n = AppLocalizations.of(context)!;
    final translator = TaxonomyTranslator.of(context);
    final pair = ref.watch(recipePairsProvider).valueOrNull?[recipe.id];
    final meta = recipeMetaLine(l10n, recipe);

    String nameOf(String id) => isCourse
        ? translator.translateCourse(taxonomy.CourseData.courses.firstWhere((e) => e.id == id).name)
        : translator.translateCategory(taxonomy.CategoryData.categories.firstWhere((e) => e.id == id).name);

    return Padding(
      padding: const EdgeInsets.only(bottom: Space.md),
      child: Material(
        color: isSelected ? c.selectedFill : c.card,
        borderRadius: Radii.cardAll,
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          onLongPress: onLongPress,
          child: Padding(
            padding: const EdgeInsets.all(Space.md),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    if (isSelecting) ...[
                      Icon(
                        isSelected ? Icons.check_circle_rounded : Icons.radio_button_unchecked_rounded,
                        color: isSelected ? c.accentText : c.textTertiary,
                      ),
                      const SizedBox(width: Space.md),
                    ],
                    ClipRRect(
                      borderRadius: Radii.lgAll,
                      child: RecipeImage.thumbnail(
                        imagePath: recipe.imagePath,
                        recipeId: recipe.id,
                        recipeName: recipe.title,
                        course: recipe.courseId,
                        category: recipe.categoryId,
                        width: 64,
                        height: 64,
                      ),
                    ),
                    const SizedBox(width: Space.md + 2),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            recipe.title,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 16,
                              height: 1.25,
                              fontWeight: FontWeight.w600,
                              color: c.textPrimary,
                            ),
                          ),
                          if (pair != null || meta.isNotEmpty) ...[
                            const SizedBox(height: 3),
                            VersionMetaLine(
                              role: pair?.role,
                              meta: meta,
                              style: TextStyle(fontSize: 14, color: c.textTertiary),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ],
                ),
                if (!isSelecting) ...[
                  const SizedBox(height: Space.md),
                  Wrap(
                    spacing: Space.sm,
                    runSpacing: Space.sm,
                    children: [
                      for (final id in CategorySuggestions.forTitle(recipe.title, course: isCourse))
                        _FilePill(label: nameOf(id), onTap: () => onFile(id)),
                      _FilePill(label: l10n.other, quiet: true, onTap: onOther),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// A one-tap place for a recipe. [quiet] is the way to the whole list.
class _FilePill extends StatelessWidget {
  final String label;
  final bool quiet;
  final VoidCallback onTap;
  const _FilePill({required this.label, this.quiet = false, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final c = context.appColors;
    return Semantics(
      button: true,
      child: Material(
        color: c.fill,
        shape: const StadiumBorder(),
        child: InkWell(
          customBorder: const StadiumBorder(),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: Space.lg, vertical: 11),
            child: Text(
              label,
              style: TextStyle(
                fontSize: 14.5,
                fontWeight: quiet ? FontWeight.w500 : FontWeight.w600,
                color: quiet ? c.textSecondary : c.textPrimary,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _BulkActionBar extends StatelessWidget {
  final int selectedCount;
  final bool isCourse;
  final VoidCallback onDelete;
  final VoidCallback onSetCourse;
  final VoidCallback onSetCategory;
  final VoidCallback onFavorite;

  const _BulkActionBar({
    required this.selectedCount,
    required this.isCourse,
    required this.onDelete,
    required this.onSetCourse,
    required this.onSetCategory,
    required this.onFavorite,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context)!;

    return Container(
      padding: EdgeInsets.fromLTRB(
          8, 8, 8, 8 + MediaQuery.of(context).padding.bottom),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerHighest,
        border: Border(
          top: BorderSide(
              color: theme.colorScheme.outline.withValues(alpha: 0.2)),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          _ActionButton(
            icon: Icons.restaurant_menu,
            label: l10n.bulkCourse,
            onTap: onSetCourse,
          ),
          _ActionButton(
            icon: Icons.category,
            label: l10n.bulkCategory,
            onTap: onSetCategory,
          ),
          _ActionButton(
            icon: Icons.star_outline,
            label: l10n.bulkFavorite,
            onTap: onFavorite,
          ),
          _ActionButton(
            icon: Icons.delete_outline,
            label: l10n.actionDelete,
            onTap: onDelete,
            color: context.appColors.destructive,
          ),
        ],
      ),
    );
  }
}

class _ActionButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final Color? color;

  const _ActionButton({
    required this.icon,
    required this.label,
    required this.onTap,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final c = color ?? theme.colorScheme.onSurface;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 22, color: c),
            const SizedBox(height: 4),
            Text(label,
                style: TextStyle(fontSize: 11, color: c)),
          ],
        ),
      ),
    );
  }
}