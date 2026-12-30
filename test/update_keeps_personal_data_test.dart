// "Import & update existing" brings the recipe of the file. What the person
// made of the recipe they have stays: the rating, the tags, the cooking log,
// photos, the video and, when the file is someone else's, the heart and the pin.
import 'dart:convert';
import 'dart:io';

import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:recipespellbook/database/database.dart';
import 'package:recipespellbook/models/recipe_extras.dart';
import 'package:recipespellbook/services/auth_service.dart';
import 'package:recipespellbook/services/export_import_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'backup_restore_support.dart';
import 'sync_test_server.dart';

const _book = 'cb_dinners';
const _soup = 'recipe_soup';

CookEntry _cooked(String id, int day, [String? note]) => CookEntry(id: id, at: DateTime(2026, 11, day), note: note);

Map<String, dynamic> _recipe(String id, [Map<String, dynamic> more = const {}]) => {
      'id': id,
      'title': 'Title of $id',
      'ingredients': [
        {'id': 'ing_1', 'sortOrder': 0, 'name': 'red lentils'},
      ],
      'steps': [
        {'id': 'step_1', 'sortOrder': 0, 'instruction': 'Simmer for 20 minutes.'},
      ],
      ...more,
    };

List<Map<String, dynamic>> _tags(Map<String, String> nameById) => [
      for (final MapEntry(:key, :value) in nameById.entries) {'id': key, 'name': value},
    ];

/// The person's own library, or one cookbook someone gave them. Neither says
/// when it was made, so its recipes replace the ones here.
enum _Kind {
  full('a full backup'),
  one('a file with one cookbook');

  const _Kind(this.label);
  final String label;

  Map<String, dynamic> data(List<Map<String, dynamic>> recipes) => switch (this) {
        full => {
            'version': 2,
            'cookbooks': [
              {'id': _book, 'name': 'Dinners', 'recipes': recipes},
            ],
          },
        one => {
            'version': 1,
            'cookbook': {'id': _book, 'name': 'Dinners'},
            'recipes': recipes,
          },
      };
}

void main() {
  final phones = Phones.install();
  late Phone phone;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    phone = phones('phone')..use();
    await phone.db.into(phone.db.cookbooks).insert(CookbooksCompanion.insert(id: _book, name: 'Dinners'));
  });

  Future<void> have(String id,
      {int? rating = 5, bool heart = true, bool pin = true, RecipeExtras? extras, DateTime? deleted}) async {
    await phone.db.into(phone.db.recipes).insert(RecipesCompanion.insert(
          id: id,
          cookbookId: _book,
          title: 'Title of $id',
          notes: const Value('Notes from last year'),
          rating: Value(rating),
          isFavorite: Value(heart),
          isPinned: Value(pin),
          extrasJson: Value(extras?.encode()),
          deletedAt: Value(deleted),
        ));
    await phone.db.into(phone.db.ingredients).insert(
        IngredientsCompanion.insert(id: '${id}_old', recipeId: id, sortOrder: 0, name: 'brown lentils'));
  }

  Future<Recipe> recipe([String id = _soup]) =>
      (phone.db.select(phone.db.recipes)..where((r) => r.id.equals(id))).getSingle();
  Future<RecipeExtras> extras([String id = _soup]) async => RecipeExtras.parse((await recipe(id)).extrasJson);
  List<String> ids(RecipeExtras extras) => [for (final c in extras.cookLog) c.id];

  Future<void> tag(AppDatabase db, String recipeId, List<String> tagIds) async {
    for (final id in tagIds) {
      await db.into(db.recipeTags).insert(RecipeTagsCompanion.insert(recipeId: recipeId, tagId: id));
    }
  }

  /// Imports a zip with [recipes] the way "Import & update existing" does.
  Future<void> update(_Kind kind, List<Map<String, dynamic>> recipes,
      {Map<String, List<int>> photos = const {}, Map<String, String> tags = const {}}) async {
    final data = {...kind.data(recipes), 'tags': _tags(tags)};
    final zip = File(phone.file('update.zip'))
      ..writeAsBytesSync(zipOf({'data.json': jsonBytes(data), ...photos}));
    final result = await phone.service.importFromZipPath(zip.path, updateExisting: true);
    expect(result.success, isTrue, reason: result.message);
  }

  for (final kind in _Kind.values) {
    final own = kind == _Kind.full;
    group('from ${kind.label}:', () {
      test('no rating in the file clears none here', () async {
        for (final id in ['missing', 'none', 'zero', 'rated', 'never_rated']) {
          await have(id, rating: id == 'never_rated' ? null : 5);
        }
        await update(kind, [
          _recipe('missing'),
          _recipe('none', {'rating': null}),
          _recipe('zero', {'rating': 0}),
          _recipe('rated', {'rating': 2}),
          _recipe('never_rated', {'rating': 3}),
        ]);
        final ratings = {for (final r in await phone.db.select(phone.db.recipes).get()) r.id: r.rating};
        // A rating in the person's own backup is theirs. Someone else's is not.
        expect(ratings, {'missing': 5, 'none': 5, 'zero': 5, 'rated': own ? 2 : 5, 'never_rated': own ? 3 : null});
        expect((await phone.ingredientsOf('none')).single.name, 'red lentils');
      });

      test('the cooking log stays when the file has none', () async {
        await have(_soup, extras: RecipeExtras(cookLog: [_cooked('c1', 1, 'More salt')], removedCooks: const ['gone']));
        await update(kind, [
          _recipe(_soup, {'extras': '{"videoUrl":"https://example.com/soup"}'}),
        ]);
        final after = await extras();
        expect(after.cookLog.single.toJson(), _cooked('c1', 1, 'More salt').toJson());
        expect(after.removedCooks, ['gone']);
        expect(after.videoUrl, 'https://example.com/soup');
      });

      test(own ? 'two cooking logs become one, without what was removed on either side' : 'its cooking log is ignored',
          () async {
        await have(_soup,
            extras: RecipeExtras(
              cookLog: [_cooked('c1', 1), _cooked('c2', 2), _cooked('c4', 9)],
              removedCooks: const ['c5'],
            ));
        await update(kind, [
          _recipe(_soup, {
            'extras': RecipeExtras(
              cookLog: [_cooked('c2', 2), _cooked('c3', 5), _cooked('c5', 6)],
              removedCooks: const ['c1'],
            ).encode(),
          }),
        ]);
        final after = await extras();
        expect(ids(after), own ? ['c2', 'c3', 'c4'] : ['c1', 'c2', 'c4']);
        expect(after.removedCooks, unorderedEquals(own ? ['c1', 'c5'] : ['c5']));
      });

      test('photos, video and what a newer app saved stay when the file has nothing for them', () async {
        final mine = File(p.join(phone.docs.path, 'mine.jpg'))..writeAsBytesSync(photo(1));
        final before = jsonEncode({
          'later': {'with': 'recipe_x'},
          'videoUrl': 'https://example.com/mine',
          'photos': [
            {'id': 'p1', 'path': mine.path, 'serverPath': 'user1/p1.jpg'},
            {'id': 'p2', 'serverPath': 'user1/p2.jpg'},
          ],
        });
        for (final id in ['other_key', 'broken', 'only_photos']) {
          await have(id, extras: RecipeExtras.parse(before));
        }
        await update(kind, [
          _recipe('other_key', {'extras': '{"another":true}'}),
          _recipe('broken', {'extras': 'not json'}),
          _recipe('only_photos', {'extraPhotos': <Object>[]}),
        ]);
        expect(jsonDecode((await recipe('other_key')).extrasJson!), {...jsonDecode(before) as Map, 'another': true});
        expect(jsonDecode((await recipe('broken')).extrasJson!), jsonDecode(before));
        expect(jsonDecode((await recipe('only_photos')).extrasJson!), jsonDecode(before));
        expect(mine.readAsBytesSync(), photo(1));
      });

      test('a photo and a video in the file come in, and no photo here is lost', () async {
        final mine = File(p.join(phone.docs.path, 'mine.jpg'))..writeAsBytesSync(photo(1));
        await have(_soup,
            extras: RecipeExtras(videoUrl: 'https://example.com/mine', photos: [
              RecipePhoto(id: 'both', path: mine.path, serverPath: 'user1/both.jpg'),
              const RecipePhoto(id: 'cloud', serverPath: 'user1/cloud.jpg'),
              const RecipePhoto(id: 'only_here', serverPath: 'user1/only_here.jpg'),
            ]));
        final file = _recipe(_soup, {
          'extras': '{"videoUrl":"https://example.com/theirs"}',
          'extraPhotos': [
            for (final id in ['new', 'both', 'cloud', 'left_out']) {'id': id, 'imagePath': 'images/recipes/$id.jpg'},
          ],
        });
        // Twice: the second time adds nothing.
        for (var i = 0; i < 2; i++) {
          await update(kind, [
            file,
          ], photos: {
            'images/recipes/new.jpg': photo(2),
            'images/recipes/both.jpg': photo(1),
            'images/recipes/cloud.jpg': photo(3),
          });
          final after = await extras();
          expect(after.videoUrl, 'https://example.com/theirs');
          expect([for (final p in after.photos) p.id], ['new', 'both', 'cloud', 'only_here']);
          final [added, both, cloud, onlyHere] = after.photos;
          expect(File(added.path!).readAsBytesSync(), photo(2));
          expect((both.path, both.serverPath), (mine.path, 'user1/both.jpg'));
          expect(File(cloud.path!).readAsBytesSync(), photo(3));
          expect(cloud.serverPath, 'user1/cloud.jpg');
          expect((onlyHere.path, onlyHere.serverPath), (null, 'user1/only_here.jpg'));
          expect(mine.readAsBytesSync(), photo(1));
          // Only the photos in use were kept of what was unpacked.
          expect(phone.restoredImages.listSync(), hasLength(2));
        }
      });

      test(own ? 'the heart and the pin are as in the file' : 'the heart and the pin stay', () async {
        await have('loved', rating: 4);
        await have('plain', rating: 4, heart: false, pin: false);
        await update(kind, [
          _recipe('loved', {'isFavorite': false, 'isPinned': false, 'rating': null}),
          _recipe('plain', {'isFavorite': true, 'isPinned': true, 'rating': null}),
        ]);
        final (loved, plain) = (await recipe('loved'), await recipe('plain'));
        expect((loved.isFavorite, loved.isPinned, loved.rating), (!own, !own, 4));
        expect((plain.isFavorite, plain.isPinned, plain.rating), (own, own, 4));
      });

      test('its tags are added to the ones here, none twice', () async {
        await have(_soup);
        for (final (id, name) in [('tag_sunday', 'Sunday'), ('tag_my_holiday', ' holiday ')]) {
          await phone.db.into(phone.db.tags).insert(TagsCompanion.insert(id: id, name: name));
        }
        await tag(phone.db, _soup, ['tag_sunday', 'tag_my_holiday', 'tag_quick']);
        for (var i = 0; i < 2; i++) {
          await update(kind, [
            _recipe(_soup, {
              'tagIds': ['tag_quick', 'tag_their_holiday', 'tag_soups', 'tag_not_in_the_file'],
            }),
            _recipe('recipe_new', {
              'tagIds': ['tag_their_holiday', 'tag_soups'],
            }),
          ], tags: {
            'tag_their_holiday': 'Holiday',
            'tag_soups': 'Soups',
          });
          expect(await phone.tagsOf(_soup), ['tag_my_holiday', 'tag_quick', 'tag_soups', 'tag_sunday']);
          // A new recipe has the tags of the file and no others.
          expect(await phone.tagsOf('recipe_new'), ['tag_my_holiday', 'tag_soups']);
        }
        expect((await phone.ingredientsOf(_soup)).single.name, 'red lentils');
      });

      test('a file without tags takes none away', () async {
        for (final id in ['none', 'missing']) {
          await have(id);
          await tag(phone.db, id, ['tag_quick']);
        }
        await update(kind, [
          _recipe('none', {'tagIds': <String>[]}),
          _recipe('missing'),
        ]);
        expect([await phone.tagsOf('none'), await phone.tagsOf('missing')], [
          ['tag_quick'],
          ['tag_quick'],
        ]);
      });

      test("a recipe copied out of someone's shared cookbook shows no tag twice", () async {
        await have(_soup);
        await tag(phone.db, _soup, ['friend:tag_quick', 'tag_vegan']);
        await update(kind, [
          _recipe(_soup, {
            'tagIds': ['tag_quick', 'tag_vegan', 'tag_keto'],
          }),
        ]);
        final shown = [for (final t in await phone.db.tagsDao.getTagsForRecipe(_soup)) t.id];
        expect(shown, unorderedEquals(['tag_quick', 'tag_vegan', 'tag_keto']));
        expect(await phone.tagsOf(_soup), contains('friend:tag_quick'));
      });

      test('the next sync sends the tags here and the ones that came in', () async {
        final server = SyncTestServer();
        final db = await freshInstall();
        addTearDown(() async {
          AuthService.instance.debugSetSession(null, null);
          await db.close();
        });
        await db.into(db.cookbooks).insert(CookbooksCompanion.insert(id: _book, name: 'Dinners'));
        await db.into(db.recipes).insert(RecipesCompanion.insert(
              id: _soup,
              cookbookId: _book,
              title: 'Soup',
              updatedAt: Value(DateTime(2026, 11, 1)),
            ));
        await tag(db, _soup, ['tag_quick']);
        await server.run(syncOk);
        server.pushes.clear();

        final data = {
          ...kind.data([
            _recipe(_soup, {
              'tagIds': ['tag_soups'],
            }),
          ]),
          'tags': _tags({'tag_soups': 'Soups'}),
        };
        final result = await ExportImportService(db).importData(throughFile(data), updateExisting: true);
        expect(result.success, isTrue, reason: result.message);
        await server.run(syncOk);

        final push = server.pushes.first;
        expect(rowsOf(push, 'recipes')[_soup]!['tags'], unorderedEquals(['tag_quick', 'tag_soups']));
        expect(rowsOf(push, 'tags').keys, contains('tag_soups'));
      });

      test('text, ingredients, steps and notes are the ones in the file', () async {
        await have(_soup, extras: RecipeExtras(cookLog: [_cooked('c1', 1)]));
        await update(kind, [
          _recipe(_soup, {
            'title': 'Red Lentil Soup',
            'description': 'Rewritten',
            'notes': 'Rinse the lentils first.',
            'servings': '6',
            'rating': null,
            'extras': '{}',
          }),
        ]);
        final after = await recipe();
        expect((after.title, after.description, after.notes, after.servings),
            ('Red Lentil Soup', 'Rewritten', 'Rinse the lentils first.', '6'));
        expect((await phone.ingredientsOf(_soup)).single.name, 'red lentils');
        expect((await phone.stepsOf(_soup)).single.instruction, 'Simmer for 20 minutes.');
        expect(after.rating, 5);
        expect(ids(await extras()), ['c1']);
      });

      test('a recipe that is new here arrives as before', () async {
        await have(_soup);
        await update(kind, [
          _recipe(_soup, {'rating': null}),
          _recipe('recipe_new', {
            'rating': 4,
            'isFavorite': true,
            'isPinned': true,
            'extras': RecipeExtras(
              videoUrl: 'https://example.com/v',
              cookLog: [_cooked('c2', 2), _cooked('c1', 1)],
              removedCooks: const ['gone'],
            ).encode(),
            'extraPhotos': [
              {'id': 'p1', 'imagePath': 'images/recipes/p1.jpg'},
            ],
          }),
        ], photos: {
          'images/recipes/p1.jpg': photo(4),
        });
        final (added, more) = (await recipe('recipe_new'), await extras('recipe_new'));
        expect((added.rating, added.isFavorite, added.isPinned), (4, true, true));
        expect(more.videoUrl, 'https://example.com/v');
        expect(ids(more), own ? ['c2', 'c1'] : isEmpty);
        expect(more.removedCooks, own ? ['gone'] : isEmpty);
        expect(File(more.photos.single.path!).readAsBytesSync(), photo(4));
        expect((await recipe()).rating, 5);
      });

      test('a recipe that comes back from the trash has its rating and log', () async {
        await have(_soup, extras: RecipeExtras(cookLog: [_cooked('c1', 1)]), deleted: DateTime(2026, 12, 1));
        await update(kind, [
          _recipe(_soup, {'rating': null, 'extras': '{"videoUrl":"https://example.com/soup"}'}),
        ]);
        final after = await recipe();
        expect((after.deletedAt, after.rating), (null, 5));
        expect(ids(await extras()), ['c1']);
      });

      test('a file the app made on another phone', () async {
        final old = DateTime(2026, 11, 1);
        await have(_soup, extras: RecipeExtras(cookLog: [_cooked('c1', 1)]));
        await (phone.db.update(phone.db.recipes)).write(RecipesCompanion(updatedAt: Value(old)));

        final other = phones('other')..use();
        await other.db.into(other.db.cookbooks).insert(CookbooksCompanion.insert(id: _book, name: 'Dinners'));
        await other.db.into(other.db.recipes).insert(RecipesCompanion.insert(
              id: _soup,
              cookbookId: _book,
              title: 'Better soup',
              extrasJson: Value(RecipeExtras(videoUrl: 'https://example.com/v', cookLog: [_cooked('c2', 2)]).encode()),
            ));
        final data = own ? await other.service.exportAll() : await other.service.exportCookbook(_book);

        phone.use();
        final result = await phone.service.importData(throughFile(data), updateExisting: true);
        expect(result.success, isTrue, reason: result.message);
        final (after, more) = (await recipe(), await extras());
        expect((after.title, after.rating), ('Better soup', 5));
        expect((after.isFavorite, after.isPinned), (!own, !own));
        expect(ids(more), own ? ['c1', 'c2'] : ['c1']);
        expect(more.videoUrl, 'https://example.com/v');
      });
    });
  }
}
