// What another app shares to this one: it goes through the Add a recipe
// sheet, into the cookbook the person chooses, and never into nothing.
import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:drift/drift.dart' show BooleanExpressionOperators;
import 'package:flutter/material.dart' hide Step;
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:path/path.dart' as p;
import 'package:recipespellbook/database/database.dart';
import 'package:recipespellbook/services/shared_import.dart';
import 'package:recipespellbook/services/waiting_shares.dart';
import 'package:recipespellbook/ui/screens/import/ai_import_screen.dart';
import 'package:recipespellbook/ui/screens/import/open_shared_import.dart';
import 'package:recipespellbook/ui/widgets/cookbook_cover_thumb.dart';
import 'package:recipespellbook/ui/widgets/new_recipe_dialog.dart';
import 'package:recipespellbook/utils/pending_deep_link.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'import_preview_harness.dart';
import 'import_sheet_harness.dart';
import 'web_import_helpers.dart';

const _link = 'https://food.example.com/pancakes';
const _written = 'Apple Cake\nIngredients\n2 cups flour\n3 apples\nInstructions\nMix it all.\nBake for an hour.';

/// A library with the one cookbook "Family Cookbook".
Future<AppDatabase> library(WidgetTester tester) async {
  final db = await openDb(tester);
  await tester.runAsync(() => (db.delete(db.cookbooks)..where((c) => c.id.equals('book').not())).go());
  return db;
}

Future<void> share(WidgetTester tester, AppDatabase db, SharedImport shared) async {
  await pumpApp(
    tester,
    db,
    onOpen: (context) => openSharedImport(context, ProviderScope.containerOf(context).read, shared),
  );
}

Future<void> answered(WidgetTester tester) async {
  await settleUntil(tester, () => previewOpen() || find.byIcon(Icons.error_rounded).evaluate().isNotEmpty);
  await settle(tester);
}

void main() {
  useImportFolders();
  useFilePicker();
  setUp(() => SharedPreferences.setMockInitialValues({}));
  tearDown(() => splashActive = false);

  testWidgets('a shared link is read like a pasted one', (tester) async {
    final db = await library(tester);
    await withWeb({_link: jsonLdPage(recipeJson())}, () async {
      await share(tester, db, const SharedImport(text: 'Look at this! $_link'));
      await answered(tester);
    });
    expect(previewOpen(), isTrue);
    expect(find.text('Pancakes'), findsWidgets);
    await clearSnackbar(tester);
  });

  testWidgets('a link that does not answer leaves the text that came with it', (tester) async {
    final db = await library(tester);
    await withWeb({}, () async {
      await share(tester, db, const SharedImport(text: '$_written\n$_link'));
      await answered(tester);
    });
    expect(previewOpen(), isTrue);
    expect(find.text('Apple Cake'), findsWidgets);
    await clearSnackbar(tester);
  });

  testWidgets('it says so when nothing was recognised', (tester) async {
    final db = await library(tester);
    await withWeb({}, () async {
      await share(tester, db, const SharedImport(text: _link));
      await answered(tester);
    });
    expect(previewOpen(), isFalse);
    expect(sheetMessage(tester), isNotNull);
    await clearSnackbar(tester);
  });

  /// A second cookbook, so there is something to choose.
  Future<AppDatabase> twoCookbooks(WidgetTester tester) async {
    final db = await library(tester);
    await tester.runAsync(
        () => db.into(db.cookbooks).insert(CookbooksCompanion.insert(id: 'second', name: 'Weeknight Book')));
    return db;
  }

  testWidgets('with two cookbooks a link is read before it asks for one', (tester) async {
    final db = await twoCookbooks(tester);
    final answer = Completer<http.Response>();
    await http.runWithClient(() async {
      await share(tester, db, const SharedImport(text: _link));
      await settle(tester, rounds: 3);
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      expect(find.text('Weeknight Book'), findsNothing);

      answer.complete(http.Response(jsonLdPage(recipeJson()), 200, headers: {'content-type': 'text/html'}));
      await settleUntil(tester, () => find.text('Weeknight Book').evaluate().isNotEmpty);
    }, () => MockClient((_) => answer.future));
    await settle(tester);
    expect(find.byType(CookbookCoverThumb), findsNWidgets(2));
    await tester.tap(find.text('Weeknight Book'));
    await answered(tester);
    expect(previewOpen(), isTrue);
    await importSelected(tester, 1);
    expect((await saved(tester, db, 'Pancakes')).cookbookId, 'second');
    await clearSnackbar(tester);
  });

  testWidgets('backing out of the cookbooks leaves the link to try again', (tester) async {
    final db = await twoCookbooks(tester);
    await withWeb({_link: jsonLdPage(recipeJson())}, () async {
      await share(tester, db, const SharedImport(text: _link));
      await settleUntil(tester, () => find.text('Weeknight Book').evaluate().isNotEmpty);
      await settle(tester);
      await tester.binding.handlePopRoute();
      await settle(tester);
    });
    expect(previewOpen(), isFalse);
    expect(find.text('Weeknight Book'), findsNothing);
    expect(tester.widget<TextField>(find.byType(TextField)).controller!.text, _link);
  });

  group('a site that blocks the app', () {
    const blockedText = 'This site blocks automatic recipe imports. '
        'Copy the recipe text from the page and paste it here instead.';

    /// Shares [_link] from a site that refuses every request, then chooses
    /// Paste recipe text from the restricted-site rescue sheet.
    Future<AppDatabase> shareBlocked(WidgetTester tester) async {
      final db = await twoCookbooks(tester);
      await http.runWithClient(() async {
        await share(tester, db, const SharedImport(text: _link));
        await settleUntil(tester, () => find.text('Paste Recipe Text').evaluate().isNotEmpty);
        await settle(tester);
        await tester.tap(find.text('Paste Recipe Text'));
        await settleUntil(tester, () => find.text(blockedText).evaluate().isNotEmpty);
      }, () => MockClient((_) async => http.Response('nope', 403)));
      await settle(tester);
      return db;
    }

    testWidgets('asks for the text at once, and no cookbook before there is a recipe', (tester) async {
      final db = await shareBlocked(tester);
      expect(find.text(blockedText), findsOneWidget);
      expect(find.text('Weeknight Book'), findsNothing);

      await tester.enterText(find.byType(TextField).last, _written);
      await tester.tap(find.text('Parse recipe'));
      await settleUntil(tester, () => find.text('Weeknight Book').evaluate().isNotEmpty);
      await settle(tester);
      await tester.tap(find.text('Weeknight Book'));
      await answered(tester);
      await importSelected(tester, 1);
      final recipe = await saved(tester, db, 'Apple Cake');
      expect((recipe.cookbookId, recipe.sourceUrl), ('second', _link));
      await clearSnackbar(tester);
    });

    testWidgets('the AI gets the text and the link', (tester) async {
      await shareBlocked(tester);
      await tester.enterText(find.byType(TextField).last, 'cake: flour, apples. bake it');
      await tester.tap(find.widgetWithText(OutlinedButton, 'Import with AI'));
      await settleUntil(tester, () => find.byType(AiImportScreen).evaluate().isNotEmpty);
      await settle(tester);
      final screen = tester.widget<AiImportScreen>(find.byType(AiImportScreen));
      expect((screen.sourceText, screen.sourceUrl, screen.askCookbook), ('cake: flour, apples. bake it', _link, true));
    });
  });

  testWidgets('with two cookbooks a recipe that is there already asks at once', (tester) async {
    final db = await twoCookbooks(tester);
    await share(tester, db, const SharedImport(text: _written));
    await settleUntil(tester, () => find.text('Weeknight Book').evaluate().isNotEmpty);
    expect(previewOpen(), isFalse);
    await settle(tester);
    await tester.tap(find.text('Weeknight Book').last);
    await answered(tester);
    expect(previewOpen(), isTrue);
    await importSelected(tester, 1);
    expect((await saved(tester, db, 'Apple Cake')).cookbookId, 'second');
    await clearSnackbar(tester);
  });

  testWidgets('a photo with the whole recipe as its caption keeps both', (tester) async {
    final db = await library(tester);
    final file = File(p.join(elsewhere.path, 'cake photo.jpg'))..writeAsBytesSync(photo(1));
    // The way iOS hands the path over.
    await share(tester, db, SharedImport(text: _written, paths: [file.path.replaceAll(' ', '%20')]));
    await answered(tester);
    expect(previewOpen(), isTrue);
    await importSelected(tester, 1);
    final recipe = await saved(tester, db, 'Apple Cake');
    expect(File(recipe.imagePath!).readAsBytesSync(), photo(1));
    expect(file.existsSync(), isTrue, reason: 'the file belongs to the other app');
    await clearSnackbar(tester);
  });

  testWidgets('every recipe of a shared file is offered', (tester) async {
    final db = await library(tester);
    final file = File(p.join(elsewhere.path, 'mine.paprikarecipes'))
      ..writeAsBytesSync(paprikaFile([
        for (final name in ['One', 'Two', 'Three'])
          {'name': name, 'ingredients': '1 cup flour', 'directions': 'Bake.'},
      ]));
    await share(tester, db, SharedImport(paths: [file.path]));
    await answered(tester);
    expect(find.text('Import 3 recipes'), findsOneWidget);
    await clearSnackbar(tester);
  });

  testWidgets('of several recipe files the first is imported, and that is said', (tester) async {
    final db = await library(tester);
    final files = [
      for (final name in ['One', 'Two'])
        File(p.join(elsewhere.path, '$name.json'))
          ..writeAsStringSync(jsonEncode([
            {'name': name, 'ingredients': '1 cup flour', 'directions': 'Bake.'},
          ])),
    ];
    await share(tester, db, SharedImport(paths: [for (final file in files) file.path]));
    await answered(tester);
    expect(find.text('Only the first file is imported. Share the others one at a time.'), findsOneWidget);
    expect(find.text('One'), findsWidgets);
    expect(find.text('Two'), findsNothing);
    await clearSnackbar(tester);
  });

  testWidgets('a file that is gone is said', (tester) async {
    final db = await library(tester);
    await share(tester, db, SharedImport(paths: [p.join(elsewhere.path, 'gone.pdf')]));
    await settle(tester, rounds: 8);
    expect(find.text('That file could not be read.'), findsOneWidget);
    expect(previewOpen(), isFalse);
    await clearSnackbar(tester);
  });

  testWidgets('Cancel stops a link that takes its time, and its answer opens nothing', (tester) async {
    final db = await library(tester);
    final answer = Completer<http.Response>();
    await http.runWithClient(() async {
      await pumpApp(tester, db,
          onOpen: (context) => showImportDialog(context, 'book', shared: const SharedImport(text: _link)));
      await settle(tester, rounds: 3);
      expect(find.text('Cancel'), findsOneWidget);
      await tester.tap(find.text('Cancel'));
      answer.complete(http.Response(jsonLdPage(recipeJson()), 200, headers: {'content-type': 'text/html'}));
      await settle(tester, rounds: 8);
    }, () => MockClient((_) => answer.future));
    expect(previewOpen(), isFalse);
    expect(find.text('Cancel'), findsNothing);
  });

  test('what is shared while the splash is up waits for it', () {
    final done = <int>[];
    splashActive = true;
    afterSplash(() => done.add(1));
    expect(done, isEmpty);
    splashActive = false;
    runAfterSplash();
    expect(done, [1]);
    runAfterSplash();
    afterSplash(() => done.add(2));
    expect(done, [1, 2]);
  });

  test('a share the iOS extension kept is read like one that opened the app', () {
    final shared = WaitingShares.parse(jsonEncode({
      'content': _link,
      'attachments': [
        {'path': 'file:///private/group/ShareExtension/1/cake.jpg', 'type': 0},
      ],
    }));
    expect(shared?.text, _link);
    expect(shared?.paths, ['/private/group/ShareExtension/1/cake.jpg']);
    expect(WaitingShares.parse(null), isNull);
    expect(WaitingShares.parse('{"content":null,"attachments":[]}'), isNull);
  });

  group('the shares that wait for the app on iOS', () {
    const channel = MethodChannel('recipespellbook/waiting_shares');

    /// What the extension has left, newest first, by the id of the share.
    late Map<String, String> waiting;
    late List<Object?> asked;
    late List<String?> opened;
    late DateTime now;
    late WaitingShares shares;

    /// While the splash screen is up: opens what came in the meantime.
    late List<void Function()> behindSplash;
    late bool splash;

    WaitingShares startApp() => WaitingShares((shared, done) {
          void open() {
            opened.add(shared.text);
            done();
          }

          splash ? behindSplash.add(open) : open();
        }, supported: true, now: () => now);

    String share(String text) => jsonEncode({'content': text, 'attachments': <Object?>[]});

    setUp(() {
      waiting = {};
      asked = [];
      opened = [];
      now = DateTime(2026);
      behindSplash = [];
      splash = false;
      // The way AppDelegate.swift does it: the one that is asked for, or the
      // newest, and it waits until the app says that it has opened it.
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(channel, (call) async {
        await Future<void>.delayed(Duration.zero);
        if (call.method == 'ack') {
          waiting.remove(call.arguments);
          return null;
        }
        expect(call.method, 'take');
        asked.add(call.arguments);
        final id = call.arguments as String? ?? waiting.keys.firstOrNull;
        final json = waiting[id];
        return json == null ? null : {'id': id, 'json': json};
      });
      shares = startApp();
    });
    tearDown(() =>
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(channel, null));

    test('the link and the app coming up find one share once, in either order', () async {
      for (final linkFirst in [true, false]) {
        waiting = {'1': share('cake')};
        opened.clear();
        now = now.add(const Duration(minutes: 1));
        shares = startApp();
        await Future.wait(linkFirst ? [shares.opened('1'), shares.look()] : [shares.look(), shares.opened('1')]);
        await pumpEventQueue();
        expect(opened, ['cake'], reason: 'link first: $linkFirst');
        expect(waiting, isEmpty);
      }
    });

    test('a share that was not opened yet is not lost when the app is closed, and not opened twice', () async {
      waiting = {'2': share('soup'), '1': share('cake')};
      splash = true;
      await shares.opened('1');
      await pumpEventQueue();
      expect(opened, isEmpty);
      expect(waiting.keys, ['2', '1']);

      // Closed behind the splash screen. The next start has both.
      behindSplash.clear();
      shares = startApp();
      await Future.wait([shares.opened('1'), shares.look(), shares.opened('1')]);
      now = now.add(const Duration(minutes: 1));
      await shares.look();
      await shares.look();
      expect(behindSplash, hasLength(2));
      for (final open in behindSplash) {
        open();
      }
      await pumpEventQueue();
      expect(opened, ['cake', 'soup']);
      expect(waiting, isEmpty);
    });

    test('a share that cannot be removed is opened once, not every time the app comes up', () async {
      final messenger = TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
      messenger.setMockMethodCallHandler(channel, (call) async {
        if (call.method == 'ack') throw PlatformException(code: 'unknown');
        return {'id': '1', 'json': share('cake')};
      });
      for (var i = 0; i < 3; i++) {
        await shares.look();
        await pumpEventQueue();
        now = now.add(const Duration(minutes: 1));
      }
      expect(opened, ['cake']);
    });

    test('of two shares the link opens its own, and the other waits for the next time', () async {
      waiting = {'2': share('soup'), '1': share('cake')};
      await Future.wait([shares.opened('1'), shares.look()]);
      await pumpEventQueue();
      expect(opened, ['cake']);
      expect(waiting.keys, ['2']);

      // Not on top of the one that was just opened.
      now = now.add(const Duration(seconds: 2));
      await shares.look();
      expect(opened, ['cake']);
      now = now.add(const Duration(seconds: 2));
      await shares.look();
      expect(opened, ['cake', 'soup']);
      await pumpEventQueue();
      expect(waiting, isEmpty);
    });

    test('the same recipe shared again later is opened again', () async {
      waiting = {'1': share('cake')};
      await shares.opened('1');
      waiting = {'2': share('cake')};
      await shares.opened('2');
      expect(opened, ['cake', 'cake']);
    });

    test('nothing waiting, a share that cannot be read and an old app do no harm', () async {
      await shares.look();
      waiting = {'1': 'not json', '0': '{"content":null,"attachments":[]}', '2': share('soup')};
      await shares.opened('1');
      await shares.opened('0');
      await shares.opened('gone');
      expect(opened, isEmpty);
      // It does not come back every time.
      expect(waiting.keys, ['2']);
      await shares.opened('2');
      expect(opened, ['soup']);

      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(channel, null);
      now = now.add(const Duration(minutes: 1));
      await shares.look();
      expect(opened, ['soup']);
    });

    test('no other platform is asked', () async {
      waiting = {'1': share('cake')};
      final elsewhere = WaitingShares((shared, _) => opened.add(shared.text), supported: false);
      await elsewhere.opened('1');
      await elsewhere.look();
      expect(asked, isEmpty);
      expect(opened, isEmpty);
    });
  });

  test('the same share twice is one, and only files of the iOS extension are moved', () {
    expect(const SharedImport(text: 'a', paths: ['x']), const SharedImport(text: 'a', paths: ['x']));
    expect(const SharedImport(text: 'a', paths: ['x']), isNot(const SharedImport(text: 'a', paths: ['y'])));
    expect(SharedImport.isExtensionFile('/private/var/mobile/Containers/Shared/AppGroup/ABC/cake.jpg'), isTrue);
    expect(SharedImport.isExtensionFile('/storage/emulated/0/DCIM/cake.jpg'), isFalse);
  });

  test('files of the iOS extension are taken out of its folder, which goes with the last one', () async {
    final folder = Directory(p.join(elsewhere.path, 'Containers/Shared/AppGroup/ABC/SharedRecipes/1'))
      ..createSync(recursive: true);
    final group = folder.parent.path.replaceAll('\\', '/');
    final names = ['cake 100% rye.jpg', 'soup.pdf'];
    for (final name in names) {
      File('$group/1/$name').writeAsStringSync(name);
    }
    final readable = await SharedImport(paths: [for (final name in names) '$group/1/$name']).withReadableFiles();
    expect(readable.paths.map(p.basename), names);
    expect(readable.paths.map((path) => File(path).readAsStringSync()), names);
    expect(folder.existsSync(), isFalse);
    expect(folder.parent.existsSync(), isTrue);
  });
}
