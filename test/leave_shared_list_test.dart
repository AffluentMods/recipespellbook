// A shopping list someone else shares is left, never deleted. Deleting it
// used to keep the membership and record every item as deleted, and the next
// sync could then take them off the list of everyone on it.
import 'dart:convert';

import 'package:drift/drift.dart' as drift;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:recipespellbook/data/app_enums.dart';
import 'package:recipespellbook/database/database.dart';
import 'package:recipespellbook/database/sync_journal.dart';
import 'package:recipespellbook/l10n/app_localizations.dart';
import 'package:recipespellbook/providers/database_provider.dart';
import 'package:recipespellbook/services/auth_service.dart';
import 'package:recipespellbook/services/collab_service.dart';
import 'package:recipespellbook/services/home_widget_snapshot.dart' show shoppingLastListPrefKey;
import 'package:recipespellbook/theme/app_theme.dart';
import 'package:recipespellbook/ui/screens/shopping/shopping_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'sync_test_server.dart';

const _share = {
  'id': 'share_1',
  'resourceType': 'shopping_list',
  'resourceId': 'market',
  'permission': 'full',
  'ownerId': 'owner1',
  'sharedWithUserId': 'user1',
};

void main() {
  late SyncTestServer server;
  late AppDatabase db;

  /// The items every push to the shared lists carried.
  final sentItems = <Map<String, dynamic>>[];

  /// What the server says this account may do on which list.
  var permissions = <String, String>{};

  Future<void> join() async {
    await db.into(db.shoppingLists).insert(ShoppingListsCompanion.insert(id: 'market', name: 'Saturday market'));
    for (final name in ['Eggs', 'Bread']) {
      await db.into(db.shoppingListItems).insert(ShoppingListItemsCompanion.insert(id: name, listId: 'market', name: name));
    }
    await CollabService.instance.markCollab('market', 'full');
    permissions = {'market': 'full'};
    server.receivedShares = [_share];
  }

  Future<void> start() async {
    server = SyncTestServer();
    sentItems.clear();
    permissions = {};
    db = await freshInstall();
    CollabService.instance.setDatabase(db);
    server.other = (request) async {
      if (!request.url.path.startsWith('/v1/collab/')) return null;
      if (request.method == 'POST') {
        sentItems.addAll(((jsonDecode(request.body) as Map)['items'] as List).cast<Map<String, dynamic>>());
      }
      return SyncTestServer.json({
        'serverTime': DateTime.now().toUtc().toIso8601String(),
        'lists': <Object>[],
        'items': <Object>[],
        'permissions': permissions,
      });
    };
  }

  Future<List<String>> lists() async => [for (final l in await db.select(db.shoppingLists).get()) l.id];

  group('the service', () {
    setUp(start);
    tearDown(() async {
      AuthService.instance.debugSetSession(null, null);
      CollabService.instance.resetForTesting();
      await db.close();
    });

    test('leaving tells the server and deletes no item for anyone', () async {
      await join();
      expect(await server.run(() => CollabService.instance.isJoinedList('market')), isTrue);
      expect(await server.run(() => CollabService.instance.leaveSharedList('market')), isTrue);

      expect(server.deletedShares, ['share_1']);
      expect(await lists(), isNot(contains('market')));
      expect(await db.select(db.shoppingListItems).get(), isEmpty);
      expect(await SyncJournal.pendingDeletions(db), isEmpty);
      expect(CollabService.instance.isCollab('market'), isFalse);

      // Even a server that still thinks so gets no deletions.
      await server.run(() => CollabService.instance.syncNow());
      await server.run(() => CollabService.instance.syncNow());
      expect(sentItems, isEmpty);
    });

    test('without the server nothing changes', () async {
      await join();
      server.other = (request) async => throw Exception('Failed host lookup');
      server.receivedShares = [_share, {..._share, 'id': 'gone', 'resourceId': 'x'}];
      final offline = http.runWithClient(
        () => CollabService.instance.leaveSharedList('market'),
        () => throw Exception('Failed host lookup'),
      );
      expect(await offline, isFalse);
      expect(await lists(), contains('market'));
      expect(CollabService.instance.isCollab('market'), isTrue);
    });

    test('a list of mine that others are on is not one I joined', () async {
      await join();
      server.receivedShares = [];
      expect(await server.run(() => CollabService.instance.isJoinedList('market')), isFalse);
      expect(await server.run(() => CollabService.instance.isJoinedList('list_default')), isFalse);
    });

    test('a list deleted whole here takes no items off the list of the others', () async {
      await join();
      // What an older version of the app left behind.
      await db.shoppingDao.deleteList('market');
      expect(await SyncJournal.pendingDeletions(db), isNotEmpty);
      await server.run(() => CollabService.instance.syncNow());
      await server.run(() => CollabService.instance.syncNow());
      expect(sentItems.where((i) => i['deletedAt'] != null), isEmpty);
    });
  });

  testWidgets('Delete on a joined list asks to leave it', (tester) async {
    drift.driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
    tester.view.physicalSize = const Size(560, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    Future<void> settle([int rounds = 5]) async {
      for (var i = 0; i < rounds; i++) {
        await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 10)));
        await tester.pump(const Duration(milliseconds: 100));
      }
    }

    await tester.runAsync(() async {
      await start();
      await join();
      await (await SharedPreferences.getInstance()).setString(shoppingLastListPrefKey, 'market');
    });
    await server.run(() async {
      await tester.pumpWidget(ProviderScope(
        overrides: [databaseProvider.overrideWithValue(db)],
        child: MaterialApp(
          theme: AppTheme.lightTheme(AppColorTheme.values.first),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const ShoppingScreen(),
        ),
      ));
      await settle();
      await tester.tap(find.text('Saturday market'));
      await settle();
      final row = find.ancestor(of: find.text('Saturday market').last, matching: find.byType(Row)).first;
      await tester.tap(find.descendant(of: row, matching: find.byTooltip('More')));
      await settle();
      await tester.tap(find.text('Delete').last);
      await settle();
      expect(find.text('Leave list'), findsOneWidget);
      expect(find.widgetWithText(FilledButton, 'Delete'), findsNothing);
      await tester.tap(find.widgetWithText(FilledButton, 'Leave'));
      await settle(8);
    });

    expect(server.deletedShares, ['share_1']);
    final left = await tester.runAsync(lists);
    expect(left, isNot(contains('market')));
    expect(await tester.runAsync(() => SyncJournal.pendingDeletions(db)), isEmpty);
    await tester.pumpWidget(const SizedBox());
    await settle();
    AuthService.instance.debugSetSession(null, null);
    CollabService.instance.resetForTesting();
    await tester.runAsync(() => db.close().timeout(const Duration(seconds: 2), onTimeout: () {}));
  }, timeout: const Timeout(Duration(seconds: 120)));
}
