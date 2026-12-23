// Signing in with another account on a device that holds somebody's recipes:
// the person is asked, and nobody's recipes are mixed, sent or lost without
// that.
import 'dart:convert';

import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:recipespellbook/database/database.dart';
import 'package:recipespellbook/database/library_files.dart';
import 'package:recipespellbook/models/user_doc_items.dart';
import 'package:recipespellbook/providers/auth_provider.dart';
import 'package:recipespellbook/providers/database_provider.dart';
import 'package:recipespellbook/providers/library_provider.dart';
import 'package:recipespellbook/services/auth_service.dart';
import 'package:recipespellbook/services/device_data_wiper.dart';
import 'package:recipespellbook/services/sync_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'backup_restore_support.dart';

const _anna = AuthUser(id: 'anna', email: 'anna@example.com');
const _ben = AuthUser(id: 'ben', email: 'ben@example.com');

void main() {
  final phones = Phones.install();
  late ProviderContainer container;
  final keychain = <String, String>{};
  final asked = <int>[];
  LibraryChoice? answer;

  setUp(() async {
    keychain.clear();
    asked.clear();
    debugDefaultTargetPlatformOverride = TargetPlatform.windows; // no push service in a test
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(
        const MethodChannel('plugins.it_nomads.com/flutter_secure_storage'), (call) async {
      final args = (call.arguments as Map).cast<String, Object?>();
      final key = args['key'] as String?;
      return switch (call.method) {
        'read' => keychain[key],
        'write' => (keychain[key!] = args['value'] as String) == '' ? null : null,
        'delete' => keychain.remove(key) == '' ? null : null,
        _ => null,
      };
    });
    SharedPreferences.setMockInitialValues({'pantry_updated_at': 5});
    phones('phone').use();
    container = ProviderContainer();
    SyncService.instance.setDatabase(container.read(databaseProvider));
    container.read(authProvider.notifier).askAboutLibrary = (user, recipes) async {
      asked.add(recipes);
      return answer;
    };
  });
  tearDown(() async {
    debugDefaultTargetPlatformOverride = null;
    SyncService.instance.reset();
    AuthService.instance.debugSetSession(null, null);
    await container.read(databaseProvider).close();
    container.dispose();
  });

  AppDatabase db() => container.read(databaseProvider);
  Future<void> signIn(AuthUser user) async {
    AuthService.instance.debugSetSession(user, 'jwt');
    await container.read(authProvider.notifier).handleSignInResult(AuthState(user: user, jwt: 'jwt'));
  }

  Future<void> add(String title) =>
      db().into(db().recipes).insert(RecipesCompanion.insert(id: title, cookbookId: 'starter', title: title));
  Future<bool> has(String id) async => await db().recipeDao.getRecipeById(id) != null;

  test('kept separate: each has a library, and signing back in brings it back', () async {
    await signIn(_anna);
    await add('Anna soup');
    answer = LibraryChoice.separate;
    await signIn(_ben);
    expect(asked, [1]);
    expect(await has('Anna soup'), isFalse);
    expect(await db().cookbookDao.getAllCookbooks(), isNotEmpty, reason: 'a new library has its first cookbook');
    expect((await SharedPreferences.getInstance()).get('pantry_updated_at'), isNull);
    await add('Ben stew');

    await signIn(_anna);
    expect(asked, hasLength(1), reason: 'she has a library here: nothing to ask');
    expect(await has('Anna soup'), isTrue);
    expect(await has('Ben stew'), isFalse);
    expect((await SharedPreferences.getInstance()).get('pantry_updated_at'), 5);
    await signIn(_ben);
    expect(await has('Ben stew'), isTrue);
  });

  test('after "Delete everything" by one, the other still gets the library of their own', () async {
    await signIn(_anna);
    await add('Anna soup');
    answer = LibraryChoice.separate;
    await signIn(_ben);
    await add('Ben stew');
    final bens = await LibraryFiles.ofUser('ben');
    await signIn(_anna);

    await db().deleteAllUserData();
    await DeviceDataWiper.wipe(keep: null);
    expect(await AuthService.instance.getLastBoundUserId(), isNull);
    await signIn(_ben);
    expect(await has('Ben stew'), isTrue);
    expect(await LibraryFiles.ofUser('ben'), bens);
    expect(asked, hasLength(1));

    // The first library is nobody's now: whoever keeps apart next gets it.
    await signIn(_anna);
    expect(asked, hasLength(2));
    expect(await LibraryFiles.ofUser('anna'), LibraryFiles.mainKey);
    expect(await has('Ben stew'), isFalse);
    expect(await LibraryFiles.ofUser('ben'), bens);
  });

  test('a library that is recorded as somebody else\'s is not taken without asking', () async {
    await signIn(_anna);
    await add('Anna soup');
    await AuthService.instance.forgetLastBoundUserId(); // the keychain was lost
    answer = LibraryChoice.separate;
    await signIn(_ben);
    expect(asked, [1]);
    expect(await has('Anna soup'), isFalse);
    expect(await LibraryFiles.ofUser('anna'), LibraryFiles.mainKey);
  });

  test('the record of a library is never overwritten', () async {
    await LibraryFiles.assign('ben', 'library2');
    await LibraryFiles.assign('ben', LibraryFiles.mainKey);
    expect(await LibraryFiles.ofUser('ben'), 'library2');
  });

  group('the app was closed while the question was open', () {
    Future<void> restart(AuthUser user) async {
      SharedPreferences.setMockInitialValues({
        for (final key in (await SharedPreferences.getInstance()).getKeys())
          key: (await SharedPreferences.getInstance()).get(key)!,
      });
      keychain['auth_jwt'] = 'jwt';
      keychain['auth_user'] = jsonEncode(user.toJson());
      await http.runWithClient(
          () => container.read(authProvider.notifier).initialize(), () => MockClient((_) async => throw http.ClientException('offline')));
    }

    test('nobody is signed in, and the recipes stay whose they were', () async {
      await signIn(_anna);
      await add('Anna soup');
      await restart(_ben);
      expect(container.read(authProvider).isSignedIn, isFalse);
      expect(await LibraryFiles.ofUser('anna'), LibraryFiles.mainKey);
      expect(await LibraryFiles.ofUser('ben'), isNull);
    });

    test('the library of the account that is signed in is opened', () async {
      await signIn(_anna);
      await add('Anna soup');
      answer = LibraryChoice.separate;
      await signIn(_ben);
      await add('Ben stew');
      await signIn(_anna);
      await restart(_ben);
      expect(container.read(authProvider).user?.id, 'ben');
      expect(await has('Ben stew'), isTrue);
    });
  });

  group('asked whenever something here is somebody\'s own', () {
    final now = DateTime.now();
    final things = <String, Future<void> Function()>{
      'a shopping item': () => db().shoppingDao
          .insertItem(ShoppingListItemsCompanion.insert(id: 'milk', listId: 'list_default', name: 'Milk')),
      'a shopping list': () => db().into(db().shoppingLists).insert(ShoppingListsCompanion.insert(id: 'party', name: 'Party')),
      'a planned meal': () => db().into(db().mealPlans).insert(MealPlansCompanion.insert(id: 'mp', date: now)),
      'a cookbook': () => db().into(db().cookbooks).insert(CookbooksCompanion.insert(id: 'mine', name: 'Mine')),
      'a tag': () => db().into(db().tags).insert(TagsCompanion.insert(id: 'tag_1', name: 'Mine')),
      'a category': () => db().into(db().customCategories)
          .insert(CustomCategoriesCompanion.insert(id: 'cc', cookbookId: 'starter', name: 'Mine')),
      'a menu': () => db().userDocsDao.putItem(UserDocKeys.menus, 'm', {'name': 'Mine'}),
      'a recipe in the trash': () => db().into(db().recipes)
          .insert(RecipesCompanion.insert(id: 'old', cookbookId: 'starter', title: 'Old', deletedAt: Value(now))),
      'the pantry': () async => (await SharedPreferences.getInstance()).setString('pantry_items', '["rice"]'),
    };
    for (final MapEntry(key: name, value: make) in things.entries) {
      test(name, () async {
        await signIn(_anna);
        await make();
        answer = null;
        await signIn(_ben);
        expect(asked, [0]);
        expect(container.read(authProvider).isSignedIn, isFalse);
      });
    }
  });

  test('added: the same library, now with the new account', () async {
    await signIn(_anna);
    await add('Anna soup');
    answer = LibraryChoice.add;
    await signIn(_ben);
    expect(await has('Anna soup'), isTrue);
    expect(await LibraryFiles.ofUser('ben'), LibraryFiles.mainKey);
    expect(await LibraryFiles.ofUser('anna'), isNull);
    expect(container.read(authProvider).user?.id, 'ben');
  });

  test('closed without an answer: nobody is signed in, and nothing changed', () async {
    await signIn(_anna);
    await add('Anna soup');
    answer = null;
    await signIn(_ben);
    expect(container.read(authProvider).isSignedIn, isFalse);
    expect(await has('Anna soup'), isTrue);
    expect(await LibraryFiles.ofUser('anna'), LibraryFiles.mainKey);
    await signIn(_anna);
    expect(asked, hasLength(1));
  });

  test('the starter cookbook in another language is nobody\'s own', () async {
    await (db().update(db().cookbooks)..where((c) => c.id.equals('starter')))
        .write(const CookbooksCompanion(name: Value('Meine Rezepte')));
    expect(await container.read(libraryProvider).hasOwnThings(), isFalse);
    await (db().update(db().cookbooks)..where((c) => c.id.equals('starter')))
        .write(const CookbooksCompanion(name: Value('Omas Buch')));
    expect(await container.read(libraryProvider).hasOwnThings(), isTrue);
  });

  test('only starter recipes here: nothing to ask', () async {
    await signIn(_anna);
    await signIn(_ben);
    expect(asked, isEmpty);
    expect(container.read(authProvider).user?.id, 'ben');
  });
}
