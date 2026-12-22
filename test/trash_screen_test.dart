// The trash page shows deleted cookbooks and brings one back whole.
import 'dart:async';

import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:recipespellbook/database/database.dart';
import 'package:recipespellbook/l10n/app_localizations.dart';
import 'package:recipespellbook/providers/database_provider.dart';
import 'package:recipespellbook/ui/screens/settings/trash_screen.dart';

void main() {
  // The database answers in real time, the page moves in the test's own.
  Future<void> until(WidgetTester tester, bool Function() done) async {
    for (var i = 0; i < 200 && !done(); i++) {
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 5)));
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(done(), isTrue, reason: 'timed out');
  }

  Future<T> ask<T>(WidgetTester tester, Future<T> Function() question) async {
    late T answer;
    var done = false;
    unawaited(question().then((a) {
      answer = a;
      done = true;
    }));
    await until(tester, () => done);
    return answer;
  }

  bool shows(String text) => find.text(text).evaluate().isNotEmpty;

  testWidgets('a deleted cookbook is listed, restored with its recipes, or deleted for good', (tester) async {
    tester.view.physicalSize = const Size(400, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final db = (await tester.runAsync(() async {
      final db = AppDatabase.forTesting(NativeDatabase.memory());
      await db.into(db.cookbooks).insert(CookbooksCompanion.insert(id: 'b', name: 'Baking'));
      await db.into(db.recipes).insert(RecipesCompanion.insert(id: 'pie', cookbookId: 'b', title: 'Apple pie'));
      await db.cookbookDao.deleteCookbook('b');
      return db;
    }))!;

    await tester.pumpWidget(ProviderScope(
      overrides: [databaseProvider.overrideWithValue(db)],
      child: const MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: TrashScreen(),
      ),
    ));
    await until(tester, () => shows('Baking') && shows('Apple pie'));
    expect(find.textContaining('1 recipe'), findsOneWidget);
    expect(tester.takeException(), isNull);

    await tester.tap(find.text('Restore').first);
    await until(tester, () => shows('Trash is empty'));
    expect((await ask(tester, () => db.recipeDao.getRecipeById('pie')))!.deletedAt, isNull);

    await ask(tester, () => db.cookbookDao.deleteCookbook('b'));
    await until(tester, () => shows('Baking'));
    await tester.tap(find.text('Baking'));
    await until(tester, () => find.byIcon(Icons.delete_forever).evaluate().isNotEmpty);
    await tester.pump(const Duration(seconds: 1));
    await tester.tap(find.byIcon(Icons.delete_forever));
    await until(tester, () => shows('Delete'));
    await tester.pump(const Duration(seconds: 1));
    await tester.tap(find.text('Delete'));
    await until(tester, () => shows('Trash is empty'));
    expect(await ask(tester, () => db.cookbookDao.getCookbookById('b')), isNull);
    expect(await ask(tester, () => db.recipeDao.getRecipeById('pie')), isNull);

    await tester.pump(const Duration(seconds: 10));
    await tester.pump(const Duration(seconds: 1));
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 1));
    var closed = false;
    unawaited(db.close().then((_) => closed = true));
    await until(tester, () => closed);
  });
}
