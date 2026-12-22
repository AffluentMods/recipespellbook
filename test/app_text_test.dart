// Texts for code without a BuildContext, the names of built-in things in the
// app's language, and counts in every language.
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:recipespellbook/database/database.dart';
import 'package:recipespellbook/database/seeded_defaults.dart';
import 'package:recipespellbook/l10n/app_localizations.dart';
import 'package:recipespellbook/services/export_import_service.dart';
import 'package:recipespellbook/utils/app_text.dart';

import 'sync_test_server.dart';

AppLocalizations inLanguage(String code) => lookupAppLocalizations(Locale(code));

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  tearDown(() => AppText.languageCode = 'system');

  test('the language of the settings wins over the device, and English stands in', () {
    AppText.languageCode = 'de';
    expect(AppText.current.localeName, 'de');
    expect(AppText.resolveLocale('system', const Locale('fr', 'CA')), const Locale('fr'));
    expect(AppText.resolveLocale('system', const Locale('sv')), const Locale('en'));
  });

  test('the confirm word works in the app language and as DELETE', () {
    for (final locale in AppLocalizations.supportedLocales) {
      final l10n = lookupAppLocalizations(locale);
      expect(isDeleteWord(l10n, ' ${l10n.typeDeleteHint.toLowerCase()} '), isTrue, reason: '$locale');
      expect(isDeleteWord(l10n, 'DELETE'), isTrue, reason: '$locale');
      expect(isDeleteWord(l10n, ''), isFalse);
      // What the texts ask for is what is accepted.
      expect(l10n.typeDeleteToConfirm, contains(l10n.typeDeleteHint), reason: '$locale');
      expect(l10n.typeDeleteToConfirmAccount, contains(l10n.typeDeleteHint), reason: '$locale');
    }
  });

  test('only the built-in list that was never renamed is shown under a translated name', () {
    final de = inLanguage('de');
    expect(shownListName(de, 'list_default', 'Shopping List'), de.defaultShoppingListName);
    expect(shownListName(de, 'list_default~0123456789', 'Shopping List'), de.defaultShoppingListName);
    expect(shownListName(de, 'list_default', 'Party'), 'Party');
    expect(shownListName(de, 'list_1', 'Shopping List'), 'Shopping List');
  });

  group('the starter cookbook', () {
    Future<Cookbook> starterOf(AppDatabase db) =>
        (db.select(db.cookbooks)..where((c) => c.id.equals('starter'))).getSingle();

    test('is named in the app language on a new install and still counts as seeded', () async {
      AppText.languageCode = 'de';
      final db = await freshInstall();
      addTearDown(db.close);
      final starter = await starterOf(db);
      expect(starter.name, 'Meine Rezepte');
      expect(SeededDefaults.untouchedStarter(starter), isTrue);
      expect(SeededDefaults.untouched(SeededDefaults.cookbookRows, 'starter', starter), isTrue);
      expect(SeededDefaults.untouched(SeededDefaults.cookbookRows, 'starter', starter.copyWith(name: 'Family')), isFalse);
    });

    test('keeps its name when the language changes later', () async {
      final db = await freshInstall();
      addTearDown(db.close);
      AppText.languageCode = 'de';
      await db.cookbookDao.getCookbookById('starter');
      expect((await starterOf(db)).name, 'My Recipes');
    });

    test('in a backup from a phone in another language goes into the one here', () async {
      AppText.languageCode = 'de';
      final db = await freshInstall();
      addTearDown(db.close);
      final result = await ExportImportService(db).importData({
        'version': 2,
        'cookbooks': [
          {
            'id': 'starter',
            'name': 'My Recipes',
            'recipes': [
              {'id': 'soup', 'title': 'Soup', 'ingredients': [], 'steps': []},
            ],
          },
        ],
      });
      expect(result.success, isTrue);
      expect((await db.select(db.cookbooks).get()).map((c) => c.name), ['Meine Rezepte']);
    });

    test('is sent dated as untouched while it is empty, and as usual once it holds a recipe', () async {
      final server = SyncTestServer();
      AppText.languageCode = 'de';
      final db = await freshInstall();
      addTearDown(db.close);
      await server.run(syncOk);
      final epoch = SeededDefaults.epoch.toIso8601String();
      expect(rowsOf(server.pushes.first, 'cookbooks')['starter']!['updatedAt'], epoch);

      final other = SyncTestServer();
      final used = await freshInstall();
      addTearDown(used.close);
      await used.into(used.recipes).insert(RecipesCompanion.insert(id: 'soup', cookbookId: 'starter', title: 'Soup'));
      await other.run(syncOk);
      expect(rowsOf(other.pushes.first, 'cookbooks')['starter']!['updatedAt'], isNot(epoch));
    });
  });

  group('counts', () {
    test('Russian and Polish use the right form', () {
      final ru = inLanguage('ru'), pl = inLanguage('pl');
      expect([1, 2, 5, 21].map(ru.trashBulkRestored), [
        'Восстановлен 1 рецепт',
        'Восстановлено 2 рецепта',
        'Восстановлено 5 рецептов',
        'Восстановлен 21 рецепт',
      ]);
      expect([1, 2, 5, 22].map(pl.trashBulkRestored), [
        'Przywrócono 1 przepis',
        'Przywrócono 2 przepisy',
        'Przywrócono 5 przepisów',
        'Przywrócono 22 przepisy',
      ]);
      // The form for 1 also serves 21, so it must not say 1.
      expect(ru.countRecipes(21), '21 рецепт');
      expect(ru.pantryAddedAgo(21), 'Добавлено 21 день назад');
    });

    test('none is not one in French and Portuguese, which use one form for both', () {
      expect(inLanguage('fr').countSteps(0), isNot(contains('1')));
      expect(inLanguage('fr').scalingServings(0), '0 portion');
      expect(inLanguage('pt').scalingServings(0), startsWith('0 '));
    });

    test('every language says the number, and one differs from many where it should', () {
      for (final locale in AppLocalizations.supportedLocales) {
        final l10n = lookupAppLocalizations(locale);
        for (final text in [
          l10n.nutritionServings,
          l10n.trashDaysLeft,
          l10n.shoppingAddCountItems,
          l10n.deleteRecipesConfirm,
          l10n.starterRecipesAdded,
          l10n.trashBulkDeleted,
          l10n.isbnPages,
          l10n.faqStepsCount,
          l10n.mergeCookbooksButton,
          l10n.cravingFoundRecipes,
        ]) {
          for (final n in [1, 2, 5, 21, 100]) {
            expect(text(n), contains('$n'), reason: '$locale');
            expect(text(n), isNot(contains('(s)')));
          }
          // "1 recipes" was the bug.
          if (!const ['ja', 'ko', 'zh'].contains(locale.languageCode) && text != l10n.shoppingAddCountItems && text != l10n.isbnPages) {
            expect(text(1).replaceFirst('1', ''), isNot(text(5).replaceFirst('5', '')), reason: '$locale ${text(1)}');
          }
        }
      }
    });
  });
}
