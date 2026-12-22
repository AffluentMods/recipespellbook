// The recipe page and cooking mode together: notes and units, ticks a screen
// reader can use, substitutes, the cooking log, photos, and timers that go on
// after cooking mode is left.
import 'package:drift/drift.dart' as drift;
import 'package:drift/native.dart';
import 'package:flutter/material.dart' hide Step;
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:recipespellbook/data/app_enums.dart';
import 'package:recipespellbook/data/ingredient_images.dart';
import 'package:recipespellbook/database/database.dart';
import 'package:recipespellbook/l10n/app_localizations.dart';
import 'package:recipespellbook/models/recipe_extras.dart';
import 'package:recipespellbook/providers/database_provider.dart';
import 'package:recipespellbook/router/router.dart' show rootNavigatorKey;
import 'package:recipespellbook/services/cooking_service.dart';
import 'package:recipespellbook/theme/app_theme.dart';
import 'package:recipespellbook/ui/screens/recipe/recipe_screen.dart';
import 'package:recipespellbook/ui/widgets/cooking_mode_screen.dart';
import 'package:recipespellbook/ui/widgets/cooking_timer_bar.dart';
import 'package:recipespellbook/ui/widgets/recipe_photo_gallery.dart';
import 'package:recipespellbook/utils/unit_conversion.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<void> _settle(WidgetTester tester, {int rounds = 6}) async {
  for (var i = 0; i < rounds; i++) {
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 5)));
    await tester.pump(const Duration(milliseconds: 150));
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

Future<AppDatabase> _db(WidgetTester tester, {String? extras}) async => (await tester.runAsync(() async {
      final db = AppDatabase.forTesting(NativeDatabase.memory());
      await db.into(db.cookbooks).insert(CookbooksCompanion.insert(id: 'c', name: 'C'));
      for (final (id, title) in [('r', 'Pie'), ('r2', 'Custard')]) {
        await db.into(db.recipes).insert(RecipesCompanion.insert(
              id: id,
              cookbookId: 'c',
              title: title,
              servings: const drift.Value('6'),
              extrasJson: drift.Value(id == 'r' ? extras : null),
            ));
        for (final (i, s) in ['Mix it.', 'Bake for 10 minutes.', 'Rest.'].indexed) {
          await db
              .into(db.steps)
              .insert(StepsCompanion.insert(id: '$id-s$i', recipeId: id, sortOrder: i, instruction: s));
        }
      }
      const ings = [
        ('Crust', null, null, '__header__'),
        ('butter', '4', 'oz', 'softened'),
        ('Filling', null, null, '__header__'),
        ('apples', '3', null, null),
        ('custard', '1', 'cup', null),
      ];
      for (final (i, (name, amount, unit, notes)) in ings.indexed) {
        await db.into(db.ingredients).insert(IngredientsCompanion.insert(
              id: 'i$i',
              recipeId: 'r',
              sortOrder: i,
              name: name,
              amount: drift.Value(amount),
              unit: drift.Value(unit),
              notes: drift.Value(notes),
            ));
      }
      await db.recipeDao.addIngredientRecipeLink('r', 'i4', 'r2');
      return db;
    }))!;

Future<ProviderContainer> _show(WidgetTester tester, AppDatabase db, {Widget? home, Size size = const Size(1280, 1400)}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  _fakePlatform();
  final container = ProviderContainer(overrides: [databaseProvider.overrideWithValue(db)]);
  addTearDown(container.dispose);
  await tester.pumpWidget(UncontrolledProviderScope(
    container: container,
    child: MaterialApp(
      navigatorKey: rootNavigatorKey,
      theme: AppTheme.lightTheme(AppColorTheme.values.first),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: CookingTimerFrame(child: home ?? const RecipeScreen(recipeId: 'r')),
    ),
  ));
  await _settle(tester, rounds: 10);
  return container;
}

Future<void> _close(WidgetTester tester, AppDatabase db) async {
  await tester.pump(const Duration(seconds: 5));
  await _settle(tester);
  await tester.pumpWidget(const SizedBox());
  await tester.pump(const Duration(seconds: 1));
  await tester.runAsync(() => db.close().timeout(const Duration(seconds: 2), onTimeout: () {}));
}

Finder _line(String text) => find.textContaining(text, findRichText: true);

void main() {
  drift.driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  setUp(() => SharedPreferences.setMockInitialValues({'auto_convert_units': false}));
  const timeout = Timeout(Duration(seconds: 120));

  testWidgets('notes show after the name and linked ingredients stay in their section', (tester) async {
    final db = await _db(tester);
    await _show(tester, db);
    expect(_line('butter (softened)'), findsOneWidget);
    final filling = tester.getTopLeft(find.text('Filling')).dy;
    expect(tester.getTopLeft(_line('apples').first).dy, greaterThan(filling));
    expect(tester.getTopLeft(_line('1 cup custard').first).dy, greaterThan(tester.getTopLeft(_line('apples').first).dy));
    expect(find.byTooltip('Fewer servings'), findsOneWidget);
    expect(find.byTooltip('More servings'), findsOneWidget);
    await _close(tester, db);
  }, timeout: timeout);

  testWidgets('every ingredient has its picture, which a screen reader leaves out', (tester) async {
    final handle = tester.ensureSemantics();
    final db = await _db(tester);
    await _show(tester, db);
    final butter = IngredientImages.getEmoji('butter');
    expect(find.text(butter), findsOneWidget);
    expect(find.text(IngredientImages.getEmoji('apples')), findsOneWidget);
    expect(find.bySemanticsLabel(RegExp(butter)), findsNothing);
    await _close(tester, db);
    handle.dispose();
  });

  testWidgets('ticks are labelled checkboxes and the whole row is the target', (tester) async {
    final handle = tester.ensureSemantics();
    final db = await _db(tester);
    await _show(tester, db);
    final butter = _line('butter (softened)').first;
    expect(tester.getSemantics(butter), containsSemantics(hasCheckedState: true, isChecked: false, hasTapAction: true));
    expect(tester.getSemantics(butter).label, contains('butter (softened)'));
    await tester.tap(butter);
    await _settle(tester, rounds: 2);
    // The only one of its section, so the section folds; it stays ticked.
    expect(tester.takeException(), isNull);

    final step = find.bySemanticsLabel('Step 1');
    expect(tester.getSemantics(step), containsSemantics(hasCheckedState: true, isChecked: false));
    await tester.tap(_line('Mix it.').first);
    await _settle(tester, rounds: 2);
    expect(tester.getSemantics(find.bySemanticsLabel('Step 1')), containsSemantics(isChecked: true));
    handle.dispose();
    await _close(tester, db);
  }, timeout: timeout);

  testWidgets('a long press on an ingredient opens its substitutes', (tester) async {
    final db = await _db(tester);
    await _show(tester, db, size: const Size(800, 1400));
    await tester.longPress(_line('butter (softened)').first);
    await _settle(tester);
    expect(find.byType(DraggableScrollableSheet), findsOneWidget);
    expect(tester.takeException(), isNull);
    await _close(tester, db);
  }, timeout: timeout);

  testWidgets('"I cooked this" adds to the log, which can be edited and emptied', (tester) async {
    final db = await _db(tester, extras: '{"cookLog":[{"id":"a","at":"2025-05-03T12:00:00.000Z"}]}');
    await _show(tester, db);
    expect(find.text('Cooked once, on May 3, 2025'), findsOneWidget);
    await tester.tap(find.text('I cooked this'));
    await _settle(tester);
    await tester.enterText(find.byType(TextField), 'Less sugar');
    await tester.tap(find.text('Save'));
    await _settle(tester, rounds: 10);
    expect(find.textContaining('Cooked 2 times, last on'), findsOneWidget);

    await tester.tap(find.textContaining('Cooked 2 times'));
    await _settle(tester);
    expect(find.text('Less sugar'), findsOneWidget);
    // Newest first: delete the one just added.
    await tester.tap(find.byTooltip('Delete').first);
    await _settle(tester);
    await tester.tap(find.widgetWithText(FilledButton, 'Delete'));
    await _settle(tester, rounds: 10);
    expect(find.text('Less sugar'), findsNothing);
    expect(find.text('Cooked once, on May 3, 2025'), findsOneWidget);
    await _close(tester, db);
  }, timeout: timeout);

  testWidgets('more photos are swiped through and open full screen, the video has a line', (tester) async {
    final db = await _db(tester,
        extras: '{"videoUrl":"https://www.youtube.com/watch?v=a","photos":'
            '[{"id":"a","serverPath":"u/a.jpg"},{"id":"b","serverPath":"u/b.jpg"}]}');
    await _show(tester, db, size: const Size(390, 844));
    expect(find.text('Watch the video on youtube.com'), findsOneWidget);
    final pager = find.byType(RecipePhotoPager);
    expect(pager, findsOneWidget);
    await tester.drag(pager, const Offset(-350, 0));
    await _settle(tester);
    await tester.tap(pager);
    await _settle(tester);
    expect(find.text('2 / 2'), findsOneWidget);
    await tester.tap(find.byTooltip('Close'));
    await _settle(tester);
    expect(find.text('2 / 2'), findsNothing);
    await _close(tester, db);
  }, timeout: timeout);

  testWidgets('units and servings go along into cooking mode', (tester) async {
    final db = await _db(tester);
    await _show(
      tester,
      db,
      home: const Scaffold(body: SizedBox()),
    );
    launchCookingMode(rootNavigatorKey.currentContext!, 'r',
        scaleFactor: 0.6667, conversion: UnitConversion.toMetric);
    await _settle(tester, rounds: 10);
    expect(find.text('Step 1 / 3, Serves 4'), findsOneWidget);
    expect(find.textContaining('0.66'), findsNothing);
    await tester.tap(find.byTooltip('Ingredients'));
    await _settle(tester);
    expect(find.textContaining(RegExp(r'^7\d g butter \(softened\)$')), findsOneWidget);
    await _close(tester, db);
  }, timeout: timeout);

  testWidgets('a timer goes on after cooking mode is left, and the bar leads back', (tester) async {
    final db = await _db(tester);
    final container = await _show(tester, db);
    final service = container.read(cookingServiceProvider);

    launchCookingMode(rootNavigatorKey.currentContext!, 'r', startAtStepId: 'r-s1', startTimerSeconds: 600);
    await _settle(tester, rounds: 10);
    expect(service.onScreen, isTrue);
    expect(find.byTooltip('Back to cooking'), findsNothing, reason: 'cooking mode shows it itself');
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await _settle(tester, rounds: 10);
    expect(find.byType(CookingModeScreen), findsNothing);
    expect(service.timers, hasLength(1));
    expect(find.byTooltip('Back to cooking'), findsOneWidget);
    expect(find.text('Pie, Step 2, 10 min'), findsOneWidget);

    // Back to the step it was left on.
    await tester.tap(find.byTooltip('Back to cooking'));
    await _settle(tester, rounds: 10);
    expect(find.text('Step 2 / 3'), findsOneWidget);
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await _settle(tester, rounds: 10);

    // A second recipe: both are there to switch between.
    launchCookingMode(rootNavigatorKey.currentContext!, 'r2');
    await _settle(tester, rounds: 10);
    expect(find.byType(ChoiceChip), findsNWidgets(2));
    expect(find.text('Step 1 / 3'), findsOneWidget);
    await tester.tap(find.widgetWithText(ChoiceChip, 'Pie'));
    await _settle(tester, rounds: 10);
    expect(find.text('Step 2 / 3'), findsOneWidget);
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await _settle(tester, rounds: 10);

    await tester.tap(find.byTooltip('Stop timer'));
    await _settle(tester, rounds: 2);
    expect(find.byTooltip('Back to cooking'), findsNothing);
    expect(service.timers, isEmpty);
    await _close(tester, db);
  }, timeout: timeout);

  testWidgets('a timer that runs out on another page says so', (tester) async {
    final db = await _db(tester);
    final container = await _show(tester, db, home: const Scaffold(body: Text('Planner')));
    container.read(cookingServiceProvider).startTimer(
        recipeId: 'r', recipeTitle: 'Pie', label: '1 sec', alertTitle: 'Timer Done!', seconds: 1);
    await tester.pump();
    expect(find.byTooltip('Back to cooking'), findsOneWidget);
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 1100)));
    await tester.pump(const Duration(seconds: 1));
    await _settle(tester);
    expect(find.textContaining('Timer done!'), findsOneWidget);
    expect(find.textContaining('Pie, 1 sec'), findsOneWidget);
    await tester.tap(find.text('OK'));
    await _settle(tester);
    await _close(tester, db);
  }, timeout: timeout);

  testWidgets('finishing puts it in the log, with a note if there is one', (tester) async {
    final db = await _db(tester);
    await _show(tester, db);
    launchCookingMode(rootNavigatorKey.currentContext!, 'r', startAtStepId: 'r-s2');
    await _settle(tester, rounds: 10);
    await tester.tap(find.byTooltip('Finish'));
    await _settle(tester);
    expect(find.text('Enjoy your meal'), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'Bake longer');
    await tester.tap(find.text('Save'));
    await _settle(tester, rounds: 12);
    expect(find.byType(CookingModeScreen), findsNothing);
    final recipe = await tester.runAsync(() => db.recipeDao.getRecipeById('r'));
    expect([for (final e in RecipeExtras.parse(recipe!.extrasJson).cookLog) e.note], ['Bake longer']);
    expect(find.textContaining('Cooked once, on'), findsOneWidget, reason: 'the page under it read it again');
    await _close(tester, db);
  }, timeout: timeout);
}
