// Regression tests for selecting a newly imported/created cookbook before
// cookbooksProvider's Drift stream catches up, and persisting the selection.
import 'dart:async';

import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:recipespellbook/data/app_enums.dart';
import 'package:recipespellbook/database/database.dart';
import 'package:recipespellbook/l10n/app_localizations.dart';
import 'package:recipespellbook/providers/cookbook_provider.dart';
import 'package:recipespellbook/providers/database_provider.dart';
import 'package:recipespellbook/providers/settings_provider.dart';
import 'package:recipespellbook/services/export_import_service.dart';
import 'package:recipespellbook/ui/widgets/backup_restore.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  group('selectedCookbookProvider race and fallback', () {
    late AppDatabase db;

    setUp(() async {
      SharedPreferences.setMockInitialValues({'current_cookbook_id': 'starter'});
      db = AppDatabase.forTesting(NativeDatabase.memory());
      await db.select(db.cookbooks).get();
    });

    tearDown(() async {
      await db.close();
    });

    test('selecting a newly inserted cookbook before cookbooksProvider emits keeps it selected and persists it',
        () async {
      final container = ProviderContainer(overrides: [databaseProvider.overrideWithValue(db)]);
      addTearDown(container.dispose);

      // Load settings and prime cookbooksProvider with the initial [starter] list.
      container.read(settingsProvider);
      final sub = container.listen(selectedCookbookProvider, (_, _) {}, fireImmediately: true);
      addTearDown(sub.close);
      await container.read(cookbooksProvider.future);
      await Future<void>.delayed(const Duration(milliseconds: 50));
      expect(container.read(selectedCookbookProvider).valueOrNull?.id, 'starter');

      // Insert a new cookbook in SQLite and switch to it synchronously in the
      // same turn, before watchAllCookbooks() has delivered the updated list.
      await db.cookbookDao.insertCookbook(
        CookbooksCompanion.insert(id: 'cb_imported', name: 'Imported Gems'),
      );
      final persistFuture = selectCookbook(container.read, 'cb_imported');

      // Immediately after switching while the stream cache is still stale,
      // selectedCookbookProvider is loading rather than flashing 'starter'.
      final immediate = container.read(selectedCookbookProvider);
      expect(immediate.isLoading, isTrue);

      await persistFuture;
      await Future<void>.delayed(const Duration(milliseconds: 100));

      expect(container.read(selectedCookbookIdProvider), 'cb_imported');
      expect(container.read(selectedCookbookProvider).valueOrNull?.id, 'cb_imported');
      expect(container.read(selectedCookbookProvider).valueOrNull?.name, 'Imported Gems');
      expect(container.read(settingsProvider).currentCookbookId, 'cb_imported');
      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getString('current_cookbook_id'), 'cb_imported');

      // Simulate an app restart: a fresh container restores the persisted cookbook.
      final restarted = ProviderContainer(overrides: [databaseProvider.overrideWithValue(db)]);
      addTearDown(restarted.dispose);
      restarted.read(settingsProvider);
      await Future<void>.delayed(const Duration(milliseconds: 50));
      expect(restarted.read(selectedCookbookIdProvider), 'cb_imported');
    });

    test('a genuinely missing cookbook still falls back to starter and persists it', () async {
      final container = ProviderContainer(overrides: [databaseProvider.overrideWithValue(db)]);
      addTearDown(container.dispose);

      container.read(settingsProvider);
      final sub = container.listen(selectedCookbookProvider, (_, _) {});
      addTearDown(sub.close);
      await container.read(cookbooksProvider.future);
      await Future<void>.delayed(const Duration(milliseconds: 50));

      container.read(selectedCookbookIdProvider.notifier).state = 'does_not_exist';
      await Future<void>.delayed(const Duration(milliseconds: 100));

      expect(container.read(selectedCookbookIdProvider), 'starter');
      expect(container.read(selectedCookbookProvider).valueOrNull?.id, 'starter');
      expect(container.read(settingsProvider).currentCookbookId, 'starter');
      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getString('current_cookbook_id'), 'starter');
    });

    test('a trashed cookbook still falls back to starter and persists it', () async {
      await db.cookbookDao.insertCookbook(CookbooksCompanion.insert(id: 'cb_trashed', name: 'Old'));
      await db.cookbookDao.deleteCookbook('cb_trashed');

      final container = ProviderContainer(overrides: [databaseProvider.overrideWithValue(db)]);
      addTearDown(container.dispose);

      container.read(settingsProvider);
      final sub = container.listen(selectedCookbookProvider, (_, _) {});
      addTearDown(sub.close);
      await container.read(cookbooksProvider.future);
      await Future<void>.delayed(const Duration(milliseconds: 50));

      container.read(selectedCookbookIdProvider.notifier).state = 'cb_trashed';
      await Future<void>.delayed(const Duration(milliseconds: 100));

      expect(container.read(selectedCookbookIdProvider), 'starter');
      expect(container.read(selectedCookbookProvider).valueOrNull?.id, 'starter');
      expect(container.read(settingsProvider).currentCookbookId, 'starter');
    });

    test('a re-keyed cookbook still falls back to its moved ~id and persists it', () async {
      await db.cookbookDao.insertCookbook(CookbooksCompanion.insert(id: 'mine~0123456789', name: 'Mine'));

      final container = ProviderContainer(overrides: [databaseProvider.overrideWithValue(db)]);
      addTearDown(container.dispose);

      container.read(settingsProvider);
      final sub = container.listen(selectedCookbookProvider, (_, _) {});
      addTearDown(sub.close);
      await container.read(cookbooksProvider.future);
      await Future<void>.delayed(const Duration(milliseconds: 50));

      container.read(selectedCookbookIdProvider.notifier).state = 'mine';
      await Future<void>.delayed(const Duration(milliseconds: 100));

      expect(container.read(selectedCookbookIdProvider), 'mine~0123456789');
      expect(container.read(selectedCookbookProvider).valueOrNull?.id, 'mine~0123456789');
      expect(container.read(settingsProvider).currentCookbookId, 'mine~0123456789');
    });
  });

  testWidgets('showBackupRestoreResult keeps newly imported cookbook across delayed stream and persists it',
      (tester) async {
    SharedPreferences.setMockInitialValues({
      'current_cookbook_id': 'starter',
      'app_theme': AppColorTheme.forest.name,
    });
    final widgetDb = (await tester.runAsync(() async {
      final d = AppDatabase.forTesting(NativeDatabase.memory());
      await d.select(d.cookbooks).get();
      return d;
    }))!;
    final stream = StreamController<List<Cookbook>>();

    try {
      final initialBooks = (await tester.runAsync(() => widgetDb.cookbookDao.getAllCookbooks()))!;
      stream.add(initialBooks);

      late BuildContext hostContext;
      late WidgetRef hostRef;

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            databaseProvider.overrideWithValue(widgetDb),
            cookbooksProvider.overrideWith((ref) => stream.stream),
          ],
          child: MaterialApp(
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: Consumer(
              builder: (context, ref, _) {
                hostContext = context;
                hostRef = ref;
                ref.watch(settingsProvider);
                final selected = ref.watch(selectedCookbookProvider);
                return Scaffold(
                  body: Text(selected.when(
                    data: (cb) => cb?.name ?? 'none',
                    loading: () => 'loading',
                    error: (_, _) => 'error',
                  )),
                );
              },
            ),
          ),
        ),
      );
      await tester.pump();
      expect(find.text('My Recipes'), findsOneWidget);

      // Insert the new cookbook into SQLite, but hold back the cookbooksProvider
      // stream emission to guarantee the exact race window.
      await tester.runAsync(() => widgetDb.cookbookDao.insertCookbook(
            CookbooksCompanion.insert(id: 'cb_small', name: 'Small Import'),
          ));
      showBackupRestoreResult(
        hostContext,
        ImportResult(
          success: true,
          message: 'Imported 1 cookbook(s), 1 recipe(s)',
          cookbooksImported: 1,
          recipesImported: 1,
          importedCookbookId: 'cb_small',
        ),
      );

      // Drain microtasks and async DB checks while the stream is still stale.
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 50)));
      await tester.pump();

      // Selection must NOT have reverted to 'starter', and Home must show loading
      // rather than flashing 'My Recipes'.
      expect(hostRef.read(selectedCookbookIdProvider), 'cb_small');
      expect(find.text('loading'), findsOneWidget);

      // Now deliver the updated cookbook list from the stream.
      final updatedBooks = (await tester.runAsync(() => widgetDb.cookbookDao.getAllCookbooks()))!;
      stream.add(updatedBooks);
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 50)));
      await tester.pump();

      expect(hostRef.read(selectedCookbookIdProvider), 'cb_small');
      expect(hostRef.read(selectedCookbookProvider).valueOrNull?.id, 'cb_small');
      expect(find.text('Small Import'), findsOneWidget);
      expect(hostRef.read(settingsProvider).appTheme, AppColorTheme.forest);
      expect(hostRef.read(settingsProvider).currentCookbookId, 'cb_small');

      final prefs = await tester.runAsync(() => SharedPreferences.getInstance());
      expect(prefs!.getString('current_cookbook_id'), 'cb_small');

      ScaffoldMessenger.of(hostContext).clearSnackBars();
      await tester.pump(const Duration(seconds: 5));
    } finally {
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 1));
      unawaited(stream.close());
      var closed = false;
      unawaited(widgetDb.close().then((_) => closed = true));
      for (var i = 0; i < 100 && !closed; i++) {
        await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 5)));
        await tester.pump(const Duration(milliseconds: 50));
      }
    }
  });
}
