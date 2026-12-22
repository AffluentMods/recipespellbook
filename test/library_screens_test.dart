import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter/material.dart' hide Step;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:recipespellbook/database/database.dart';
import 'package:recipespellbook/l10n/app_localizations.dart';
import 'package:recipespellbook/providers/cookbook_provider.dart';
import 'package:recipespellbook/providers/database_provider.dart';
import 'package:recipespellbook/ui/screens/recipe/categories_browse_screen.dart';
import 'package:recipespellbook/ui/screens/recipe/recipe_list_screen.dart';
import 'package:recipespellbook/ui/screens/recipe/uncategorized_recipes_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Browse and "Uncategorized", the two screens that sort the library.
void main() {
  late AppDatabase db;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    db = AppDatabase.forTesting(NativeDatabase.memory());
    await db.into(db.cookbooks).insert(CookbooksCompanion.insert(id: 'b', name: 'Mine'));
    Future<void> add(String id, String title, {String? course, String? category}) =>
        db.into(db.recipes).insert(RecipesCompanion.insert(
              id: id,
              cookbookId: 'b',
              title: title,
              courseId: Value(course),
              categoryId: Value(category),
            ));
    await add('r1', 'Lentil Soup', course: 'main', category: 'soup');
    await add('r2', 'Tomato Soup');
  });

  Future<void> pump(WidgetTester tester, String location) async {
    tester.view.physicalSize = const Size(400, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final router = GoRouter(
      initialLocation: location,
      routes: [
        GoRoute(path: '/courses', builder: (_, _) => const CategoriesBrowseScreen(mode: BrowseMode.courses)),
        GoRoute(path: '/recipes/uncategorized', builder: (_, _) => const UncategorizedRecipesScreen()),
        GoRoute(
          path: '/recipes',
          builder: (_, s) => RecipeListScreen(
            cookbookId: 'b',
            courseId: s.uri.queryParameters['course'],
            title: s.uri.queryParameters['title']!,
          ),
        ),
        GoRoute(path: '/loose', builder: (_, _) => const UncategorizedRecipesScreen()),
      ],
    );
    await tester.pumpWidget(ProviderScope(
      overrides: [
        databaseProvider.overrideWithValue(db),
        selectedCookbookIdProvider.overrideWith((ref) => 'b'),
      ],
      child: MaterialApp.router(
        routerConfig: router,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
      ),
    ));
    await settle(tester);
  }

  testWidgets('Browse shows what has recipes, and the empty ones on request', (tester) async {
    await pump(tester, '/courses');
    expect(find.text('Main Dish'), findsOneWidget);
    expect(find.text('Snack'), findsNothing);

    await tester.tap(find.text('Show empty ones'));
    await settle(tester);
    expect(find.text('Snack'), findsOneWidget);

    await tester.tap(find.text('Categories'));
    await settle(tester);
    expect(find.text('Soup'), findsOneWidget);
    expect(find.text('Main Dish'), findsNothing);
    await close(tester, db);
  });

  testWidgets('no recipe disappears: every count is what the page behind it shows', (tester) async {
    await tester.runAsync(() async {
      Future<void> add(String id, String title, String course) => db.into(db.recipes).insert(
          RecipesCompanion.insert(id: id, cookbookId: 'b', title: title, courseId: Value(course)));
      // Stored by its English name (an import), and by an id that is gone.
      await add('r3', 'Roast', 'Main Dish');
      await add('r4', 'Old Friend', 'custom_deleted');
    });
    await pump(tester, '/courses');
    Finder row(String name, String count) =>
        find.ancestor(of: find.text(name), matching: find.ancestor(of: find.text(count), matching: find.byType(InkWell)));
    expect(row('Main Dish', '2 recipes'), findsOneWidget);
    expect(row('No course', '2 recipes'), findsOneWidget);

    await tester.tap(find.text('Main Dish'));
    await settle(tester);
    expect(find.text('Lentil Soup'), findsOneWidget);
    expect(find.text('Roast'), findsOneWidget);
    expect(find.text('Tomato Soup'), findsNothing);
    await tester.pageBack();
    await settle(tester);

    await tester.tap(find.text('No course'));
    await settle(tester);
    expect(find.text('Old Friend'), findsOneWidget);
    expect(find.text('Tomato Soup'), findsOneWidget);
    expect(find.text('Roast'), findsNothing);
    await close(tester, db);
  });

  testWidgets('a suggestion files the recipe, and Undo takes it back', (tester) async {
    await pump(tester, '/loose?type=category');
    expect(find.text('Tomato Soup'), findsOneWidget);
    expect(find.text('Lentil Soup'), findsNothing);

    await tester.tap(find.text('Soup'));
    await settle(tester);
    expect(find.text('Tomato Soup'), findsNothing);
    expect((await tester.runAsync(() => db.recipeDao.getRecipeById('r2')))!.categoryId, 'soup');

    await tester.tap(find.text('Undo'));
    await settle(tester);
    expect(find.text('Tomato Soup'), findsOneWidget);
    expect((await tester.runAsync(() => db.recipeDao.getRecipeById('r2')))!.categoryId, isNull);
    await close(tester, db);
  });
}

/// Lets the database answer and the screen follow.
Future<void> settle(WidgetTester tester) async {
  for (var i = 0; i < 12; i++) {
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 15)));
    await tester.pump(const Duration(milliseconds: 60));
  }
}

Future<void> close(WidgetTester tester, AppDatabase db) async {
  await tester.pumpWidget(const SizedBox());
  await tester.pump(const Duration(seconds: 10));
  await tester.runAsync(() => db.close().timeout(const Duration(seconds: 2), onTimeout: () {}));
}
