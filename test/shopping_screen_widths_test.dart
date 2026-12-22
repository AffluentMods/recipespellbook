// The shopping list on a phone, a tablet and a desktop. The test font is about
// twice as wide as a real one, so 560 stands for a small phone.
import 'package:drift/drift.dart' as drift;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:recipespellbook/data/app_enums.dart';
import 'package:recipespellbook/database/database.dart';
import 'package:recipespellbook/l10n/app_localizations.dart';
import 'package:recipespellbook/providers/database_provider.dart';
import 'package:recipespellbook/theme/app_theme.dart';
import 'package:recipespellbook/ui/screens/shopping/shopping_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

var _width = 560.0;

Future<void> _settle(WidgetTester tester, {int rounds = 4}) async {
  for (var i = 0; i < rounds; i++) {
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 5)));
    await tester.pump(const Duration(milliseconds: 100));
  }
}

Future<AppDatabase> _open(WidgetTester tester, Future<void> Function(AppDatabase db) fill,
    {Map<String, Object> prefs = const {}}) async {
  tester.view.physicalSize = Size(_width, 800);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  SharedPreferences.setMockInitialValues(prefs);
  final db = (await tester.runAsync(() async {
    final db = AppDatabase.forTesting(NativeDatabase.memory());
    await db.select(db.shoppingLists).get();
    await fill(db);
    return db;
  }))!;
  await tester.pumpWidget(ProviderScope(
    overrides: [databaseProvider.overrideWithValue(db)],
    child: MaterialApp(
      theme: AppTheme.lightTheme(AppColorTheme.values.first),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: const ShoppingScreen(),
    ),
  ));
  await _settle(tester);
  return db;
}

Future<void> _close(WidgetTester tester, AppDatabase db) async {
  await tester.pumpWidget(const SizedBox());
  await _settle(tester);
  await tester.runAsync(() => db.close().timeout(const Duration(seconds: 2), onTimeout: () {}));
}

void main() {
  drift.driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  for (final width in [560.0, 800.0, 1300.0]) {
    testWidgets('the shopping list fits at $width', (tester) async {
      _width = width;
      final db = await _open(tester, (db) => db.shoppingDao.addLines(listId: 'list_default', lines: [
            ShoppingLine.typed('100 g butter'),
            ShoppingLine.typed('2 tbsp butter'),
            ShoppingLine.typed('1 (14 oz) can chopped tomatoes with a very long name for a small phone'),
          ]));
      expect(find.textContaining('100 g + 2 tbsp', findRichText: true), findsWidgets);
      expect(tester.takeException(), isNull);
      await _close(tester, db);
    });
  }
}
