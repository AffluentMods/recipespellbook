// The built-in AI on its two screens: the import of a text and the fix of a
// recipe. The real screens run on an in-memory database; the AI itself is
// stood in for.
import 'dart:async';
import 'dart:convert';

import 'package:drift/drift.dart' as drift;
import 'package:flutter/material.dart' hide Step;
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:recipespellbook/database/database.dart';
import 'package:recipespellbook/l10n/app_localizations.dart';
import 'package:recipespellbook/providers/auth_provider.dart';
import 'package:recipespellbook/providers/subscription_provider.dart';
import 'package:recipespellbook/services/ai_assistant_service.dart';
import 'package:recipespellbook/services/auth_service.dart';
import 'package:recipespellbook/ui/screens/import/ai_import_screen.dart';
import 'package:recipespellbook/ui/screens/recipe/recipe_enhance_screen.dart';
import 'package:recipespellbook/ui/widgets/ai_assist_panel.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'import_preview_harness.dart';

AiQuota _free(int left) => AiQuota(available: true, unlimited: false, freeUsesRemaining: left);
const _paid = AiQuota(available: true, unlimited: true, freeUsesRemaining: 0);

final _soup = jsonEncode([
  {
    'title': 'Lentil Soup',
    'ingredients': [
      {'amount': '1', 'unit': 'cup', 'name': 'lentils', 'notes': null},
    ],
    'steps': [
      {'instruction': 'Simmer the lentils.', 'durationMinutes': 30, 'notes': null},
    ],
  },
]);

/// Counts the tries the way the server does.
class _FakeAi implements AiAssistantService {
  _FakeAi(this.left);

  /// What the account may still do.
  AiQuota left;

  /// Fails the next request with this.
  AiAssistProblem? problem;

  /// Holds the next answer back.
  Completer<void>? wait;

  /// What the server says of the account once it has looked at the purchase.
  AiQuota? afterLooking;
  String recipes = _soup;

  final texts = <String>[];
  final wishes = <String>[];
  final sent = <Map<String, dynamic>>[];
  final cancels = <AiCancellation>[];
  int get cancelled => cancels.where((c) => c.isCancelled).length;

  Future<AiAnswer> _answer(AiCancellation? cancel) async {
    if (cancel != null) cancels.add(cancel);
    await wait?.future;
    if (problem case final problem?) throw AiAssistException(problem);
    if (!left.unlimited) left = _free(left.freeUsesRemaining - 1);
    return (recipes: recipes, quota: left);
  }

  @override
  Future<AiQuota> quota({bool paidHere = false}) async {
    if (texts.isNotEmpty && paidHere && afterLooking != null) {
      left = afterLooking!;
      if (left.unlimited) problem = null;
    }
    return left;
  }

  @override
  Future<AiAnswer> importText(String text, {AiCancellation? cancel}) {
    texts.add(text);
    return _answer(cancel);
  }

  @override
  Future<AiAnswer> enhance(Map<String, dynamic> recipe, {String instruction = '', AiCancellation? cancel}) {
    sent.add(recipe);
    wishes.add(instruction);
    return _answer(cancel);
  }
}

AuthUser _cook(String id) =>
    AuthUser(id: id, email: '$id@example.com', tier: 'free', createdAt: DateTime(2026));

void main() {
  useImportFolders();
  final en = lookupAppLocalizations(const Locale('en'));
  setUp(() => SharedPreferences.setMockInitialValues({aiAgreedPref('u1'): true}));

  Future<AppDatabase> open(
    WidgetTester tester,
    _FakeAi ai,
    Widget screen, {
    bool signedIn = true,
    bool paid = false,
    String user = 'u1',
    AppDatabase? db,
  }) async {
    tester.view.physicalSize = const Size(390, 1200);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final library = db ?? await openDb(tester);
    await pumpApp(
      tester,
      library,
      onOpen: (context) => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => screen)),
      overrides: [
        aiAssistantProvider.overrideWithValue(ai),
        isSignedInProvider.overrideWithValue(signedIn),
        currentUserProvider.overrideWithValue(signedIn ? _cook(user) : null),
        isPaidProvider.overrideWithValue(paid),
      ],
    );
    await settle(tester);
    return library;
  }

  Future<AppDatabase> openImport(WidgetTester tester, _FakeAi ai, {bool signedIn = true, bool paid = false}) =>
      open(tester, ai, const AiImportScreen(cookbookId: 'book', sourceText: 'lentils, simmer'),
          signedIn: signedIn, paid: paid);

  final button = find.widgetWithText(FilledButton, en.aiImportAction);

  /// Puts [text] on the clipboard.
  void pasteboard(String text) {
    final messenger = TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(
        SystemChannels.platform, (call) async => call.method == 'Clipboard.getData' ? {'text': text} : null);
    addTearDown(() => messenger.setMockMethodCallHandler(SystemChannels.platform, null));
  }

  testWidgets('one tap: the text is read, previewed and saved, and the try is counted', (tester) async {
    final ai = _FakeAi(_free(2));
    final db = await openImport(tester, ai);
    expect(find.text('2 free tries left'), findsOneWidget);
    // The way by hand is there, folded away.
    expect(find.text(en.aiOwnTitle), findsOneWidget);
    expect(find.text(en.aiPasteResponseTitle), findsNothing);

    await tester.tap(button);
    await settle(tester);
    expect(ai.texts, ['lentils, simmer']);
    expect(find.text('Lentil Soup'), findsOneWidget);
    await tester.tap(find.text(en.aiImportToCookbook));
    await settle(tester, rounds: 8);
    expect((await saved(tester, db, 'Lentil Soup')).cookbookId, 'book');
    await clearSnackbar(tester);
  });

  testWidgets('closing the preview does not cost another try', (tester) async {
    final ai = _FakeAi(_free(2));
    await openImport(tester, ai);
    await tester.tap(button);
    await settle(tester);
    await tester.binding.handlePopRoute();
    await settle(tester);
    expect(find.text('Lentil Soup'), findsNothing);
    expect(find.text('1 free try left'), findsOneWidget);

    await tester.tap(find.text(en.previewAndImport));
    await settle(tester);
    expect(find.text('Lentil Soup'), findsOneWidget);
    expect(ai.texts, hasLength(1));

    // Another text is another recipe.
    await tester.binding.handlePopRoute();
    await settle(tester);
    await tester.enterText(find.byType(TextField), 'something else');
    await tester.pump();
    expect(find.text(en.previewAndImport), findsNothing);
    // Typed back, it is the same one again.
    await tester.enterText(find.byType(TextField), 'lentils, simmer');
    await tester.pump();
    expect(find.text(en.previewAndImport), findsOneWidget);
    // Pasting over it is another text too.
    pasteboard('eggs, fry them');
    await tester.tap(find.text(en.actionPaste));
    await settle(tester);
    expect(find.text('eggs, fry them'), findsOneWidget);
    expect(find.text(en.previewAndImport), findsNothing);
  });

  testWidgets('while the AI works the text cannot change under it', (tester) async {
    final ai = _FakeAi(_free(2))..wait = Completer();
    await openImport(tester, ai);
    pasteboard('eggs, fry them');
    final paste = find.widgetWithText(TextButton, en.actionPaste);
    expect(tester.widget<TextField>(find.byType(TextField)).enabled, isTrue);
    await tester.tap(button);
    await settle(tester, rounds: 3);
    expect(tester.widget<TextField>(find.byType(TextField)).enabled, isFalse);
    expect(tester.widget<TextButton>(paste).onPressed, isNull);

    ai.wait!.complete();
    await settle(tester);
    expect(find.text('Lentil Soup'), findsOneWidget);
    await tester.binding.handlePopRoute();
    await settle(tester);
    expect(tester.widget<TextField>(find.byType(TextField)).enabled, isTrue);
    expect(tester.widget<TextButton>(paste).onPressed, isNotNull);
  });

  testWidgets('an answer to a text that is not on the page any more opens nothing', (tester) async {
    final ai = _FakeAi(_free(2))..wait = Completer();
    await openImport(tester, ai);
    await tester.tap(button);
    await settle(tester, rounds: 3);
    // However it got there: the box is locked for the user.
    tester.widget<TextField>(find.byType(TextField)).controller!.text = 'eggs, fry them';
    ai.wait!.complete();
    await settle(tester);
    expect(find.text('Lentil Soup'), findsNothing);
    expect(find.text(en.previewAndImport), findsNothing);
    expect(find.text('1 free try left'), findsOneWidget);
  });

  testWidgets('with no tries left it offers the upgrade, and Premium opens it again', (tester) async {
    final ai = _FakeAi(_free(0));
    await openImport(tester, ai);
    expect(find.text('To continue using this feature, please upgrade.'), findsOneWidget);
    expect(button, findsNothing);

    await tester.tap(find.widgetWithText(FilledButton, 'Upgrade'));
    await settle(tester);
    expect(find.text('upgrade page'), findsOneWidget);
    ai.left = _paid;
    await tester.binding.handlePopRoute();
    await settle(tester);
    expect(button, findsOneWidget);
    expect(find.textContaining('free tr'), findsNothing);
  });

  testWidgets('the last try was used on another device', (tester) async {
    final ai = _FakeAi(_free(1))..problem = AiAssistProblem.upgradeRequired;
    await openImport(tester, ai);
    ai.left = _free(0);
    await tester.tap(button);
    await settle(tester);
    expect(find.text(en.aiUpgradeToContinue), findsOneWidget);
    expect(button, findsNothing);
  });

  testWidgets('somebody who has paid gets the answer when the server only had to look again', (tester) async {
    final ai = _FakeAi(_free(1))
      ..problem = AiAssistProblem.upgradeRequired
      ..afterLooking = _paid;
    await openImport(tester, ai, paid: true);
    await tester.tap(button);
    await settle(tester);
    expect(ai.texts, ['lentils, simmer', 'lentils, simmer']);
    expect(find.text('Lentil Soup'), findsOneWidget);
    expect(find.text(en.aiUpgradeToContinue), findsNothing);
  });

  testWidgets('it asks a second time at most, and not at all when nothing was bought', (tester) async {
    final ai = _FakeAi(_free(1))
      ..problem = AiAssistProblem.upgradeRequired
      ..afterLooking = _free(0);
    await openImport(tester, ai, paid: true);
    await tester.tap(button);
    await settle(tester);
    expect(ai.texts, hasLength(1));
    expect(find.text(en.aiUpgradeToContinue), findsOneWidget);
  });

  testWidgets('a paid account sees no count', (tester) async {
    await openImport(tester, _FakeAi(_paid), paid: true);
    expect(button, findsOneWidget);
    expect(find.textContaining('free tr'), findsNothing);
    expect(find.text(en.aiUpgradeToContinue), findsNothing);
  });

  testWidgets('signed out it asks to sign in, and sends nothing before that', (tester) async {
    final ai = _FakeAi(_free(2));
    await openImport(tester, ai, signedIn: false);
    expect(find.text(en.aiSignInFirst), findsOneWidget);
    await tester.tap(button);
    await settle(tester);
    expect(find.text(en.signInToContinue), findsOneWidget);
    await tester.binding.handlePopRoute();
    await settle(tester);
    expect(ai.texts, isEmpty);
    expect(button, findsOneWidget);
  });

  testWidgets('nothing is sent before the user agrees, and it is asked once', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final ai = _FakeAi(_free(2));
    await openImport(tester, ai);
    await tester.tap(button);
    await settle(tester);
    expect(find.text(en.aiConsentTitle), findsOneWidget);
    expect(find.textContaining('Anthropic'), findsOneWidget);
    await tester.tap(find.text(en.cancel));
    await settle(tester);
    expect(ai.texts, isEmpty);

    await tester.tap(button);
    await settle(tester);
    await tester.tap(find.text(en.aiConsentAgree));
    await settle(tester);
    expect(ai.texts, hasLength(1));
    await tester.binding.handlePopRoute();
    await settle(tester);

    await tester.tap(button);
    await settle(tester);
    expect(find.text(en.aiConsentTitle), findsNothing);
    expect(ai.texts, hasLength(2));
  });

  testWidgets('another account on the same phone is asked for itself', (tester) async {
    final ai = _FakeAi(_free(2));
    await open(tester, ai, const AiImportScreen(cookbookId: 'book', sourceText: 'soup'), user: 'u2');
    await tester.tap(button);
    await settle(tester);
    expect(find.text(en.aiConsentTitle), findsOneWidget);
    expect(ai.texts, isEmpty);
    await tester.tap(find.text(en.aiConsentAgree));
    await settle(tester);
    expect(ai.texts, hasLength(1));
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getKeys(), {'ai_send_agreed_v1_u1', 'ai_send_agreed_v1_u2'});
  });

  testWidgets('closing one page does not stop the AI on another', (tester) async {
    final ai = _FakeAi(_free(2))..wait = Completer();
    await openImport(tester, ai);
    await tester.tap(button);
    await settle(tester, rounds: 3);
    // A second one over it, closed while the first still works.
    final navigator = tester.state<NavigatorState>(find.byType(Navigator).last);
    unawaited(navigator.push(MaterialPageRoute<void>(
        builder: (_) => const AiImportScreen(cookbookId: 'book', sourceText: 'eggs'))));
    await settle(tester);
    await tester.tap(button.last);
    await settle(tester, rounds: 3);
    expect(ai.texts, ['lentils, simmer', 'eggs']);
    navigator.pop();
    await settle(tester);
    expect([for (final c in ai.cancels) c.isCancelled], [false, true]);
    ai.wait!.complete();
    await settle(tester);
    expect(find.text('Lentil Soup'), findsOneWidget);
  });

  testWidgets('Cancel stops it, and a late answer opens nothing', (tester) async {
    final ai = _FakeAi(_free(2))..wait = Completer();
    await openImport(tester, ai);
    await tester.tap(button);
    await settle(tester, rounds: 3);
    expect(find.text(en.aiWorking), findsOneWidget);
    await tester.tap(find.text(en.cancel));
    await tester.pump();
    expect(ai.cancelled, 1);
    ai.wait!.complete();
    await settle(tester);
    expect(find.text('Lentil Soup'), findsNothing);
    expect(find.text(en.aiWorking), findsNothing);
    expect(button, findsOneWidget);
  });

  testWidgets('leaving the page stops it', (tester) async {
    final ai = _FakeAi(_free(2))..wait = Completer();
    await openImport(tester, ai);
    await tester.tap(button);
    await settle(tester, rounds: 3);
    await tester.binding.handlePopRoute();
    await settle(tester);
    expect(ai.cancelled, 1);
    ai.wait!.complete();
    await settle(tester);
    expect(tester.takeException(), isNull);
  });

  testWidgets('what went wrong is said on the page, and the next try works', (tester) async {
    final ai = _FakeAi(_free(2));
    await openImport(tester, ai);
    for (final (problem, message) in [
      (AiAssistProblem.noRecipe, en.aiErrNoRecipe),
      (AiAssistProblem.busy, en.aiErrBusy),
      (AiAssistProblem.offline, en.aiErrOffline),
      (AiAssistProblem.tooLarge, en.aiErrTooLarge),
    ]) {
      ai.problem = problem;
      await tester.tap(button);
      await settle(tester);
      expect(find.text(message), findsOneWidget, reason: problem.name);
      expect(find.text('2 free tries left'), findsOneWidget);
    }
    ai.problem = null;
    await tester.tap(button);
    await settle(tester);
    expect(find.text(en.aiErrTooLarge), findsNothing);
    expect(find.text('Lentil Soup'), findsOneWidget);
  });

  testWidgets('when the server does not offer it, the way by hand is open', (tester) async {
    await openImport(tester, _FakeAi(AiQuota.unavailable));
    expect(find.text(en.aiErrUnavailable), findsOneWidget);
    expect(button, findsNothing);
    expect(find.text(en.aiPasteResponseTitle), findsOneWidget);
  });

  testWidgets('without a text there is nothing to send', (tester) async {
    final ai = _FakeAi(_free(2));
    await open(tester, ai, const AiImportScreen(cookbookId: 'book'));
    expect(tester.widget<FilledButton>(button).onPressed, isNull);
    await tester.enterText(find.byType(TextField), 'eggs, fry them');
    await tester.pump();
    expect(tester.widget<FilledButton>(button).onPressed, isNotNull);
  });

  testWidgets('something shared asks for the cookbook once the recipes are chosen', (tester) async {
    final ai = _FakeAi(_free(2));
    final db = await openDb(tester);
    await tester.runAsync(
        () => db.into(db.cookbooks).insert(CookbooksCompanion.insert(id: 'second', name: 'Weeknight Book')));
    await open(tester, ai, const AiImportScreen(cookbookId: 'book', askCookbook: true, sourceText: 'soup'), db: db);
    await tester.tap(button);
    await settle(tester);
    expect(find.text('Weeknight Book'), findsNothing);
    await tester.tap(find.text(en.aiImportToCookbook));
    await settle(tester);
    await tester.tap(find.text('Weeknight Book'));
    await settle(tester, rounds: 8);
    expect((await saved(tester, db, 'Lentil Soup')).cookbookId, 'second');
    await clearSnackbar(tester);
  });

  group('fixing a recipe', () {
    Future<AppDatabase> openFix(WidgetTester tester, _FakeAi ai, {Future<void> Function(AppDatabase db)? before}) async {
      final db = await openDb(tester, existing: ['Soup'], ingredients: {
        'Soup': ['lentils'],
      });
      if (before != null) await tester.runAsync(() => before(db));
      return open(tester, ai, const RecipeEnhanceScreen(recipeId: 'existing_0'), db: db);
    }

    testWidgets('one tap: the recipe and the wish go out, the changes are shown, then saved', (tester) async {
      final ai = _FakeAi(_free(1));
      final db = await openFix(tester, ai);
      await tester.enterText(find.byType(TextField), 'for two');
      await tester.tap(find.widgetWithText(FilledButton, en.aiFixAction));
      await settle(tester);
      expect(ai.wishes, ['for two']);
      expect(ai.sent.single['title'], 'Soup');
      expect(find.text(en.enhanceWhatChanged), findsOneWidget);
      expect(find.text('Lentil Soup'), findsOneWidget);
      // Nothing is changed before it is accepted.
      expect((await saved(tester, db, 'Soup')).title, 'Soup');

      // Going back keeps the answer: it was paid for with a try.
      await tester.tap(find.text(en.actionDiscard));
      await settle(tester);
      expect(find.text(en.aiUpgradeToContinue), findsOneWidget);
      await tester.tap(find.text(en.enhancePreviewChanges));
      await settle(tester);
      await tester.tap(find.text(en.enhanceAccept));
      await settle(tester, rounds: 8);
      expect((await saved(tester, db, 'Lentil Soup')).id, 'existing_0');
      expect(ai.sent, hasLength(1));
      await clearSnackbar(tester);
    });

    /// Asks the AI, up to the preview of its answer.
    Future<void> fix(WidgetTester tester) async {
      await tester.tap(find.widgetWithText(FilledButton, en.aiFixAction));
      await settle(tester);
      expect(find.text(en.enhanceWhatChanged), findsOneWidget);
    }

    testWidgets('all that will be stored is shown before it is accepted', (tester) async {
      final ai = _FakeAi(_free(2))
        ..recipes = jsonEncode([
          {
            'title': 'Soup',
            'servings': '2',
            'prepTimeMinutes': 5,
            'cookTimeMinutes': 60,
            'notes': 'Freezes well.',
            'ingredients': [
              {'amount': '1', 'unit': 'cup', 'name': 'lentils', 'notes': null},
            ],
            'steps': [
              {'instruction': 'Simmer the lentils.', 'durationMinutes': 60, 'notes': null},
            ],
          },
        ]);
      final db = await openFix(tester, ai, before: (db) async {
        await db.update(db.recipes).write(const RecipesCompanion(
          servings: drift.Value('4'),
          cookTimeMinutes: drift.Value(30),
          notes: drift.Value('From Grandma.'),
        ));
        await db.delete(db.steps).go();
        await db.into(db.steps).insert(StepsCompanion.insert(
              id: 's1',
              recipeId: 'existing_0',
              sortOrder: 0,
              instruction: 'Simmer the lentils.',
              durationMinutes: const drift.Value(30),
              notes: const drift.Value('Lid on.'),
            ));
      });
      await fix(tester);
      expect(find.text('${en.recipeFieldServings}  4 → 2', findRichText: true), findsOneWidget);
      expect(find.text('${en.prepMin}  ${en.none} → 5', findRichText: true), findsOneWidget);
      expect(find.text('${en.cookMin}  30 → 60', findRichText: true), findsOneWidget);
      expect(find.text(en.enhanceFieldChanged(en.notesTitle)), findsOneWidget);
      expect(find.text(en.enhanceIngredientsChanged(1)), findsOneWidget);
      expect(find.text(en.enhanceStepTimesChanged(1)), findsOneWidget);
      expect(find.text('30 min → 1 hr'), findsOneWidget);
      expect(find.text('Lid on.'), findsOneWidget);
      expect(find.text('From Grandma.\n\nFreezes well.'), findsOneWidget);
      expect(find.text(en.enhanceFormattingRefined), findsNothing);
      expect(find.text(en.enhanceNoChanges), findsNothing);

      await tester.tap(find.text(en.enhanceCompare));
      await settle(tester);
      expect(find.text('${en.recipeFieldServings}  4'), findsOneWidget);
      expect(find.text('${en.recipeFieldServings}  2'), findsOneWidget);
      expect(find.text('Simmer the lentils. (30 min)\nLid on.'), findsOneWidget);
      expect(find.text('Simmer the lentils. (1 hr)\nLid on.'), findsOneWidget);
      expect(find.text('Freezes well.'), findsOneWidget);

      await tester.tap(find.text(en.enhanceAccept));
      await settle(tester, rounds: 8);
      final now = await saved(tester, db, 'Soup');
      expect((now.servings, now.prepTimeMinutes, now.cookTimeMinutes), ('2', 5, 60));
      expect(now.notes, 'From Grandma.\n\nFreezes well.');
      final step = await tester.runAsync(() => db.select(db.steps).getSingle());
      expect((step!.durationMinutes, step.notes), (60, 'Lid on.'));
      await clearSnackbar(tester);
    });

    testWidgets('only the layout is called formatting, and nothing is called nothing', (tester) async {
      Map<String, Object?> soup(List<Map<String, Object?>> steps) => {
            'title': 'Soup',
            'ingredients': [
              {'name': 'lentils'},
            ],
            'steps': steps,
          };
      final ai = _FakeAi(_paid)
        ..recipes = jsonEncode([
          soup([
            {'instruction': 'Simmer.'},
          ]),
        ]);
      await openFix(tester, ai, before: (db) async {
        await db.delete(db.steps).go();
        for (final (i, (text, notes)) in [('For the soup', '__header__'), ('Simmer.', null)].indexed) {
          await db.into(db.steps).insert(StepsCompanion.insert(
              id: 's$i', recipeId: 'existing_0', sortOrder: i, instruction: text, notes: drift.Value(notes)));
        }
      });
      await fix(tester);
      expect(find.text(en.enhanceFormattingRefined), findsOneWidget);

      await tester.tap(find.text(en.actionDiscard));
      await settle(tester);
      ai.recipes = jsonEncode([
        soup([
          {'instruction': 'For the soup', 'notes': '__header__'},
          {'instruction': 'Simmer.'},
        ]),
      ]);
      await fix(tester);
      expect(find.text(en.enhanceNoChanges), findsOneWidget);
      expect(find.text(en.enhanceFormattingRefined), findsNothing);
    });

    testWidgets('a link that will go is said before', (tester) async {
      await openFix(tester, _FakeAi(_free(2))..recipes = _soup.replaceAll('"name":"lentils"', '"name":"beans"'),
          before: (db) async {
        await db.into(db.recipes).insert(RecipesCompanion.insert(id: 'x', cookbookId: 'book', title: 'Vegetable Stock'));
        await db.into(db.ingredients).insert(
            IngredientsCompanion.insert(id: 'stock', recipeId: 'existing_0', sortOrder: 1, name: 'stock'));
        await db.into(db.recipeLinks).insert(
            RecipeLinksCompanion.insert(sourceRecipeId: 'existing_0', ingredientId: 'stock', linkedRecipeId: 'x'));
      });
      await fix(tester);
      expect(find.text(en.enhanceLinkLost('Vegetable Stock')), findsOneWidget);
    });

    testWidgets('changed meanwhile, it shows the answer against the new recipe instead of saving', (tester) async {
      final ai = _FakeAi(_free(1));
      final db = await openFix(tester, ai);
      await fix(tester);
      await tester.runAsync(() => db.update(db.recipes).write(const RecipesCompanion(title: drift.Value('Winter Soup'))));

      await tester.tap(find.text(en.enhanceAccept));
      await settle(tester, rounds: 6);
      expect(find.text(en.enhanceRecipeChanged), findsOneWidget);
      expect(find.text('${en.recipeFieldTitle}  Winter Soup → Lentil Soup', findRichText: true), findsOneWidget);
      expect((await saved(tester, db, 'Winter Soup')).id, 'existing_0');

      // Accepting it now is a choice, and costs no second try.
      await tester.tap(find.text(en.enhanceAccept));
      await settle(tester, rounds: 8);
      expect((await saved(tester, db, 'Lentil Soup')).id, 'existing_0');
      expect(ai.sent, hasLength(1));
      await clearSnackbar(tester);
    });

    testWidgets('deleted meanwhile, it says so and saves nothing', (tester) async {
      final db = await openFix(tester, _FakeAi(_free(1)));
      await fix(tester);
      await tester.runAsync(
          () => db.update(db.recipes).write(RecipesCompanion(deletedAt: drift.Value(DateTime(2026)))));
      await tester.tap(find.text(en.enhanceAccept));
      await settle(tester, rounds: 6);
      expect(find.text(en.enhanceRecipeDeleted), findsOneWidget);
      expect(find.text(en.enhanceRecipeUpdated), findsNothing);
      expect((await saved(tester, db, 'Soup')).deletedAt, isNotNull);
      await tester.tap(find.text(en.shortcutGoBack));
      await settle(tester);
      expect(find.byType(RecipeEnhanceScreen), findsNothing);
    });

    testWidgets('the back button leaves the preview first, and another wish is another request', (tester) async {
      final ai = _FakeAi(_free(2));
      await openFix(tester, ai);
      await fix(tester);
      await tester.binding.handlePopRoute();
      await settle(tester);
      expect(find.byType(RecipeEnhanceScreen), findsOneWidget);
      expect(find.text(en.enhancePreviewChanges), findsOneWidget);
      await tester.enterText(find.byType(TextField), 'for two');
      await tester.pump();
      expect(find.text(en.enhancePreviewChanges), findsNothing);
      await tester.binding.handlePopRoute();
      await settle(tester);
      expect(find.byType(RecipeEnhanceScreen), findsNothing);
    });

    testWidgets('an answer that is no recipe changes nothing', (tester) async {
      final ai = _FakeAi(_free(2))..recipes = '[]';
      await openFix(tester, ai);
      await tester.tap(find.widgetWithText(FilledButton, en.aiFixAction));
      await settle(tester);
      expect(find.text(en.aiErrBusy), findsOneWidget);
      expect(find.text(en.enhanceWhatChanged), findsNothing);
    });
  });
}
