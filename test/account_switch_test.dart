// Signing in with another account on a device that holds somebody's recipes:
// the person is asked, and nobody's recipes are mixed, sent or lost without
// that.
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:recipespellbook/database/database.dart';
import 'package:recipespellbook/database/library_files.dart';
import 'package:recipespellbook/providers/auth_provider.dart';
import 'package:recipespellbook/providers/database_provider.dart';
import 'package:recipespellbook/providers/library_provider.dart';
import 'package:recipespellbook/services/auth_service.dart';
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

  test('only starter recipes here: nothing to ask', () async {
    await signIn(_anna);
    await signIn(_ben);
    expect(asked, isEmpty);
    expect(container.read(authProvider).user?.id, 'ben');
  });
}
