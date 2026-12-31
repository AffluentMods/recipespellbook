import 'dart:convert';
import 'dart:io';
import 'dart:ui' show Locale;

import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:path/path.dart' as p;
import 'package:recipespellbook/database/database.dart';
import 'package:recipespellbook/l10n/app_localizations.dart';
import 'package:recipespellbook/models/recipe_extras.dart';
import 'package:recipespellbook/models/recipe_pair.dart';
import 'package:recipespellbook/providers/recipe_pairs_provider.dart';
import 'package:recipespellbook/services/auth_service.dart';
import 'package:recipespellbook/services/collab_service.dart';
import 'package:recipespellbook/services/community_cookbook_writer.dart';
import 'package:recipespellbook/services/community_photo_uploader.dart';
import 'package:recipespellbook/services/community_publish_pipeline.dart';
import 'package:recipespellbook/services/community_service.dart';
import 'package:recipespellbook/services/image_service.dart';
import 'package:recipespellbook/services/recipe_photos.dart';
import 'package:recipespellbook/services/share_snapshot.dart';
import 'package:recipespellbook/services/sync_service.dart';
import 'package:recipespellbook/services/transfer_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../backup_restore_support.dart';
import '../sync_test_server.dart';
import '../transfer_barcode_support.dart';

const _book = 'cb_dinners';

CookEntry _cooked(String id, int day, [String? note]) =>
    CookEntry(id: id, at: DateTime.utc(2026, 11, day), note: note);

Map<String, dynamic> _recipeMap(String id, String title, [Map<String, dynamic> more = const {}]) => {
      'id': id,
      'title': title,
      'ingredients': [
        {'id': '${id}_ing_0', 'sortOrder': 0, 'name': 'short ribs'},
      ],
      'steps': [
        {'id': '${id}_step_0', 'sortOrder': 0, 'instruction': 'Sear the beef.'},
        {'id': '${id}_step_1', 'sortOrder': 1, 'instruction': 'Braise until tender.'},
      ],
      ...more,
    };

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  final phones = Phones.install();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    CollabService.instance.resetForTesting();
  });

  group('backup and import carrying (pair, myNotes, After 2.7.1 fixes)', () {
    Future<void> seedPair(Phone phone, {String? myNotes}) async {
      await phone.db.into(phone.db.cookbooks).insert(CookbooksCompanion.insert(id: _book, name: 'Dinners'));
      await phone.db.into(phone.db.recipes).insert(RecipesCompanion.insert(
            id: 'r_home',
            cookbookId: _book,
            title: 'Short Ribs',
            notes: const Value('Cookbook note'),
            extrasJson: Value(RecipeExtras(
              pair: const RecipePair(withId: 'r_chef', role: PairRole.home),
              myNotes: myNotes,
              cookLog: [_cooked('c1', 2, 'Great')],
              videoUrl: 'https://example.com/home',
            ).encode()),
          ));
      await phone.db.into(phone.db.recipes).insert(RecipesCompanion.insert(
            id: 'r_chef',
            cookbookId: _book,
            title: 'Short Ribs on the Bone',
            extrasJson: Value(const RecipeExtras(
              pair: RecipePair(withId: 'r_home', role: PairRole.chef),
            ).encode()),
          ));
    }

    test('exportAll includes myNotes and pair; exportCookbook strips myNotes and cookLog', () async {
      final phone = phones('exporter')..use();
      await seedPair(phone, myNotes: 'Private family tip');

      final full = await phone.service.exportAll();
      final fullCb = (full['cookbooks'] as List)
          .cast<Map<String, dynamic>>()
          .firstWhere((c) => c['id'] == _book);
      final fullHome = (fullCb['recipes'] as List)
          .cast<Map<String, dynamic>>()
          .firstWhere((r) => r['id'] == 'r_home');
      final fullExtras = RecipeExtras.parse(fullHome['extras'] as String?);
      expect(fullExtras.myNotes, 'Private family tip');
      expect(fullExtras.pair, const RecipePair(withId: 'r_chef', role: PairRole.home));
      expect(fullExtras.cookLog, hasLength(1));

      final shared = await phone.service.exportCookbook(_book);
      final sharedHome = (shared['recipes'] as List)
          .cast<Map<String, dynamic>>()
          .firstWhere((r) => r['id'] == 'r_home');
      final sharedExtras = RecipeExtras.parse(sharedHome['extras'] as String?);
      expect(sharedExtras.myNotes, isNull);
      expect(sharedExtras.cookLog, isEmpty);
      expect(sharedExtras.pair, const RecipePair(withId: 'r_chef', role: PairRole.home));
      expect(sharedExtras.videoUrl, 'https://example.com/home');
    });

    test('restore on empty DB, over same library, and as a copy (remapped ids)', () async {
      final src = phones('src')..use();
      await seedPair(src, myNotes: 'Keep this personal note');
      final backup = await src.service.exportAll();

      // 1. Empty DB restore.
      final empty = phones('empty')..use();
      final resEmpty = await empty.service.importData(throughFile(backup), updateExisting: true);
      expect(resEmpty.success, isTrue, reason: resEmpty.message);
      expect(await loadRecipePairs(empty.db), {
        'r_home': const ResolvedRecipePair(partnerId: 'r_chef', role: PairRole.home),
        'r_chef': const ResolvedRecipePair(partnerId: 'r_home', role: PairRole.chef),
      });
      final restoredHome = await empty.db.recipeDao.getRecipeById('r_home');
      expect(RecipeExtras.parse(restoredHome!.extrasJson).myNotes, 'Keep this personal note');

      // 2. Restore over same library does NOT overwrite a working pair the user changed.
      await empty.db.into(empty.db.recipes).insert(RecipesCompanion.insert(
            id: 'r_custom_chef',
            cookbookId: _book,
            title: 'My Custom Chef Ribs',
          ));
      await empty.db.recipeDao.pairRecipes('r_home', 'r_custom_chef');
      // Age local rows so backup replaces them.
      await (empty.db.update(empty.db.recipes)).write(RecipesCompanion(updatedAt: Value(DateTime(2024, 1, 1))));
      final resOver = await empty.service.importData(throughFile(backup), updateExisting: true);
      expect(resOver.success, isTrue, reason: resOver.message);
      expect(await loadRecipePairs(empty.db), {
        'r_home': const ResolvedRecipePair(partnerId: 'r_custom_chef', role: PairRole.home),
        'r_custom_chef': const ResolvedRecipePair(partnerId: 'r_home', role: PairRole.chef),
      });

      // 3. Restore as a copy (updateExisting: false) gives new ids and remaps pair.with.
      final resCopy = await empty.service.importData(throughFile(backup), updateExisting: false);
      expect(resCopy.success, isTrue, reason: resCopy.message);
      final allPairs = await loadRecipePairs(empty.db);
      expect(allPairs.length, 4, reason: 'original pair + copied pair with remapped ids');
      final copiedIds = allPairs.keys.where((id) => id != 'r_home' && id != 'r_custom_chef').toList();
      expect(copiedIds, hasLength(2));
      expect(allPairs[copiedIds[0]]!.partnerId, copiedIds[1]);
      expect(allPairs[copiedIds[1]]!.partnerId, copiedIds[0]);
      expect(allPairs[copiedIds[0]]!.role, allPairs[copiedIds[1]]!.role.opposite);
    });

    test('backup restore as a copy preserves unknown nested keys inside pair across id remap', () async {
      final phone = phones('nested_backup')..use();
      final data = {
        'version': 2,
        'cookbooks': [
          {
            'id': _book,
            'name': 'Dinners',
            'recipes': [
              _recipeMap('r_home', 'Short Ribs', {
                'pair': {
                  'with': 'r_chef',
                  'as': 'home',
                  'futureTag': 'weeknight',
                  'futureMeta': {'v': 3},
                },
              }),
              _recipeMap('r_chef', 'Short Ribs Chef', {
                'pair': {
                  'with': 'r_home',
                  'as': 'chef',
                  'futureTag': 'weekend',
                },
              }),
            ],
          },
        ],
      };

      // First import, then import again with updateExisting: false to force new remapped ids.
      expect((await phone.service.importData(throughFile(data), updateExisting: true)).success, isTrue);
      expect((await phone.service.importData(throughFile(data), updateExisting: false)).success, isTrue);

      final allPairs = await loadRecipePairs(phone.db);
      expect(allPairs.length, 4);
      final copiedIds = allPairs.keys.where((id) => id != 'r_home' && id != 'r_chef').toList();
      expect(copiedIds, hasLength(2));
      final copiedHomeId = copiedIds.firstWhere((id) => allPairs[id]!.role == PairRole.home);
      final copiedChefId = copiedIds.firstWhere((id) => allPairs[id]!.role == PairRole.chef);

      final copiedHomeJson = jsonDecode((await phone.db.recipeDao.getRecipeById(copiedHomeId))!.extrasJson!) as Map<String, dynamic>;
      expect(copiedHomeJson['pair'], {
        'with': copiedChefId,
        'as': 'home',
        'futureTag': 'weeknight',
        'futureMeta': {'v': 3},
      });
      final copiedChefJson = jsonDecode((await phone.db.recipeDao.getRecipeById(copiedChefId))!.extrasJson!) as Map<String, dynamic>;
      expect(copiedChefJson['pair'], {
        'with': copiedHomeId,
        'as': 'chef',
        'futureTag': 'weekend',
      });
    });

    test('ZIP with top-level pair imported twice keeps cookLog, video, myNotes, step photos, lastViewedAt, and original',
        () async {
      final phone = phones('phone')..use();
      await phone.db.into(phone.db.cookbooks).insert(CookbooksCompanion.insert(id: _book, name: 'Dinners'));
      final viewedAt = DateTime(2026, 12, 15, 18, 30);
      final stepPhoto0 = File(p.join(phone.docs.path, 'step0.jpg'))..writeAsBytesSync(photo(1));
      final stepPhoto1 = File(p.join(phone.docs.path, 'step1.jpg'))..writeAsBytesSync(photo(2));

      await phone.db.into(phone.db.recipes).insert(RecipesCompanion.insert(
            id: 'r_home',
            cookbookId: _book,
            title: 'Short Ribs',
            notes: const Value('Old author note'),
            lastViewedAt: Value(viewedAt),
            updatedAt: Value(DateTime(2025, 1, 1)),
            extrasJson: Value(RecipeExtras(
              videoUrl: 'https://example.com/my-video',
              cookLog: [_cooked('c1', 5, 'Tender')],
              removedCooks: const ['c0'],
              myNotes: 'Add rosemary sprig',
              original: const {'title': 'Cotes de boeuf'},
            ).encode()),
          ));
      await phone.db.into(phone.db.steps).insert(StepsCompanion.insert(
            id: 'r_home_step_0',
            recipeId: 'r_home',
            sortOrder: 0,
            instruction: 'Sear the beef.',
            imagePath: Value(stepPhoto0.path),
            imageServerPath: const Value('u1/step0.jpg'),
          ));
      await phone.db.into(phone.db.steps).insert(StepsCompanion.insert(
            id: 'r_home_step_1',
            recipeId: 'r_home',
            sortOrder: 1,
            instruction: 'Braise until tender.',
            imagePath: Value(stepPhoto1.path),
            imageServerPath: const Value('u1/step1.jpg'),
          ));
      await phone.db.into(phone.db.recipes).insert(RecipesCompanion.insert(
            id: 'r_chef',
            cookbookId: _book,
            title: 'Short Ribs on the Bone',
            updatedAt: Value(DateTime(2025, 1, 1)),
          ));

      // Flagship ZIP format: top-level `pair`, no `extras`, new step inserted above + step 1 slightly reworded.
      final zipData = {
        'version': 2,
        'cookbooks': [
          {
            'id': _book,
            'name': 'Dinners',
            'recipes': [
              {
                'id': 'r_home',
                'title': 'Short Ribs',
                'notes': 'Updated author note',
                'lastViewedAt': null,
                'pair': {'with': 'r_chef', 'as': 'home'},
                'ingredients': [
                  {'id': 'i0', 'sortOrder': 0, 'name': 'short ribs'},
                ],
                'steps': [
                  {'id': 's_pre', 'sortOrder': 0, 'instruction': 'Pat the beef dry.'},
                  {'id': 's0', 'sortOrder': 1, 'instruction': 'Sear the beef.'},
                  {'id': 's1', 'sortOrder': 2, 'instruction': 'Braise low and slow until tender.'},
                  {'id': 's2', 'sortOrder': 3, 'instruction': 'Rest 10 minutes.', 'imagePath': 'images/recipes/new_step.jpg'},
                ],
              },
              _recipeMap('r_chef', 'Short Ribs on the Bone', {
                'pair': {'with': 'r_home', 'as': 'chef'},
              }),
            ],
          },
        ],
      };
      final zipFile = File(phone.file('flagship.zip'))
        ..writeAsBytesSync(zipOf({
          'data.json': jsonBytes(zipData),
          'images/recipes/new_step.jpg': photo(3),
        }));

      for (var run = 0; run < 2; run++) {
        final result = await phone.service.importFromZipPath(zipFile.path, updateExisting: true);
        expect(result.success, isTrue, reason: result.message);

        expect(await loadRecipePairs(phone.db), {
          'r_home': const ResolvedRecipePair(partnerId: 'r_chef', role: PairRole.home),
          'r_chef': const ResolvedRecipePair(partnerId: 'r_home', role: PairRole.chef),
        });

        final home = (await phone.db.recipeDao.getRecipeById('r_home'))!;
        expect(home.notes, 'Updated author note');
        expect(home.lastViewedAt, viewedAt);

        final extras = RecipeExtras.parse(home.extrasJson);
        expect(extras.myNotes, 'Add rosemary sprig');
        expect(extras.videoUrl, 'https://example.com/my-video');
        expect(extras.cookLog.single.id, 'c1');
        expect(extras.removedCooks, ['c0']);
        expect(extras.original, {'title': 'Cotes de boeuf'});

        final steps = await phone.db.recipeDao.getStepsForRecipe('r_home');
        expect(steps, hasLength(4));
        // Step 0 ("Sear the beef.") shifted to sortOrder 1 and kept its photo!
        expect((steps[1].imagePath, steps[1].imageServerPath), (stepPhoto0.path, 'u1/step0.jpg'));
        // New step 3 got the incoming ZIP photo.
        expect(File(steps[3].imagePath!).readAsBytesSync(), photo(3));
      }
    });

    test('non-own cookbook ZIP with extras does NOT overwrite user myNotes, cookLog, original, or lastViewedAt',
        () async {
      final phone = phones('phone')..use();
      await phone.db.into(phone.db.cookbooks).insert(CookbooksCompanion.insert(id: _book, name: 'Dinners'));
      final myViewed = DateTime(2026, 12, 10, 12, 0);
      await phone.db.into(phone.db.recipes).insert(RecipesCompanion.insert(
            id: 'r_soup',
            cookbookId: _book,
            title: 'Soup',
            lastViewedAt: Value(myViewed),
            updatedAt: Value(DateTime(2025, 1, 1)),
            extrasJson: Value(RecipeExtras(
              cookLog: [_cooked('mine', 3)],
              myNotes: 'My secret spice blend',
              original: const {'title': 'Soupe'},
            ).encode()),
          ));

      // Single-cookbook (v1, own == false) file carrying stranger's extras and lastViewedAt.
      final foreignData = {
        'version': 1,
        'cookbook': {'id': _book, 'name': 'Dinners'},
        'recipes': [
          _recipeMap('r_soup', 'Soup', {
            'lastViewedAt': '2026-12-29T00:00:00.000Z',
            'extras': RecipeExtras(
              cookLog: [_cooked('theirs', 9)],
              myNotes: 'Stranger note should be ignored',
              original: const {'title': 'Stranger original'},
            ).encode(),
          }),
          _recipeMap('r_new', 'New From Friend', {
            'extras': const RecipeExtras(myNotes: 'Should not import stranger myNotes').encode(),
          }),
        ],
      };

      final res = await phone.service.importData(throughFile(foreignData), updateExisting: true);
      expect(res.success, isTrue, reason: res.message);

      final soup = (await phone.db.recipeDao.getRecipeById('r_soup'))!;
      expect(soup.lastViewedAt, myViewed);
      final soupExtras = RecipeExtras.parse(soup.extrasJson);
      expect(soupExtras.myNotes, 'My secret spice blend');
      expect(soupExtras.cookLog.single.id, 'mine');
      expect(soupExtras.original, {'title': 'Soupe'});

      final added = (await phone.db.recipeDao.getRecipeById('r_new'))!;
      expect(RecipeExtras.parse(added.extrasJson).myNotes, isNull);
    });

    test('skipped recipe gets pair ONLY from top-level pair key, never from stale backup extras', () async {
      final phone = phones('phone')..use();
      await phone.db.into(phone.db.cookbooks).insert(CookbooksCompanion.insert(id: _book, name: 'Dinners'));
      final newer = DateTime(2026, 12, 20);
      await phone.db.into(phone.db.recipes).insert(RecipesCompanion.insert(
            id: 'r_home',
            cookbookId: _book,
            title: 'Short Ribs',
            updatedAt: Value(newer),
          ));
      await phone.db.into(phone.db.recipes).insert(RecipesCompanion.insert(
            id: 'r_chef',
            cookbookId: _book,
            title: 'Short Ribs on the Bone',
            updatedAt: Value(newer),
          ));

      // 1. Old backup (older timestamp -> both recipes skipped) has pair ONLY inside extras:
      // must NOT resurrect the pair the user unpaired.
      final oldBackup = {
        'version': 2,
        'exportedAt': '2026-01-01T00:00:00.000Z',
        'cookbooks': [
          {
            'id': _book,
            'name': 'Dinners',
            'recipes': [
              _recipeMap('r_home', 'Short Ribs', {
                'updatedAt': '2026-01-01T00:00:00.000Z',
                'extras': const RecipeExtras(
                  pair: RecipePair(withId: 'r_chef', role: PairRole.home),
                ).encode(),
              }),
              _recipeMap('r_chef', 'Short Ribs on the Bone', {
                'updatedAt': '2026-01-01T00:00:00.000Z',
                'extras': const RecipeExtras(
                  pair: RecipePair(withId: 'r_home', role: PairRole.chef),
                ).encode(),
              }),
            ],
          },
        ],
      };
      await phone.service.importData(throughFile(oldBackup), updateExisting: true);
      expect(await loadRecipePairs(phone.db), isEmpty);

      // 2. Official ZIP (same older timestamp -> both skipped) has top-level `pair`:
      // applies ONLY the pair key to the skipped recipes.
      final flagshipZip = {
        'version': 2,
        'exportedAt': '2026-01-01T00:00:00.000Z',
        'cookbooks': [
          {
            'id': _book,
            'name': 'Dinners',
            'recipes': [
              _recipeMap('r_home', 'Short Ribs', {
                'updatedAt': '2026-01-01T00:00:00.000Z',
                'pair': {'with': 'r_chef', 'as': 'home'},
              }),
              _recipeMap('r_chef', 'Short Ribs on the Bone', {
                'updatedAt': '2026-01-01T00:00:00.000Z',
                'pair': {'with': 'r_home', 'as': 'chef'},
              }),
            ],
          },
        ],
      };
      await phone.service.importData(throughFile(flagshipZip), updateExisting: true);
      expect(await loadRecipePairs(phone.db), {
        'r_home': const ResolvedRecipePair(partnerId: 'r_chef', role: PairRole.home),
        'r_chef': const ResolvedRecipePair(partnerId: 'r_home', role: PairRole.chef),
      });
    });
  });

  group('transfer carrying (pair id remap and myNotes)', () {
    test('clashing recipe ids on transfer remap pair.with and keep myNotes intact', () async {
      final receiver = phones('receiver')..use();
      TransferService.instance.setDatabase(receiver.db);
      // Pre-populate receiver with DIFFERENT recipes that occupy the same ids!
      await receiver.db.into(receiver.db.recipes).insert(RecipesCompanion.insert(
            id: 'r_home',
            cookbookId: 'starter',
            title: 'Existing Different Dish A',
            createdAt: Value(DateTime(2025, 3, 1)),
            updatedAt: Value(DateTime(2025, 3, 2)),
          ));
      await receiver.db.into(receiver.db.recipes).insert(RecipesCompanion.insert(
            id: 'r_chef',
            cookbookId: 'starter',
            title: 'Existing Different Dish B',
            createdAt: Value(DateTime(2025, 3, 1)),
            updatedAt: Value(DateTime(2025, 3, 2)),
          ));

      final transfers = TransferServer();
      final code = transfers.offer({
        'cookbooks': <Object>[],
        'recipes': [
          {
            'id': 'r_home',
            'cookbookId': 'starter',
            'title': 'Transferred Short Ribs',
            'createdAt': '2026-05-01T10:00:00.000Z',
            'updatedAt': '2026-05-02T10:00:00.000Z',
            'extrasJson': jsonEncode({
              'pair': {
                'with': 'r_chef',
                'as': 'home',
                'futureFlag': 'from_sender',
              },
              'myNotes': 'Transferred personal note',
            }),
            'ingredients': [
              {'id': 'r_home_ing_0', 'sortOrder': 0, 'name': 'beef'},
            ],
            'steps': [
              {'id': 'r_home_step_0', 'sortOrder': 0, 'instruction': 'Braise.'},
            ],
          },
          {
            'id': 'r_chef',
            'cookbookId': 'starter',
            'title': 'Transferred Short Ribs Chef',
            'createdAt': '2026-05-01T10:00:00.000Z',
            'updatedAt': '2026-05-02T10:00:00.000Z',
            'extrasJson': const RecipeExtras(
              pair: RecipePair(withId: 'r_home', role: PairRole.chef),
            ).encode(),
            'ingredients': [
              {'id': 'r_chef_ing_0', 'sortOrder': 0, 'name': 'bone-in ribs'},
            ],
            'steps': [
              {'id': 'r_chef_step_0', 'sortOrder': 0, 'instruction': 'Sear and braise.'},
            ],
          },
        ],
      });

      await http.runWithClient(() => TransferService.instance.claimTransfer(code), () => transfers.client);

      // Both transferred recipes got `_transferred` ids and point at each other.
      expect(await loadRecipePairs(receiver.db), {
        'r_home_transferred': const ResolvedRecipePair(partnerId: 'r_chef_transferred', role: PairRole.home),
        'r_chef_transferred': const ResolvedRecipePair(partnerId: 'r_home_transferred', role: PairRole.chef),
      });
      final transferredHome = (await receiver.db.recipeDao.getRecipeById('r_home_transferred'))!;
      expect(RecipeExtras.parse(transferredHome.extrasJson).myNotes, 'Transferred personal note');
      final transferredHomeJson = jsonDecode(transferredHome.extrasJson!) as Map<String, dynamic>;
      expect(transferredHomeJson['pair'], {
        'with': 'r_chef_transferred',
        'as': 'home',
        'futureFlag': 'from_sender',
      });
      // Receiver's original recipes stay untouched and unpaired.
      expect((await receiver.db.recipeDao.getRecipeById('r_home'))!.extrasJson, isNull);
    });
  });

  group('sync carrying and clashing id rekey fixes', () {
    test('RecipePhotos.forServer and fromServer preserve pair and myNotes while merging cookLog', () {
      final serverExtras = RecipeExtras(
        pair: const RecipePair(withId: 'r_chef', role: PairRole.home),
        myNotes: 'Server personal note',
        cookLog: [_cooked('c_server', 4)],
        photos: const [RecipePhoto(id: 'p1', serverPath: 'u1/p1.jpg')],
      ).encode();
      final localExtras = RecipeExtras(
        pair: const RecipePair(withId: 'r_old', role: PairRole.home),
        myNotes: 'Older local note',
        cookLog: [_cooked('c_local', 2)],
        photos: const [RecipePhoto(id: 'p1', path: '/tmp/p1.jpg', serverPath: 'u1/p1.jpg')],
      ).encode();

      final pushed = RecipeExtras.parse(RecipePhotos.forServer(localExtras));
      expect(pushed.pair, const RecipePair(withId: 'r_old', role: PairRole.home));
      expect(pushed.myNotes, 'Older local note');
      expect(pushed.photos.single.path, isNull);
      expect(pushed.photos.single.serverPath, 'u1/p1.jpg');

      final merged = RecipeExtras.parse(RecipePhotos.fromServer(serverExtras, localExtras));
      expect(merged.pair, const RecipePair(withId: 'r_chef', role: PairRole.home));
      expect(merged.myNotes, 'Server personal note');
      expect(merged.cookLog.map((c) => c.id), ['c_local', 'c_server']);
    });

    test('sync clashing id rename rewrites partner pair.with and pushes partner', () async {
      final db = await freshInstall(userId: 'user_pair');
      final server = SyncTestServer();
      addTearDown(() async {
        SyncService.instance.reset();
        AuthService.instance.debugSetSession(null, null);
        await db.close();
      });

      await db.into(db.cookbooks).insert(CookbooksCompanion.insert(id: _book, name: 'Dinners'));
      await db.into(db.recipes).insert(RecipesCompanion.insert(
            id: 'r_home',
            cookbookId: _book,
            title: 'Home Ribs',
            updatedAt: Value(DateTime(2026, 1, 1)),
          ));
      await db.into(db.recipes).insert(RecipesCompanion.insert(
            id: 'r_chef',
            cookbookId: _book,
            title: 'Chef Ribs',
            updatedAt: Value(DateTime(2026, 1, 1)),
          ));
      await db.recipeDao.pairRecipes('r_home', 'r_chef');

      // Server reports `r_home` clashed with another account on the first push.
      var reported = false;
      server.pushAnswer = (push) {
        if (!reported && rowsOf(push, 'recipes').containsKey('r_home')) {
          reported = true;
          return {
            'conflicts': {'recipes': ['r_home']},
          };
        }
        return {};
      };

      await server.run(syncOk);

      final pairs = await loadRecipePairs(db);
      expect(pairs.keys, hasLength(2));
      final renamedHomeId = pairs.keys.firstWhere((id) => id.startsWith('r_home~'));
      expect(pairs[renamedHomeId], const ResolvedRecipePair(partnerId: 'r_chef', role: PairRole.home));
      expect(pairs['r_chef'], ResolvedRecipePair(partnerId: renamedHomeId, role: PairRole.chef));

      // Second push inside syncOk sent BOTH the renamed recipe and its updated partner.
      expect(server.pushes.length, greaterThanOrEqualTo(2));
      final followUpRecipes = rowsOf(server.pushes.last, 'recipes');
      expect(followUpRecipes.keys, containsAll([renamedHomeId, 'r_chef']));
      final pushedChefExtras = RecipeExtras.parse(followUpRecipes['r_chef']!['extrasJson'] as String?);
      expect(pushedChefExtras.pair, RecipePair(withId: renamedHomeId, role: PairRole.chef));
    });

    test('sync clashing id rename for BOTH halves in one sync rewrites both to each other', () async {
      final db = await freshInstall(userId: 'user_both');
      final server = SyncTestServer();
      addTearDown(() async {
        SyncService.instance.reset();
        AuthService.instance.debugSetSession(null, null);
        await db.close();
      });

      await db.into(db.cookbooks).insert(CookbooksCompanion.insert(id: _book, name: 'Dinners'));
      await db.into(db.recipes).insert(RecipesCompanion.insert(id: 'r_home', cookbookId: _book, title: 'Home'));
      await db.into(db.recipes).insert(RecipesCompanion.insert(id: 'r_chef', cookbookId: _book, title: 'Chef'));
      await db.recipeDao.pairRecipes('r_home', 'r_chef');

      var reported = false;
      server.pushAnswer = (push) {
        if (!reported && rowsOf(push, 'recipes').containsKey('r_home')) {
          reported = true;
          return {
            'conflicts': {'recipes': ['r_home', 'r_chef']},
          };
        }
        return {};
      };

      await server.run(syncOk);

      final pairs = await loadRecipePairs(db);
      expect(pairs.keys, hasLength(2));
      final newHome = pairs.keys.firstWhere((id) => id.startsWith('r_home~'));
      final newChef = pairs.keys.firstWhere((id) => id.startsWith('r_chef~'));
      expect(pairs[newHome], ResolvedRecipePair(partnerId: newChef, role: PairRole.home));
      expect(pairs[newChef], ResolvedRecipePair(partnerId: newHome, role: PairRole.chef));
    });

    test('sync clashing id rename when target already exists moves links, meal plans, shopping items, and pair partner',
        () async {
      final db = await freshInstall(userId: 'user_clash');
      final server = SyncTestServer();
      addTearDown(() async {
        SyncService.instance.reset();
        AuthService.instance.debugSetSession(null, null);
        await db.close();
      });

      await db.into(db.cookbooks).insert(CookbooksCompanion.insert(id: _book, name: 'Dinners'));
      // First discover the exact deterministic suffix for user_clash by letting one dummy recipe clash,
      // OR compute it directly: sync_service uses sha256(userId).substring(0, 10).
      // Let's seed `r_probe` first to read its exact rekeyed suffix without duplicating hash code!
      await db.into(db.recipes).insert(RecipesCompanion.insert(id: 'r_probe', cookbookId: _book, title: 'Probe'));
      var probeClashed = false;
      server.pushAnswer = (push) {
        if (!probeClashed && rowsOf(push, 'recipes').containsKey('r_probe')) {
          probeClashed = true;
          return {
            'conflicts': {'recipes': ['r_probe']},
          };
        }
        return {};
      };
      await server.run(syncOk);
      final probeRekeyed = (await db.select(db.recipes).get()).singleWhere((r) => r.id.startsWith('r_probe~')).id;
      final suffix = probeRekeyed.substring('r_probe~'.length);

      final existingToId = 'r_main~$suffix';

      // Set up: `r_main` (stale duplicate) AND `r_main~$suffix` (already pulled from another device).
      await db.into(db.recipes).insert(RecipesCompanion.insert(id: 'r_main', cookbookId: _book, title: 'Main Dish'));
      await db.into(db.recipes).insert(RecipesCompanion.insert(
            id: existingToId,
            cookbookId: _book,
            title: 'Main Dish',
            extrasJson: Value(const RecipeExtras(
              pair: RecipePair(withId: 'r_chef', role: PairRole.home),
            ).encode()),
          ));
      await db.into(db.recipes).insert(RecipesCompanion.insert(id: 'r_sub', cookbookId: _book, title: 'Sauce'));
      await db.into(db.recipes).insert(RecipesCompanion.insert(id: 'r_parent', cookbookId: _book, title: 'Feast'));
      await db.into(db.recipes).insert(RecipesCompanion.insert(
            id: 'r_chef',
            cookbookId: _book,
            title: 'Main Dish Chef',
            extrasJson: Value(const RecipeExtras(
              pair: RecipePair(withId: 'r_main', role: PairRole.chef),
            ).encode()),
          ));

      // Ingredients on both r_main and existingToId, plus r_parent.
      await db.into(db.ingredients).insert(
            IngredientsCompanion.insert(id: 'r_main_ing_0', recipeId: 'r_main', sortOrder: 0, name: 'sauce'),
          );
      await db.into(db.ingredients).insert(
            IngredientsCompanion.insert(
              id: 'r_main_ing_0~$suffix',
              recipeId: existingToId,
              sortOrder: 0,
              name: 'sauce',
            ),
          );
      await db.into(db.ingredients).insert(
            IngredientsCompanion.insert(id: 'r_parent_ing_0', recipeId: 'r_parent', sortOrder: 0, name: 'main'),
          );

      // Outgoing link from r_main -> r_sub, and incoming link from r_parent -> r_main.
      await db.into(db.recipeLinks).insert(RecipeLinksCompanion.insert(
            sourceRecipeId: 'r_main',
            ingredientId: 'r_main_ing_0',
            linkedRecipeId: 'r_sub',
            scale: const Value(0.5),
          ));
      await db.into(db.recipeLinks).insert(RecipeLinksCompanion.insert(
            sourceRecipeId: 'r_parent',
            ingredientId: 'r_parent_ing_0',
            linkedRecipeId: 'r_main',
            scale: const Value(2.0),
          ));

      // Meal plan and shopping item pointing at r_main.
      await db.into(db.mealPlans).insert(MealPlansCompanion.insert(
            id: 'mp_1',
            date: DateTime(2026, 12, 24),
            recipeId: const Value('r_main'),
          ));
      await db.into(db.shoppingListItems).insert(ShoppingListItemsCompanion.insert(
            id: 'item_1',
            listId: 'list_default',
            name: 'Ribs',
            recipeId: const Value('r_main'),
          ));

      // Now server reports `r_main` clashed!
      var clashed = false;
      server.pushAnswer = (push) {
        if (!clashed && rowsOf(push, 'recipes').containsKey('r_main')) {
          clashed = true;
          return {
            'conflicts': {'recipes': ['r_main']},
          };
        }
        return {};
      };

      await server.run(syncOk);

      // Stale duplicate is gone.
      expect(await db.recipeDao.getRecipeByIdIncludingDeleted('r_main'), isNull);

      // Outgoing link moved to existingToId -> r_sub.
      final outLinks = await (db.select(db.recipeLinks)..where((l) => l.sourceRecipeId.equals(existingToId))).get();
      expect(outLinks, hasLength(1));
      expect((outLinks.single.ingredientId, outLinks.single.linkedRecipeId, outLinks.single.scale),
          ('r_main_ing_0~$suffix', 'r_sub', 0.5));

      // Incoming link from r_parent now points to existingToId instead of being dropped!
      final inLinks = await (db.select(db.recipeLinks)..where((l) => l.sourceRecipeId.equals('r_parent'))).get();
      expect(inLinks, hasLength(1));
      expect((inLinks.single.linkedRecipeId, inLinks.single.scale), (existingToId, 2.0));

      // Meal plan and shopping item moved to existingToId.
      final meal = await (db.select(db.mealPlans)..where((m) => m.id.equals('mp_1'))).getSingle();
      expect(meal.recipeId, existingToId);
      final item = await (db.select(db.shoppingListItems)..where((i) => i.id.equals('item_1'))).getSingle();
      expect(item.recipeId, existingToId);

      // Partner's pair.with rewritten to existingToId so the pair resolves cleanly.
      expect(await loadRecipePairs(db), {
        existingToId: const ResolvedRecipePair(partnerId: 'r_chef', role: PairRole.home),
        'r_chef': ResolvedRecipePair(partnerId: existingToId, role: PairRole.chef),
      });
    });

    test('sync clashing id rename handles duplicate sortOrder ingredients unambiguously without attaching to wrong target',
        () async {
      final db = await freshInstall(userId: 'user_dup_order');
      final server = SyncTestServer();
      addTearDown(() async {
        SyncService.instance.reset();
        AuthService.instance.debugSetSession(null, null);
        await db.close();
      });

      await db.into(db.cookbooks).insert(CookbooksCompanion.insert(id: _book, name: 'Dinners'));
      // Discover deterministic suffix for user_dup_order.
      await db.into(db.recipes).insert(RecipesCompanion.insert(id: 'r_probe', cookbookId: _book, title: 'Probe'));
      var probeClashed = false;
      server.pushAnswer = (push) {
        if (!probeClashed && rowsOf(push, 'recipes').containsKey('r_probe')) {
          probeClashed = true;
          return {
            'conflicts': {'recipes': ['r_probe']},
          };
        }
        return {};
      };
      await server.run(syncOk);
      final probeRekeyed = (await db.select(db.recipes).get()).singleWhere((r) => r.id.startsWith('r_probe~')).id;
      final suffix = probeRekeyed.substring('r_probe~'.length);

      final existingToId = 'r_bowl~$suffix';
      await db.into(db.recipes).insert(RecipesCompanion.insert(id: 'r_bowl', cookbookId: _book, title: 'Grain Bowl'));
      await db.into(db.recipes).insert(RecipesCompanion.insert(id: existingToId, cookbookId: _book, title: 'Grain Bowl'));
      await db.into(db.recipes).insert(RecipesCompanion.insert(id: 'r_pesto', cookbookId: _book, title: 'Pesto'));
      await db.into(db.recipes).insert(RecipesCompanion.insert(id: 'r_salsa', cookbookId: _book, title: 'Salsa'));
      await db.into(db.recipes).insert(RecipesCompanion.insert(id: 'r_glaze', cookbookId: _book, title: 'Glaze'));

      // Source recipe `r_bowl` has THREE ingredients sharing duplicate sortOrder == 0,
      // with different ids than `existingToId`:
      //  - `src_pesto` ("Pesto") -> matches `dst_pesto` uniquely by (sortOrder, name/amount/unit)
      //  - `src_salsa` ("Salsa") -> matches `dst_salsa` uniquely by (sortOrder, name/amount/unit)
      //  - `src_glaze` ("Old Glaze") -> renamed on target to "Soy Reduction" at same duplicate sortOrder 0
      //    (cannot match unambiguously, so must NOT attach to dst_pesto/dst_salsa/dst_soy;
      //     preserved on its own rekeyed ingredient row instead).
      await db.into(db.ingredients).insert(
            IngredientsCompanion.insert(id: 'src_pesto', recipeId: 'r_bowl', sortOrder: 0, name: 'Pesto', amount: const Value('2'), unit: const Value('tbsp')),
          );
      await db.into(db.ingredients).insert(
            IngredientsCompanion.insert(id: 'src_salsa', recipeId: 'r_bowl', sortOrder: 0, name: 'Salsa', amount: const Value('3'), unit: const Value('tbsp')),
          );
      await db.into(db.ingredients).insert(
            IngredientsCompanion.insert(id: 'src_glaze', recipeId: 'r_bowl', sortOrder: 0, name: 'Old Glaze', amount: const Value('1'), unit: const Value('tbsp')),
          );

      await db.into(db.ingredients).insert(
            IngredientsCompanion.insert(id: 'dst_pesto', recipeId: existingToId, sortOrder: 0, name: ' pesto ', amount: const Value('2'), unit: const Value('TBSP')),
          );
      await db.into(db.ingredients).insert(
            IngredientsCompanion.insert(id: 'dst_salsa', recipeId: existingToId, sortOrder: 0, name: 'Salsa', amount: const Value('3'), unit: const Value('tbsp')),
          );
      await db.into(db.ingredients).insert(
            IngredientsCompanion.insert(id: 'dst_soy', recipeId: existingToId, sortOrder: 0, name: 'Soy Reduction', amount: const Value('1'), unit: const Value('tbsp')),
          );

      await db.into(db.recipeLinks).insert(RecipeLinksCompanion.insert(
            sourceRecipeId: 'r_bowl',
            ingredientId: 'src_pesto',
            linkedRecipeId: 'r_pesto',
          ));
      await db.into(db.recipeLinks).insert(RecipeLinksCompanion.insert(
            sourceRecipeId: 'r_bowl',
            ingredientId: 'src_salsa',
            linkedRecipeId: 'r_salsa',
          ));
      await db.into(db.recipeLinks).insert(RecipeLinksCompanion.insert(
            sourceRecipeId: 'r_bowl',
            ingredientId: 'src_glaze',
            linkedRecipeId: 'r_glaze',
          ));

      var clashed = false;
      server.pushAnswer = (push) {
        if (!clashed && rowsOf(push, 'recipes').containsKey('r_bowl')) {
          clashed = true;
          return {
            'conflicts': {'recipes': ['r_bowl']},
          };
        }
        return {};
      };

      await server.run(syncOk);

      final links = await (db.select(db.recipeLinks)..where((l) => l.sourceRecipeId.equals(existingToId))).get();
      final byLinked = {for (final l in links) l.linkedRecipeId: l.ingredientId};
      // Each unambiguous duplicate-sortOrder ingredient got its OWN exact link (never collapsed onto one).
      expect(byLinked['r_pesto'], 'dst_pesto');
      expect(byLinked['r_salsa'], 'dst_salsa');
      // The ambiguous/renamed ingredient's link was preserved on its own rekeyed ingredient row,
      // NOT attached to dst_soy, dst_pesto, or dst_salsa.
      expect(byLinked['r_glaze'], 'src_glaze~$suffix');
      final preservedIng = await (db.select(db.ingredients)..where((i) => i.id.equals('src_glaze~$suffix'))).getSingleOrNull();
      expect(preservedIng, isNotNull);
      expect((preservedIng!.recipeId, preservedIng.name), (existingToId, 'Old Glaze'));
    });

    test('sync clashing id rename keeps links on matching ingredients when reordered with regenerated IDs', () async {
      final db = await freshInstall(userId: 'user_reorder');
      final server = SyncTestServer();
      addTearDown(() async {
        SyncService.instance.reset();
        AuthService.instance.debugSetSession(null, null);
        await db.close();
      });

      await db.into(db.cookbooks).insert(CookbooksCompanion.insert(id: _book, name: 'Dinners'));
      await db.into(db.recipes).insert(RecipesCompanion.insert(id: 'r_probe', cookbookId: _book, title: 'Probe'));
      var probeClashed = false;
      server.pushAnswer = (push) {
        if (!probeClashed && rowsOf(push, 'recipes').containsKey('r_probe')) {
          probeClashed = true;
          return {
            'conflicts': {'recipes': ['r_probe']},
          };
        }
        return {};
      };
      await server.run(syncOk);
      final probeRekeyed = (await db.select(db.recipes).get()).singleWhere((r) => r.id.startsWith('r_probe~')).id;
      final suffix = probeRekeyed.substring('r_probe~'.length);

      final existingToId = 'r_taco~$suffix';
      await db.into(db.recipes).insert(RecipesCompanion.insert(id: 'r_taco', cookbookId: _book, title: 'Taco Bowl'));
      await db.into(db.recipes).insert(RecipesCompanion.insert(id: existingToId, cookbookId: _book, title: 'Taco Bowl'));
      await db.into(db.recipes).insert(RecipesCompanion.insert(id: 'r_pesto', cookbookId: _book, title: 'Pesto'));
      await db.into(db.recipes).insert(RecipesCompanion.insert(id: 'r_salsa', cookbookId: _book, title: 'Salsa'));

      // Source has Pesto at sortOrder 0 and Salsa at sortOrder 1.
      await db.into(db.ingredients).insert(
            IngredientsCompanion.insert(id: 'src_pesto', recipeId: 'r_taco', sortOrder: 0, name: 'Pesto', amount: const Value('2'), unit: const Value('tbsp')),
          );
      await db.into(db.ingredients).insert(
            IngredientsCompanion.insert(id: 'src_salsa', recipeId: 'r_taco', sortOrder: 1, name: 'Salsa', amount: const Value('3'), unit: const Value('tbsp')),
          );

      // Existing target reordered them (Salsa at 0, Pesto at 1) with regenerated IDs.
      await db.into(db.ingredients).insert(
            IngredientsCompanion.insert(id: 'dst_salsa', recipeId: existingToId, sortOrder: 0, name: 'Salsa', amount: const Value('3'), unit: const Value('tbsp')),
          );
      await db.into(db.ingredients).insert(
            IngredientsCompanion.insert(id: 'dst_pesto', recipeId: existingToId, sortOrder: 1, name: 'Pesto', amount: const Value('2'), unit: const Value('tbsp')),
          );

      await db.into(db.recipeLinks).insert(RecipeLinksCompanion.insert(
            sourceRecipeId: 'r_taco',
            ingredientId: 'src_pesto',
            linkedRecipeId: 'r_pesto',
          ));
      await db.into(db.recipeLinks).insert(RecipeLinksCompanion.insert(
            sourceRecipeId: 'r_taco',
            ingredientId: 'src_salsa',
            linkedRecipeId: 'r_salsa',
          ));

      var clashed = false;
      server.pushAnswer = (push) {
        if (!clashed && rowsOf(push, 'recipes').containsKey('r_taco')) {
          clashed = true;
          return {
            'conflicts': {'recipes': ['r_taco']},
          };
        }
        return {};
      };

      await server.run(syncOk);

      final links = await (db.select(db.recipeLinks)..where((l) => l.sourceRecipeId.equals(existingToId))).get();
      final byLinked = {for (final l in links) l.linkedRecipeId: l.ingredientId};
      // Signature matching runs before sortOrder, so Pesto stays on Pesto and Salsa stays on Salsa.
      expect(byLinked, {'r_pesto': 'dst_pesto', 'r_salsa': 'dst_salsa'});
    });

    test('sync clashing id rename preserves two separate ingredients linking to the same sub-recipe with different scales',
        () async {
      final db = await freshInstall(userId: 'user_multi_use');
      final server = SyncTestServer();
      addTearDown(() async {
        SyncService.instance.reset();
        AuthService.instance.debugSetSession(null, null);
        await db.close();
      });

      await db.into(db.cookbooks).insert(CookbooksCompanion.insert(id: _book, name: 'Dinners'));
      await db.into(db.recipes).insert(RecipesCompanion.insert(id: 'r_probe', cookbookId: _book, title: 'Probe'));
      var probeClashed = false;
      server.pushAnswer = (push) {
        if (!probeClashed && rowsOf(push, 'recipes').containsKey('r_probe')) {
          probeClashed = true;
          return {
            'conflicts': {'recipes': ['r_probe']},
          };
        }
        return {};
      };
      await server.run(syncOk);
      final probeRekeyed = (await db.select(db.recipes).get()).singleWhere((r) => r.id.startsWith('r_probe~')).id;
      final suffix = probeRekeyed.substring('r_probe~'.length);

      final existingToId = 'r_chicken~$suffix';
      await db.into(db.recipes).insert(RecipesCompanion.insert(id: 'r_chicken', cookbookId: _book, title: 'Glazed Chicken'));
      await db.into(db.recipes).insert(RecipesCompanion.insert(id: existingToId, cookbookId: _book, title: 'Glazed Chicken'));
      await db.into(db.recipes).insert(RecipesCompanion.insert(id: 'r_teriyaki', cookbookId: _book, title: 'Teriyaki Sauce'));

      // Source has two ambiguous ingredients (both sortOrder 0, neither present on target)
      // that both link to the same sub-recipe `r_teriyaki` at different scales (0.5 and 1.5).
      await db.into(db.ingredients).insert(
            IngredientsCompanion.insert(
              id: 'src_marinade',
              recipeId: 'r_chicken',
              sortOrder: 0,
              name: 'Teriyaki marinade',
              amount: const Value('1/2'),
              unit: const Value('cup'),
            ),
          );
      await db.into(db.ingredients).insert(
            IngredientsCompanion.insert(
              id: 'src_glaze',
              recipeId: 'r_chicken',
              sortOrder: 0,
              name: 'Teriyaki glaze',
              amount: const Value('1 1/2'),
              unit: const Value('cups'),
            ),
          );

      // Existing target already has a different unrelated ingredient and does not carry either source row.
      await db.into(db.ingredients).insert(
            IngredientsCompanion.insert(
              id: 'dst_chicken',
              recipeId: existingToId,
              sortOrder: 0,
              name: 'Chicken thighs',
              amount: const Value('1'),
              unit: const Value('lb'),
            ),
          );

      await db.into(db.recipeLinks).insert(RecipeLinksCompanion.insert(
            sourceRecipeId: 'r_chicken',
            ingredientId: 'src_marinade',
            linkedRecipeId: 'r_teriyaki',
            scale: const Value(0.5),
          ));
      await db.into(db.recipeLinks).insert(RecipeLinksCompanion.insert(
            sourceRecipeId: 'r_chicken',
            ingredientId: 'src_glaze',
            linkedRecipeId: 'r_teriyaki',
            scale: const Value(1.5),
          ));

      var clashed = false;
      server.pushAnswer = (push) {
        if (!clashed && rowsOf(push, 'recipes').containsKey('r_chicken')) {
          clashed = true;
          return {
            'conflicts': {'recipes': ['r_chicken']},
          };
        }
        return {};
      };

      await server.run(syncOk);

      final links = await (db.select(db.recipeLinks)..where((l) => l.sourceRecipeId.equals(existingToId))).get();
      expect(links, hasLength(2));
      final byIng = {for (final l in links) l.ingredientId: (l.linkedRecipeId, l.scale)};
      expect(byIng, {
        'src_marinade~$suffix': ('r_teriyaki', 0.5),
        'src_glaze~$suffix': ('r_teriyaki', 1.5),
      });
    });

    test('sync clashing id rename reserves targets one-to-one when signature and sortOrder matches would collide',
        () async {
      final db = await freshInstall(userId: 'user_reserve_1to1');
      final server = SyncTestServer();
      addTearDown(() async {
        SyncService.instance.reset();
        AuthService.instance.debugSetSession(null, null);
        await db.close();
      });

      await db.into(db.cookbooks).insert(CookbooksCompanion.insert(id: _book, name: 'Dinners'));
      await db.into(db.recipes).insert(RecipesCompanion.insert(id: 'r_probe', cookbookId: _book, title: 'Probe'));
      var probeClashed = false;
      server.pushAnswer = (push) {
        if (!probeClashed && rowsOf(push, 'recipes').containsKey('r_probe')) {
          probeClashed = true;
          return {
            'conflicts': {'recipes': ['r_probe']},
          };
        }
        return {};
      };
      await server.run(syncOk);
      final probeRekeyed = (await db.select(db.recipes).get()).singleWhere((r) => r.id.startsWith('r_probe~')).id;
      final suffix = probeRekeyed.substring('r_probe~'.length);

      final existingToId = 'r_noodles~$suffix';
      await db.into(db.recipes).insert(RecipesCompanion.insert(id: 'r_noodles', cookbookId: _book, title: 'Glazed Noodles'));
      await db.into(db.recipes).insert(RecipesCompanion.insert(id: existingToId, cookbookId: _book, title: 'Glazed Noodles'));
      await db.into(db.recipes).insert(RecipesCompanion.insert(id: 'r_tare', cookbookId: _book, title: 'Tare'));

      // Source has:
      // - `src_base` at sortOrder 0 ("Old Base"), linked to r_tare at scale 1.5 (would match dst_0 by unique sortOrder 0)
      // - `src_finish` at sortOrder 1 ("Tare"), linked to r_tare at scale 0.5 (matches dst_0 by unique signature "Tare")
      // Pass 3 (signature) must claim dst_0 for `src_finish`, forcing `src_base` to preserve its own row `src_base~$suffix`
      // so neither link nor scale is lost.
      await db.into(db.ingredients).insert(
            IngredientsCompanion.insert(
              id: 'src_base',
              recipeId: 'r_noodles',
              sortOrder: 0,
              name: 'Old Base',
              amount: const Value('1'),
              unit: const Value('cup'),
            ),
          );
      await db.into(db.ingredients).insert(
            IngredientsCompanion.insert(
              id: 'src_finish',
              recipeId: 'r_noodles',
              sortOrder: 1,
              name: 'Tare',
              amount: const Value('2'),
              unit: const Value('tbsp'),
            ),
          );

      await db.into(db.ingredients).insert(
            IngredientsCompanion.insert(
              id: 'dst_0',
              recipeId: existingToId,
              sortOrder: 0,
              name: 'Tare',
              amount: const Value('2'),
              unit: const Value('tbsp'),
            ),
          );

      await db.into(db.recipeLinks).insert(RecipeLinksCompanion.insert(
            sourceRecipeId: 'r_noodles',
            ingredientId: 'src_base',
            linkedRecipeId: 'r_tare',
            scale: const Value(1.5),
          ));
      await db.into(db.recipeLinks).insert(RecipeLinksCompanion.insert(
            sourceRecipeId: 'r_noodles',
            ingredientId: 'src_finish',
            linkedRecipeId: 'r_tare',
            scale: const Value(0.5),
          ));

      var clashed = false;
      server.pushAnswer = (push) {
        if (!clashed && rowsOf(push, 'recipes').containsKey('r_noodles')) {
          clashed = true;
          return {
            'conflicts': {'recipes': ['r_noodles']},
          };
        }
        return {};
      };

      await server.run(syncOk);

      final links = await (db.select(db.recipeLinks)..where((l) => l.sourceRecipeId.equals(existingToId))).get();
      expect(links, hasLength(2));
      final byIng = {for (final l in links) l.ingredientId: (l.linkedRecipeId, l.scale)};
      expect(byIng, {
        'dst_0': ('r_tare', 0.5),
        'src_base~$suffix': ('r_tare', 1.5),
      });
      final preserved = await (db.select(db.ingredients)..where((i) => i.id.equals('src_base~$suffix'))).getSingleOrNull();
      expect(preserved, isNotNull);
      expect(preserved!.name, 'Old Base');
    });

    test('sync clashing id rename preserves two identical source ingredient links during fallback without collapsing them',
        () async {
      final db = await freshInstall(userId: 'user_dup_fallback');
      final server = SyncTestServer();
      addTearDown(() async {
        SyncService.instance.reset();
        AuthService.instance.debugSetSession(null, null);
        await db.close();
      });

      await db.into(db.cookbooks).insert(CookbooksCompanion.insert(id: _book, name: 'Dinners'));
      await db.into(db.recipes).insert(RecipesCompanion.insert(id: 'r_probe', cookbookId: _book, title: 'Probe'));
      var probeClashed = false;
      server.pushAnswer = (push) {
        if (!probeClashed && rowsOf(push, 'recipes').containsKey('r_probe')) {
          probeClashed = true;
          return {
            'conflicts': {'recipes': ['r_probe']},
          };
        }
        return {};
      };
      await server.run(syncOk);
      final probeRekeyed = (await db.select(db.recipes).get()).singleWhere((r) => r.id.startsWith('r_probe~')).id;
      final suffix = probeRekeyed.substring('r_probe~'.length);

      final existingToId = 'r_lasagna~$suffix';
      await db.into(db.recipes).insert(RecipesCompanion.insert(id: 'r_lasagna', cookbookId: _book, title: 'Lasagna'));
      await db.into(db.recipes).insert(RecipesCompanion.insert(id: existingToId, cookbookId: _book, title: 'Lasagna'));
      await db.into(db.recipes).insert(RecipesCompanion.insert(id: 'r_ragu', cookbookId: _book, title: 'Ragu'));

      // Two distinct source ingredients with IDENTICAL name, amount, unit, linkedRecipeId, and scale.
      // Neither exists on target, so both go through fallback preservation and BOTH must survive.
      await db.into(db.ingredients).insert(
            IngredientsCompanion.insert(
              id: 'src_layer1',
              recipeId: 'r_lasagna',
              sortOrder: 0,
              name: 'Ragu',
              amount: const Value('1'),
              unit: const Value('cup'),
            ),
          );
      await db.into(db.ingredients).insert(
            IngredientsCompanion.insert(
              id: 'src_layer2',
              recipeId: 'r_lasagna',
              sortOrder: 0,
              name: 'Ragu',
              amount: const Value('1'),
              unit: const Value('cup'),
            ),
          );
      await db.into(db.ingredients).insert(
            IngredientsCompanion.insert(
              id: 'dst_pasta',
              recipeId: existingToId,
              sortOrder: 0,
              name: 'Pasta sheets',
              amount: const Value('12'),
              unit: const Value('pcs'),
            ),
          );

      await db.into(db.recipeLinks).insert(RecipeLinksCompanion.insert(
            sourceRecipeId: 'r_lasagna',
            ingredientId: 'src_layer1',
            linkedRecipeId: 'r_ragu',
            scale: const Value(1.0),
          ));
      await db.into(db.recipeLinks).insert(RecipeLinksCompanion.insert(
            sourceRecipeId: 'r_lasagna',
            ingredientId: 'src_layer2',
            linkedRecipeId: 'r_ragu',
            scale: const Value(1.0),
          ));

      var clashed = false;
      server.pushAnswer = (push) {
        if (!clashed && rowsOf(push, 'recipes').containsKey('r_lasagna')) {
          clashed = true;
          return {
            'conflicts': {'recipes': ['r_lasagna']},
          };
        }
        return {};
      };

      await server.run(syncOk);

      final links = await (db.select(db.recipeLinks)..where((l) => l.sourceRecipeId.equals(existingToId))).get();
      expect(links, hasLength(2));
      final byIng = {for (final l in links) l.ingredientId: (l.linkedRecipeId, l.scale)};
      expect(byIng, {
        'src_layer1~$suffix': ('r_ragu', 1.0),
        'src_layer2~$suffix': ('r_ragu', 1.0),
      });
    });
  });

  group('Community and share snapshot', () {
    test('Community publish never exports myNotes even when includeNotes is true', () async {
      final db = AppDatabase.forTesting(NativeDatabase.memory());
      addTearDown(db.close);
      AuthService.instance.debugSetSession(const AuthUser(id: 'cook1', email: 'cook@example.com'), 'token');
      addTearDown(() => AuthService.instance.debugSetSession(null, null));

      await db.into(db.cookbooks).insert(CookbooksCompanion.insert(id: _book, name: 'Dinners'));
      await db.into(db.recipes).insert(RecipesCompanion.insert(
            id: 'r1',
            cookbookId: _book,
            title: 'Braised Ribs',
            notes: const Value('Public recipe note'),
            extrasJson: Value(const RecipeExtras(
              myNotes: 'TOP SECRET PERSONAL NOTE',
              pair: RecipePair(withId: 'r2', role: PairRole.home),
            ).encode()),
          ));
      await db.into(db.ingredients).insert(
            IngredientsCompanion.insert(id: 'i1', recipeId: 'r1', sortOrder: 0, name: 'ribs'),
          );
      await db.into(db.steps).insert(
            StepsCompanion.insert(id: 's1', recipeId: 'r1', sortOrder: 0, instruction: 'Cook.'),
          );

      final posted = <Map<String, dynamic>>[];
      final client = MockClient((request) async {
        if (request.url.path.endsWith('/v1/community/me/upload-status')) {
          return http.Response(jsonEncode({'canUpload': true, 'locked': false, 'bytesToday': 0, 'dailyLimitBytes': 1000000}), 200);
        }
        if (request.method == 'POST' && request.url.path.endsWith('/v1/community')) {
          posted.add(jsonDecode(request.body) as Map<String, dynamic>);
          return http.Response(jsonEncode({'id': 'pub1', 'status': 'published'}), 201);
        }
        return http.Response('{"error":"not found"}', 404);
      });

      final pipeline = CommunityPublishPipeline(
        recipeDao: db.recipeDao,
        tagsDao: db.tagsDao,
        uploader: () => CommunityPhotoUploader(wait: (_) async {}),
      );
      final l10n = lookupAppLocalizations(const Locale('en'));

      final job = await pipeline.prepare(
        recipes: await db.recipeDao.getRecipesForCookbook(_book),
        title: 'Dinners',
        description: 'Good food',
        tags: const ['dinner'],
        includeImages: false,
        includeNotes: true,
        kind: 'cookbook',
        sourceId: _book,
        sourceName: 'Dinners',
      );
      await http.runWithClient(
        () => pipeline.run(job, token: PublishRunToken(), l10n: l10n),
        () => client,
      );

      expect(posted, hasLength(1));
      final serialized = jsonEncode(posted.single);
      expect(serialized, contains('Public recipe note'));
      expect(serialized, isNot(contains('TOP SECRET PERSONAL NOTE')));
      expect(serialized, isNot(contains('myNotes')));
      expect(serialized, isNot(contains('extras')));
    });

    test('CommunityRecipeWriter.replace preserves myNotes and pair', () async {
      final db = AppDatabase.forTesting(NativeDatabase.memory());
      addTearDown(db.close);
      await db.into(db.cookbooks).insert(CookbooksCompanion.insert(id: _book, name: 'Dinners'));
      await db.into(db.recipes).insert(RecipesCompanion.insert(
            id: 'r_home',
            cookbookId: _book,
            title: 'Old Title',
            notes: const Value('Old note'),
            extrasJson: Value(RecipeExtras(
              myNotes: 'Keep my note across Community update',
              pair: const RecipePair(withId: 'r_chef', role: PairRole.home),
              cookLog: [_cooked('c1', 1)],
            ).encode()),
          ));
      await db.into(db.recipes).insert(RecipesCompanion.insert(
            id: 'r_chef',
            cookbookId: _book,
            title: 'Chef Title',
            extrasJson: Value(const RecipeExtras(
              pair: RecipePair(withId: 'r_home', role: PairRole.chef),
            ).encode()),
          ));

      final writer = CommunityRecipeWriter(db);
      final updated = CommunityRecipe(
        title: 'New Community Title',
        notes: 'New Community Note',
        ingredients: const [CommunityIngredient(sortOrder: 0, name: 'salt')],
        steps: const [CommunityStep(sortOrder: 0, instruction: 'Season.')],
        tags: const ['dinner'],
      );
      await db.transaction(() => writer.replace('r_home', updated, 0, CommunityPhotoPlan.none(), keepPhoto: true));

      final after = (await db.recipeDao.getRecipeById('r_home'))!;
      expect(after.title, 'New Community Title');
      expect(after.notes, 'New Community Note');
      final extras = RecipeExtras.parse(after.extrasJson);
      expect(extras.myNotes, 'Keep my note across Community update');
      expect(extras.pair, const RecipePair(withId: 'r_chef', role: PairRole.home));
      expect(extras.cookLog.single.id, 'c1');
      expect(await loadRecipePairs(db), {
        'r_home': const ResolvedRecipePair(partnerId: 'r_chef', role: PairRole.home),
        'r_chef': const ResolvedRecipePair(partnerId: 'r_home', role: PairRole.chef),
      });
    });

    test('ShareSnapshotBuilder carries pair in cookbook links, omits in single recipe links, and never leaks myNotes',
        () async {
      final db = AppDatabase.forTesting(NativeDatabase.memory());
      addTearDown(db.close);
      await db.into(db.cookbooks).insert(CookbooksCompanion.insert(id: _book, name: 'Dinners'));
      await db.into(db.cookbooks).insert(CookbooksCompanion.insert(id: 'cb_other', name: 'Other'));
      await db.into(db.recipes).insert(RecipesCompanion.insert(
            id: 'r_home',
            cookbookId: _book,
            title: 'Short Ribs',
            notes: const Value('Shared recipe note'),
            extrasJson: Value(const RecipeExtras(
              pair: RecipePair(withId: 'r_chef', role: PairRole.home),
              myNotes: 'NEVER LEAK THIS',
            ).encode()),
          ));
      await db.into(db.recipes).insert(RecipesCompanion.insert(
            id: 'r_chef',
            cookbookId: _book,
            title: 'Short Ribs Chef',
            extrasJson: Value(const RecipeExtras(
              pair: RecipePair(withId: 'r_home', role: PairRole.chef),
            ).encode()),
          ));
      // Cross-cookbook pair: partner is outside `_book`, so it must NOT be emitted in `_book`'s share snapshot.
      await db.into(db.recipes).insert(RecipesCompanion.insert(
            id: 'r_cross',
            cookbookId: _book,
            title: 'Cross Home',
            extrasJson: Value(const RecipeExtras(
              pair: RecipePair(withId: 'r_outside', role: PairRole.home),
            ).encode()),
          ));
      await db.into(db.recipes).insert(RecipesCompanion.insert(
            id: 'r_outside',
            cookbookId: 'cb_other',
            title: 'Cross Chef',
            extrasJson: Value(const RecipeExtras(
              pair: RecipePair(withId: 'r_cross', role: PairRole.chef),
            ).encode()),
          ));

      final builder = ShareSnapshotBuilder(
        db,
        includeNotes: true,
        upload: (_) async => CommunityUploadOutcome.uploaded(
          const ImageUploadResult(path: 'u/x.jpg', url: 'https://x'),
          bytesSent: 1,
        ),
        fetchRemotePhoto: (_) async => null,
      );

      final cookbookSnap = await builder.cookbook((await db.cookbookDao.getCookbookById(_book))!);
      final cbJson = jsonEncode(cookbookSnap.data);
      expect(cbJson, isNot(contains('NEVER LEAK THIS')));
      expect(cbJson, isNot(contains('myNotes')));

      final recipes = (cookbookSnap.data['recipes'] as List).cast<Map<String, dynamic>>();
      final byId = {for (final r in recipes) r['id'] as String: r};
      expect(byId['r_home']!['pair'], {'with': 'r_chef', 'as': 'home'});
      expect(byId['r_chef']!['pair'], {'with': 'r_home', 'as': 'chef'});
      expect(byId['r_cross']!.containsKey('pair'), isFalse);

      // Single recipe share link stays a single recipe (no pair, no myNotes).
      final singleSnap = await builder.recipe((await db.recipeDao.getRecipeById('r_home'))!);
      expect(singleSnap.data.containsKey('pair'), isFalse);
      expect(jsonEncode(singleSnap.data), isNot(contains('NEVER LEAK THIS')));
      expect(singleSnap.data['notes'], 'Shared recipe note');
    });
  });
}
