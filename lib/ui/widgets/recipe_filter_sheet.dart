import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../../database/database.dart';
import '../../l10n/app_localizations.dart';
import '../../models/recipe_filter.dart';
import '../../models/user_doc_items.dart';
import '../../providers/database_provider.dart';
import '../../providers/recipe_search_provider.dart';
import '../../providers/recipe_taxonomy_provider.dart';
import '../../theme/app_colors.dart';
import '../../theme/tokens.dart';
import '../../utils/duration_format.dart';
import '../../utils/responsive_utils.dart';
import '../../utils/taxonomy_translator.dart';
import 'app_controls.dart';
import 'app_snackbar.dart';
import 'name_dialog.dart';
import 'sheet_chrome.dart';
import 'taxonomy_picker_sheet.dart';
import 'tap_area.dart';

/// The user's tags, for the filter sheet.
final _filterTagsProvider =
    StreamProvider.autoDispose<List<Tag>>((ref) => ref.watch(tagsDaoProvider).watchAllTags());

/// Opens the recipe filters. Every change is applied at once through
/// [onChanged]; [countFor] says how many recipes a filter leaves.
///
/// [cookbookId] limits the user's own courses and categories to one
/// cookbook; null offers those of all of them.
Future<void> showRecipeFilterSheet(
  BuildContext context, {
  required RecipeFilter filter,
  required ValueChanged<RecipeFilter> onChanged,
  required int Function(RecipeFilter filter) countFor,
  String? cookbookId,
}) =>
    Responsive.showAdaptiveSheet<void>(
      context,
      desktopMaxHeight: 720,
      builder: (_) => AdaptiveDraggableSheet(
        initialChildSize: 0.85,
        minChildSize: 0.4,
        maxChildSize: 0.95,
        expand: false,
        builder: (_, scroll) => RecipeFilterSheet(
          filter: filter,
          onChanged: onChanged,
          countFor: countFor,
          cookbookId: cookbookId,
          scrollController: scroll,
        ),
      ),
    );

class RecipeFilterSheet extends ConsumerStatefulWidget {
  final RecipeFilter filter;
  final ValueChanged<RecipeFilter> onChanged;
  final int Function(RecipeFilter filter) countFor;
  final String? cookbookId;
  final ScrollController? scrollController;

  const RecipeFilterSheet({
    super.key,
    required this.filter,
    required this.onChanged,
    required this.countFor,
    this.cookbookId,
    this.scrollController,
  });

  @override
  ConsumerState<RecipeFilterSheet> createState() => _RecipeFilterSheetState();
}

class _RecipeFilterSheetState extends ConsumerState<RecipeFilterSheet> {
  late RecipeFilter _filter = widget.filter;

  static const _minutes = [15, 30, 45, 60, 90, 120];

  void _set(RecipeFilter filter) {
    setState(() => _filter = filter);
    widget.onChanged(filter);
  }

  static Set<String> _toggled(Set<String> set, String id) =>
      set.contains(id) ? ({...set}..remove(id)) : {...set, id};

  Future<void> _save() async {
    final l10n = AppLocalizations.of(context)!;
    final name = await showNameDialog(context, title: l10n.filterSave, label: l10n.filterName);
    if (name == null || !mounted) return;
    // The same name again replaces the filter that had it.
    final saved = ref.read(savedFiltersProvider).valueOrNull ?? const <SavedRecipeFilter>[];
    final same = saved.where((s) => s.name.toLowerCase() == name.toLowerCase()).firstOrNull;
    await ref.read(userDocsDaoProvider).putItem(
      UserDocKeys.savedFilters,
      same?.id ?? 'filter_${const Uuid().v4()}',
      {'name': name, 'filter': _filter.toJson()},
    );
  }

  Future<void> _delete(SavedRecipeFilter saved) async {
    final l10n = AppLocalizations.of(context)!;
    final dao = ref.read(userDocsDaoProvider);
    await dao.removeItem(UserDocKeys.savedFilters, saved.id);
    if (!mounted) return;
    AppSnackbar.successWithAction(
      context,
      l10n.filterDeleted(saved.name),
      actionLabel: l10n.actionUndo,
      onAction: () => dao.putItem(
        UserDocKeys.savedFilters,
        saved.id,
        {'name': saved.name, 'filter': saved.filter.toJson()},
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final c = context.appColors;
    final translator = TaxonomyTranslator(l10n);
    final cookbookId = widget.cookbookId;
    final (allCourses, allCategories) =
        ref.watch(allCustomTaxonomyProvider).valueOrNull ?? (const <CustomCourse>[], const <CustomCategory>[]);
    final courses = courseOptions(
        translator, allCourses.where((e) => cookbookId == null || e.cookbookId == cookbookId));
    final categories = categoryOptions(
        translator, allCategories.where((e) => cookbookId == null || e.cookbookId == cookbookId));
    final tags = ref.watch(_filterTagsProvider).valueOrNull ?? const <Tag>[];
    final saved = ref.watch(savedFiltersProvider).valueOrNull ?? const <SavedRecipeFilter>[];
    final canCheckAllergies = ref.watch(recipeAllergyCheckProvider) != null;
    final current = _filter.toJson().toString();
    final count = widget.countFor(_filter);

    Widget chips(List<Widget> children) => Wrap(spacing: Space.sm, runSpacing: Space.sm, children: children);

    return Column(
      children: [
        const SheetHandle(top: Space.md),
        Padding(
          padding: const EdgeInsets.fromLTRB(Space.xl, Space.md, Space.md, Space.sm),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  l10n.searchFilters,
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w600),
                ),
              ),
              if (!_filter.isEmpty)
                TextButton(onPressed: () => _set(RecipeFilter.none), child: Text(l10n.actionClear)),
            ],
          ),
        ),
        Expanded(
          child: ListView(
            controller: widget.scrollController,
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            padding: const EdgeInsets.fromLTRB(Space.xl, 0, Space.xl, Space.xl),
            children: [
              if (saved.isNotEmpty) ...[
                _Heading(l10n.filterSaved, first: true),
                chips([
                  for (final s in saved)
                    _RemovableChip(
                      key: ValueKey(s.id),
                      label: s.name,
                      selected: s.filter.toJson().toString() == current,
                      onTap: () => _set(s.filter),
                      onRemove: () => _delete(s),
                    ),
                ]),
              ],
              _Heading(l10n.filterWithIngredients, first: saved.isEmpty),
              _IngredientFilter(
                key: const ValueKey('with'),
                values: _filter.withIngredients,
                onChanged: (v) => _set(_filter.copyWith(withIngredients: v)),
              ),
              _Heading(l10n.filterWithoutIngredients),
              _IngredientFilter(
                key: const ValueKey('without'),
                values: _filter.withoutIngredients,
                onChanged: (v) => _set(_filter.copyWith(withoutIngredients: v)),
              ),
              _Heading(l10n.filterMaxTime),
              chips([
                for (final m in {..._minutes, ?_filter.maxMinutes}.toList()..sort())
                  TouchChip(
                    label: formatDurationMinutes(l10n, m)!,
                    selected: _filter.maxMinutes == m,
                    onTap: () => _set(_filter.copyWith(maxMinutes: () => _filter.maxMinutes == m ? null : m)),
                  ),
              ]),
              _Heading(l10n.filterMinRating),
              chips([
                for (var stars = 1; stars <= 5; stars++)
                  Semantics(
                    label: l10n.filterStars(stars),
                    excludeSemantics: true,
                    button: true,
                    selected: _filter.minRating == stars,
                    onTap: () => _rate(stars),
                    child: TouchChip(
                      label: '$stars \u2605',
                      selected: _filter.minRating == stars,
                      onTap: () => _rate(stars),
                    ),
                  ),
              ]),
              const SizedBox(height: Space.lg),
              TouchGroup(
                margin: EdgeInsets.zero,
                children: [
                  TouchSwitchRow(
                    icon: Icons.favorite_border_rounded,
                    label: l10n.filterFavoritesOnly,
                    value: _filter.favoritesOnly,
                    onChanged: (v) => _set(_filter.copyWith(favoritesOnly: v)),
                  ),
                  if (canCheckAllergies)
                    TouchSwitchRow(
                      icon: Icons.health_and_safety_outlined,
                      label: l10n.filterAllergyFree,
                      detail: l10n.allergyCheckLabel,
                      value: _filter.allergyFree,
                      onChanged: (v) => _set(_filter.copyWith(allergyFree: v)),
                    ),
                ],
              ),
              _Heading(l10n.coursesTitle),
              chips([
                for (final (id, _, name) in courses)
                  TouchChip(
                    label: name,
                    selected: _filter.courseIds.contains(id),
                    onTap: () => _set(_filter.copyWith(courseIds: _toggled(_filter.courseIds, id))),
                  ),
              ]),
              _Heading(l10n.categoriesTitle),
              chips([
                for (final (id, _, name) in categories)
                  TouchChip(
                    label: name,
                    selected: _filter.categoryIds.contains(id),
                    onTap: () => _set(_filter.copyWith(categoryIds: _toggled(_filter.categoryIds, id))),
                  ),
              ]),
              if (tags.isNotEmpty) ...[
                _Heading(l10n.recipeFieldTags),
                chips([
                  for (final tag in tags)
                    TouchChip(
                      label: tag.icon == null ? tag.name : '${tag.icon} ${tag.name}',
                      selected: _filter.tagIds.contains(tag.id),
                      onTap: () => _set(_filter.copyWith(tagIds: _toggled(_filter.tagIds, tag.id))),
                    ),
                ]),
              ],
              const SizedBox(height: Space.xl),
              Center(
                child: QuietPill(
                  icon: Icons.bookmark_add_outlined,
                  label: l10n.filterSave,
                  onPressed: _filter.isEmpty ? null : _save,
                ),
              ),
            ],
          ),
        ),
        DecoratedBox(
          decoration: BoxDecoration(border: Border(top: BorderSide(color: c.hairline))),
          child: SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(Space.xl, Space.md, Space.xl, Space.md),
              child: SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: () => Navigator.of(context).maybePop(),
                  child: Text(count == 0 ? l10n.filterNoMatches : l10n.countRecipes(count)),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  void _rate(int stars) =>
      _set(_filter.copyWith(minRating: () => _filter.minRating == stars ? null : stars));
}

class _Heading extends StatelessWidget {
  final String text;
  final bool first;
  const _Heading(this.text, {this.first = false});

  @override
  Widget build(BuildContext context) => Padding(
        padding: EdgeInsets.only(top: first ? Space.sm : Space.xl, bottom: Space.sm + 2),
        child: Text(
          text,
          style: TextStyle(fontSize: 15.5, fontWeight: FontWeight.w600, color: context.appColors.textPrimary),
        ),
      );
}

/// A field that collects ingredient words as chips.
class _IngredientFilter extends StatefulWidget {
  final List<String> values;
  final ValueChanged<List<String>> onChanged;
  const _IngredientFilter({super.key, required this.values, required this.onChanged});

  @override
  State<_IngredientFilter> createState() => _IngredientFilterState();
}

class _IngredientFilterState extends State<_IngredientFilter> {
  final _controller = TextEditingController();
  final _focus = FocusNode();

  @override
  void initState() {
    super.initState();
    // What was typed and not entered still counts when the field is left.
    _focus.addListener(() {
      if (!_focus.hasFocus) _add();
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    _focus.dispose();
    super.dispose();
  }

  void _add() {
    final typed = [
      for (final part in _controller.text.split(','))
        if (part.trim().isNotEmpty) part.trim(),
    ];
    if (typed.isEmpty) return;
    _controller.clear();
    final have = {for (final v in widget.values) v.toLowerCase()};
    final fresh = [
      for (final t in typed)
        if (have.add(t.toLowerCase())) t,
    ];
    if (fresh.isNotEmpty) widget.onChanged([...widget.values, ...fresh]);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TextField(
          controller: _controller,
          focusNode: _focus,
          textInputAction: TextInputAction.done,
          onSubmitted: (_) {
            _add();
            _focus.requestFocus();
          },
          onTapOutside: (_) => _focus.unfocus(),
          decoration: InputDecoration(
            hintText: l10n.filterAddIngredient,
            isDense: true,
            suffixIcon: IconButton(
              icon: const Icon(Icons.add_rounded),
              tooltip: l10n.actionAdd,
              onPressed: _add,
            ),
          ),
        ),
        if (widget.values.isNotEmpty) ...[
          const SizedBox(height: Space.sm),
          Wrap(
            spacing: Space.sm,
            runSpacing: Space.sm,
            children: [
              for (final v in widget.values)
                _RemovableChip(
                  label: v,
                  selected: true,
                  onRemove: () => widget.onChanged([...widget.values]..remove(v)),
                ),
            ],
          ),
        ],
      ],
    );
  }
}

/// A [TouchChip] with a way to take it off.
class _RemovableChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback? onTap;
  final VoidCallback onRemove;
  const _RemovableChip({
    super.key,
    required this.label,
    required this.selected,
    required this.onRemove,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.appColors;
    final ink = selected ? c.surface : c.textPrimary;
    return Semantics(
      selected: selected,
      child: Material(
        color: selected ? c.textPrimary : c.fill,
        shape: const StadiumBorder(),
        clipBehavior: Clip.antiAlias,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Flexible(
              child: InkWell(
                onTap: onTap,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(15, 10, 2, 10),
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontSize: 14, height: 1.3, fontWeight: FontWeight.w500, color: ink),
                  ),
                ),
              ),
            ),
            TapArea(
              child: Tooltip(
                message: AppLocalizations.of(context)!.actionDelete,
                child: InkWell(
                  customBorder: const CircleBorder(),
                  onTap: onRemove,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(6, 10, 12, 10),
                    child: Icon(Icons.close_rounded, size: 17, color: ink),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
