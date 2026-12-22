// Large text on a narrow phone: at 1.5 and 2.0 times the text size, 320 wide,
// nothing on the main pages may run out of its box.
import 'dart:io';

import 'package:drift/drift.dart' as drift;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:recipespellbook/data/app_enums.dart';
import 'package:recipespellbook/database/database.dart';
import 'package:recipespellbook/l10n/app_localizations.dart';
import 'package:recipespellbook/providers/database_provider.dart';
import 'package:recipespellbook/theme/app_theme.dart';
import 'package:recipespellbook/ui/screens/home/home_screen.dart';
import 'package:recipespellbook/ui/screens/planner/planner_screen.dart';
import 'package:recipespellbook/ui/screens/recipe/categories_browse_screen.dart';
import 'package:recipespellbook/ui/screens/recipe/recipe_list_screen.dart';
import 'package:recipespellbook/ui/screens/recipe/recipe_screen.dart';
import 'package:recipespellbook/ui/screens/search/search_screen.dart';
import 'package:recipespellbook/ui/screens/settings/settings_screen.dart';
import 'package:recipespellbook/ui/screens/shopping/shopping_screen.dart';
import 'package:recipespellbook/ui/shell/app_shell.dart';
import 'package:recipespellbook/ui/widgets/app_controls.dart';
import 'package:recipespellbook/ui/widgets/cooking_mode_screen.dart';
import 'package:recipespellbook/utils/text_scale.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// The test font is a square per letter, twice as wide as real text. Use the
/// font an Android phone draws with, from the Flutter that runs the test.
Future<void> _loadRoboto() async {
  final root = Platform.environment['FLUTTER_ROOT'];
  if (root == null) return;
  final loader = FontLoader('Roboto');
  for (final style in ['Regular', 'Medium', 'Bold']) {
    final file = File('$root/bin/cache/artifacts/material_fonts/roboto-${style.toLowerCase()}.ttf');
    if (file.existsSync()) loader.addFont(file.readAsBytes().then((b) => ByteData.sublistView(b)));
  }
  await loader.load();
  final icons = File('$root/bin/cache/artifacts/material_fonts/materialicons-regular.otf');
  if (icons.existsSync()) {
    await (FontLoader('MaterialIcons')..addFont(icons.readAsBytes().then((b) => ByteData.sublistView(b)))).load();
  }
  final serif = FontLoader('Fraunces')..addFont(rootBundle.load('assets/fonts/Fraunces-Variable.ttf'));
  await serif.load();
}

Future<void> _settle(WidgetTester tester, {int rounds = 5}) async {
  for (var i = 0; i < rounds; i++) {
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 5)));
    await tester.pump(const Duration(milliseconds: 200));
  }
}

void _fakePlatform() {
  final messenger = TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
  messenger.setMockMethodCallHandler(SystemChannels.platform, (_) async => null);
  for (final name in ['toggle', 'isEnabled']) {
    messenger.setMockMessageHandler(
      'dev.flutter.pigeon.wakelock_plus_platform_interface.WakelockPlusApi.$name',
      (_) async => const StandardMessageCodec().encodeMessage(<Object?>[false]),
    );
  }
}

Future<AppDatabase> _library() async {
  final db = AppDatabase.forTesting(NativeDatabase.memory());
  await db.select(db.cookbooks).get();
  final now = DateTime.now();
  final today = DateTime(now.year, now.month, now.day);
  for (var i = 0; i < 6; i++) {
    await db.into(db.recipes).insert(RecipesCompanion.insert(
          id: 'r$i',
          cookbookId: 'starter',
          title: i == 0 ? 'Slow roasted tomato and white bean stew' : 'Chicken pie $i',
          description: const drift.Value('A warm bowl for a cold evening, good for the freezer too.'),
          servings: const drift.Value('4'),
          prepTimeMinutes: const drift.Value(25),
          cookTimeMinutes: const drift.Value(95),
          courseId: const drift.Value('main'),
          categoryId: const drift.Value('soup'),
          rating: const drift.Value(4),
          isFavorite: const drift.Value(true),
          lastViewedAt: drift.Value(now),
          notes: const drift.Value('Better the next day.'),
          nutritionJson: const drift.Value('{"calories":500,"protein":20,"carbohydrates":60,"fat":10}'),
        ));
  }
  const names = ['white beans', 'roasted red peppers', 'extra virgin olive oil'];
  for (var i = 0; i < names.length; i++) {
    await db.into(db.ingredients).insert(IngredientsCompanion.insert(
        id: 'i$i', recipeId: 'r0', sortOrder: i, name: names[i], amount: const drift.Value('250'), unit: const drift.Value('g')));
    await db.into(db.shoppingListItems).insert(ShoppingListItemsCompanion.insert(
        id: 's$i', listId: 'list_default', name: names[i], quantity: const drift.Value('250'), unit: const drift.Value('g')));
  }
  const steps = ['Roast the tomatoes for 40 minutes until they are soft.', 'Stir in the beans and simmer.', 'Serve.'];
  for (var i = 0; i < steps.length; i++) {
    await db.into(db.steps).insert(StepsCompanion.insert(id: 'p$i', recipeId: 'r0', sortOrder: i, instruction: steps[i]));
  }
  for (final (type, recipe) in [('Breakfast', 'r1'), ('Lunch', null), ('Dinner', 'r0')]) {
    await db.into(db.mealPlans).insert(MealPlansCompanion.insert(
          id: 'm$type',
          date: today,
          mealType: drift.Value(type),
          recipeId: drift.Value(recipe),
          customMeal: drift.Value(recipe == null ? 'Leftovers from the weekend' : null),
        ));
  }
  return db;
}

/// Opens [page] and scrolls it to its end, and returns what overflowed.
Future<Set<String>> _overflows(WidgetTester tester, Widget page, double scale, Locale locale,
    {Map<String, Object> prefs = const {}, bool shell = false, Future<void> Function(WidgetTester)? then}) async {
  tester.view.physicalSize = const Size(320, 640);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  SharedPreferences.setMockInitialValues(prefs);
  _fakePlatform();
  await tester.runAsync(_loadRoboto);
  final found = <String>{};
  final report = FlutterError.onError;
  FlutterError.onError = (details) {
    final text = details.toString();
    if (!text.contains('overflowed')) return report?.call(details);
    final where = RegExp(r'(\w+):file:///\S+/(lib/\S+)').firstMatch(text);
    final by = RegExp(r'overflowed by (.*)\.').firstMatch(text)?.group(1);
    found.add('${where?.group(1)} ${where?.group(2)} by $by');
  };
  final db = (await tester.runAsync(_library))!;
  final router = GoRouter(routes: [
    if (shell)
      ShellRoute(
        builder: (_, _, child) => AppShell(child: child),
        routes: [GoRoute(path: '/', builder: (_, _) => page)],
      )
    else
      GoRoute(path: '/', builder: (_, _) => page),
  ]);
  await tester.pumpWidget(ProviderScope(
    overrides: [databaseProvider.overrideWithValue(db)],
    child: MaterialApp.router(
      routerConfig: router,
      locale: locale,
      theme: AppTheme.lightTheme(AppColorTheme.values.first),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context).copyWith(textScaler: AppTextScaler(TextScaler.noScaling, scale)),
        child: child!,
      ),
    ),
  ));
  await _settle(tester);
  await then?.call(tester);
  for (final list in find.byType(Scrollable).evaluate().toList()) {
    if (!list.mounted) continue;
    final state = (list as StatefulElement).state as ScrollableState;
    if (!state.mounted || state.position.axis != Axis.vertical) continue;
    for (var i = 0; i < 12 && state.mounted && state.position.extentAfter > 0; i++) {
      state.position.jumpTo((state.position.pixels + 400).clamp(0, state.position.maxScrollExtent));
      await tester.pump(const Duration(milliseconds: 50));
    }
  }
  await _settle(tester, rounds: 2);
  FlutterError.onError = report;
  await tester.pumpWidget(const SizedBox());
  await _settle(tester);
  router.dispose();
  await tester.runAsync(() => db.close().timeout(const Duration(seconds: 2), onTimeout: () {}));
  return found;
}

void main() {
  drift.driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  final pages = <String, ({Widget page, Map<String, Object> prefs, bool shell, Future<void> Function(WidgetTester)? then})>{
    'Home': (page: const HomeScreen(), prefs: {}, shell: true, then: null),
    'the recipe list': (page: const RecipeListScreen(cookbookId: 'starter', title: 'Family cookbook', showAllRecipes: true), prefs: {}, shell: false, then: null),
    'Browse': (page: const CategoriesBrowseScreen(mode: BrowseMode.categories), prefs: {}, shell: false, then: null),
    'search': (page: const SearchScreen(initialQuery: 'chicken'), prefs: {}, shell: false, then: null),
    'the recipe page': (page: const RecipeScreen(recipeId: 'r0'), prefs: {}, shell: false, then: null),
    'the planner day': (page: const PlannerScreen(), prefs: {'plannerViewMode': 'day'}, shell: true, then: null),
    'the planner week': (page: const PlannerScreen(), prefs: {'plannerViewMode': 'week'}, shell: true, then: null),
    'the planner month': (page: const PlannerScreen(), prefs: {'plannerViewMode': 'month'}, shell: true, then: null),
    'adding a meal': (
      page: const PlannerScreen(),
      prefs: {},
      shell: true,
      then: (tester) async {
        await tester.tap(find.byType(AccentFab));
        await _settle(tester);
      },
    ),
    'editing a meal': (
      page: const PlannerScreen(),
      prefs: {},
      shell: true,
      then: (tester) async {
        await tester.tap(find.text('Chicken pie 1').first);
        await _settle(tester);
      },
    ),
    'the recipe filters': (
      page: const RecipeListScreen(cookbookId: 'starter', title: 'Family cookbook', showAllRecipes: true),
      prefs: {},
      shell: false,
      then: (tester) async {
        await tester.tap(find.byIcon(Icons.tune_rounded).first);
        await _settle(tester);
      },
    ),
    'shopping': (page: const ShoppingScreen(), prefs: {}, shell: true, then: null),
    'settings': (page: const SettingsScreen(), prefs: {}, shell: true, then: null),
    for (final group in SettingsGroup.values)
      'settings, ${group.name}': (page: SettingsScreen(group: group), prefs: {}, shell: false, then: null),
    'cooking mode': (page: const CookingModeScreen(recipeId: 'r0'), prefs: {}, shell: false, then: null),
  };
  for (final MapEntry(key: name, value: p) in pages.entries) {
    for (final (scale, locale) in [(1.5, const Locale('en')), (2.0, const Locale('en')), (2.0, const Locale('de'))]) {
      testWidgets('$name fits at $scale in ${locale.languageCode}', (tester) async {
        expect(await _overflows(tester, p.page, scale, locale, prefs: p.prefs, shell: p.shell, then: p.then), isEmpty);
      }, timeout: const Timeout(Duration(seconds: 60)));
    }
  }
}
