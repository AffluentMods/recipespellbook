// Blocking people in the Community: at once on this device, kept for the
// account, sent to the server when it can take it, and honest when it cannot
// (an older server has no blocks). Blocked people leave the feed, the search,
// the followed creators and their own page.
import 'dart:convert';

import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:recipespellbook/database/database.dart';
import 'package:recipespellbook/l10n/app_localizations.dart';
import 'package:recipespellbook/providers/database_provider.dart';
import 'package:recipespellbook/services/auth_service.dart';
import 'package:recipespellbook/services/community_blocks.dart';
import 'package:recipespellbook/services/community_service.dart';
import 'package:recipespellbook/ui/screens/community/community_detail_screen.dart';
import 'package:recipespellbook/ui/screens/community/community_recipe_full_screen.dart';
import 'package:recipespellbook/ui/screens/community/community_screen.dart';
import 'package:recipespellbook/ui/screens/community/creator_profile_screen.dart';
import 'package:recipespellbook/ui/screens/settings/blocked_people_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

final _blocks = CommunityBlocks.instance;

/// A Community of two authors. [hasBlocks]: the server knows blocks.
class _Server {
  bool hasBlocks = true;
  bool down = false;
  bool ratingFails = false;
  bool single = false;
  final blocked = <String, String>{};
  final requests = <String>[];
  final bodies = <String, Map<String, dynamic>>{};

  static http.Response _json(Object body, [int status = 200]) =>
      http.Response.bytes(utf8.encode(jsonEncode(body)), status, headers: {'content-type': 'application/json'});

  Map<String, dynamic> _recipe(String id, String author) => {
        'id': id,
        'title': 'Recipe $id',
        'cookbook': {
          'id': 'pub-$author',
          'title': 'Book of $author',
          'kind': single ? 'recipe' : 'cookbook',
          'publisher': {'id': author, 'name': 'Chef $author'},
        },
      };

  Map<String, dynamic> _pub(String author) => {
        'id': 'pub-$author',
        'title': 'Book of $author',
        'recipeCount': 1,
        'downloadCount': 3,
        'averageRating': 4,
        'ratingCount': 2,
        'kind': single ? 'recipe' : 'cookbook',
        'createdAt': '2026-12-01T00:00:00Z',
        'publisher': {'id': author, 'name': 'Chef $author'},
      };

  MockClient get client => MockClient((r) async {
        final path = r.url.path;
        requests.add('${r.method} $path');
        if (r.body.isNotEmpty) bodies['${r.method} $path'] = jsonDecode(r.body) as Map<String, dynamic>;
        if (down) throw http.ClientException('offline');
        if (path == '/v1/community/blocks') {
          if (!hasBlocks) return _json({'error': 'Not found'}, 404);
          if (r.method == 'POST') {
            final id = (jsonDecode(r.body) as Map)['userId'] as String;
            blocked[id] = 'Chef $id';
            return _json({'ok': true});
          }
          return _json({
            'blocks': [
              for (final e in blocked.entries)
                {'userId': e.key, 'name': e.value, 'avatarUrl': null, 'createdAt': '2026-12-01T00:00:00Z'},
            ],
          });
        }
        if (path.startsWith('/v1/community/blocks/') && r.method == 'DELETE') {
          if (!hasBlocks) return _json({'error': 'Not found'}, 404);
          blocked.remove(path.split('/').last);
          return _json({'ok': true});
        }
        if (path == '/v1/community/recipes') {
          return _json({'recipes': [_recipe('r1', 'ann'), _recipe('r2', 'bob')], 'page': 1, 'total': 2, 'totalPages': 1});
        }
        if (path == '/v1/community') {
          return _json({'publications': [_pub('ann'), _pub('bob')], 'page': 1, 'total': 2, 'totalPages': 1});
        }
        if (path == '/v1/community/me/follows') {
          return _json({'creators': [{'id': 'bob', 'name': 'Chef bob', 'publications': []}]});
        }
        if (path.endsWith('/report')) return _json({'ok': true});
        if (path.endsWith('/rate')) return ratingFails ? _json({'error': 'boom'}, 500) : _json({'averageRating': 5, 'ratingCount': 3, 'yourRating': 5});
        if (path.endsWith('/my-rating')) return _json({'rating': 4});
        if (path.startsWith('/v1/community/creator/')) {
          final id = path.split('/')[4];
          return _json({
            'user': {'id': id, 'name': 'Chef $id', 'memberSince': '2026-01-01T00:00:00Z'},
            'stats': {'totalRecipes': 1, 'followerCount': 0},
            'publications': [_pub(id)],
          });
        }
        if (path.startsWith('/v1/community/pub-')) {
          final author = path.split('-').last;
          return _json({..._pub(author), 'recipes': [{'id': 'r-$author', 'title': 'Recipe of $author'}]});
        }
        return _json({'error': 'Not found'}, 404);
      });
}

Future<void> _settle(WidgetTester tester, {int rounds = 6}) async {
  for (var i = 0; i < rounds; i++) {
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 2)));
    await tester.pump(const Duration(milliseconds: 200));
  }
}

/// The real pages behind a router, at [location].
Future<void> _open(WidgetTester tester, _Server server, String location, Future<void> Function(GoRouter) body) async {
  tester.view.physicalSize = const Size(500, 1400);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await http.runWithClient(() async {
    final db = (await tester.runAsync(() async => AppDatabase.forTesting(NativeDatabase.memory())))!;
    final router = GoRouter(
      initialLocation: '/start',
      routes: [
        GoRoute(path: '/start', builder: (_, __) => const Scaffold(body: Text('Start'))),
        GoRoute(path: '/community', builder: (_, __) => const CommunityScreen()),
        GoRoute(path: '/community/creator/:id', builder: (_, s) => CreatorProfileScreen(userId: s.pathParameters['id']!)),
        GoRoute(path: '/community/:id', builder: (_, s) => CommunityDetailScreen(publicationId: s.pathParameters['id']!)),
        GoRoute(
          path: '/community/:id/recipe/:recipe',
          builder: (_, s) => CommunityRecipeLoaderScreen(
              publicationId: s.pathParameters['id']!, recipeId: s.pathParameters['recipe']),
        ),
        GoRoute(path: '/blocked', builder: (_, __) => const BlockedPeopleScreen()),
      ],
    );
    await tester.pumpWidget(ProviderScope(
      overrides: [databaseProvider.overrideWithValue(db)],
      child: MaterialApp.router(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        routerConfig: router,
      ),
    ));
    router.push(location);
    await _settle(tester);
    await body(router);
    // Let a message on screen go first.
    await tester.pump(const Duration(seconds: 8));
    await tester.pumpAndSettle();
    router.dispose();
    await tester.pumpWidget(const SizedBox());
    await tester.runAsync(db.close);
  }, () => server.client);
}

void main() {
  late _Server server;

  setUp(() {
    server = _Server();
    SharedPreferences.setMockInitialValues({'community_view_mode': 'list'});
    AuthService.instance.debugSetSession(const AuthUser(id: 'me', email: 'me@example.com'), 'token');
    _blocks.debugReset();
  });
  tearDown(() {
    AuthService.instance.debugSetSession(null, null);
    _blocks.debugReset();
  });

  Future<T> on<T>(Future<T> Function() body) => http.runWithClient(body, () => server.client);

  test('a block takes the person out of the feed, the cookbooks and the followed creators', () => on(() async {
        expect(await _blocks.block(userId: 'bob', name: 'Chef bob'), isTrue);
        expect(server.blocked.keys, ['bob']);
        final service = CommunityService.instance;
        expect((await service.browseRecipes(query: 'recipe'))!.recipes.map((r) => r.id), ['r1']);
        expect((await service.browse())!.publications.map((p) => p.id), ['pub-ann']);
        expect(await service.getMyFollows(), isEmpty);
      }));

  test('a server without blocks: hidden here, said so, kept after a restart, and sent later', () => on(() async {
        server.hasBlocks = false;
        expect(await _blocks.block(userId: 'bob', name: 'Chef bob'), isFalse);
        expect(server.requests, contains('DELETE /v1/community/creator/bob/follow'));
        expect(_blocks.isBlocked('bob'), isTrue);

        _blocks.debugReset();
        expect((await CommunityService.instance.browseRecipes())!.recipes.map((r) => r.id), ['r1']);
        expect(await _blocks.refresh(), BlockListState.unsupported);
        expect(_blocks.people.single.saved, isFalse);

        server.hasBlocks = true;
        expect(await _blocks.refresh(), BlockListState.loaded);
        expect(server.blocked.keys, ['bob']);
        expect(_blocks.people.single.saved, isTrue);
      }));

  test('the list follows the server, and belongs to one account', () => on(() async {
        server.blocked['ann'] = 'Chef ann';
        expect(await _blocks.refresh(), BlockListState.loaded);
        expect(_blocks.isBlocked('ann'), isTrue);

        AuthService.instance.debugSetSession(const AuthUser(id: 'other', email: 'o@example.com'), 'token');
        expect(_blocks.isBlocked('ann'), isFalse);
        expect(_blocks.people, isEmpty);
        await _blocks.ensureLoaded();
        expect(_blocks.isBlocked('ann'), isFalse);

        // Unblocked on another device.
        AuthService.instance.debugSetSession(const AuthUser(id: 'me', email: 'me@example.com'), 'token');
        server.blocked.clear();
        await _blocks.refresh();
        expect(_blocks.people, isEmpty);
      }));

  test('an unblock the server did not hear keeps them blocked', () => on(() async {
        await _blocks.block(userId: 'bob', name: 'Chef bob');
        server.down = true;
        expect(await _blocks.unblock('bob'), isFalse);
        expect(_blocks.isBlocked('bob'), isTrue);
        server.down = false;
        expect(await _blocks.unblock('bob'), isTrue);
        expect(server.blocked, isEmpty);
        expect(_blocks.isBlocked('bob'), isFalse);
      }));

  test('nobody blocks themselves', () => on(() async {
        expect(await _blocks.block(userId: 'me'), isFalse);
        expect(_blocks.people, isEmpty);
      }));

  testWidgets('blocking from a profile shows the blocked page, and unblock brings the profile back', (tester) async {
    await _open(tester, server, '/community/creator/bob', (_) async {
      expect(find.text('Book of bob'), findsOneWidget);
      await tester.tap(find.byIcon(Icons.more_horiz_rounded));
      await _settle(tester, rounds: 2);
      await tester.tap(find.text('Block Chef bob'));
      await _settle(tester, rounds: 2);
      expect(find.text('Block Chef bob?'), findsOneWidget);
      await tester.tap(find.widgetWithText(FilledButton, 'Block'));
      await _settle(tester);
      expect(find.text('You blocked Chef bob'), findsOneWidget);
      expect(find.text('Book of bob'), findsNothing);

      await tester.tap(find.text('Unblock'));
      await _settle(tester);
      expect(find.text('Book of bob'), findsOneWidget);
    });
  });

  testWidgets('a report carries the note and then offers to block, which clears the open feed', (tester) async {
    await _open(tester, server, '/community', (router) async {
      expect(find.text('Recipe r2'), findsOneWidget);
      router.push('/community/pub-bob');
      await _settle(tester);
      await tester.tap(find.byIcon(Icons.more_horiz_rounded).last);
      await _settle(tester, rounds: 2);
      await tester.tap(find.text('Report'));
      await _settle(tester, rounds: 2);
      // Nothing to send before a reason is picked.
      expect(tester.widget<FilledButton>(find.widgetWithText(FilledButton, 'Send report')).onPressed, isNull);
      await tester.tap(find.text('Spam or low quality'));
      await tester.enterText(find.byType(TextField).last, '  The same ad five times ');
      await _settle(tester, rounds: 1);
      await tester.tap(find.text('Send report'));
      await _settle(tester);
      expect(server.bodies['POST /v1/community/pub-bob/report'],
          {'reason': 'spam', 'note': 'The same ad five times', 'details': 'The same ad five times'});
      expect(find.text('Report sent'), findsOneWidget);

      await tester.tap(find.text('Block Chef bob'));
      await _settle(tester, rounds: 2);
      await tester.tap(find.widgetWithText(FilledButton, 'Block'));
      await _settle(tester);
      // Back on the feed, without them.
      expect(find.text('Recipe r1'), findsOneWidget);
      expect(find.text('Recipe r2'), findsNothing);
    });
  });

  testWidgets('a recipe published on its own names its author, who can be reported and blocked', (tester) async {
    server.single = true;
    await _open(tester, server, '/community/pub-bob', (_) async {
      expect(find.text('Recipe of bob'), findsOneWidget);
      await tester.tap(find.byIcon(Icons.more_horiz_rounded));
      await _settle(tester, rounds: 2);
      expect(find.text('Report'), findsOneWidget);
      expect(find.text('Block Chef bob'), findsOneWidget);
      await tester.tapAt(const Offset(5, 5));
      await _settle(tester, rounds: 2);

      await tester.tap(find.text('by Chef bob'));
      await _settle(tester);
      expect(find.byType(CreatorProfileScreen), findsOneWidget);
    });
  });

  testWidgets('coming back from a cookbook does not load the feed again', (tester) async {
    await _open(tester, server, '/community', (router) async {
      int loads() => server.requests.where((r) => r == 'GET /v1/community/recipes').length;
      final before = loads();
      await tester.tap(find.textContaining('Book of ann').first);
      await _settle(tester);
      expect(find.byType(CommunityDetailScreen), findsOneWidget);
      router.pop();
      await _settle(tester);
      expect(find.text('Recipe r1'), findsOneWidget);
      expect(loads(), before);
    });
  });

  testWidgets('a rating that does not go through leaves the old stars', (tester) async {
    server.ratingFails = true;
    await _open(tester, server, '/community/pub-ann', (_) async {
      expect(find.byIcon(Icons.star_rounded), findsNWidgets(4));
      await tester.ensureVisible(find.byTooltip('1 out of 5 stars'));
      await tester.tap(find.byTooltip('1 out of 5 stars'));
      await _settle(tester);
      expect(find.byIcon(Icons.star_rounded), findsNWidgets(4));
    });
  });

  testWidgets('the list of blocked people says what is only here, and unblocks', (tester) async {
    server.hasBlocks = false;
    await http.runWithClient(() => _blocks.block(userId: 'bob', name: 'Chef bob'), () => server.client);
    await _open(tester, server, '/blocked', (_) async {
      expect(find.text('Chef bob'), findsOneWidget);
      expect(find.text('On this device only for now'), findsOneWidget);
      await tester.tap(find.text('Unblock'));
      await _settle(tester);
      expect(find.text('Chef bob'), findsNothing);
      expect(find.textContaining('You have not blocked anyone'), findsOneWidget);
    });
  });
}
