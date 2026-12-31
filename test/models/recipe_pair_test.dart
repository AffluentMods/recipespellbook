import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:recipespellbook/models/recipe_extras.dart';
import 'package:recipespellbook/models/recipe_pair.dart';

void main() {
  group('PairRole & RecipePair JSON', () {
    test('wire strings round-trip cleanly', () {
      expect(PairRole.home.wire, 'home');
      expect(PairRole.chef.wire, 'chef');
      expect(PairRole.home.opposite, PairRole.chef);
      expect(PairRole.chef.opposite, PairRole.home);
      expect(PairRole.fromWire('home'), PairRole.home);
      expect(PairRole.fromWire('chef'), PairRole.chef);
      expect(PairRole.fromWire('HOME'), isNull);
      expect(PairRole.fromWire('other'), isNull);
      expect(PairRole.fromWire(null), isNull);

      const pair = RecipePair(withId: 'recipe_chef', role: PairRole.home);
      expect(pair.toJson(), {'with': 'recipe_chef', 'as': 'home'});
      expect(RecipePair.fromJson(pair.toJson()), pair);
    });

    test('malformed or empty pair JSON is ignored cleanly', () {
      for (final bad in [
        null,
        'recipe_a',
        123,
        <Object>[],
        <String, dynamic>{},
        {'with': '', 'as': 'home'},
        {'with': '   ', 'as': 'chef'},
        {'with': 42, 'as': 'home'},
        {'with': 'recipe_b'},
        {'with': 'recipe_b', 'as': 'restaurant'},
        {'with': 'recipe_b', 'as': ''},
        {'with': 'recipe_b', 'as': null},
        {'as': 'home'},
      ]) {
        expect(RecipePair.fromJson(bad), isNull, reason: 'input: $bad');
      }
    });
  });

  group('resolveRecipePairs', () {
    test('resolves a valid mutual home/chef pair', () {
      final resolved = resolveRecipePairs({
        'r_home': const RecipePair(withId: 'r_chef', role: PairRole.home),
        'r_chef': const RecipePair(withId: 'r_home', role: PairRole.chef),
      });

      expect(resolved, {
        'r_home': const ResolvedRecipePair(partnerId: 'r_chef', role: PairRole.home),
        'r_chef': const ResolvedRecipePair(partnerId: 'r_home', role: PairRole.chef),
      });
    });

    test('ignores one-sided claim when partner is missing or trashed', () {
      // Missing or trashed partners are omitted from the non-deleted claims map.
      final resolved = resolveRecipePairs({
        'r_home': const RecipePair(withId: 'r_missing_or_trashed', role: PairRole.home),
      });
      expect(resolved, isEmpty);
    });

    test('ignores one-sided claim when partner names someone else', () {
      final resolved = resolveRecipePairs({
        'r_a': const RecipePair(withId: 'r_b', role: PairRole.home),
        'r_b': const RecipePair(withId: 'r_c', role: PairRole.chef),
      });
      expect(resolved, isEmpty);
    });

    test('ignores self-claim', () {
      final resolved = resolveRecipePairs({
        'r_self': const RecipePair(withId: 'r_self', role: PairRole.home),
      });
      expect(resolved, isEmpty);
    });

    test('ignores same role twice (both home or both chef)', () {
      expect(
        resolveRecipePairs({
          'r_a': const RecipePair(withId: 'r_b', role: PairRole.home),
          'r_b': const RecipePair(withId: 'r_a', role: PairRole.home),
        }),
        isEmpty,
      );
      expect(
        resolveRecipePairs({
          'r_a': const RecipePair(withId: 'r_b', role: PairRole.chef),
          'r_b': const RecipePair(withId: 'r_a', role: PairRole.chef),
        }),
        isEmpty,
      );
    });

    test('ignores stale duplicate claim while keeping the real pair intact', () {
      final resolved = resolveRecipePairs({
        'r_home': const RecipePair(withId: 'r_chef', role: PairRole.home),
        'r_chef': const RecipePair(withId: 'r_home', role: PairRole.chef),
        'r_copy_from_old_app': const RecipePair(withId: 'r_chef', role: PairRole.home),
      });

      expect(resolved, {
        'r_home': const ResolvedRecipePair(partnerId: 'r_chef', role: PairRole.home),
        'r_chef': const ResolvedRecipePair(partnerId: 'r_home', role: PairRole.chef),
      });
      expect(resolved.containsKey('r_copy_from_old_app'), isFalse);
    });

    test('ignores empty keys or empty withId constructed in Dart', () {
      final resolved = resolveRecipePairs({
        '': const RecipePair(withId: 'r_b', role: PairRole.home),
        'r_b': const RecipePair(withId: '', role: PairRole.chef),
      });
      expect(resolved, isEmpty);
    });
  });

  group('RecipeExtras pair, myNotes, and unknown keys', () {
    test('round-trips pair, myNotes, and preserves unknown keys untouched', () {
      final raw = jsonEncode({
        'videoUrl': 'https://example.com/v',
        'pair': {'with': 'recipe_chef', 'as': 'home'},
        'myNotes': '  Add extra lemon at the end.\nWorks well in cast iron.  ',
        'futureFlag': true,
        'futureObj': {'nested': [1, 2, 3]},
      });

      final parsed = RecipeExtras.parse(raw);
      expect(parsed.videoUrl, 'https://example.com/v');
      expect(parsed.pair, const RecipePair(withId: 'recipe_chef', role: PairRole.home));
      expect(parsed.myNotes, 'Add extra lemon at the end.\nWorks well in cast iron.');
      expect(parsed.isEmpty, isFalse);

      final reEncoded = jsonDecode(parsed.encode()!) as Map<String, dynamic>;
      expect(reEncoded['pair'], {'with': 'recipe_chef', 'as': 'home'});
      expect(reEncoded['myNotes'], 'Add extra lemon at the end.\nWorks well in cast iron.');
      expect(reEncoded['futureFlag'], true);
      expect(reEncoded['futureObj'], {'nested': [1, 2, 3]});
    });

    test('broken JSON and malformed pair/myNotes are ignored cleanly', () {
      expect(RecipeExtras.parse('not valid json').isEmpty, isTrue);
      expect(RecipeExtras.parse('[1, 2, 3]').isEmpty, isTrue);

      final badFields = RecipeExtras.parse(jsonEncode({
        'pair': {'with': '', 'as': 'invalid'},
        'myNotes': 12345,
        'keepMe': 'still here',
      }));
      expect(badFields.pair, isNull);
      expect(badFields.myNotes, isNull);
      expect(badFields.isEmpty, isFalse);
      final encoded = jsonDecode(badFields.encode()!) as Map<String, dynamic>;
      expect(encoded, {'keepMe': 'still here'});
    });

    test('empty and whitespace-only myNotes trim to null on parse, encode, and copyWith', () {
      for (final blank in ['', '   ', '\n\t  \r\n']) {
        final fromJson = RecipeExtras.parse(jsonEncode({'myNotes': blank}));
        expect(fromJson.myNotes, isNull);
        expect(fromJson.isEmpty, isTrue);
        expect(fromJson.encode(), isNull);

        final direct = RecipeExtras(myNotes: blank);
        expect(direct.isEmpty, isTrue);
        expect(direct.encode(), isNull);

        final cleared = const RecipeExtras(myNotes: 'Saved note').copyWith(myNotes: () => blank);
        expect(cleared.myNotes, isNull);
        expect(cleared.isEmpty, isTrue);
        expect(cleared.encode(), isNull);
      }
    });

    test('copyWith clears pair or myNotes independently while keeping other keys', () {
      final base = RecipeExtras.parse(jsonEncode({
        'pair': {'with': 'recipe_chef', 'as': 'home'},
        'myNotes': 'Half the sugar',
        'later': 99,
      }));

      final noPair = base.copyWith(pair: () => null);
      expect(noPair.pair, isNull);
      expect(noPair.myNotes, 'Half the sugar');
      final noPairJson = jsonDecode(noPair.encode()!) as Map<String, dynamic>;
      expect(noPairJson, {'myNotes': 'Half the sugar', 'later': 99});

      final noNotes = base.copyWith(myNotes: () => null);
      expect(noNotes.myNotes, isNull);
      expect(noNotes.pair, const RecipePair(withId: 'recipe_chef', role: PairRole.home));
      final noNotesJson = jsonDecode(noNotes.encode()!) as Map<String, dynamic>;
      expect(noNotesJson, {
        'pair': {'with': 'recipe_chef', 'as': 'home'},
        'later': 99,
      });
    });

    test('editing myNotes or other extras fields preserves unknown nested keys inside pair', () {
      final raw = jsonEncode({
        'pair': {
          'with': 'recipe_chef',
          'as': 'home',
          'futureLabel': 'Weeknight',
          'futureMeta': {'v': 2, 'flags': ['quick']},
        },
        'myNotes': 'Old note',
        'laterTop': true,
      });

      final parsed = RecipeExtras.parse(raw);
      expect(parsed.pair, const RecipePair(withId: 'recipe_chef', role: PairRole.home));

      final edited = parsed.copyWith(myNotes: () => 'Updated personal note');
      final encoded = jsonDecode(edited.encode()!) as Map<String, dynamic>;
      expect(encoded['myNotes'], 'Updated personal note');
      expect(encoded['laterTop'], true);
      expect(encoded['pair'], {
        'with': 'recipe_chef',
        'as': 'home',
        'futureLabel': 'Weeknight',
        'futureMeta': {'v': 2, 'flags': ['quick']},
      });

      // RecipePair.copyWith also preserves unknown nested keys when rewriting withId.
      final remapped = parsed.pair!.copyWith(withId: 'recipe_chef_v2');
      expect(remapped.toJson(), {
        'with': 'recipe_chef_v2',
        'as': 'home',
        'futureLabel': 'Weeknight',
        'futureMeta': {'v': 2, 'flags': ['quick']},
      });
    });
  });
}
