// The Favorites sheet and the star of an item, on a narrow phone with large
// text and long words.
import 'dart:async';

import 'package:drift/drift.dart' as drift;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:recipespellbook/database/database.dart';
import 'package:recipespellbook/l10n/app_localizations.dart';
import 'package:recipespellbook/providers/database_provider.dart';
import 'package:recipespellbook/services/shopping_favorites.dart';
import 'package:recipespellbook/ui/screens/shopping/widgets/favorite_items.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  drift.driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 6; i++) {
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 10)));
      await tester.pump(const Duration(milliseconds: 120));
    }
  }

  for (final language in ['en', 'de', 'ru']) {
    testWidgets('star, repeat and one tap to add in $language', (tester) async {
      SharedPreferences.setMockInitialValues({});
      tester.view.physicalSize = const Size(320, 640);
      tester.view.devicePixelRatio = 1;
      tester.platformDispatcher.textScaleFactorTestValue = 1.3;
      addTearDown(tester.view.reset);
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

      final db = AppDatabase.forTesting(NativeDatabase.memory());
      late ShoppingListItem item;
      late String listId;
      await tester.runAsync(() async {
        listId = 'list';
        await db.shoppingDao.insertList(ShoppingListsCompanion.insert(id: listId, name: 'List'));
        await db.shoppingDao.addLines(listId: listId, lines: [ShoppingLine.typed('2 l milk')]);
        item = (await db.select(db.shoppingListItems).get()).single;
      });

      await tester.pumpWidget(ProviderScope(
        overrides: [databaseProvider.overrideWithValue(db)],
        child: MaterialApp(
          locale: Locale(language),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: Builder(
              builder: (context) => ListView(children: [
                Padding(padding: const EdgeInsets.all(20), child: FavoriteItemControls(item: item)),
                TextButton(onPressed: () => showFavoriteItems(context, listId: listId), child: const Text('open')),
              ]),
            ),
          ),
        ),
      ));
      await settle(tester);
      await tester.tap(find.byIcon(Icons.star_outline_rounded));
      await settle(tester);
      expect(find.byType(RepeatChoice), findsOneWidget);

      // Not in runAsync: the screen's own queries would wait for this zone.
      Future<void> change() async {
        final favorites = ShoppingFavorites(db);
        await favorites.setRepeat((await favorites.all()).single, 14);
        await db.delete(db.shoppingListItems).go();
        db.notifyUpdates({drift.TableUpdate.onTable(db.shoppingListItems)});
      }

      unawaited(change());
      await settle(tester);
      await tester.tap(find.text('open'));
      await settle(tester);
      await tester.tap(find.byIcon(Icons.add_rounded));
      await settle(tester);
      expect(find.byIcon(Icons.check_rounded), findsOneWidget);
      var names = <String>[];
      unawaited(db.select(db.shoppingListItems).get().then((rows) => names = [for (final i in rows) i.name]));
      await settle(tester);
      expect(names, ['2 l milk']);

      await tester.pumpWidget(const SizedBox());
      await settle(tester);
      await tester.runAsync(() => db.close().timeout(const Duration(seconds: 1), onTimeout: () {}));
    });
  }
}
