import 'package:drift/drift.dart' as drift;
import 'package:drift/native.dart';
import 'package:flutter/foundation.dart' show debugDefaultTargetPlatformOverride;
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:recipespellbook/data/app_enums.dart';
import 'package:recipespellbook/database/database.dart';
import 'package:recipespellbook/l10n/app_localizations.dart';
import 'package:recipespellbook/providers/database_provider.dart';
import 'package:recipespellbook/providers/today_provider.dart';
import 'package:recipespellbook/services/collab_service.dart';
import 'package:recipespellbook/theme/app_colors.dart';
import 'package:recipespellbook/theme/app_theme.dart';
import 'package:recipespellbook/theme/tokens.dart';
import 'package:recipespellbook/ui/screens/shopping/shopping_screen.dart';
import 'package:recipespellbook/ui/widgets/app_snackbar.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<void> _settle(WidgetTester tester, {int rounds = 5}) async {
  for (var i = 0; i < rounds; i++) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 5)),
    );
    await tester.pump(const Duration(milliseconds: 100));
  }
}

class _TestHarness {
  final AppDatabase db;
  final GoRouter router;
  final List<String> navigatedRoutes;

  _TestHarness(this.db, this.router, this.navigatedRoutes);
}

class _FixedTodayNotifier extends TodayNotifier {
  final DateTime value;
  _FixedTodayNotifier(this.value);

  @override
  DateTime build() => value;
}

Future<_TestHarness> _open(
  WidgetTester tester, {
  Size size = const Size(1280, 900),
  required Future<void> Function(AppDatabase db) fill,
  Map<String, Object> prefs = const {},
  Locale locale = const Locale('en'),
  bool dark = false,
  DateTime? today,
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  addTearDown(() {
    CollabService.instance.resetForTesting();
    debugShoppingPrintHook = null;
  });

  SharedPreferences.setMockInitialValues(prefs);
  CollabService.instance.resetForTesting();

  final db = (await tester.runAsync(() async {
    final db = AppDatabase.forTesting(NativeDatabase.memory());
    await db.select(db.shoppingLists).get();
    await fill(db);
    return db;
  }))!;

  final navigated = <String>[];
  final router = GoRouter(
    initialLocation: '/shopping',
    routes: [
      GoRoute(
        path: '/shopping',
        builder: (context, state) => const ShoppingScreen(),
      ),
      GoRoute(
        path: '/recipe/:id',
        builder: (context, state) {
          final id = state.pathParameters['id']!;
          navigated.add('/recipe/$id');
          return Scaffold(body: Text('RecipePage:$id'));
        },
      ),
      GoRoute(
        path: '/planner',
        builder: (context, state) {
          navigated.add('/planner');
          return const Scaffold(body: Text('PlannerPage'));
        },
      ),
    ],
  );

  final theme = dark
      ? AppTheme.darkTheme(AppColorTheme.values.first)
      : AppTheme.lightTheme(AppColorTheme.values.first);

  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        databaseProvider.overrideWithValue(db),
        if (today != null)
          todayProvider.overrideWith(() => _FixedTodayNotifier(today)),
      ],
      child: MaterialApp.router(
        locale: locale,
        theme: theme,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        routerConfig: router,
      ),
    ),
  );
  await _settle(tester);
  return _TestHarness(db, router, navigated);
}

Future<void> _close(
  WidgetTester tester,
  _TestHarness harness, {
  bool drainSnackbars = false,
}) async {
  if (drainSnackbars) {
    // Drain any 6-second Undo snackbar timer and its fade-out animation cleanly.
    for (var i = 0; i < 8; i++) {
      await tester.pump(const Duration(seconds: 1));
    }
  }
  await tester.pumpWidget(const SizedBox());
  await _settle(tester, rounds: 3);
  harness.router.dispose();
  await tester.runAsync(
    () => harness.db.close().timeout(
      const Duration(seconds: 2),
      onTimeout: () {},
    ),
  );
}

Color? _animatedContainerColor(WidgetTester tester, Finder ancestor) {
  final container = tester.widget<AnimatedContainer>(
    find.descendant(of: ancestor, matching: find.byType(AnimatedContainer)).first,
  );
  final deco = container.decoration as BoxDecoration?;
  return deco?.color;
}

void main() {
  drift.driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  setUpAll(() async {
    await initializeDateFormatting('en');
    await initializeDateFormatting('de');
  });

  testWidgets('list tabs show counts, switch lists, open New list dialog, and show context menu', (tester) async {
    final harness = await _open(
      tester,
      size: const Size(1280, 900),
      fill: (db) async {
        await db.shoppingDao.insertList(
          ShoppingListsCompanion.insert(id: 'party', name: 'Saturday party'),
        );
        await db.shoppingDao.addLines(
          listId: 'list_default',
          lines: [
            ShoppingLine.typed('2 apples'),
            ShoppingLine.typed('1 gallon milk'),
          ],
        );
        await db.shoppingDao.addLines(
          listId: 'party',
          lines: [ShoppingLine.typed('3 lemons')],
        );
      },
    );

    // Header title and buttons.
    expect(find.text('Shopping'), findsOneWidget);
    expect(find.byKey(const ValueKey('shopping-print-button')), findsOneWidget);
    expect(find.byKey(const ValueKey('shopping-share-button')), findsOneWidget);
    expect(find.byKey(const ValueKey('shopping-more-button')), findsOneWidget);

    // List tabs with unchecked counts.
    final defaultTab = find.byKey(const ValueKey('shopping-tab-list_default'));
    final partyTab = find.byKey(const ValueKey('shopping-tab-party'));
    expect(defaultTab, findsOneWidget);
    expect(partyTab, findsOneWidget);
    expect(find.descendant(of: defaultTab, matching: find.text('2')), findsOneWidget);
    expect(find.descendant(of: partyTab, matching: find.text('1')), findsOneWidget);
    expect(find.text('2 apples'), findsOneWidget);
    expect(find.text('3 lemons'), findsNothing);

    // Switch to Saturday party tab.
    await tester.tap(partyTab);
    await _settle(tester);
    expect(find.text('3 lemons'), findsOneWidget);
    expect(find.text('2 apples'), findsNothing);

    // Right-click context menu on non-default tab shows Rename, Share, Default, Delete.
    final partyCenter = tester.getCenter(partyTab);
    final gesture = await tester.startGesture(
      partyCenter,
      kind: PointerDeviceKind.mouse,
      buttons: kSecondaryMouseButton,
    );
    await gesture.up();
    await _settle(tester);
    expect(find.text('Rename'), findsOneWidget);
    expect(find.text('Default'), findsOneWidget);
    expect(find.text('Delete'), findsOneWidget);
    // Dismiss menu.
    await tester.tapAt(const Offset(10, 10));
    await _settle(tester);

    // Tap "+ New list" button opens the create dialog.
    await tester.tap(find.byKey(const ValueKey('shopping-new-list-button')));
    await _settle(tester);
    expect(find.byType(AlertDialog), findsOneWidget);
    await tester.tap(find.text('Cancel'));
    await _settle(tester);

    expect(tester.takeException(), isNull);
    await _close(tester, harness);
  });

  testWidgets('multi-column aisles render 2 cols at 1024px, 3 cols at 1280px, and 4 cols at 1920px', (tester) async {
    Future<void> seedFourAisles(AppDatabase db) async {
      await db.shoppingDao.insertItem(ShoppingListItemsCompanion.insert(
        id: 'i1',
        listId: 'list_default',
        name: '2 apples',
        shoppingCategoryId: const drift.Value('produce'),
      ));
      await db.shoppingDao.insertItem(ShoppingListItemsCompanion.insert(
        id: 'i2',
        listId: 'list_default',
        name: '1 gallon milk',
        shoppingCategoryId: const drift.Value('dairy'),
      ));
      await db.shoppingDao.insertItem(ShoppingListItemsCompanion.insert(
        id: 'i3',
        listId: 'list_default',
        name: '1 loaf sourdough',
        shoppingCategoryId: const drift.Value('bakery'),
      ));
      await db.shoppingDao.insertItem(ShoppingListItemsCompanion.insert(
        id: 'i4',
        listId: 'list_default',
        name: '1 lb chicken breast',
        shoppingCategoryId: const drift.Value('meat'),
      ));
    }

    // 1024px -> 2 columns + 248px aside.
    var harness = await _open(
      tester,
      size: const Size(1024, 900),
      fill: seedFourAisles,
    );
    expect(find.byKey(const ValueKey('shopping-aisle-column-0')), findsOneWidget);
    expect(find.byKey(const ValueKey('shopping-aisle-column-1')), findsOneWidget);
    expect(find.byKey(const ValueKey('shopping-aisle-column-2')), findsNothing);
    expect(tester.getSize(find.byKey(const ValueKey('shopping-aside'))).width, 248);
    expect(tester.takeException(), isNull);
    await _close(tester, harness);

    // 1280px -> 3 columns + 300px aside.
    harness = await _open(
      tester,
      size: const Size(1280, 900),
      fill: seedFourAisles,
    );
    expect(find.byKey(const ValueKey('shopping-aisle-column-0')), findsOneWidget);
    expect(find.byKey(const ValueKey('shopping-aisle-column-1')), findsOneWidget);
    expect(find.byKey(const ValueKey('shopping-aisle-column-2')), findsOneWidget);
    expect(find.byKey(const ValueKey('shopping-aisle-column-3')), findsNothing);
    expect(tester.getSize(find.byKey(const ValueKey('shopping-aside'))).width, 300);
    expect(tester.takeException(), isNull);
    await _close(tester, harness);

    // 1920px -> 4 columns + 420px aside.
    harness = await _open(
      tester,
      size: const Size(1920, 1080),
      fill: seedFourAisles,
    );
    expect(find.byKey(const ValueKey('shopping-aisle-column-0')), findsOneWidget);
    expect(find.byKey(const ValueKey('shopping-aisle-column-1')), findsOneWidget);
    expect(find.byKey(const ValueKey('shopping-aisle-column-2')), findsOneWidget);
    expect(find.byKey(const ValueKey('shopping-aisle-column-3')), findsOneWidget);
    expect(tester.getSize(find.byKey(const ValueKey('shopping-aside'))).width, 420);
    expect(tester.takeException(), isNull);
    await _close(tester, harness);
  });

  testWidgets('narrow desktop pane (<640px) collapses the aside cleanly', (tester) async {
    tester.view.physicalSize = const Size(1024, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    SharedPreferences.setMockInitialValues({});
    CollabService.instance.resetForTesting();

    final db = (await tester.runAsync(() async {
      final db = AppDatabase.forTesting(NativeDatabase.memory());
      await db.select(db.shoppingLists).get();
      await db.shoppingDao.addLines(
        listId: 'list_default',
        lines: [ShoppingLine.typed('2 apples')],
      );
      return db;
    }))!;

    await tester.pumpWidget(
      ProviderScope(
        overrides: [databaseProvider.overrideWithValue(db)],
        child: MaterialApp(
          theme: AppTheme.lightTheme(AppColorTheme.values.first),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const Align(
            alignment: Alignment.topLeft,
            child: SizedBox(width: 580, height: 900, child: ShoppingScreen()),
          ),
        ),
      ),
    );
    await _settle(tester);

    expect(find.byKey(const ValueKey('shopping-aside')), findsNothing);
    expect(find.byKey(const ValueKey('shopping-aisle-column-0')), findsOneWidget);
    expect(find.text('2 apples'), findsOneWidget);
    expect(tester.takeException(), isNull);

    await tester.pumpWidget(const SizedBox());
    await _settle(tester, rounds: 3);
    await tester.runAsync(
      () => db.close().timeout(const Duration(seconds: 2), onTimeout: () {}),
    );
  });

  testWidgets('hovering and focusing a recipe in the aside highlights its items, and item hover highlights its recipe', (tester) async {
    final today = DateTime.now();
    final harness = await _open(
      tester,
      size: const Size(1280, 900),
      fill: (db) async {
        await db.into(db.cookbooks).insert(
              CookbooksCompanion.insert(id: 'book1', name: 'Dinner'),
            );
        await db.into(db.recipes).insert(
              RecipesCompanion.insert(
                id: 'rec_pasta',
                cookbookId: 'book1',
                title: 'Garlic Pasta (Quick)',
              ),
            );
        await db.into(db.recipes).insert(
              RecipesCompanion.insert(
                id: 'rec_soup',
                cookbookId: 'book1',
                title: 'Tomato Soup',
              ),
            );
        await db.mealPlanDao.insertMealPlan(
          MealPlansCompanion.insert(
            id: 'mp1',
            date: DateTime(today.year, today.month, today.day),
            mealType: const drift.Value('dinner'),
            recipeId: const drift.Value('rec_pasta'),
          ),
        );
        await db.shoppingDao.addLines(
          listId: 'list_default',
          recipeId: 'rec_pasta',
          recipeName: 'Garlic Pasta (Quick)',
          lines: [
            const ShoppingLine(
              name: 'spaghetti',
              amounts: [(amount: '1', unit: 'lb')],
              categoryId: 'grainsAndPasta',
            ),
            const ShoppingLine(
              name: 'garlic',
              amounts: [(amount: '4', unit: 'cloves')],
              categoryId: 'produce',
            ),
          ],
        );
        await db.shoppingDao.addLines(
          listId: 'list_default',
          recipeId: 'rec_soup',
          recipeName: 'Tomato Soup',
          lines: [
            const ShoppingLine(
              name: 'garlic',
              amounts: [(amount: '2', unit: 'cloves')],
              categoryId: 'produce',
            ),
            const ShoppingLine(
              name: 'crushed tomatoes',
              amounts: [(amount: '1', unit: 'can')],
              categoryId: 'cannedGoods',
            ),
          ],
        );
      },
    );

    final ctx = tester.element(find.byType(ShoppingScreen));
    final highlightColor = ctx.appColors.selectedFill;

    // Aside lists both recipes, planned slot, and source labels ("2 recipes" on garlic).
    expect(find.text('What it is for'), findsOneWidget);
    expect(find.text('Point at a recipe to see its items.'), findsOneWidget);
    expect(find.text('Today, Dinner'), findsOneWidget);
    expect(find.text('Not in the plan'), findsOneWidget);
    expect(find.text('2 recipes'), findsOneWidget);
    expect(find.text('Garlic Pasta'), findsWidgets);

    final items = await tester.runAsync(
      () => harness.db.shoppingDao.getItemsForList('list_default'),
    );
    final spaghetti = items!.firstWhere((i) => i.name.contains('spaghetti'));
    final garlic = items.firstWhere((i) => i.name.contains('garlic'));
    final tomatoes = items.firstWhere((i) => i.name.contains('tomatoes'));

    final pastaAside = find.byKey(const ValueKey('shopping-aside-recipe-rec_pasta'));
    final spaghettiRow = find.byKey(ValueKey('shopping-item-${spaghetti.id}'));
    final garlicRow = find.byKey(ValueKey('shopping-item-${garlic.id}'));
    final tomatoesRow = find.byKey(ValueKey('shopping-item-${tomatoes.id}'));

    // Hover over Garlic Pasta in aside -> spaghetti & garlic highlight; tomatoes does not.
    final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    await mouse.addPointer(location: Offset.zero);
    addTearDown(mouse.removePointer);

    await mouse.moveTo(tester.getCenter(pastaAside));
    await tester.pump(const Duration(milliseconds: 200));

    expect(_animatedContainerColor(tester, spaghettiRow), highlightColor);
    expect(_animatedContainerColor(tester, garlicRow), highlightColor);
    expect(_animatedContainerColor(tester, tomatoesRow), Colors.transparent);

    // Move mouse onto tomatoes item -> Tomato Soup highlights in aside, Garlic Pasta does not.
    final soupAside = find.byKey(const ValueKey('shopping-aside-recipe-rec_soup'));
    await mouse.moveTo(tester.getCenter(tomatoesRow));
    await tester.pump(const Duration(milliseconds: 200));

    expect(_animatedContainerColor(tester, soupAside), highlightColor);
    expect(_animatedContainerColor(tester, pastaAside), Colors.transparent);

    // Move mouse away, then keyboard-focus Tomato Soup in aside -> tomatoes & garlic highlight.
    await mouse.moveTo(const Offset(5, 5));
    await tester.pump(const Duration(milliseconds: 200));

    final soupFocusNode = Focus.of(
      tester.element(
        find.descendant(of: soupAside, matching: find.text('Tomato Soup')),
      ),
    );
    soupFocusNode.requestFocus();
    await tester.pump(const Duration(milliseconds: 200));

    expect(_animatedContainerColor(tester, tomatoesRow), highlightColor);
    expect(_animatedContainerColor(tester, garlicRow), highlightColor);
    expect(_animatedContainerColor(tester, spaghettiRow), Colors.transparent);

    // Clicking a recipe in the aside navigates to /recipe/<id>.
    await tester.tap(pastaAside);
    await _settle(tester);
    expect(harness.navigatedRoutes, contains('/recipe/rec_pasta'));
    expect(find.text('RecipePage:rec_pasta'), findsOneWidget);

    // Pop back to shopping, wait for pop transition to complete, then click "Change the plan" -> navigates to /planner.
    harness.router.pop();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 600));
    await _settle(tester);
    await tester.tap(find.byKey(const ValueKey('shopping-change-plan')));
    await _settle(tester);
    expect(harness.navigatedRoutes, contains('/planner'));
    expect(find.text('PlannerPage'), findsOneWidget);

    expect(tester.takeException(), isNull);
    await _close(tester, harness);
  });

  testWidgets('aside shows empty state when items have no recipes', (tester) async {
    final harness = await _open(
      tester,
      size: const Size(1280, 900),
      fill: (db) async {
        await db.shoppingDao.addLines(
          listId: 'list_default',
          lines: [ShoppingLine.typed('paper towels')],
        );
      },
    );

    expect(find.text('What it is for'), findsOneWidget);
    expect(
      find.text('Items you add from recipes will appear here.'),
      findsOneWidget,
    );
    expect(find.byKey(const ValueKey('shopping-change-plan')), findsOneWidget);
    expect(tester.takeException(), isNull);
    await _close(tester, harness);
  });

  testWidgets('keyboard navigation, Space check, Del with Undo snackbar, and In the basket section', (tester) async {
    final harness = await _open(
      tester,
      size: const Size(1280, 900),
      fill: (db) async {
        await db.shoppingDao.insertItem(ShoppingListItemsCompanion.insert(
          id: 'item_a',
          listId: 'list_default',
          name: '2 apples',
          shoppingCategoryId: const drift.Value('produce'),
          sortOrder: const drift.Value(0),
        ));
        await db.shoppingDao.insertItem(ShoppingListItemsCompanion.insert(
          id: 'item_b',
          listId: 'list_default',
          name: '1 bunch carrots',
          shoppingCategoryId: const drift.Value('produce'),
          sortOrder: const drift.Value(1),
        ));
        await db.shoppingDao.insertItem(ShoppingListItemsCompanion.insert(
          id: 'item_done',
          listId: 'list_default',
          name: '1 loaf bread',
          shoppingCategoryId: const drift.Value('bakery'),
          isChecked: const drift.Value(true),
          sortOrder: const drift.Value(2),
        ));
      },
    );

    // Checked items appear in "In the basket" with Put away in the pantry.
    expect(find.text('In the basket'), findsOneWidget);
    expect(find.byKey(const ValueKey('shopping-put-away')), findsOneWidget);
    expect(find.byKey(const ValueKey('shopping-clear-checked')), findsOneWidget);

    // Tap first item to focus list (wait past double-tap timeout), then press Space to check it off.
    await tester.tap(find.byKey(const ValueKey('shopping-item-item_a')));
    await _settle(tester, rounds: 5);
    await tester.sendKeyEvent(LogicalKeyboardKey.space);
    await _settle(tester, rounds: 2);

    var rowA = await tester.runAsync(
      () => (harness.db.select(harness.db.shoppingListItems)
            ..where((t) => t.id.equals('item_a')))
          .getSingle(),
    );
    expect(rowA!.isChecked, isTrue);

    // Arrow down to item_b and press Delete -> item deleted, Undo snackbar shown.
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
    await _settle(tester, rounds: 2);
    await tester.sendKeyEvent(LogicalKeyboardKey.delete);
    await _settle(tester, rounds: 3);

    var remaining = await tester.runAsync(
      () => harness.db.shoppingDao.getItemsForList('list_default'),
    );
    expect(remaining!.any((i) => i.id == 'item_b'), isFalse);
    expect(find.text('Item removed'), findsOneWidget);
    expect(find.text('Undo'), findsOneWidget);

    // Tap Undo within 6 seconds -> item_b is restored.
    await tester.tap(find.text('Undo'));
    await _settle(tester, rounds: 3);
    remaining = await tester.runAsync(
      () => harness.db.shoppingDao.getItemsForList('list_default'),
    );
    expect(remaining!.any((i) => i.id == 'item_b'), isTrue);

    AppSnackbar.dismiss(tester.element(find.byType(ShoppingScreen)));
    expect(tester.takeException(), isNull);
    await _close(tester, harness, drainSnackbars: true);
  });

  testWidgets('read-only shared list disables adding, editing, checking, and deleting', (tester) async {
    final harness = await _open(
      tester,
      size: const Size(1280, 900),
      fill: (db) async {
        await db.shoppingDao.insertItem(ShoppingListItemsCompanion.insert(
          id: 'ro_item',
          listId: 'list_default',
          name: '2 cups oats',
          shoppingCategoryId: const drift.Value('breakfastCereal'),
        ));
        await CollabService.instance.markCollab('list_default', 'read');
      },
    );

    // Quick add input is hidden on read-only shared list.
    expect(find.byKey(const ValueKey('shopping-quick-add-field')), findsNothing);
    expect(find.textContaining('view only'), findsOneWidget);

    // Tapping item + Space or Delete does not modify DB.
    await tester.tap(find.byKey(const ValueKey('shopping-item-ro_item')));
    await _settle(tester, rounds: 2);
    await tester.sendKeyEvent(LogicalKeyboardKey.space);
    await tester.sendKeyEvent(LogicalKeyboardKey.delete);
    await _settle(tester, rounds: 3);

    final rows = await tester.runAsync(
      () => harness.db.shoppingDao.getItemsForList('list_default'),
    );
    expect(rows, hasLength(1));
    expect(rows!.single.isChecked, isFalse);

    expect(tester.takeException(), isNull);
    await _close(tester, harness);
  });

  testWidgets('Print button triggers print hook and buildShoppingListPdf creates valid PDF bytes', (tester) async {
    String? printedName;
    int? printedCount;
    debugShoppingPrintHook = (name, items) async {
      printedName = name;
      printedCount = items.length;
    };

    final harness = await _open(
      tester,
      size: const Size(1280, 900),
      fill: (db) async {
        await db.shoppingDao.insertItem(ShoppingListItemsCompanion.insert(
          id: 'p1',
          listId: 'list_default',
          name: '3 tomatoes',
          shoppingCategoryId: const drift.Value('produce'),
        ));
        await db.shoppingDao.insertItem(ShoppingListItemsCompanion.insert(
          id: 'p2',
          listId: 'list_default',
          name: '1 carton eggs',
          shoppingCategoryId: const drift.Value('dairy'),
          isChecked: const drift.Value(true),
        ));
      },
    );

    await tester.tap(find.byKey(const ValueKey('shopping-print-button')));
    await _settle(tester, rounds: 2);
    expect(printedName, isNotNull);
    expect(printedCount, 2);

    // Also verify buildShoppingListPdf produces real PDF bytes.
    final items = await tester.runAsync(
      () => harness.db.shoppingDao.getItemsForList('list_default'),
    );
    final categories = await tester.runAsync(
      () => harness.db.shoppingDao.getAllShoppingCategories(),
    );
    final l10n = lookupAppLocalizations(const Locale('en'));
    final bytes = await tester.runAsync(() async {
      final doc = await buildShoppingListPdf(
        listName: 'Groceries',
        items: items!,
        categories: categories!,
        userMappings: const {},
        l10n: l10n,
      );
      return doc.save();
    });
    expect(bytes, isNotNull);
    expect(bytes!.length, greaterThan(500));
    // PDF header "%PDF-"
    expect(String.fromCharCodes(bytes.take(5)), '%PDF-');

    expect(tester.takeException(), isNull);
    await _close(tester, harness);
  });

  testWidgets('phone view (<900px) stays unchanged with mobile layout', (tester) async {
    final harness = await _open(
      tester,
      size: const Size(560, 900),
      fill: (db) async {
        await db.shoppingDao.addLines(
          listId: 'list_default',
          lines: [ShoppingLine.typed('2 apples')],
        );
      },
    );

    // Desktop-only elements are NOT shown on phone.
    expect(find.byKey(const ValueKey('shopping-aside')), findsNothing);
    expect(find.byKey(const ValueKey('shopping-print-button')), findsNothing);
    expect(find.byKey(const ValueKey('shopping-tab-list_default')), findsNothing);
    expect(find.byKey(const ValueKey('shopping-aisle-column-0')), findsNothing);

    // Phone layout elements are intact.
    expect(find.textContaining('2 apples', findRichText: true), findsOneWidget);
    expect(find.text('By section'), findsOneWidget);
    expect(find.text('By recipe'), findsOneWidget);
    expect(tester.takeException(), isNull);
    await _close(tester, harness);
  });

  testWidgets(
      'German locale at 1024/1280/1920px renders cleanly with localized appetizer/dessert slots, live todayProvider, and Kitchen Table surfaces',
      (tester) async {
    final fixedToday = DateTime(2026, 3, 7); // Day before US spring DST transition.
    final l10nDe = lookupAppLocalizations(const Locale('de'));

    Future<void> seedGerman(AppDatabase db) async {
      await db.into(db.cookbooks).insert(
            CookbooksCompanion.insert(id: 'book_de', name: 'Familienkueche'),
          );
      await db.into(db.recipes).insert(
            RecipesCompanion.insert(
              id: 'rec_dessert',
              cookbookId: 'book_de',
              title: 'Apfelstrudel mit Vanillesosse',
            ),
          );
      await db.into(db.recipes).insert(
            RecipesCompanion.insert(
              id: 'rec_app',
              cookbookId: 'book_de',
              title: 'Knoblauchbrot aus dem Ofen',
            ),
          );
      await db.mealPlanDao.insertMealPlan(
        MealPlansCompanion.insert(
          id: 'mp_dessert',
          date: fixedToday,
          mealType: const drift.Value('dessert'),
          recipeId: const drift.Value('rec_dessert'),
        ),
      );
      await db.mealPlanDao.insertMealPlan(
        MealPlansCompanion.insert(
          id: 'mp_app',
          date: DateTime(2026, 3, 8),
          mealType: const drift.Value('appetizer'),
          recipeId: const drift.Value('rec_app'),
        ),
      );
      await db.shoppingDao.addLines(
        listId: 'list_default',
        recipeId: 'rec_dessert',
        recipeName: 'Apfelstrudel mit Vanillesosse',
        lines: [
          const ShoppingLine(
            name: 'Aepfel',
            amounts: [(amount: '4', unit: '')],
            categoryId: 'produce',
          ),
        ],
      );
      await db.shoppingDao.addLines(
        listId: 'list_default',
        recipeId: 'rec_app',
        recipeName: 'Knoblauchbrot aus dem Ofen',
        lines: [
          const ShoppingLine(
            name: 'Baguette',
            amounts: [(amount: '1', unit: '')],
            categoryId: 'bakery',
          ),
        ],
      );
    }

    for (final size in const [
      Size(1024, 900),
      Size(1280, 900),
      Size(1920, 1080),
    ]) {
      final harness = await _open(
        tester,
        size: size,
        locale: const Locale('de'),
        today: fixedToday,
        fill: seedGerman,
      );

      final scaffold = tester.widget<Scaffold>(
        find.byKey(const ValueKey('shopping-desktop-scaffold')),
      );
      final ctx = tester.element(
        find.byKey(const ValueKey('shopping-desktop-scaffold')),
      );
      expect(scaffold.backgroundColor, ctx.appColors.desktopPage);

      // Localized appetizer and dessert meal types appear with Today / Tomorrow.
      expect(
        find.text('${l10nDe.today}, ${l10nDe.mealTypeDessert}'),
        findsOneWidget,
      );
      expect(
        find.text('${l10nDe.dateTomorrow}, ${l10nDe.mealTypeAppetizer}'),
        findsOneWidget,
      );
      expect(tester.takeException(), isNull);
      await _close(tester, harness);
    }
  });

  testWidgets('dark mode renders cleanly with Kitchen Table desktopPage and desktopRaised dropdown surfaces', (tester) async {
    final harness = await _open(
      tester,
      size: const Size(1280, 900),
      dark: true,
      fill: (db) async {
        await db.shoppingDao.addLines(
          listId: 'list_default',
          lines: [
            ShoppingLine.typed('2 apples'),
            ShoppingLine.typed('1 gallon milk'),
          ],
        );
      },
    );

    final scaffold = tester.widget<Scaffold>(
      find.byKey(const ValueKey('shopping-desktop-scaffold')),
    );
    final ctx = tester.element(
      find.byKey(const ValueKey('shopping-desktop-scaffold')),
    );
    expect(scaffold.backgroundColor, ctx.appColors.desktopPage);

    // Typing into Quick Add opens the autocomplete dropdown on desktopRaised.
    await tester.tap(find.byKey(const ValueKey('shopping-quick-add-field')));
    await tester.enterText(
      find.byKey(const ValueKey('shopping-quick-add-field')),
      'tom',
    );
    await _settle(tester, rounds: 3);

    final dropdownFinder = find.byKey(const ValueKey('shopping-quick-add-dropdown'));
    expect(dropdownFinder, findsOneWidget);
    final dropdown = tester.widget<Material>(dropdownFinder);
    expect(dropdown.color, ctx.appColors.desktopRaised);
    expect(tester.takeException(), isNull);

    await _close(tester, harness);
  });

  testWidgets('shared read and check lists hide Rename from tab menu, block _renameList on downgrade, and enforce check/add/delete guards', (tester) async {
    final harness = await _open(
      tester,
      size: const Size(1280, 900),
      fill: (db) async {
        await db.shoppingDao.insertList(
          ShoppingListsCompanion.insert(id: 'shared_read', name: 'Read List'),
        );
        await db.shoppingDao.insertList(
          ShoppingListsCompanion.insert(id: 'shared_check', name: 'Check List'),
        );
        await db.shoppingDao.insertItem(ShoppingListItemsCompanion.insert(
          id: 'chk_item',
          listId: 'shared_check',
          name: '1 carton eggs',
          shoppingCategoryId: const drift.Value('dairy'),
        ));
        await db.shoppingDao.insertItem(ShoppingListItemsCompanion.insert(
          id: 'ro_item',
          listId: 'shared_read',
          name: '2 lemons',
          shoppingCategoryId: const drift.Value('produce'),
        ));
        await CollabService.instance.markCollab('shared_read', 'read');
        await CollabService.instance.markCollab('shared_check', 'check');
      },
    );

    // Right-click on read-only tab omits Rename.
    Future<void> rightClickTab(String listId) async {
      final tab = find.byKey(ValueKey('shopping-tab-$listId'));
      final gesture = await tester.startGesture(
        tester.getCenter(tab),
        kind: PointerDeviceKind.mouse,
        buttons: kSecondaryMouseButton,
      );
      await gesture.up();
      await _settle(tester, rounds: 2);
    }

    await rightClickTab('shared_read');
    expect(find.text('Rename'), findsNothing);
    expect(find.text('Default'), findsOneWidget);
    await tester.tapAt(const Offset(10, 10));
    await _settle(tester, rounds: 2);

    // Right-click on check-only tab also omits Rename.
    await rightClickTab('shared_check');
    expect(find.text('Rename'), findsNothing);
    expect(find.text('Default'), findsOneWidget);
    await tester.tapAt(const Offset(10, 10));
    await _settle(tester, rounds: 2);

    // Switch to check-only list: quick-add is hidden, Space checks off item,
    // Enter does not open edit dialog, and Delete does not delete item.
    await tester.tap(find.byKey(const ValueKey('shopping-tab-shared_check')));
    await _settle(tester);
    expect(find.byKey(const ValueKey('shopping-quick-add-field')), findsNothing);

    await tester.tap(find.byKey(const ValueKey('shopping-item-chk_item')));
    await _settle(tester, rounds: 4);
    await tester.sendKeyEvent(LogicalKeyboardKey.space);
    await _settle(tester, rounds: 2);
    var chkRow = await tester.runAsync(
      () => (harness.db.select(harness.db.shoppingListItems)
            ..where((t) => t.id.equals('chk_item')))
          .getSingle(),
    );
    expect(chkRow!.isChecked, isTrue);

    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await _settle(tester, rounds: 2);
    expect(find.byType(AlertDialog), findsNothing);

    await tester.sendKeyEvent(LogicalKeyboardKey.delete);
    await _settle(tester, rounds: 2);
    final checkRows = await tester.runAsync(
      () => harness.db.shoppingDao.getItemsForList('shared_check'),
    );
    expect(checkRows, hasLength(1));

    // Downgrade guard on _renameList: open Rename on editable default list,
    // then downgrade permission to 'read' before tapping Save -> DB name stays unchanged.
    await rightClickTab('list_default');
    expect(find.text('Rename'), findsOneWidget);
    await tester.tap(find.text('Rename'));
    await _settle(tester, rounds: 2);
    expect(find.byType(AlertDialog), findsOneWidget);

    await tester.enterText(
      find.descendant(of: find.byType(AlertDialog), matching: find.byType(TextField)),
      'Blocked Rename',
    );
    await tester.runAsync(() => CollabService.instance.markCollab('list_default', 'read'));
    await tester.tap(find.text('Save'));
    await _settle(tester, rounds: 3);

    final defaultList = await tester.runAsync(
      () => (harness.db.select(harness.db.shoppingLists)
            ..where((t) => t.id.equals('list_default')))
          .getSingle(),
    );
    expect(defaultList!.name, isNot('Blocked Rename'));

    AppSnackbar.dismiss(tester.element(find.byType(ShoppingScreen)));
    expect(tester.takeException(), isNull);
    await _close(tester, harness, drainSnackbars: true);
  });

  testWidgets('Ctrl+Z keyboard undo restores deleted item, blocks restore after read-only downgrade, and ignores modified shortcuts', (tester) async {
    debugDefaultTargetPlatformOverride = TargetPlatform.windows;
    addTearDown(() => debugDefaultTargetPlatformOverride = null);

    final harness = await _open(
      tester,
      size: const Size(1280, 900),
      fill: (db) async {
        await db.shoppingDao.insertItem(ShoppingListItemsCompanion.insert(
          id: 'u1',
          listId: 'list_default',
          name: '2 apples',
          shoppingCategoryId: const drift.Value('produce'),
          sortOrder: const drift.Value(0),
        ));
        await db.shoppingDao.insertItem(ShoppingListItemsCompanion.insert(
          id: 'u2',
          listId: 'list_default',
          name: '3 carrots',
          shoppingCategoryId: const drift.Value('produce'),
          sortOrder: const drift.Value(1),
        ));
      },
    );

    // Focus first item (u1).
    await tester.tap(find.byKey(const ValueKey('shopping-item-u1')));
    await _settle(tester, rounds: 4);

    // Alt+ArrowDown and Ctrl+Delete are ignored (neither moves focus nor deletes u1).
    await tester.sendKeyDownEvent(LogicalKeyboardKey.altLeft);
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.altLeft);
    await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
    await tester.sendKeyEvent(LogicalKeyboardKey.delete);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
    await _settle(tester, rounds: 2);

    var remaining = await tester.runAsync(
      () => harness.db.shoppingDao.getItemsForList('list_default'),
    );
    expect(remaining, hasLength(2));

    // Plain Delete removes u1; Ctrl+Shift+Z is ignored; plain Ctrl+Z restores u1.
    await tester.sendKeyEvent(LogicalKeyboardKey.delete);
    await _settle(tester, rounds: 3);
    remaining = await tester.runAsync(
      () => harness.db.shoppingDao.getItemsForList('list_default'),
    );
    expect(remaining!.any((i) => i.id == 'u1'), isFalse);

    await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
    await tester.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
    await tester.sendKeyEvent(LogicalKeyboardKey.keyZ);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
    await _settle(tester, rounds: 2);
    remaining = await tester.runAsync(
      () => harness.db.shoppingDao.getItemsForList('list_default'),
    );
    expect(remaining!.any((i) => i.id == 'u1'), isFalse);

    await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
    await tester.sendKeyEvent(LogicalKeyboardKey.keyZ);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
    await _settle(tester, rounds: 3);
    remaining = await tester.runAsync(
      () => harness.db.shoppingDao.getItemsForList('list_default'),
    );
    expect(remaining!.any((i) => i.id == 'u1'), isTrue);

    // Delete u2, downgrade list to 'read', then Ctrl+Z must NOT restore u2.
    await tester.tap(find.byKey(const ValueKey('shopping-item-u2')));
    await _settle(tester, rounds: 4);
    await tester.sendKeyEvent(LogicalKeyboardKey.delete);
    await _settle(tester, rounds: 3);
    await tester.runAsync(() => CollabService.instance.markCollab('list_default', 'read'));

    await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
    await tester.sendKeyEvent(LogicalKeyboardKey.keyZ);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
    await _settle(tester, rounds: 3);
    remaining = await tester.runAsync(
      () => harness.db.shoppingDao.getItemsForList('list_default'),
    );
    expect(remaining!.any((i) => i.id == 'u2'), isFalse);

    AppSnackbar.dismiss(tester.element(find.byType(ShoppingScreen)));
    expect(tester.takeException(), isNull);
    await _close(tester, harness, drainSnackbars: true);
  });
}
