// All recipes and Search: the filter sheet, filters kept under a name, chips
// that stay beside an open recipe, the user's own courses in bulk edits, Undo
// after a bulk delete, and picking with the keyboard.
import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:recipespellbook/data/app_enums.dart';
import 'package:recipespellbook/database/database.dart';
import 'package:recipespellbook/l10n/app_localizations.dart';
import 'package:recipespellbook/models/user_doc_items.dart';
import 'package:recipespellbook/providers/database_provider.dart';
import 'package:recipespellbook/theme/app_theme.dart';
import 'package:recipespellbook/ui/screens/recipe/recipe_list_screen.dart';
import 'package:recipespellbook/ui/screens/search/search_screen.dart';
import 'package:recipespellbook/ui/widgets/app_controls.dart';
import 'package:recipespellbook/ui/widgets/recipe_cards.dart';
import 'package:recipespellbook/ui/widgets/recipe_filter_sheet.dart';
import 'package:recipespellbook/ui/widgets/selection_action_bar.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<void> _settle(WidgetTester tester, {int rounds = 6}) async {
  for (var i = 0; i < rounds; i++) {
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 5)));
    await tester.pump(const Duration(milliseconds: 200));
  }
}

Future<AppDatabase> _library(WidgetTester tester) async => (await tester.runAsync(() async {
      final db = AppDatabase.forTesting(NativeDatabase.memory());
      await db.into(db.cookbooks).insert(CookbooksCompanion.insert(id: 'c', name: 'Cookbook'));
      await db.into(db.customCourses).insert(
          CustomCoursesCompanion.insert(id: 'mine', cookbookId: 'c', name: 'Picnic', emoji: const Value('P')));
      Future<void> add(String id, String title, List<String> ingredients,
          {int? minutes, String? course, bool favorite = false}) async {
        await db.into(db.recipes).insert(RecipesCompanion.insert(
              id: id,
              cookbookId: 'c',
              title: title,
              cookTimeMinutes: Value(minutes),
              courseId: Value(course),
              isFavorite: Value(favorite),
            ));
        for (final (i, name) in ingredients.indexed) {
          await db.into(db.ingredients).insert(
              IngredientsCompanion.insert(id: '$id-$i', recipeId: id, sortOrder: i, name: name));
        }
      }

      await add('a', 'Apple Pie', ['apples', 'butter'], course: 'dessert');
      await add('b', 'Bean Stew', ['beans', 'onion'], minutes: 50, course: 'main');
      await add('d', 'Chicken Rice', ['chicken', 'rice', 'butter'], minutes: 25, course: 'main', favorite: true);
      await add('e', 'Tortilla Wrap', ['chicken', 'tortilla'], minutes: 15, course: 'mine');
      return db;
    }))!;

Future<void> _open(WidgetTester tester, AppDatabase db, Widget page, Size size) async {
  SharedPreferences.setMockInitialValues({});
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final router = GoRouter(routes: [
    GoRoute(path: '/', builder: (_, _) => page),
    GoRoute(path: '/recipe/:id', name: 'recipe', builder: (_, s) => Text('recipe ${s.pathParameters['id']}')),
  ]);
  addTearDown(router.dispose);
  await tester.pumpWidget(ProviderScope(
    overrides: [databaseProvider.overrideWithValue(db)],
    child: MaterialApp.router(
      theme: AppTheme.lightTheme(AppColorTheme.values.first),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      routerConfig: router,
    ),
  ));
  await _settle(tester);
}

Future<void> _close(WidgetTester tester, AppDatabase db) async {
  await tester.pump(const Duration(seconds: 7));
  await _settle(tester);
  await tester.pumpWidget(const SizedBox());
  await _settle(tester);
  await tester.runAsync(() => db.close().timeout(const Duration(seconds: 2), onTimeout: () {}));
}

List<String> _cards(WidgetTester tester) =>
    [for (final card in tester.widgetList<RecipeGridCard>(find.byType(RecipeGridCard))) card.recipe.title];
List<String> _rows(WidgetTester tester) =>
    [for (final row in tester.widgetList<RecipeListRow>(find.byType(RecipeListRow))) row.recipe.title];

const _phone = Size(400, 900);
const _desktop = Size(1400, 900);

void main() {
  testWidgets('phone: the filter sheet narrows the list, and a filter can be kept and used again', (tester) async {
    final db = await _library(tester);
    await _open(tester, db, const RecipeListScreen(cookbookId: 'c', title: 'All recipes'), _phone);
    expect(_cards(tester), hasLength(4));

    await tester.tap(find.byTooltip('Filters'));
    await _settle(tester);
    await tester.enterText(find.byType(TextField).at(1), 'chicken');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await _settle(tester);
    expect(find.text('2 recipes'), findsOneWidget);
    await tester.enterText(find.byType(TextField).at(2), 'butter');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await _settle(tester);
    expect(find.text('1 recipe'), findsOneWidget);

    // Nothing can check allergies here, so that switch is not offered.
    expect(find.text('Free of my allergies'), findsNothing);
    await tester.scrollUntilVisible(find.text('Save this filter'), 300,
        scrollable: find.descendant(of: find.byType(RecipeFilterSheet), matching: find.byType(Scrollable)).first);
    await tester.tap(find.text('Save this filter'));
    await _settle(tester);
    await tester.enterText(find.widgetWithText(TextField, 'Filter name'), 'No butter');
    await tester.pump();
    await tester.tap(find.text('Save'));
    await _settle(tester);
    final saved = await tester.runAsync(() => db.userDocsDao.getItems(UserDocKeys.savedFilters));
    expect(saved!.single.data['name'], 'No butter');

    await tester.tap(find.text('1 recipe'));
    await _settle(tester);
    expect(_cards(tester), ['Tortilla Wrap']);

    // Cleared, then taken from the kept ones.
    await tester.tap(find.byTooltip('Filters'));
    await _settle(tester);
    await tester.tap(find.text('Clear'));
    await _settle(tester);
    expect(find.text('4 recipes'), findsOneWidget);
    await tester.tap(find.text('No butter'));
    await _settle(tester);
    expect(find.text('1 recipe'), findsOneWidget);
    expect(tester.takeException(), isNull);
    await _close(tester, db);
  });

  testWidgets('phone: every word of a search counts, in any order, over the ingredients too', (tester) async {
    final db = await _library(tester);
    await _open(tester, db, const RecipeListScreen(cookbookId: 'c', title: 'All recipes'), _phone);
    await tester.enterText(find.byType(TextField), 'rice chicken');
    await _settle(tester);
    expect(_cards(tester), ['Chicken Rice']);
    await tester.enterText(find.byType(TextField), 'nothing like this');
    await _settle(tester);
    expect(_cards(tester), isEmpty);
    await tester.tap(find.text('Clear filters'));
    await _settle(tester);
    expect(_cards(tester), hasLength(4));
    await _close(tester, db);
  });

  testWidgets('phone: Quickest puts a recipe without a time last', (tester) async {
    final db = await _library(tester);
    await _open(tester, db, const RecipeListScreen(cookbookId: 'c', title: 'All recipes'), _phone);
    await tester.tap(find.byTooltip('Sort order').first, warnIfMissed: false);
    await _settle(tester);
    await tester.tap(find.text('Quickest').last);
    await _settle(tester);
    expect(_cards(tester), ['Tortilla Wrap', 'Chicken Rice', 'Bean Stew', 'Apple Pie']);
    await _close(tester, db);
  });

  testWidgets("phone: a bulk edit offers the user's own course, and a bulk delete can be undone", (tester) async {
    final db = await _library(tester);
    // The bar is drawn by the app's shell; the test draws it itself.
    await _open(
      tester,
      db,
      Column(children: [
        const Expanded(child: RecipeListScreen(cookbookId: 'c', title: 'All recipes')),
        Consumer(builder: (_, ref, _) => ref.watch(selectionBarProvider) ?? const SizedBox()),
      ]),
      _phone,
    );
    await tester.longPress(find.text('Apple Pie'));
    await _settle(tester);
    await tester.tap(find.text('Bean Stew'));
    await _settle(tester);

    await tester.tap(find.text('Delete'));
    await _settle(tester);
    await tester.tap(find.widgetWithText(FilledButton, 'Delete'));
    await _settle(tester);
    expect(_cards(tester), hasLength(2));
    await tester.tap(find.text('Undo'));
    await _settle(tester);
    expect(_cards(tester), hasLength(4));

    await tester.longPress(find.text('Apple Pie'));
    await _settle(tester);
    await tester.tap(find.text('More'));
    await _settle(tester);
    await tester.tap(find.text('Course'));
    await _settle(tester);
    await tester.scrollUntilVisible(find.text('Picnic'), 200, scrollable: find.byType(Scrollable).last);
    await tester.tap(find.text('Picnic'));
    await _settle(tester);
    final pie = await tester.runAsync(() => db.recipeDao.getRecipeById('a'));
    expect(pie!.courseId, 'mine');
    await _close(tester, db);
  });

  testWidgets("desktop: filters keep narrowing beside an open recipe, and the user's own course is offered",
      (tester) async {
    debugDefaultTargetPlatformOverride = TargetPlatform.windows;
    addTearDown(() => debugDefaultTargetPlatformOverride = null);
    final db = await _library(tester);
    await _open(tester, db, const RecipeListScreen(cookbookId: 'c', title: 'All recipes'), _desktop);

    // Open the Kitchen Table desktop Filters sheet and confirm the custom course
    // ("Picnic") is offered alongside built-in courses.
    await tester.tap(find.byKey(const ValueKey('desktop-filter-chip')));
    await _settle(tester);
    final sheetScroll = find
        .descendant(of: find.byType(RecipeFilterSheet), matching: find.byType(Scrollable))
        .first;
    await tester.scrollUntilVisible(
      find.widgetWithText(TouchChip, 'Picnic'),
      250,
      scrollable: sheetScroll,
    );
    final own = find.widgetWithText(TouchChip, 'Picnic').evaluate().length;

    await tester.ensureVisible(find.widgetWithText(TouchChip, 'Main Dish'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(TouchChip, 'Main Dish'));
    await _settle(tester);
    await tester.tap(find.widgetWithText(FilledButton, '2 recipes'));
    await _settle(tester);
    final filtered = _rows(tester);

    // Select Bean Stew in the split pane; the filter stays active beside it.
    await tester.tap(find.descendant(of: find.byType(RecipeListRow), matching: find.text('Bean Stew')));
    await _settle(tester);
    final beside = _rows(tester);
    final detailOpen = find.byKey(const ValueKey('recipe-list-detail-pane')).evaluate().length;
    final filterChipKept = find.byKey(const ValueKey('desktop-filter-chip')).evaluate().length;

    // Quick "Under 30 min" chip also narrows beside the open recipe and toggles back off.
    await tester.tap(find.byKey(const ValueKey('desktop-quick-filter-chip')));
    await _settle(tester);
    final quickBeside = _rows(tester);
    await tester.tap(find.byKey(const ValueKey('desktop-quick-filter-chip')));
    await _settle(tester);
    final restoredBeside = _rows(tester);

    final error = tester.takeException();
    await _close(tester, db);

    expect(error, isNull);
    expect(own, 1);
    expect(filtered, ['Bean Stew', 'Chicken Rice']);
    expect(beside, ['Bean Stew', 'Chicken Rice']);
    expect(detailOpen, 1);
    expect(filterChipKept, 1);
    expect(quickBeside, ['Chicken Rice']);
    expect(restoredBeside, ['Bean Stew', 'Chicken Rice']);
  });

  testWidgets('a card can be reached with Tab and opened with Enter', (tester) async {
    final db = await _library(tester);
    await _open(tester, db, const RecipeListScreen(cookbookId: 'c', title: 'All recipes'), _phone);
    final card = find.byWidgetPredicate((w) => w is RecipeGridCard && w.recipe.id == 'b');
    for (var i = 0; i < 30; i++) {
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      final focused = FocusManager.instance.primaryFocus?.context;
      if (focused != null &&
          find.descendant(of: card, matching: find.byElementPredicate((e) => e == focused)).evaluate().isNotEmpty) {
        break;
      }
    }
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await _settle(tester);
    expect(find.text('recipe b'), findsOneWidget);
    await _close(tester, db);
  });

  testWidgets('desktop search has the chips, Ctrl-click selects, and a filter works with nothing typed',
      (tester) async {
    debugDefaultTargetPlatformOverride = TargetPlatform.windows;
    addTearDown(() => debugDefaultTargetPlatformOverride = null);
    final db = await _library(tester);
    await _open(tester, db, const SearchScreen(), _desktop);
    await tester.enterText(find.byType(TextField), 'chicken');
    await _settle(tester);
    final found = _rows(tester);
    await tester.tap(find.widgetWithText(TouchChip, 'Favorites'));
    await _settle(tester);
    final favorites = _rows(tester);
    await tester.tap(find.widgetWithText(TouchChip, 'All'));
    await _settle(tester);

    await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
    await tester.tap(find.text('Chicken Rice'));
    await tester.pump();
    await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
    await _settle(tester);
    final bar = find.text('Move').evaluate().length;
    await tester.tap(find.byIcon(Icons.close).first);
    await _settle(tester);

    await tester.enterText(find.byType(TextField), '');
    await _settle(tester);
    final none = _rows(tester);
    await tester.tap(find.byTooltip('Filters'));
    await _settle(tester);
    await tester.tap(find.widgetWithText(TouchChip, '30 min'));
    await _settle(tester);
    await tester.tap(find.widgetWithText(FilledButton, '2 recipes'));
    await _settle(tester);
    final quick = _rows(tester);
    final error = tester.takeException();
    await _close(tester, db);

    expect(error, isNull);
    expect(found, ['Chicken Rice', 'Tortilla Wrap']);
    expect(favorites, ['Chicken Rice']);
    expect(bar, 1);
    expect(none, isEmpty);
    expect(quick, unorderedEquals(['Chicken Rice', 'Tortilla Wrap']));
  });
}
