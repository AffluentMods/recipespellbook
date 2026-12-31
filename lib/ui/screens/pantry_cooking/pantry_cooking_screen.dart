import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../data/course_category_data.dart';
import '../../../database/database.dart';
import '../../../l10n/app_localizations.dart';
import '../../../providers/cookbook_provider.dart';
import '../../../providers/pantry_cooking_provider.dart';
import '../../../services/pantry_cooking_service.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/tokens.dart';
import '../../../utils/recipe_title.dart';
import '../../../utils/responsive_utils.dart';
import '../../../utils/taxonomy_translator.dart';
import '../../../utils/friendly_error.dart';
import '../../widgets/app_controls.dart';
import '../../widgets/cookbook_cover_thumb.dart';
import '../../widgets/recipe_image.dart';
import '../../widgets/sheet_chrome.dart';
import '../import/faq_screen.dart' show openFaqHowTo;
import 'pantry_cooking_widgets.dart';

/// "What can I make?": every recipe in every cookbook (copies shown once),
/// ranked by how much of it the pantry covers, with what is missing and a
/// one-tap "Add missing" to the shopping list. Quick filters for ready now,
/// one or two missing, a course or a cookbook. It opens on the cookbook
/// chosen on Home, with "All cookbooks" first on the cookbook chip. The
/// pantry itself sits beside the results on desktop and one tap away on
/// phones.
class PantryCookingScreen extends ConsumerStatefulWidget {
  const PantryCookingScreen({super.key});

  @override
  ConsumerState<PantryCookingScreen> createState() => _PantryCookingScreenState();
}

class _PantryCookingScreenState extends ConsumerState<PantryCookingScreen> {
  PantryFilter _filter = PantryFilter.all;
  String? _course;
  String? _cookbook;

  /// The cookbook chosen on Home was looked at, once the cookbooks were known.
  bool _cookbookDefaulted = false;

  @override
  void initState() {
    super.initState();
    // In a cookbook, say Cocktails, "What can I make?" is about its recipes
    // first. Only with more than one cookbook, and only one that is there:
    // otherwise all of them, as before.
    final selected = ref.read(selectedCookbookIdProvider);
    if (selected == null) return;
    var initializing = true;
    ref.listenManual<AsyncValue<List<Cookbook>>>(cookbooksProvider, (_, next) {
      final cookbooks = next.valueOrNull;
      if (_cookbookDefaulted || cookbooks == null) return;
      _cookbookDefaulted = true;
      if (cookbooks.length < 2 || !cookbooks.any((cb) => cb.id == selected)) return;
      if (initializing) {
        _cookbook = selected;
      } else if (mounted) {
        setState(() => _cookbook = selected);
      }
    }, fireImmediately: true);
    initializing = false;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final c = context.appColors;
    final pantryAsync = ref.watch(pantryProvider);
    final matchesAsync = ref.watch(pantryMatchesProvider);
    final pantry = pantryAsync.valueOrNull;
    final ranked = matchesAsync.valueOrNull;
    final desktop = Responsive.isDesktopLayout(context);

    // The count follows the cookbook chosen: "109 recipes in Cocktails use
    // them".
    final cookbookName = _cookbook == null
        ? null
        : ref.watch(cookbooksProvider).valueOrNull?.where((cb) => cb.id == _cookbook).firstOrNull?.name;
    final usable = ranked == null
        ? const <PantryRecipeMatch>[]
        : filterPantryMatches(ranked, cookbookId: cookbookName == null ? null : _cookbook);
    final recipesLine = cookbookName == null
        ? l10n.pantryCookRecipesUsing(usable.length)
        : l10n.pantryCookRecipesInCookbookUsing(usable.length, cookbookName);
    final summary = pantry == null || pantry.isEmpty
        ? null
        : '${l10n.pantryCookItemsInPantry(pantry.items.length)}, $recipesLine';

    final Widget results;
    if (pantry == null || (ranked == null && !matchesAsync.hasError)) {
      results = const Center(child: CircularProgressIndicator());
    } else if (matchesAsync.hasError && ranked == null) {
      results = Center(child: Text(friendlyError(l10n, matchesAsync.error, what: l10n.errorLoadFailed)));
    } else if (pantry.isEmpty) {
      results = _EmptyPantry(showQuickAdd: !desktop);
    } else {
      results = _Results(
        ranked: ranked!,
        filter: _filter,
        course: _course,
        cookbook: _cookbook,
        onFilter: (f) => setState(() => _filter = f),
        onCourse: (v) => setState(() => _course = v),
        onCookbook: (v) => setState(() => _cookbook = v),
        desktop: desktop,
      );
    }

    if (desktop) {
      final windowWidth = MediaQuery.sizeOf(context).width;
      final isWide = windowWidth >= 1800;
      final isNarrowDesktop = windowWidth < 1180;
      final edgePad = isWide ? Space.xxxl : Space.xxl;
      final pantryWidth = isWide ? 380.0 : (isNarrowDesktop ? 296.0 : 340.0);
      final titleStyle = Theme.of(context).textTheme.headlineSmall?.copyWith(
            fontFamily: 'Fraunces',
            fontSize: isWide ? 32 : 27,
            fontWeight: FontWeight.w600,
            letterSpacing: -0.3,
            height: 1.15,
            color: c.textPrimary,
          );
      final sectionStyle = Theme.of(context).textTheme.titleLarge?.copyWith(
            fontFamily: 'Fraunces',
            fontSize: isWide ? 20 : 19,
            fontWeight: FontWeight.w600,
            color: c.textPrimary,
          );

      return Scaffold(
        key: const ValueKey('pantry-cooking-desktop'),
        backgroundColor: c.desktopPage,
        body: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: EdgeInsets.fromLTRB(edgePad, Space.xl, edgePad, Space.md),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  if (Navigator.of(context).canPop()) ...[
                    const HeaderBackButton(),
                    const SizedBox(width: Space.sm),
                  ],
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          l10n.pantryCookTitle,
                          style: titleStyle,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        if (summary != null) ...[
                          const SizedBox(height: Space.xs),
                          Text(
                            summary,
                            style: TextStyle(
                              fontSize: isWide ? 15 : 14,
                              height: 1.35,
                              color: c.textSecondary,
                            ),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(width: Space.md),
                  ToolbarIconButton(
                    tooltip: l10n.pantryHowItWorks,
                    icon: Icons.help_outline_rounded,
                    onPressed: () => openFaqHowTo(context, 'pantry'),
                  ),
                ],
              ),
            ),
            Divider(height: 1, thickness: 1, color: c.hairline),
            Expanded(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(child: results),
                  Container(width: 1, color: c.hairline),
                  SizedBox(
                    width: pantryWidth,
                    child: Material(
                      key: const ValueKey('pantry-desktop-side-panel'),
                      color: c.desktopWell,
                      child: ListView(
                        padding: EdgeInsets.fromLTRB(
                          Space.xl,
                          Space.lg,
                          Space.xl,
                          Space.huge,
                        ),
                        children: [
                          Text(l10n.myPantry, style: sectionStyle),
                          const SizedBox(height: Space.md),
                          const PantryQuickAdd(),
                          const SizedBox(height: Space.xl),
                          Divider(height: 1, color: c.hairline),
                          const SizedBox(height: Space.lg),
                          const PantryBasicsEditor(),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      );
    }

    return Scaffold(
      backgroundColor: c.surface,
      appBar: touchAppBar(
        context,
        l10n.pantryCookTitle,
        actions: [
          IconButton(
            tooltip: l10n.pantryHowItWorks,
            icon: const Icon(Icons.help_outline_rounded),
            onPressed: () => openFaqHowTo(context, 'pantry'),
          ),
          if (pantry != null && !pantry.isEmpty)
            IconButton(
              tooltip: l10n.pantryCookEditPantry,
              icon: const Icon(Icons.kitchen_outlined),
              onPressed: () => showPantrySheet(context),
            ),
        ],
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (summary != null)
            Padding(
              padding: const EdgeInsets.fromLTRB(Space.xl, 0, Space.xl, Space.xs),
              child: Text(summary, style: TextStyle(fontSize: 14.5, height: 1.35, color: c.textTertiary)),
            ),
          if (pantry != null && pantry.dueAt(DateTime.now()).isNotEmpty)
            Padding(
              padding: const EdgeInsets.fromLTRB(Space.xl, Space.xs, Space.xl, Space.sm),
              child: Material(
                color: c.selectedFill,
                borderRadius: Radii.lgAll,
                child: InkWell(
                  key: const ValueKey('pantry-due-banner'),
                  borderRadius: Radii.lgAll,
                  onTap: () => showPantrySheet(context),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: Space.md, vertical: Space.sm + 2),
                    child: Row(
                      children: [
                        Icon(Icons.schedule_rounded, size: 18, color: c.accentText),
                        const SizedBox(width: Space.sm),
                        Expanded(
                          child: Text(
                            '${l10n.pantryStillHaveTitle} ${l10n.pantryItemsToCheck(pantry.dueAt(DateTime.now()).length)}',
                            style: TextStyle(fontSize: 14.5, fontWeight: FontWeight.w600, color: c.accentText),
                          ),
                        ),
                        Icon(Icons.chevron_right_rounded, size: 20, color: c.accentText),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          Expanded(child: results),
        ],
      ),
    );
  }
}

/// The pantry editor in a sheet (phones): quick adds, items, basics.
Future<void> showPantrySheet(BuildContext context) {
  return Responsive.showAdaptiveSheet(
    context,
    builder: (ctx) {
      final c = ctx.appColors;
      final l10n = AppLocalizations.of(ctx)!;
      return Container(
        constraints: BoxConstraints(maxHeight: MediaQuery.of(ctx).size.height * 0.85),
        decoration: BoxDecoration(color: c.surface, borderRadius: SheetPresentation.surfaceRadius(ctx)),
        child: Material(type: MaterialType.transparency, child: SafeArea(
          top: false,
          child: ListView(
            shrinkWrap: true,
            padding: EdgeInsets.fromLTRB(
              Space.lg,
              Space.md,
              Space.lg,
              Space.xl + MediaQuery.viewInsetsOf(ctx).bottom,
            ),
            children: [
              const SheetHandle(top: 0, bottom: Space.sm),
              SheetTitle(l10n.myPantry, inset: false),
              const SizedBox(height: Space.xs),
              const PantryQuickAdd(),
              const SizedBox(height: Space.xl),
              const PantryBasicsEditor(),
            ],
          ),
        )),
      );
    },
  );
}

class _EmptyPantry extends StatelessWidget {
  final bool showQuickAdd;
  const _EmptyPantry({required this.showQuickAdd});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final c = context.appColors;
    return ListView(
      padding: const EdgeInsets.fromLTRB(Space.xl, Space.xxl, Space.xl, Space.huge),
      children: [
        Center(
          child: Container(
            width: 72,
            height: 72,
            decoration: BoxDecoration(color: c.selectedFill, shape: BoxShape.circle),
            child: Icon(Icons.kitchen_rounded, size: 34, color: c.accentText),
          ),
        ),
        const SizedBox(height: Space.lg),
        Text(
          l10n.pantryCookEmptyTitle,
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w600, color: c.textPrimary),
        ),
        const SizedBox(height: Space.sm),
        Text(
          l10n.pantryCookEmptyBody,
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 16, height: 1.45, color: c.textSecondary),
        ),
        if (showQuickAdd) ...[
          const SizedBox(height: Space.xl),
          const PantryQuickAdd(showItems: false),
        ],
      ],
    );
  }
}

class _Results extends ConsumerWidget {
  final List<PantryRecipeMatch> ranked;
  final PantryFilter filter;
  final String? course;
  final String? cookbook;
  final ValueChanged<PantryFilter> onFilter;
  final ValueChanged<String?> onCourse;
  final ValueChanged<String?> onCookbook;
  final bool desktop;

  const _Results({
    required this.ranked,
    required this.filter,
    required this.course,
    required this.cookbook,
    required this.onFilter,
    required this.onCourse,
    required this.onCookbook,
    required this.desktop,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final c = context.appColors;
    final translator = TaxonomyTranslator(l10n);

    // Counts for the quick filters follow the course and cookbook chosen.
    final scoped = filterPantryMatches(ranked, courseKey: course, cookbookId: cookbook);
    int count(PantryFilter f) => scoped.where((m) => pantryFilterAccepts(f, m)).length;
    final shown = [for (final m in scoped) if (pantryFilterAccepts(filter, m)) m];

    // Courses and cookbooks that have something to show. A cookbook entry
    // says how many of all its recipes use the pantry ("Cocktails  109 of
    // 121"), so the 121 on Home does not look like it went missing.
    final usable = filterPantryMatches(ranked);
    final courseCounts = <String, int>{};
    final cookbookCounts = <String, int>{};
    final cookbookTotals = <String, int>{};
    for (final m in ranked) {
      final uses = pantryFilterAccepts(PantryFilter.all, m);
      final key = m.recipe.courseKey;
      if (uses && key != null) courseCounts[key] = (courseCounts[key] ?? 0) + 1;
      for (final id in m.recipe.cookbookIds) {
        cookbookTotals[id] = (cookbookTotals[id] ?? 0) + 1;
        if (uses) cookbookCounts[id] = (cookbookCounts[id] ?? 0) + 1;
      }
    }
    String courseName(String key) {
      final builtIn = CourseData.getById(key);
      return builtIn != null ? translator.translateCourse(builtIn.name) : key;
    }

    // A chosen course or cookbook stays on offer while it is chosen, even
    // when nothing in it uses the pantry any more: its chip is what clears
    // it. Hidden, it left "No recipes match" with nothing to tap.
    final allCookbooks = ref.watch(cookbooksProvider).valueOrNull;
    final cookbooks = [
      for (final cb in allCookbooks ?? const <Cookbook>[])
        if ((cookbookCounts[cb.id] ?? 0) > 0 || cb.id == cookbook) cb,
    ];
    final courses = {...courseCounts.keys, ?course}.toList()
      ..sort((a, b) => courseName(a).compareTo(courseName(b)));
    // A chosen cookbook that is gone (deleted) has no chip to show: clear it.
    if (cookbook != null && allCookbooks != null && !allCookbooks.any((cb) => cb.id == cookbook)) {
      WidgetsBinding.instance.addPostFrameCallback((_) => onCookbook(null));
    }
    final windowWidth = MediaQuery.sizeOf(context).width;
    final isWide = windowWidth >= 1800;
    final side = desktop ? (isWide ? Space.xxxl : Space.xxl) : Space.xl;

    final filterChildren = [
      for (final f in PantryFilter.values)
        TouchChip(
          label: switch (f) {
            PantryFilter.all => l10n.pantryCookFilterAll,
            PantryFilter.readyNow => l10n.pantryCookFilterReady,
            PantryFilter.missingFew => l10n.pantryCookFilterFew,
          },
          count: count(f),
          selected: filter == f,
          onTap: () => onFilter(f),
        ),
      if (courses.isNotEmpty)
        _MenuChip<String?>(
          label: course == null ? l10n.pantryCookAllCourses : courseName(course!),
          active: course != null,
          value: course,
          desktop: desktop,
          options: [
            (null, l10n.pantryCookAllCourses),
            for (final k in courses) (k, '${courseName(k)}  ${courseCounts[k] ?? 0}'),
          ],
          onSelected: onCourse,
        ),
      if (cookbooks.length > 1 || cookbook != null)
        _MenuChip<String?>(
          label: cookbook == null
              ? l10n.pantryCookAllCookbooks
              : cookbooks.where((cb) => cb.id == cookbook).firstOrNull?.name ?? l10n.pantryCookAllCookbooks,
          active: cookbook != null,
          value: cookbook,
          desktop: desktop,
          options: [
            (null, l10n.pantryCookAllCookbooks),
            for (final cb in cookbooks)
              (
                cb.id,
                '${cb.name}  '
                    '${l10n.pantryCookCookbookCount(cookbookCounts[cb.id] ?? 0, cookbookTotals[cb.id] ?? 0)}',
              ),
          ],
          // Each cookbook's cover; "All cookbooks" a plain library mark.
          leading: (id, size) {
            final cb = id == null ? null : cookbooks.where((cb) => cb.id == id).firstOrNull;
            return cb == null ? _AllCookbooksMark(size: size) : CookbookCoverThumb(cookbook: cb, size: size);
          },
          onSelected: onCookbook,
        ),
    ];

    final filters = desktop
        ? Padding(
            padding: EdgeInsets.fromLTRB(side, Space.lg, side, Space.md),
            child: Wrap(
              spacing: Space.sm,
              runSpacing: Space.sm,
              children: filterChildren,
            ),
          )
        : SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: EdgeInsets.fromLTRB(side, Space.sm, side, Space.md),
            child: Row(
              spacing: Space.sm,
              children: filterChildren,
            ),
          );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        filters,
        Expanded(
          child: shown.isEmpty
              ? _NoResults(anyUsable: usable.isNotEmpty)
              : desktop
                  ? LayoutBuilder(
                      builder: (context, constraints) {
                        final avail =
                            (constraints.maxWidth - side * 2).clamp(1.0, double.infinity);
                        final columns = avail >= 1040 ? 3 : (avail >= 580 ? 2 : 1);
                        final rowCount = (shown.length / columns).ceil();
                        return ListView.builder(
                          key: ValueKey('pantry-desktop-grid-$columns'),
                          padding: EdgeInsets.fromLTRB(side, 0, side, Space.huge),
                          itemCount: rowCount,
                          itemBuilder: (context, row) {
                            final start = row * columns;
                            return Padding(
                              padding: const EdgeInsets.only(bottom: Space.md),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  for (var col = 0; col < columns; col++) ...[
                                    if (col > 0) const SizedBox(width: Space.md),
                                    Expanded(
                                      child: start + col < shown.length
                                          ? _MatchTile(
                                              match: shown[start + col],
                                              desktop: true,
                                            )
                                          : const SizedBox.shrink(),
                                    ),
                                  ],
                                ],
                              ),
                            );
                          },
                        );
                      },
                    )
                  : ListView.separated(
                      padding: EdgeInsets.fromLTRB(side, 0, side, Space.huge + Space.xxl),
                      itemCount: shown.length,
                      separatorBuilder: (_, _) => const SizedBox(height: Space.xs),
                      itemBuilder: (context, i) => _MatchTile(match: shown[i], desktop: false),
                    ),
        ),
        if (!desktop) Container(height: 1, color: c.hairline),
      ],
    );
  }
}

class _NoResults extends StatelessWidget {
  final bool anyUsable;
  const _NoResults({required this.anyUsable});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final c = context.appColors;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(Space.xxl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.search_off_rounded, size: 40, color: c.textTertiary),
            const SizedBox(height: Space.md),
            Text(
              anyUsable ? l10n.pantryCookNoFilterResults : l10n.pantryCookNoResults,
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: c.textPrimary),
            ),
            if (!anyUsable) ...[
              const SizedBox(height: Space.xs),
              Text(
                l10n.pantryCookNoResultsHint,
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 15, color: c.textSecondary),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// A pill that opens a menu of [options] (value, label).
class _MenuChip<T> extends StatelessWidget {
  final String label;
  final bool active;
  final T value;
  final List<(T, String)> options;
  final ValueChanged<T> onSelected;

  /// A picture for an option, at the start of its menu entry (about 28px)
  /// and of the chip while it is the chosen one. With pictures, the chosen
  /// entry's check moves to the end.
  final Widget Function(T value, double size)? leading;
  final bool desktop;

  const _MenuChip({
    required this.label,
    required this.active,
    required this.value,
    required this.options,
    required this.onSelected,
    this.leading,
    this.desktop = false,
  });

  static const _entryPicture = 28.0;
  static const _chipPicture = 22.0;

  @override
  Widget build(BuildContext context) {
    final c = context.appColors;
    final check = Icon(Icons.check_rounded, size: 18, color: c.accentText);
    final chipPicture = active ? leading?.call(value, _chipPicture) : null;
    return MenuAnchor(
      style: MenuStyle(
        backgroundColor: WidgetStatePropertyAll(desktop ? c.desktopRaised : c.surface),
        side: WidgetStatePropertyAll(BorderSide(color: c.hairline)),
        shape: WidgetStatePropertyAll(RoundedRectangleBorder(borderRadius: Radii.mdAll)),
      ),
      menuChildren: [
        for (final (v, text) in options)
          MenuItemButton(
            leadingIcon: leading != null
                ? leading!(v, _entryPicture)
                : Icon(v == value ? Icons.check_rounded : null, size: 18, color: c.accentText),
            trailingIcon: leading != null && v == value ? check : null,
            onPressed: () => onSelected(v),
            child: Text(text),
          ),
      ],
      builder: (context, controller, _) => Material(
        color: active ? c.textPrimary : (desktop ? c.desktopWell : c.fill),
        shape: const StadiumBorder(),
        child: InkWell(
          customBorder: const StadiumBorder(),
          onTap: () => controller.isOpen ? controller.close() : controller.open(),
          child: Padding(
            // A picture keeps the chip's height: 22px plus 8 above and below
            // matches the text's line plus 10.
            padding: chipPicture == null
                ? const EdgeInsets.fromLTRB(15, 10, 10, 10)
                : const EdgeInsets.fromLTRB(8, 8, 10, 8),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (chipPicture != null) ...[
                  chipPicture,
                  const SizedBox(width: Space.sm),
                ],
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 14,
                    height: 1.3,
                    fontWeight: FontWeight.w500,
                    color: active ? c.surface : c.textPrimary,
                  ),
                ),
                Icon(Icons.expand_more_rounded, size: 18, color: active ? c.surface : c.textSecondary),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// "All cookbooks" in the cookbook menu: a library mark the size of a cover.
class _AllCookbooksMark extends StatelessWidget {
  final double size;
  const _AllCookbooksMark({required this.size});

  @override
  Widget build(BuildContext context) {
    final c = context.appColors;
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: c.hoverFill,
        borderRadius: BorderRadius.circular(size * 0.24),
        border: Border.all(color: c.hairline),
      ),
      child: Icon(Icons.local_library_outlined, size: size * 0.6, color: c.textSecondary),
    );
  }
}

/// One recipe: photo, title and, in one line, what it still needs. The line
/// opens the details; the cart puts what is missing on the shopping list.
class _MatchTile extends ConsumerWidget {
  final PantryRecipeMatch match;
  final bool desktop;

  const _MatchTile({required this.match, required this.desktop});

  static const _named = 2;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final c = context.appColors;
    final recipe = match.recipe.recipe;
    const thumb = 72.0;
    final foods = match.missingFoods;
    final needs = match.missing.isEmpty
        ? null
        : l10n.pantryCookNeed(
            foods.length > _named
                ? l10n.pantryCookNeedMore(foods.take(_named).join(', '), foods.length - _named)
                : foods.join(', '),
          );

    if (desktop) {
      final isWide = MediaQuery.sizeOf(context).width >= 1800;
      const cardThumb = 64.0;
      return Material(
        color: c.desktopWell,
        shape: RoundedRectangleBorder(
          borderRadius: Radii.lgAll,
          side: BorderSide(color: c.hairline),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          borderRadius: Radii.lgAll,
          onTap: () => context.push('/recipe/${recipe.id}'),
          hoverColor: c.hoverFill,
          highlightColor: c.pressedFill,
          splashColor: c.pressedFill,
          child: Padding(
            padding: const EdgeInsets.all(Space.md),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    ClipRRect(
                      borderRadius: Radii.mdAll,
                      child: SizedBox(
                        width: cardThumb,
                        height: cardThumb,
                        child: RecipeImage.thumbnail(
                          imagePath: recipe.imagePath,
                          recipeId: recipe.id,
                          recipeName: recipe.title,
                          course: recipe.courseId,
                          category: recipe.categoryId,
                          width: cardThumb,
                          height: cardThumb,
                        ),
                      ),
                    ),
                    const SizedBox(width: Space.md),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            normalizeTitle(recipe.title).title,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: isWide ? 16.5 : 15.5,
                              height: 1.25,
                              fontWeight: FontWeight.w600,
                              color: c.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Tooltip(
                            message: l10n.pantryCookDetails,
                            waitDuration: const Duration(milliseconds: 500),
                            child: InkWell(
                              borderRadius: Radii.smAll,
                              onTap: () => _showDetails(context),
                              child: Padding(
                                padding: const EdgeInsets.symmetric(vertical: 2),
                                child: Text(
                                  needs ?? l10n.pantryCookFilterReady,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: isWide ? 14.5 : 13.5,
                                    height: 1.3,
                                    fontWeight: needs == null ? FontWeight.w600 : FontWeight.w400,
                                    color: needs == null ? c.positive : c.textSecondary,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (needs == null) ...[
                      const SizedBox(width: Space.xs),
                      Icon(Icons.check_circle_rounded, color: c.positive, size: 22),
                    ],
                  ],
                ),
                if (needs != null) ...[
                  const SizedBox(height: Space.sm + 2),
                  Align(
                    alignment: AlignmentDirectional.centerEnd,
                    child: QuietPill(
                      icon: Icons.add_shopping_cart_rounded,
                      label: l10n.pantryCookAddMissing,
                      onPressed: () => addMissingToShoppingList(context, ref, match),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      );
    }

    return Material(
      type: MaterialType.transparency,
      child: InkWell(
        borderRadius: Radii.photoAll,
        onTap: () => context.push('/recipe/${recipe.id}'),
        hoverColor: c.hoverFill,
        highlightColor: c.pressedFill,
        splashColor: c.pressedFill,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: Space.xs + 2),
          child: Row(
            children: [
              ClipRRect(
                borderRadius: Radii.lgAll,
                child: SizedBox(
                  width: thumb,
                  height: thumb,
                  child: RecipeImage.thumbnail(
                    imagePath: recipe.imagePath,
                    recipeId: recipe.id,
                    recipeName: recipe.title,
                    course: recipe.courseId,
                    category: recipe.categoryId,
                    width: thumb,
                    height: thumb,
                  ),
                ),
              ),
              const SizedBox(width: Space.md + 2),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      normalizeTitle(recipe.title).title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(fontSize: 16.5, height: 1.25, fontWeight: FontWeight.w600, color: c.textPrimary),
                    ),
                    Tooltip(
                      message: l10n.pantryCookDetails,
                      waitDuration: const Duration(milliseconds: 500),
                      child: InkWell(
                        borderRadius: Radii.smAll,
                        onTap: () => _showDetails(context),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(vertical: 4),
                          child: Text(
                            needs ?? l10n.pantryCookFilterReady,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 14.5,
                              height: 1.3,
                              fontWeight: needs == null ? FontWeight.w600 : FontWeight.w400,
                              color: needs == null ? c.positive : c.textSecondary,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: Space.sm),
              if (needs == null)
                SizedBox(
                  width: 48,
                  height: 48,
                  child: Icon(Icons.check_circle_rounded, color: c.positive, size: 24),
                )
              else if (desktop)
                QuietPill(
                  icon: Icons.add_shopping_cart_rounded,
                  label: l10n.pantryCookAddMissing,
                  onPressed: () => addMissingToShoppingList(context, ref, match),
                )
              else
                IconButton.filled(
                  tooltip: l10n.pantryCookAddMissingTooltip,
                  style: IconButton.styleFrom(
                    minimumSize: const Size(48, 48),
                    backgroundColor: c.fill,
                    foregroundColor: c.textPrimary,
                  ),
                  onPressed: () => addMissingToShoppingList(context, ref, match),
                  icon: const Icon(Icons.add_shopping_cart_rounded, size: 21),
                ),
            ],
          ),
        ),
      ),
    );
  }

  void _showDetails(BuildContext context) {
    Responsive.showAdaptiveSheet(context, builder: (_) => _MatchDetails(recipeId: match.recipe.recipe.id, first: match));
  }
}

/// Why a recipe is on the list: each thing it still needs (tap when you do
/// have it), what it takes from the pantry, and what is optional.
class _MatchDetails extends ConsumerWidget {
  final String recipeId;
  final PantryRecipeMatch first;
  const _MatchDetails({required this.recipeId, required this.first});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final c = context.appColors;
    // Follows the pantry, so an item added here leaves the list at once.
    final match = ref
            .watch(pantryMatchesProvider)
            .valueOrNull
            ?.where((m) => m.recipe.recipe.id == recipeId)
            .firstOrNull ??
        first;
    final note = TextStyle(fontSize: 15, height: 1.4, color: c.textSecondary);
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.only(bottom: Space.xl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SheetTitle(normalizeTitle(match.recipe.recipe.title).title),
            Padding(
              padding: const EdgeInsets.fromLTRB(Space.xl, 0, Space.xl, Space.lg),
              child: Text(
                match.readyNow ? l10n.pantryCookFilterReady : l10n.pantryCookCovered(match.covered, match.counted),
                style: note,
              ),
            ),
            if (match.missingFoods.isNotEmpty) ...[
              TouchGroup(children: [
                for (final food in match.missingFoods)
                  TouchRow(
                    title: food,
                    chevron: false,
                    trailing: TextButton(
                      onPressed: () => addToPantryWithUndo(context, ref, food),
                      child: Text(l10n.pantryCookHaveThis),
                    ),
                  ),
              ]),
              const SizedBox(height: Space.md),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: Space.lg),
                child: FilledButton(
                  onPressed: () {
                    final root = Navigator.of(context, rootNavigator: true).context;
                    Navigator.pop(context);
                    addMissingToShoppingList(root, ref, match);
                  },
                  style: FilledButton.styleFrom(
                    minimumSize: const Size(double.infinity, 52),
                    maximumSize: Size.infinite,
                  ),
                  child: Text(l10n.pantryCookAddMissingTooltip),
                ),
              ),
              const SizedBox(height: Space.lg),
            ],
            if (match.pantryItemsUsed.isNotEmpty)
              Padding(
                padding: const EdgeInsets.fromLTRB(Space.xl, 0, Space.xl, Space.sm),
                child: Text(l10n.pantryCookFromPantry(match.pantryItemsUsed.join(', ')), style: note),
              ),
            if (match.optionalMissing.isNotEmpty)
              Padding(
                padding: const EdgeInsets.fromLTRB(Space.xl, 0, Space.xl, Space.sm),
                child: Text(l10n.pantryCookOptionalMissing(match.optionalMissing.join(', ')), style: note),
              ),
          ],
        ),
      ),
    );
  }
}
