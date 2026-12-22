import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../data/course_category_data.dart' as taxonomy;
import '../../../database/database.dart';
import '../../../l10n/app_localizations.dart';
import '../../../providers/database_provider.dart';
import '../../../providers/cookbook_provider.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/tokens.dart';
import '../../../utils/default_recipe_images.dart';
import '../../../utils/taxonomy_translator.dart';
import '../../../utils/responsive_utils.dart';
import '../../widgets/app_controls.dart';
import '../../widgets/recipe_image.dart';

enum BrowseMode { courses, categories }

/// Unified browse item for both built-in and custom taxonomy entries
class _BrowseEntry {
  final String id;
  final String name;
  final String emoji;

  const _BrowseEntry({required this.id, required this.name, required this.emoji});
}

class CategoriesBrowseScreen extends ConsumerStatefulWidget {
  final BrowseMode mode;

  const CategoriesBrowseScreen({super.key, required this.mode});

  @override
  ConsumerState<CategoriesBrowseScreen> createState() => _CategoriesBrowseScreenState();
}

class _CategoriesBrowseScreenState extends ConsumerState<CategoriesBrowseScreen> {
  List<CustomCourse> _customCourses = [];
  List<CustomCategory> _customCategories = [];
  late BrowseMode _mode = widget.mode;
  bool _showEmpty = false;

  @override
  void initState() {
    super.initState();
    _loadCustomTaxonomy();
  }

  Future<void> _loadCustomTaxonomy() async {
    final dao = ref.read(customTaxonomyDaoProvider);
    final cookbookId = ref.read(selectedCookbookIdProvider) ?? 'starter';
    final courses = await dao.getCustomCourses(cookbookId);
    final categories = await dao.getCustomCategories(cookbookId);
    if (mounted) {
      setState(() {
        _customCourses = courses;
        _customCategories = categories;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.appColors;
    final l10n = AppLocalizations.of(context)!;
    final translator = TaxonomyTranslator.of(context);
    final cookbookId = ref.watch(selectedCookbookIdProvider) ?? 'starter';
    final recipeDao = ref.watch(recipeDaoProvider);
    final isCourse = _mode == BrowseMode.courses;
    final wide = Responsive.useNavRail(context) || Responsive.isDesktopLayout(context);
    final side = wide ? Space.xxl : Space.xl;

    return Scaffold(
      backgroundColor: c.surface,
      appBar: AppBar(
        backgroundColor: c.surface,
        centerTitle: false,
        titleSpacing: Navigator.of(context).canPop() ? 0 : Space.xl,
        title: TouchPageTitle(l10n.homeSectionBrowse),
      ),
      body: StreamBuilder<List<Recipe>>(
        stream: recipeDao.watchRecipesForCookbook(cookbookId),
        builder: (context, snapshot) {
          final recipes = snapshot.data ?? const <Recipe>[];

          // The recipes under each id (built-in and custom), and the ones
          // under none.
          final byId = <String, List<Recipe>>{};
          final without = <Recipe>[];
          for (final recipe in recipes) {
            // categoryId can be comma-separated (multi-select).
            final ids = ((isCourse ? recipe.courseId : recipe.categoryId) ?? '')
                .split(',')
                .where((s) => s.isNotEmpty);
            if (ids.isEmpty) without.add(recipe);
            for (final id in ids) {
              byId.putIfAbsent(id, () => []).add(recipe);
            }
          }

          final entries = isCourse
              ? [
                  for (final e in taxonomy.CourseData.courses)
                    _BrowseEntry(id: e.id, name: translator.translateCourse(e.name), emoji: e.emoji),
                  for (final e in _customCourses) _BrowseEntry(id: e.id, name: e.name, emoji: e.emoji),
                ]
              : [
                  for (final e in taxonomy.CategoryData.categories)
                    _BrowseEntry(id: e.id, name: translator.translateCategory(e.name), emoji: e.emoji),
                  for (final e in _customCategories) _BrowseEntry(id: e.id, name: e.name, emoji: e.emoji),
                ];
          entries.sort((a, b) {
            final byCount = (byId[b.id]?.length ?? 0).compareTo(byId[a.id]?.length ?? 0);
            return byCount != 0 ? byCount : a.name.compareTo(b.name);
          });
          final empty = entries.where((e) => !byId.containsKey(e.id)).length;
          final shown = [
            for (final e in entries)
              if (_showEmpty || byId.containsKey(e.id)) e,
          ];
          final param = isCourse ? 'course' : 'category';

          return Responsive.constrainWidth(
            context,
            child: Column(
              children: [
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: side),
                  child: TouchTabs<BrowseMode>(
                    segments: [
                      TouchSegment(value: BrowseMode.courses, label: l10n.coursesTitle),
                      TouchSegment(value: BrowseMode.categories, label: l10n.categoriesTitle),
                    ],
                    selected: _mode,
                    onChanged: (m) => setState(() => _mode = m),
                  ),
                ),
                Expanded(
                  child: CustomScrollView(
                    key: PageStorageKey('browse_$param'),
                    slivers: [
                      SliverPadding(
                        padding: EdgeInsets.fromLTRB(side - Space.sm, Space.md, side - Space.sm, 0),
                        sliver: SliverGrid(
                          gridDelegate: SliverGridDelegateWithMaxCrossAxisExtent(
                            maxCrossAxisExtent: 420,
                            mainAxisExtent: 54 + MediaQuery.textScalerOf(context).scale(22),
                            crossAxisSpacing: Space.md,
                          ),
                          delegate: SliverChildListDelegate([
                            if (recipes.isNotEmpty)
                              _BrowseRow(
                                name: l10n.viewAllRecipes,
                                subtitle: l10n.recipesTotal(recipes.length),
                                icon: Icons.menu_book_outlined,
                                onTap: () => context.push('/recipes/all?cookbook=$cookbookId'),
                              ),
                            for (final e in shown)
                              _BrowseRow(
                                key: ValueKey(e.id),
                                name: e.name,
                                subtitle: l10n.countRecipes(byId[e.id]?.length ?? 0),
                                emoji: e.emoji,
                                photoOf: _photoOf(byId[e.id]),
                                onTap: () => context.push(
                                  '/recipes?cookbook=$cookbookId&$param=${e.id}&title=${Uri.encodeComponent(e.name)}',
                                ),
                              ),
                            if (without.isNotEmpty)
                              _BrowseRow(
                                name: isCourse ? l10n.browseNoCourse : l10n.browseUncategorized,
                                subtitle: l10n.countRecipes(without.length),
                                icon: Icons.help_outline_rounded,
                                onTap: () => context.push('/recipes/uncategorized?cookbook=$cookbookId&type=$param'),
                              ),
                          ]),
                        ),
                      ),
                      if (empty > 0)
                        SliverToBoxAdapter(
                          child: Padding(
                            padding: const EdgeInsets.fromLTRB(Space.xl, Space.md, Space.xl, Space.xxxl),
                            child: Center(
                              child: TextButton(
                                onPressed: () => setState(() => _showEmpty = !_showEmpty),
                                child: Text(_showEmpty ? l10n.browseHideEmpty : l10n.browseShowEmpty),
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  /// The recipe whose photo stands for a course: the first with one.
  static Recipe? _photoOf(List<Recipe>? recipes) {
    for (final r in recipes ?? const <Recipe>[]) {
      if ((r.imagePath?.isNotEmpty ?? false) || defaultRecipeImageAsset(r.id) != null) return r;
    }
    return null;
  }
}

/// A course or category: a photo from the user's own recipes (its emoji when
/// none has one), the name and how many recipes it holds.
class _BrowseRow extends StatelessWidget {
  final String name;
  final String subtitle;
  final String? emoji;
  final IconData? icon;
  final Recipe? photoOf;
  final VoidCallback onTap;

  const _BrowseRow({
    super.key,
    required this.name,
    required this.subtitle,
    this.emoji,
    this.icon,
    this.photoOf,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.appColors;
    final photo = photoOf;
    return Material(
      type: MaterialType.transparency,
      child: InkWell(
        onTap: onTap,
        borderRadius: Radii.lgAll,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: Space.sm),
          child: Row(
            children: [
              ClipRRect(
                borderRadius: Radii.lgAll,
                child: SizedBox.square(
                  dimension: 60,
                  child: photo != null
                      ? RecipeImage.thumbnail(
                          imagePath: photo.imagePath,
                          recipeId: photo.id,
                          recipeName: photo.title,
                          course: photo.courseId,
                          category: photo.categoryId,
                          width: 60,
                          height: 60,
                        )
                      : ColoredBox(
                          color: c.fill,
                          child: Center(
                            child: icon != null
                                ? Icon(icon, size: 24, color: c.textSecondary)
                                : ExcludeSemantics(child: Text(emoji ?? '', style: const TextStyle(fontSize: 26))),
                          ),
                        ),
                ),
              ),
              const SizedBox(width: Space.md + 2),
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: c.textPrimary),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(fontSize: 14, color: c.textTertiary),
                    ),
                  ],
                ),
              ),
              Icon(Icons.chevron_right_rounded, size: 22, color: c.textTertiary),
            ],
          ),
        ),
      ),
    );
  }
}
