// The trash page shows deleted cookbooks and brings one back whole, and syncs
// before it is emptied. What that sync is for: cookbook_trash_live_recipe_test.dart.
import 'dart:async';

import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:recipespellbook/database/database.dart';
import 'package:recipespellbook/l10n/app_localizations.dart';
import 'package:recipespellbook/l10n/app_localizations_en.dart';
import 'package:recipespellbook/providers/auth_provider.dart';
import 'package:recipespellbook/providers/database_provider.dart';
import 'package:recipespellbook/providers/subscription_provider.dart';
import 'package:recipespellbook/providers/sync_provider.dart';
import 'package:recipespellbook/services/auth_service.dart';
import 'package:recipespellbook/services/revenuecat_service.dart';
import 'package:recipespellbook/services/sync_service.dart';
import 'package:recipespellbook/ui/screens/settings/trash_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'page_support.dart' show loadRoboto, phone;

class _Auth extends AuthNotifier {
  _Auth(super.ref, String? user) {
    signIn(user);
  }
  void signIn(String? user) => state =
      user == null ? const AuthState.initial() : AuthState(user: AuthUser(id: user, email: 'cook@example.com'), jwt: 'jwt');
}

class _Sync extends SyncNotifier {
  _Sync(super.ref, this.answer);
  final Future<SyncResult> Function() answer;
  int runs = 0;

  @override
  Future<SyncResult> sync({bool fullSync = false, bool retryRefused = false}) {
    runs++;
    return answer();
  }

  // By itself it does not, here.
  @override
  Future<void> autoSync({bool force = false}) async {}
}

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

  group('emptying it', () {
    final en = AppLocalizationsEn();
    late AppDatabase db;
    late _Sync sync;
    late _Auth auth;
    final open = ValueNotifier(true);
    tearDownAll(open.dispose);
    setUp(() => SharedPreferences.setMockInitialValues({}));

    /// The page with one recipe in the trash, up to where the user has
    /// confirmed that it is to be emptied.
    Future<void> confirmed(
      WidgetTester tester,
      Future<SyncResult> Function() answer, {
      String? user = 'me',
      SubscriptionTier tier = SubscriptionTier.premium,
      Locale locale = const Locale('en'),
      Size size = const Size(400, 900),
      double scale = 1,
      String inTrash = 'Apple pie',
      bool withBread = false,
      required Future<void> Function() then,
    }) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final l10n = await AppLocalizations.delegate.load(locale);
      open.value = true;
      await tester.runAsync(loadRoboto);
      db = (await tester.runAsync(() async {
        final db = AppDatabase.forTesting(NativeDatabase.memory());
        await db.into(db.recipes).insert(RecipesCompanion.insert(id: 'pie', cookbookId: 'starter', title: 'Apple pie'));
        if (inTrash == 'Apple pie') {
          await db.recipeDao.softDeleteRecipe('pie');
        } else {
          await db.into(db.cookbooks).insert(CookbooksCompanion.insert(id: 'b', name: inTrash));
          if (withBread) {
            await db.into(db.recipes).insert(RecipesCompanion.insert(id: 'bread', cookbookId: 'b', title: 'Bread'));
          }
          await db.cookbookDao.deleteCookbook('b');
        }
        return db;
      }))!;
      await tester.pumpWidget(ProviderScope(
        overrides: [
          databaseProvider.overrideWithValue(db),
          authProvider.overrideWith((ref) => auth = _Auth(ref, user)),
          currentTierProvider.overrideWithValue(tier),
          syncProvider.overrideWith((ref) => sync = _Sync(ref, answer)),
        ],
        child: Consumer(builder: (_, ref, _) {
          ref.read(syncProvider);
          return MaterialApp(
            locale: locale,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            builder: (context, child) => MediaQuery(
                data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(scale)), child: child!),
            home: ValueListenableBuilder(
                valueListenable: open, builder: (_, here, _) => here ? const TrashScreen() : const Scaffold()),
          );
        }),
      ));
      await until(tester, () => shows(inTrash));
      await tester.scrollUntilVisible(find.text(l10n.trashEmptyTrash), 100, scrollable: find.byType(Scrollable).first);
      await tester.pump();
      await tester.tap(find.text(l10n.trashEmptyTrash));
      await until(tester, () => shows(l10n.trashEmptyConfirm));
      await tester.pump(const Duration(seconds: 1));
      await tester.tap(find.byType(FilledButton).last);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));

      await then();

      // The messages go away by themselves.
      await tester.pump(const Duration(seconds: 35));
      await tester.pump(const Duration(seconds: 1));
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 1));
      var closed = false;
      unawaited(db.close().then((_) => closed = true));
      await until(tester, () => closed);
    }

    Future<bool> isThere(WidgetTester tester) async =>
        (await ask(tester, () => (db.select(db.recipes)..where((r) => r.id.equals('pie'))).get())).isNotEmpty;
    TextButton button(WidgetTester tester) => tester.widget<TextButton>(find.byType(TextButton).last);
    const worked = SyncResult(success: true);

    testWidgets('waits for the sync, with the button off, then empties it', (tester) async {
      final slow = Completer<SyncResult>();
      await confirmed(tester, () => slow.future, then: () async {
        expect(find.text(en.syncing), findsOneWidget);
        expect(find.byType(CircularProgressIndicator), findsOneWidget);
        expect(button(tester).onPressed, isNull);
        await tester.pump(const Duration(seconds: 14));
        expect(await isThere(tester), isTrue);
        expect(find.byType(AlertDialog), findsNothing);

        slow.complete(worked);
        await until(tester, () => shows(en.trashEmptied));
        expect(await isThere(tester), isFalse);
        expect(find.byType(AlertDialog), findsNothing);
        expect(sync.runs, 1);
      });
    });

    for (final (what, answer) in <(String, Future<SyncResult> Function())>[
      ('fails', () async => const SyncResult.failure('offline', offline: true)),
      ('is not in the plan after all', () async => const SyncResult.failure('no', notEntitled: true)),
      ('throws', () async => throw StateError('closed')),
      ('does not end', () => Completer<SyncResult>().future),
    ]) {
      for (final anyway in [false, true]) {
        testWidgets('when the sync $what it asks once: ${anyway ? 'Empty anyway' : 'Cancel'}', (tester) async {
          await confirmed(tester, answer, then: () async {
            await tester.pump(const Duration(seconds: 15));
            await until(tester, () => shows(en.trashSyncFailed));
            await tester.pump(const Duration(seconds: 1));
            expect(await isThere(tester), isTrue);
            expect(find.text(en.syncing), findsNothing);

            await tester.tap(find.text(anyway ? en.trashEmptyAnyway : en.actionCancel));
            await until(tester, () => !shows(en.trashSyncFailed));
            if (anyway) await until(tester, () => shows(en.trashEmptied));
            expect(await isThere(tester), !anyway);
            expect(find.byType(AlertDialog), findsNothing);
            expect(sync.runs, 1);
            if (!anyway) expect(button(tester).onPressed, isNotNull);
          });
        });
      }
    }

    for (final (who, user) in [('another account is signed in', 'other'), ('the user is signed out', null)]) {
      for (final works in [true, false]) {
        testWidgets('when $who during a sync that ${works ? 'works' : 'fails'} it stops, without asking', (tester) async {
          final slow = Completer<SyncResult>();
          await confirmed(tester, () => slow.future, then: () async {
            auth.signIn(user);
            slow.complete(works ? worked : const SyncResult.failure('offline', offline: true));
            await until(tester, () => shows(en.trashAccountChanged));
            expect(find.byType(AlertDialog), findsNothing);
            expect(await isThere(tester), isTrue);
            expect(button(tester).onPressed, isNotNull);
          });
        });
      }

      testWidgets('when $who during the question after a failed sync it stops too', (tester) async {
        await confirmed(tester, () async => const SyncResult.failure('offline', offline: true), then: () async {
          await until(tester, () => shows(en.trashSyncFailed));
          await tester.pump(const Duration(seconds: 1));
          auth.signIn(user);
          await tester.tap(find.text(en.trashEmptyAnyway));
          await until(tester, () => shows(en.trashAccountChanged));
          expect(await isThere(tester), isTrue);
        });
      });
    }

    for (final works in [true, false]) {
      testWidgets('what the sync puts in the trash stays there, ${works ? 'when it works' : 'also with Empty anyway'}',
          (tester) async {
        final slow = Completer<SyncResult>();
        await confirmed(tester, () => slow.future, then: () async {
          await ask(tester, () async {
            await db.into(db.recipes).insert(RecipesCompanion.insert(id: 'cake', cookbookId: 'starter', title: 'Cheesecake'));
            await db.recipeDao.softDeleteRecipe('cake');
            await db.into(db.cookbooks).insert(CookbooksCompanion.insert(id: 'b', name: 'Baking'));
            await db.into(db.recipes).insert(RecipesCompanion.insert(id: 'bread', cookbookId: 'b', title: 'Bread'));
            await db.cookbookDao.deleteCookbook('b');
          });
          await until(tester, () => shows('Cheesecake') && shows('Baking'));
          slow.complete(works ? worked : const SyncResult.failure('offline', offline: true));
          if (!works) {
            await until(tester, () => shows(en.trashSyncFailed));
            await tester.pump(const Duration(seconds: 1));
            await tester.tap(find.text(en.trashEmptyAnyway));
          }
          await until(tester, () => !shows('Apple pie') && shows(en.successDeleted));
          expect(await isThere(tester), isFalse);
          expect({for (final r in await ask(tester, () => db.select(db.recipes).get())) if (r.deletedAt != null) r.id},
              {'cake', 'bread'});
          expect({for (final c in await ask(tester, () => db.select(db.cookbooks).get())) if (c.deletedAt != null) c.id}, {'b'});
          expect(find.text(en.trashEmptied), findsNothing, reason: 'it is not empty');
        });
      });
    }

    for (final (what, user, tier) in [
      ('without Cloud Sync', 'me', SubscriptionTier.free),
      ('signed out', null, SubscriptionTier.premium),
    ]) {
      testWidgets('$what it is emptied at once', (tester) async {
        await confirmed(tester, () async => throw StateError('no sync'), user: user, tier: tier, then: () async {
          await until(tester, () => shows(en.trashEmptied));
          expect(sync.runs, 0);
          expect(await isThere(tester), isFalse);
        });
      });
    }

    testWidgets('a cookbook stays when the sync puts a recipe in it in the trash, and is restored with it',
        (tester) async {
      final slow = Completer<SyncResult>();
      await confirmed(tester, () => slow.future, inTrash: 'Baking', withBread: true, then: () async {
        Future<Map<String, bool>> trashed() async => {
              for (final r in await ask(tester, () => db.select(db.recipes).get()))
                if (r.cookbookId == 'b') r.id: r.deletedAt != null,
            };
        expect(await trashed(), {'bread': true});
        await ask(tester, () async {
          final baking = (await db.cookbookDao.watchDeletedCookbooks().first).single;
          await db.into(db.recipes).insert(RecipesCompanion.insert(
              id: 'cake', cookbookId: 'b', title: 'Cheesecake', deletedAt: Value(baking.deletedAt)));
        });
        await until(tester, () => shows('Cheesecake'));
        slow.complete(worked);
        await until(tester, () => !shows('Bread') && shows(en.successDeleted));
        expect(await trashed(), {'cake': true});
        expect(shows('Baking') && shows('Cheesecake'), isTrue);
        expect(find.text(en.trashEmptied), findsNothing);

        await tester.tap(find.text(en.trashRestore).first);
        await until(tester, () => !shows('Baking') && !shows('Cheesecake'));
        expect(await trashed(), {'cake': false});
        expect((await ask(tester, () => db.cookbookDao.getCookbookById('b')))?.name, 'Baking');
      });
    });

    for (final works in [true, false]) {
      testWidgets('leaving the page during a sync that ${works ? 'works' : 'fails'} empties nothing, and says so',
          (tester) async {
        final slow = Completer<SyncResult>();
        await confirmed(tester, () => slow.future, then: () async {
          open.value = false;
          await tester.pump();
          expect(find.byType(TrashScreen), findsNothing);
          slow.complete(works ? worked : const SyncResult.failure('offline', offline: true));
          await until(tester, () => shows(en.trashNotEmptied));
          expect(find.byType(AlertDialog), findsNothing);
          expect(await isThere(tester), isTrue);
          expect(tester.takeException(), isNull);
        });
      });
    }

    for (final locale in AppLocalizations.supportedLocales) {
      // With a cookbook: the row of a recipe has its own trouble with this size.
      testWidgets('the button and the question fit a phone with large text, ${locale.languageCode}', (tester) async {
        final l10n = await AppLocalizations.delegate.load(locale);
        final slow = Completer<SyncResult>();
        await confirmed(tester, () => slow.future, locale: locale, size: phone, scale: 2, inTrash: 'Baking',
            then: () async {
          expect(find.text(l10n.syncing), findsOneWidget);
          slow.complete(const SyncResult.failure('offline', offline: true));
          await until(tester, () => shows(l10n.trashSyncFailed));
          await tester.pump(const Duration(seconds: 1));
          expect(tester.takeException(), isNull);
          await tester.tap(find.text(l10n.trashEmptyAnyway));
          await until(tester, () => shows(l10n.trashEmptied));
          expect(tester.takeException(), isNull);
        });
      });
    }
  });
}
