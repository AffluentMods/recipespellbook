// Share links: a live link can be turned off, taking a person off also ends
// the link they came in by, stop sharing really ends all access or says it
// did not, and "My shared links" shows what is out there. Also against an
// older server that does not send a link's kind or turn links off by itself.
import 'dart:convert';

import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:recipespellbook/database/database.dart';
import 'package:recipespellbook/l10n/app_localizations.dart';
import 'package:recipespellbook/providers/database_provider.dart';
import 'package:recipespellbook/services/auth_service.dart';
import 'package:recipespellbook/services/collab_service.dart';
import 'package:recipespellbook/services/family_service.dart';
import 'package:recipespellbook/ui/screens/settings/shared_links_screen.dart';
import 'package:recipespellbook/ui/widgets/family_share_sheet.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _Server {
  bool old = false;
  bool linkOffFails = false;
  bool listDown = false;
  final links = <String, Map<String, dynamic>>{};
  final shares = <String, String>{'s1': 'Rowdy', 's2': 'Kim'};
  final calls = <String>[];
  final created = <Map<String, dynamic>>[];

  _Server() {
    addLink('live1', 'shopping_list', 'list_9', live: true);
    addLink('copy1', 'recipe', 'r1', live: false);
    addLink('other', 'shopping_list', 'list_8', live: true);
  }

  void addLink(String code, String type, String id, {required bool live}) => links[code] = {
        'code': code,
        'url': 'https://recipespellbook.app/s/$code',
        'resourceType': type,
        'resourceId': id,
        'kind': live ? 'collab' : 'snapshot',
        'permission': live ? 'check' : null,
        'expiresAt': DateTime.now().add(live ? const Duration(days: 36500) : const Duration(hours: 5)).toIso8601String(),
        'createdAt': DateTime.now().toIso8601String(),
      };

  static http.Response _json(Object body, [int status = 200]) => http.Response(jsonEncode(body), status);

  MockClient get client => MockClient((r) async {
        final path = r.url.path;
        calls.add('${r.method} $path');
        if (path == '/v1/share' && r.method == 'GET') {
          if (listDown) return _json({'error': 'x'}, 500);
          return _json({
            'links': [
              for (final l in links.values)
                {
                  for (final e in l.entries)
                    if (!old || (e.key != 'kind' && e.key != 'permission')) e.key: e.value,
                },
            ],
          });
        }
        if (path == '/v1/share' && r.method == 'POST') {
          final body = jsonDecode(r.body) as Map<String, dynamic>;
          created.add(body);
          addLink('new${created.length}', body['resourceType'] as String, body['resourceId'] as String, live: true);
          return _json(links['new${created.length}']!, 201);
        }
        if (path.startsWith('/v1/share/') && r.method == 'DELETE') {
          if (linkOffFails) return _json({'error': 'x'}, 500);
          return links.remove(path.split('/').last) == null ? _json({'error': 'gone'}, 404) : _json({'success': true});
        }
        if (path.startsWith('/v1/family/shares/') && r.method == 'DELETE') {
          shares.remove(path.split('/').last);
          if (!old) links.removeWhere((_, l) => l['resourceId'] == 'list_9');
          return _json({'success': true});
        }
        if (path == '/v1/family/shares/shopping_list/list_9') {
          return _json({
            'shares': [
              for (final s in shares.entries)
                {
                  'id': s.key,
                  'resourceType': 'shopping_list',
                  'resourceId': 'list_9',
                  'permission': 'full',
                  'sharedWith': {'name': s.value},
                },
            ],
          });
        }
        return _json({'error': 'Not found'}, 404);
      });
}

void main() {
  late _Server server;
  late AppDatabase db;
  final family = FamilyService.instance;

  setUp(() async {
    server = _Server();
    SharedPreferences.setMockInitialValues({});
    AuthService.instance.debugSetSession(const AuthUser(id: 'me', email: 'me@example.com'), 'jwt');
    CollabService.instance.resetForTesting();
    db = AppDatabase.forTesting(NativeDatabase.memory());
    CollabService.instance.setDatabase(db);
    await db.into(db.shoppingLists).insert(ShoppingListsCompanion.insert(id: 'list_9', name: 'Weekend'));
  });
  tearDown(() async {
    AuthService.instance.debugSetSession(null, null);
    CollabService.instance.resetForTesting();
    await db.close().timeout(const Duration(seconds: 2), onTimeout: () {});
  });

  Future<T> on<T>(Future<T> Function() body) => http.runWithClient(body, () => server.client);

  for (final old in [false, true]) {
    group(old ? 'older server' : 'server', () {
      setUp(() => server.old = old);

      test('stop sharing ends the link and everyone on it, nothing else', () async {
        await CollabService.instance.markCollab('list_9', 'full');
        expect(await on(() => family.stopSharing('shopping_list', 'list_9')), isTrue);
        expect(server.links.keys, ['copy1', 'other']);
        expect(server.shares, isEmpty);
        expect(CollabService.instance.isCollab('list_9'), isFalse);
      });

      test('taking a person off ends the link they came in by', () async {
        final shares = (await on(() => family.loadShares('shopping_list', 'list_9')))!;
        expect(await on(() => family.removePerson(shares.first)), isTrue);
        expect(server.shares.keys, ['s2']);
        expect(server.links.keys, ['copy1', 'other']);
      });

      test('live and one-time links are told apart', () async {
        final links = (await on(family.getMyShareLinks))!;
        expect({for (final l in links) l.code: l.isLive}, {'live1': true, 'copy1': false, 'other': true});
      });
    });
  }

  test('stop sharing says so when the link stays on, and keeps the people', () async {
    server.linkOffFails = true;
    expect(await on(() => family.stopSharing('shopping_list', 'list_9')), isFalse);
    expect(server.shares, hasLength(2));
  });

  test('links that did not load are not "no links"', () async {
    server.listDown = true;
    expect(await on(family.getMyShareLinks), isNull);
    expect(await on(() => family.stopSharing('shopping_list', 'list_9')), isFalse);
  });

  // The database answers outside the test clock, so time passes both ways.
  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 12; i++) {
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 5)));
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  Future<void> pump(WidgetTester tester, Widget home) async {
    tester.view.physicalSize = const Size(1100, 2600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(ProviderScope(
      overrides: [databaseProvider.overrideWithValue(db)],
      child: MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: home,
      ),
    ));
    await settle(tester);
  }

  Future<void> settleMessages(WidgetTester tester) async {
    await tester.pump(const Duration(seconds: 8));
    await settle(tester);
  }

  testWidgets('My shared links lists each link and turns it off', (tester) async {
    await on(() async {
      await pump(tester, const SharedLinksScreen());
      expect(find.text('Live links'), findsOneWidget);
      expect(find.text('One-time links'), findsOneWidget);
      expect(find.text('Weekend'), findsOneWidget);
      expect(find.textContaining('Works for 5 more hours'), findsOneWidget);

      await tester.tap(find.text('Turn off').first);
      await settle(tester);
      expect(server.links.containsKey('live1'), isFalse);
      expect(find.text('Weekend'), findsNothing);
      await settleMessages(tester);
    });
    await tester.pumpWidget(const SizedBox());
    await settle(tester);
  });

  testWidgets('the share sheet shows the link that is out, and a new one after removing someone', (tester) async {
    await on(() async {
      await pump(
        tester,
        Scaffold(
          body: Builder(
            builder: (context) => TextButton(
              onPressed: () => showResourceShareSheet(context,
                  resourceType: 'shopping_list', resourceId: 'list_9', resourceName: 'Weekend'),
              child: const Text('open'),
            ),
          ),
        ),
      );
      await tester.tap(find.text('open'));
      await settle(tester);
      expect(find.text('https://recipespellbook.app/s/live1'), findsOneWidget);
      expect(find.text('Check items'), findsOneWidget, reason: 'the link says what people who join may do');

      await tester.tap(find.byTooltip('Remove').first);
      await settle(tester);
      expect(find.text('Remove Rowdy?'), findsOneWidget);
      expect(server.shares, hasLength(2));
      await tester.tap(find.widgetWithText(FilledButton, 'Remove'));
      await settle(tester);
      expect(server.shares.values, ['Kim']);
      expect(find.text('https://recipespellbook.app/s/live1'), findsNothing);
      await settleMessages(tester);

      await tester.tap(find.text('Create invite link'));
      await settle(tester);
      expect(server.created.single['rotate'], isTrue);
      expect(find.text('https://recipespellbook.app/s/new1'), findsOneWidget);
      await settleMessages(tester);

      await tester.drag(find.byType(ListView), const Offset(0, -300));
      await settle(tester);
      await tester.tap(find.text('Stop sharing'));
      await settle(tester);
      await tester.tap(find.widgetWithText(FilledButton, 'Stop sharing'));
      await settle(tester);
      expect(server.shares, isEmpty);
      expect(server.links.keys, ['copy1', 'other']);
      await settleMessages(tester);
    });
    await tester.pumpWidget(const SizedBox());
    await settle(tester);
  });
}
