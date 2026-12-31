// The desktop library filters: course, "Under 30 min", and Favorites each
// narrow the Kitchen Table split-pane list, the tools bar stays when nothing
// matches, and clearing restores the full list.
import 'package:drift/drift.dart' as drift;
import 'package:drift/native.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:recipespellbook/data/app_enums.dart';
import 'package:recipespellbook/database/database.dart';
import 'package:recipespellbook/l10n/app_localizations.dart';
import 'package:recipespellbook/providers/database_provider.dart';
import 'package:recipespellbook/theme/app_theme.dart';
import 'package:recipespellbook/ui/screens/recipe/recipe_list_screen.dart';
import 'package:recipespellbook/ui/widgets/app_controls.dart';
import 'package:recipespellbook/ui/widgets/recipe_cards.dart';
import 'package:recipespellbook/ui/widgets/recipe_filter_sheet.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<void> _settle(WidgetTester tester) async {
  for (var i = 0; i < 6; i++) {
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 5)));
    await tester.pump(const Duration(milliseconds: 200));
  }
}

void main() {
  testWidgets('the desktop library filters narrow the list and can be cleared again', (tester) async {
    debugDefaultTargetPlatformOverride = TargetPlatform.windows;
    addTearDown(() => debugDefaultTargetPlatformOverride = null);
    SharedPreferences.setMockInitialValues({});
    tester.view.physicalSize = const Size(1280, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final db = (await tester.runAsync(() async {
      final db = AppDatabase.forTesting(NativeDatabase.memory());
      await db.into(db.cookbooks).insert(CookbooksCompanion.insert(id: 'c', name: 'Cookbook'));
      Future<void> add(String id, String title, String course, int minutes) => db.into(db.recipes).insert(
            RecipesCompanion.insert(
              id: id,
              cookbookId: 'c',
              title: title,
              courseId: drift.Value(course),
              cookTimeMinutes: drift.Value(minutes),
            ),
          );
      await add('a', 'Slow Stew', 'main', 180);
      await add('b', 'Pancakes', 'breakfast', 20);
      await add('d', 'Granola', 'breakfast', 45);
      return db;
    }))!;

    await tester.pumpWidget(ProviderScope(
      overrides: [databaseProvider.overrideWithValue(db)],
      child: MaterialApp(
        theme: AppTheme.lightTheme(AppColorTheme.values.first),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: const RecipeListScreen(cookbookId: 'c', title: 'All recipes'),
      ),
    ));
    await _settle(tester);

    List<String> shown() =>
        [for (final row in tester.widgetList<RecipeListRow>(find.byType(RecipeListRow))) row.recipe.title]..sort();

    Future<void> openFilters() async {
      await tester.tap(find.byKey(const ValueKey('desktop-filter-chip')));
      await _settle(tester);
    }

    Future<void> closeFiltersWithCountButton() async {
      await tester.tap(
        find.descendant(
          of: find.byType(RecipeFilterSheet),
          matching: find.byType(FilledButton),
        ).last,
      );
      await _settle(tester);
    }

    final all = shown();

    // Filter by course (Breakfast) via the Filters sheet.
    await openFilters();
    final sheetScroll = find
        .descendant(of: find.byType(RecipeFilterSheet), matching: find.byType(Scrollable))
        .first;
    await tester.scrollUntilVisible(
      find.widgetWithText(TouchChip, 'Breakfast'),
      250,
      scrollable: sheetScroll,
    );
    await tester.tap(find.widgetWithText(TouchChip, 'Breakfast'));
    await _settle(tester);
    await closeFiltersWithCountButton();
    final breakfast = shown();

    // Combine with the quick "Under 30 min" chip in the desktop tools bar.
    await tester.tap(find.byKey(const ValueKey('desktop-quick-filter-chip')));
    await _settle(tester);
    final quick = shown();

    // Turn off "Under 30 min", clear Breakfast, and turn on Favorites (none exist).
    await tester.tap(find.byKey(const ValueKey('desktop-quick-filter-chip')));
    await _settle(tester);
    await openFilters();
    await tester.tap(find.text('Clear'));
    await _settle(tester);
    await tester.tap(
      find.descendant(
        of: find.byType(RecipeFilterSheet),
        matching: find.byIcon(Icons.favorite_border_rounded),
      ),
    );
    await _settle(tester);
    await closeFiltersWithCountButton();
    final favorites = shown();

    // Tools bar remains visible when nothing matches, and Clear filters restores all.
    final toolsBarKept = find.byKey(const ValueKey('desktop-filter-chip')).evaluate().length;
    await tester.tap(find.text('Clear filters'));
    await _settle(tester);
    final allAgain = shown();

    final error = tester.takeException();
    await tester.pumpWidget(const SizedBox());
    await _settle(tester);
    await tester.runAsync(() => db.close().timeout(const Duration(seconds: 2), onTimeout: () {}));

    expect(error, isNull);
    expect(all, ['Granola', 'Pancakes', 'Slow Stew']);
    expect(breakfast, ['Granola', 'Pancakes']);
    expect(quick, ['Pancakes']);
    expect(favorites, isEmpty);
    expect(toolsBarKept, 1);
    expect(allAgain, all);
  });
}
