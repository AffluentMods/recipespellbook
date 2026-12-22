import 'package:flutter/material.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/tokens.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../../database/database.dart';
import '../../../l10n/app_localizations.dart';
import '../../../providers/database_provider.dart';
import '../../../utils/responsive_utils.dart';
import '../../../utils/week_start.dart' show calendarDaysBetween;
import '../../../utils/friendly_error.dart';
import '../../widgets/app_controls.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/recipe_cards.dart';

/// Recently viewed recipes in every cookbook, up to 100.
final allRecentRecipesProvider = StreamProvider<List<Recipe>>((ref) {
  return ref.watch(recipeDaoProvider).watchRecentlyViewedRecipes(limit: 100);
});

/// "Today", "Yesterday", the weekday within a week, then the date.
String _dayLabel(BuildContext context, DateTime? viewed) {
  if (viewed == null) return '';
  final l10n = AppLocalizations.of(context)!;
  final locale = Localizations.localeOf(context).toLanguageTag();
  final now = DateTime.now();
  final days = calendarDaysBetween(viewed, now);
  if (days <= 0) return l10n.today;
  if (days == 1) return l10n.yesterday;
  if (days < 7) return DateFormat.EEEE(locale).format(viewed);
  return viewed.year == now.year
      ? DateFormat.MMMMd(locale).format(viewed)
      : DateFormat.yMMMMd(locale).format(viewed);
}

class RecentRecipesScreen extends ConsumerWidget {
  const RecentRecipesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final recipesAsync = ref.watch(allRecentRecipesProvider);
    final l10n = AppLocalizations.of(context)!;

    if (Responsive.isDesktopLayout(context)) {
      final recipes = recipesAsync.valueOrNull ?? const <Recipe>[];
      return Scaffold(
        backgroundColor: context.appColors.surface,
        appBar: PageHeader(
          title: l10n.recentTitle,
          leading: Navigator.of(context).canPop() ? const HeaderBackButton() : null,
        ),
        body: recipesAsync.isLoading && !recipesAsync.hasValue
            ? const Center(child: CircularProgressIndicator())
            : recipes.isEmpty
                ? EmptyState(
                    icon: Icons.history,
                    title: l10n.recentEmpty,
                    message: l10n.recentEmptySubtitle,
                  )
                : RecipeCardGrid(
                    storageKey: 'recent_grid',
                    recipes: recipes,
                    onTap: (r) => context.push('/recipe/${r.id}'),
                    onToggleFavorite: (r) =>
                        ref.read(recipeDaoProvider).toggleFavorite(r.id, !r.isFavorite),
                  ),
      );
    }

    final c = context.appColors;
    final wide = Responsive.useNavRail(context);
    final side = wide ? Space.xxl : Space.xl;
    return Scaffold(
      backgroundColor: c.surface,
      appBar: AppBar(
        backgroundColor: c.surface,
        centerTitle: false,
        titleSpacing: Navigator.of(context).canPop() ? 0 : Space.xl,
        title: TouchPageTitle(l10n.recentTitle),
        actions: [
          IconButton(
            icon: Icon(Icons.search_rounded, color: c.textSecondary),
            tooltip: l10n.searchTitle,
            onPressed: () => context.push('/search'),
          ),
          const SizedBox(width: Space.xs),
        ],
      ),
      body: recipesAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text(friendlyError(AppLocalizations.of(context)!, e, what: AppLocalizations.of(context)!.errorLoadFailed))),
        data: (recipes) {
          if (recipes.isEmpty) {
            return EmptyState(
              icon: Icons.history,
              title: l10n.recentEmpty,
              message: l10n.recentEmptySubtitle,
            );
          }
          final rows = <Widget>[];
          String? open;
          for (final r in recipes) {
            final label = _dayLabel(context, r.lastViewedAt);
            if (label != open) {
              open = label;
              rows.add(GroupLabel(
                label,
                large: true,
                padding: EdgeInsets.fromLTRB(Space.lg, rows.isEmpty ? Space.xs : Space.xl, Space.lg, Space.xs),
              ));
            }
            rows.add(RecipeListRow(
              key: ValueKey(r.id),
              recipe: r,
              large: true,
              onTap: () => context.pushNamed('recipe', pathParameters: {'id': r.id}),
            ));
          }
          return Responsive.constrainWidth(
            context,
            child: ListView(
              key: const PageStorageKey('recent_rows'),
              padding: EdgeInsets.fromLTRB(side - Space.lg, 0, side - Space.lg, Space.xxxl),
              children: rows,
            ),
          );
        },
      ),
    );
  }
}
