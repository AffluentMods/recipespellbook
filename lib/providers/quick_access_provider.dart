import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../database/database.dart';
import 'database_provider.dart';
import 'settings_provider.dart';

/// Where a Quick Access recipe comes from.
enum QuickAccessSource { mealPlan, pinned, recent }

typedef QuickAccessItem = ({Recipe recipe, QuickAccessSource source});

/// Pinned recipes in every cookbook, kept up to date.
final pinnedRecipesProvider = StreamProvider.autoDispose<List<Recipe>>(
  (ref) => ref.watch(recipeDaoProvider).watchPinnedRecipes(),
);

/// The [limit] recipes viewed last, in every cookbook, kept up to date: a
/// recipe opened anywhere (search, Community, another cookbook) shows.
final recentlyViewedProvider = StreamProvider.autoDispose.family<List<Recipe>, int>(
  (ref, limit) => ref.watch(recipeDaoProvider).watchRecentlyViewedRecipes(limit: limit),
);

/// "Jump back in" on the home screen, phone and desktop alike: today's
/// planned recipes, then pinned ones, then recently viewed ones, from every
/// cookbook whichever one Home shows. Each part follows its switch under
/// "Jump back in" in Settings > Home screen, and the recent part its
/// history count.
final jumpBackInProvider = FutureProvider.autoDispose<List<QuickAccessItem>>((ref) async {
  final (showMealPlan, showPinned, showHistory, historyCount) = ref.watch(
    settingsProvider.select(
      (s) => (
        s.quickAccessShowMealPlan,
        s.quickAccessShowPinned,
        s.quickAccessShowHistory,
        s.quickAccessHistoryCount,
      ),
    ),
  );
  final now = DateTime.now();
  final today = DateTime(now.year, now.month, now.day);
  // Watched before any await, so each keeps this list up to date.
  final plans = showMealPlan ? ref.watch(mealPlansForDateProvider(today).future) : null;
  final pinned = showPinned ? ref.watch(pinnedRecipesProvider.future) : null;
  final recent = showHistory ? ref.watch(recentlyViewedProvider(historyCount).future) : null;

  final items = <QuickAccessItem>[];
  final seen = <String>{};
  if (plans != null) {
    for (final plan in await plans) {
      final recipe = plan.recipe;
      if (recipe == null || recipe.deletedAt != null) continue;
      if (seen.add(recipe.id)) items.add((recipe: recipe, source: QuickAccessSource.mealPlan));
    }
  }
  if (pinned != null) {
    for (final r in await pinned) {
      if (seen.add(r.id)) items.add((recipe: r, source: QuickAccessSource.pinned));
    }
  }
  if (recent != null) {
    for (final r in await recent) {
      if (seen.add(r.id)) items.add((recipe: r, source: QuickAccessSource.recent));
    }
  }
  return items;
});
