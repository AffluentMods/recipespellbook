// Verifies that TrashScreen lays out cleanly at 360px width and 200% text
// scale in English, German, and Russian without RenderFlex overflow, and that
// all row actions stay reachable and tappable.
import 'dart:async';

import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:recipespellbook/data/app_enums.dart';
import 'package:recipespellbook/database/database.dart';
import 'package:recipespellbook/l10n/app_localizations.dart';
import 'package:recipespellbook/providers/database_provider.dart';
import 'package:recipespellbook/theme/app_theme.dart';
import 'package:recipespellbook/ui/screens/settings/trash_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../page_support.dart' show loadRoboto, overflowsDuring;

void main() {
  const screenSize = Size(360, 740);
  const locales = [Locale('en'), Locale('de'), Locale('ru')];

  setUp(() => SharedPreferences.setMockInitialValues({}));

  Future<void> until(WidgetTester tester, bool Function() done) async {
    for (var i = 0; i < 200 && !done(); i++) {
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 5)));
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(done(), isTrue, reason: 'timed out waiting for UI');
  }

  Future<T> ask<T>(WidgetTester tester, Future<T> Function() fn) async {
    late T value;
    var done = false;
    unawaited(fn().then((v) {
      value = v;
      done = true;
    }));
    await until(tester, () => done);
    return value;
  }

  Future<AppDatabase> seedTrashDb(WidgetTester tester) async {
    return (await tester.runAsync(() async {
      final db = AppDatabase.forTesting(NativeDatabase.memory());
      final now = DateTime.now();
      final expiringToday = now.subtract(const Duration(days: 30));

      await db.into(db.cookbooks).insert(
            CookbooksCompanion.insert(id: 'cb_baking', name: 'Weekend Baking Collection'),
          );
      await db.into(db.recipes).insert(
            RecipesCompanion.insert(
              id: 'rec_pie',
              cookbookId: 'cb_baking',
              title: 'Caramelized Apple Tart with Cinnamon Crust',
            ),
          );
      await db.cookbookDao.deleteCookbook('cb_baking');

      await db.into(db.recipes).insert(
            RecipesCompanion.insert(
              id: 'rec_stew',
              cookbookId: 'starter',
              title: 'Slow Roasted Tomato and White Bean Stew',
              deletedAt: Value(expiringToday),
            ),
          );
      return db;
    }))!;
  }

  Future<void> pumpTrash(
    WidgetTester tester,
    AppDatabase db,
    Locale locale,
  ) async {
    tester.view.physicalSize = screenSize;
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    await tester.runAsync(loadRoboto);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [databaseProvider.overrideWithValue(db)],
        child: MaterialApp(
          locale: locale,
          theme: AppTheme.lightTheme(AppColorTheme.values.first),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context).copyWith(
              textScaler: const TextScaler.linear(2.0),
            ),
            child: child!,
          ),
          home: const TrashScreen(),
        ),
      ),
    );
  }

  Future<void> tearDownTrash(WidgetTester tester, AppDatabase db) async {
    await tester.pump(const Duration(seconds: 10));
    await tester.pump(const Duration(seconds: 1));
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 1));
    var closed = false;
    unawaited(db.close().then((_) => closed = true));
    await until(tester, () => closed);
  }

  void expectWithinScreenWidth(WidgetTester tester, Finder finder, String label) {
    final rect = tester.getRect(finder);
    expect(
      rect.left,
      greaterThanOrEqualTo(0),
      reason: '$label left edge ${rect.left} is off-screen',
    );
    expect(
      rect.right,
      lessThanOrEqualTo(screenSize.width + 0.01),
      reason: '$label right edge ${rect.right} exceeds ${screenSize.width}px',
    );
  }

  for (final locale in locales) {
    testWidgets(
      'normal mode: trashed cookbooks and recipes fit 360px at 2.0 scale without overflow (${locale.languageCode})',
      (tester) async {
        final l10n = await AppLocalizations.delegate.load(locale);
        final db = await seedTrashDb(tester);
        try {
          final overflows = await overflowsDuring(() async {
            await pumpTrash(tester, db, locale);
            await until(
              tester,
              () => find.text('Weekend Baking Collection').evaluate().isNotEmpty,
            );

            // Check cookbook row and its Restore button fit within 360px.
            expectWithinScreenWidth(tester, find.text('Weekend Baking Collection'), 'cookbook title');
            final cookbookRestoreBtn = find.widgetWithText(FilledButton, l10n.trashRestore).first;
            expectWithinScreenWidth(tester, cookbookRestoreBtn, 'cookbook restore button');

            // Scroll through both recipe rows and empty-trash button to check every row.
            await tester.scrollUntilVisible(
              find.text('Caramelized Apple Tart with Cinnamon Crust'),
              120,
              scrollable: find.byType(Scrollable).first,
            );
            await tester.pump();
            expectWithinScreenWidth(
              tester,
              find.text('Caramelized Apple Tart with Cinnamon Crust'),
              'first recipe title',
            );

            await tester.scrollUntilVisible(
              find.text('Slow Roasted Tomato and White Bean Stew'),
              120,
              scrollable: find.byType(Scrollable).first,
            );
            await tester.pump();
            expectWithinScreenWidth(
              tester,
              find.text('Slow Roasted Tomato and White Bean Stew'),
              'second recipe title',
            );

            await tester.scrollUntilVisible(
              find.text(l10n.trashEmptyTrash),
              120,
              scrollable: find.byType(Scrollable).first,
            );
            await tester.pump();
            expectWithinScreenWidth(tester, find.text(l10n.trashEmptyTrash), 'empty trash button');

            // Open the action sheet on the trashed recipe row and verify Restore / Delete fit.
            await tester.scrollUntilVisible(
              find.text('Slow Roasted Tomato and White Bean Stew'),
              -120,
              scrollable: find.byType(Scrollable).first,
            );
            await Scrollable.ensureVisible(
              tester.element(find.text('Slow Roasted Tomato and White Bean Stew')),
              alignment: 0.5,
            );
            await tester.pump();
            await tester.tap(find.text('Slow Roasted Tomato and White Bean Stew'));
            await until(tester, () => find.text(l10n.trashDeletePermanently).evaluate().isNotEmpty);
            await tester.pump(const Duration(milliseconds: 300));
            expectWithinScreenWidth(tester, find.text(l10n.trashDeletePermanently), 'sheet delete action');
            Navigator.of(tester.element(find.text(l10n.trashDeletePermanently))).pop();
            await tester.pumpAndSettle();

            // Tap Restore on the second recipe row and confirm it actually restores.
            final stewRestore = find.widgetWithText(FilledButton, l10n.trashRestore).last;
            await Scrollable.ensureVisible(tester.element(stewRestore), alignment: 0.5);
            await tester.pump();
            expectWithinScreenWidth(tester, stewRestore, 'recipe restore button');
            await tester.tap(stewRestore);
            await until(
              tester,
              () => find.text('Slow Roasted Tomato and White Bean Stew').evaluate().isEmpty,
            );
            expect(
              (await ask(tester, () => db.recipeDao.getRecipeById('rec_stew')))!.deletedAt,
              isNull,
            );

            // Clear the restore snackbar, scroll back up, open cookbook sheet, then tap Restore.
            ScaffoldMessenger.of(tester.element(find.byType(TrashScreen))).clearSnackBars();
            await tester.pump();
            await tester.scrollUntilVisible(
              find.text('Weekend Baking Collection'),
              -120,
              scrollable: find.byType(Scrollable).first,
            );
            await Scrollable.ensureVisible(
              tester.element(find.text('Weekend Baking Collection')),
              alignment: 0.3,
            );
            await tester.pump();
            final cookbookRestore = find.widgetWithText(FilledButton, l10n.trashRestore).first;
            await Scrollable.ensureVisible(tester.element(cookbookRestore), alignment: 0.5);
            await tester.pump();
            expectWithinScreenWidth(tester, cookbookRestore, 'cookbook restore button');
            await tester.tap(cookbookRestore);
            await until(tester, () => find.text(l10n.trashEmpty).evaluate().isNotEmpty);
            expect(
              (await ask(tester, () => db.cookbookDao.getCookbookById('cb_baking')))?.deletedAt,
              isNull,
            );
          });

          expect(overflows, isEmpty, reason: 'Overflows in ${locale.languageCode}: $overflows');
          expect(tester.takeException(), isNull);
        } finally {
          await tearDownTrash(tester, db);
        }
      },
    );

    testWidgets(
      'select mode: trashed recipes and app bar actions fit 360px at 2.0 scale without overflow (${locale.languageCode})',
      (tester) async {
        final l10n = await AppLocalizations.delegate.load(locale);
        final db = await seedTrashDb(tester);
        try {
          final overflows = await overflowsDuring(() async {
            await pumpTrash(tester, db, locale);
            await until(
              tester,
              () => find.text('Weekend Baking Collection').evaluate().isNotEmpty,
            );

            await tester.scrollUntilVisible(
              find.text('Slow Roasted Tomato and White Bean Stew'),
              120,
              scrollable: find.byType(Scrollable).first,
            );
            await Scrollable.ensureVisible(
              tester.element(find.text('Slow Roasted Tomato and White Bean Stew')),
              alignment: 0.5,
            );
            await tester.pump();

            // Long-press a trashed recipe to enter select mode.
            await tester.longPress(find.text('Slow Roasted Tomato and White Bean Stew'));
            await until(tester, () => find.byIcon(Icons.close).evaluate().isNotEmpty);
            await tester.pump();

            // Verify AppBar selection actions are all reachable within 360px.
            expectWithinScreenWidth(tester, find.byIcon(Icons.close), 'clear selection button');
            expectWithinScreenWidth(tester, find.byIcon(Icons.restore), 'bulk restore button');
            expectWithinScreenWidth(tester, find.byIcon(Icons.delete_forever), 'bulk delete button');

            // Verify recipe rows render cleanly in select mode (no Restore pill, checkbox visible).
            expectWithinScreenWidth(
              tester,
              find.text('Slow Roasted Tomato and White Bean Stew'),
              'selected recipe title',
            );
            expect(find.widgetWithText(FilledButton, l10n.trashRestore), findsNothing);
            expect(find.byIcon(Icons.check_circle_rounded), findsOneWidget);

            // Select all, then bulk restore via AppBar action button.
            await tester.tap(find.byIcon(Icons.select_all));
            await tester.pump();
            expect(find.byIcon(Icons.deselect), findsOneWidget);

            await tester.tap(find.byIcon(Icons.restore));
            await until(
              tester,
              () => find.text('Slow Roasted Tomato and White Bean Stew').evaluate().isEmpty,
            );
            expect(
              (await ask(tester, () => db.recipeDao.getRecipeById('rec_stew')))!.deletedAt,
              isNull,
            );
          });

          expect(overflows, isEmpty, reason: 'Overflows in ${locale.languageCode} select mode: $overflows');
          expect(tester.takeException(), isNull);
        } finally {
          await tearDownTrash(tester, db);
        }
      },
    );
  }
}
