// The cookbook form asks before it throws edits away, and "What are you
// craving?" forgets a category it no longer shows and goes back step by step.
import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:recipespellbook/database/database.dart';
import 'package:recipespellbook/l10n/app_localizations.dart';
import 'package:recipespellbook/providers/database_provider.dart';
import 'package:recipespellbook/providers/navigation_guard_provider.dart';
import 'package:recipespellbook/ui/screens/cookbooks/cookbook_edit_screen.dart';
import 'package:recipespellbook/ui/screens/craving/craving_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<void> _settle(WidgetTester tester) async {
  for (var i = 0; i < 5; i++) {
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 5)));
    await tester.pump(const Duration(milliseconds: 200));
  }
}

Future<(AppDatabase, ProviderContainer)> _open(WidgetTester tester, Widget page) async {
  tester.view.physicalSize = const Size(400, 900);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  SharedPreferences.setMockInitialValues({});
  final db = (await tester.runAsync(() async {
    final db = AppDatabase.forTesting(NativeDatabase.memory());
    await db.into(db.cookbooks).insert(CookbooksCompanion.insert(id: 'c', name: 'Sunday lunch'));
    await db.into(db.recipes).insert(RecipesCompanion.insert(
        id: 'r', cookbookId: 'c', title: 'Tomato soup', courseId: const Value('main'), categoryId: const Value('soup')));
    return db;
  }))!;
  final container = ProviderContainer(overrides: [databaseProvider.overrideWithValue(db)]);
  addTearDown(container.dispose);
  final router = GoRouter(routes: [
    GoRoute(path: '/', builder: (context, _) => TextButton(onPressed: () => context.push('/page'), child: const Text('open'))),
    GoRoute(path: '/page', builder: (_, _) => page),
  ]);
  addTearDown(router.dispose);
  await tester.pumpWidget(UncontrolledProviderScope(
    container: container,
    child: MaterialApp.router(
      routerConfig: router,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
    ),
  ));
  await tester.tap(find.text('open'));
  await _settle(tester);
  return (db, container);
}

Future<void> _close(WidgetTester tester, AppDatabase db) async {
  await tester.pumpWidget(const SizedBox());
  await _settle(tester);
  await tester.runAsync(() => db.close().timeout(const Duration(seconds: 2), onTimeout: () {}));
}

void main() {
  testWidgets('an untouched cookbook closes at once', (tester) async {
    final (db, _) = await _open(tester, const CookbookEditScreen(cookbookId: 'c'));
    expect(find.text('Sunday lunch'), findsOneWidget);
    await tester.binding.handlePopRoute();
    await _settle(tester);
    expect(find.text('open'), findsOneWidget);
    await _close(tester, db);
  });

  testWidgets('a changed cookbook asks first, for back and for the sidebar', (tester) async {
    final (db, container) = await _open(tester, const CookbookEditScreen(cookbookId: 'c'));
    await tester.enterText(find.byType(TextField).first, 'Weekend');
    await tester.binding.handlePopRoute();
    await _settle(tester);
    expect(find.byType(AlertDialog), findsOneWidget);
    await tester.tap(find.text('Keep editing'));
    await _settle(tester);
    expect(find.text('Weekend'), findsOneWidget);

    final guard = container.read(unsavedEditorGuardProvider)!();
    await _settle(tester);
    expect(find.byType(AlertDialog), findsOneWidget);
    await tester.tap(find.text('Keep editing'));
    await _settle(tester);
    expect(await guard, isFalse);

    await tester.tap(find.byType(BackButton));
    await _settle(tester);
    await tester.tap(find.text('Discard'));
    await _settle(tester);
    expect(find.text('open'), findsOneWidget);
    final book = (await tester.runAsync(() => (db.select(db.cookbooks)..where((b) => b.id.equals('c'))).getSingle()))!;
    expect(book.name, 'Sunday lunch');
    await _close(tester, db);
  });

  testWidgets('saving a changed cookbook does not ask', (tester) async {
    final (db, _) = await _open(tester, const CookbookEditScreen(cookbookId: 'c'));
    await tester.enterText(find.byType(TextField).first, 'Weekend');
    await tester.tap(find.text('Save'));
    await _settle(tester);
    expect(find.byType(AlertDialog), findsNothing);
    expect(find.text('open'), findsOneWidget);
    await _close(tester, db);
  });

  testWidgets('craving: a category goes with its mood, and back goes one step back', (tester) async {
    final (db, _) = await _open(tester, const CravingScreen());
    final l10n = AppLocalizations.of(tester.element(find.byType(PageView)))!;
    Future<void> tap(String text) async {
      await tester.tap(find.text(text).hitTestable());
      await _settle(tester);
    }

    await tap(l10n.cravingMoodSavory);
    await tap(l10n.cravingNext);
    await tap(l10n.cravingCatSoup);
    expect(find.text(l10n.cravingCountSelected(1)), findsOneWidget);
    await tester.binding.handlePopRoute();
    await _settle(tester);
    expect(find.text(l10n.cravingStep1Title), findsOneWidget);

    await tap(l10n.cravingMoodSavory);
    await tap(l10n.cravingMoodSweet);
    await tap(l10n.cravingNext);
    expect(find.text(l10n.cravingCategoryNarrowHint), findsOneWidget);

    await tester.binding.handlePopRoute();
    await _settle(tester);
    await tester.binding.handlePopRoute();
    await _settle(tester);
    expect(find.text('open'), findsOneWidget);
    await _close(tester, db);
  });
}
