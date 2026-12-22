// The word filters over the desktop recipe library: a course, "Under 30 min"
// and Favorites each narrow the grid, and the row stays when nothing matches.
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
import 'package:shared_preferences/shared_preferences.dart';

Future<void> _settle(WidgetTester tester) async {
  for (var i = 0; i < 6; i++) {
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 5)));
    await tester.pump(const Duration(milliseconds: 200));
  }
}

void main() {
  testWidgets('the chips over the desktop library narrow it and can be taken off again', (tester) async {
    debugDefaultTargetPlatformOverride = TargetPlatform.windows;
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
        [for (final card in tester.widgetList<RecipeGridCard>(find.byType(RecipeGridCard))) card.recipe.title]..sort();
    Future<void> pick(String label) async {
      await tester.tap(find.widgetWithText(TouchChip, label));
      await _settle(tester);
    }

    final all = shown();
    await pick('Breakfast');
    final breakfast = shown();
    await pick('Under 30 min');
    final quick = shown();
    await pick('Favorites');
    final favorites = shown();
    final rowKept = find.widgetWithText(TouchChip, 'All').evaluate().length;
    await pick('All');
    final allAgain = shown();
    final error = tester.takeException();
    await tester.pumpWidget(const SizedBox());
    await _settle(tester);
    debugDefaultTargetPlatformOverride = null;

    expect(error, isNull);
    expect(all, ['Granola', 'Pancakes', 'Slow Stew']);
    expect(breakfast, ['Granola', 'Pancakes']);
    expect(quick, ['Pancakes']);
    expect(favorites, isEmpty);
    expect(rowKept, 1);
    expect(allAgain, all);
  });
}
