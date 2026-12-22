// "Bring my recipes from another app" on the first-run screen, and what the
// import guides say on a phone and on a computer.
import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:recipespellbook/l10n/app_localizations.dart';
import 'package:recipespellbook/services/onboarding_service.dart';
import 'package:recipespellbook/ui/screens/import/bring_recipes_screen.dart';
import 'package:recipespellbook/ui/screens/import/import_guides_screen.dart';
import 'package:recipespellbook/ui/screens/onboarding/book_intro_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

Widget app(Widget home) => ProviderScope(
      child: MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: home,
      ),
    );

void main() {
  final originalReport = reportTestException;
  setUpAll(() {
    reportTestException = (details, testDescription) {
      if (details.exception.toString().contains('Failed to load font')) return;
      originalReport(details, testDescription);
    };
  });
  tearDownAll(() => reportTestException = originalReport);
  setUp(() => SharedPreferences.setMockInitialValues({}));

  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 6; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  testWidgets('from the first page to the steps of one app and on to the file', (tester) async {
    tester.view.physicalSize = const Size(400, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    Object? answer = 'none';
    await tester.pumpWidget(app(Builder(
      builder: (context) => TextButton(
        onPressed: () async => answer =
            await Navigator.of(context).push<BringRecipesChoice>(MaterialPageRoute(builder: (_) => const BookIntroScreen())),
        child: const Text('open'),
      ),
    )));
    await tester.tap(find.text('open'));
    await tester.pump(const Duration(milliseconds: 500));
    await settle(tester);
    await tester.pump(const Duration(seconds: 1));

    // Back out: the first page is still there and nothing is decided.
    await tester.tap(find.text('Bring my recipes from another app'));
    await settle(tester);
    expect(find.text('Where are your recipes now?'), findsOneWidget);
    await tester.binding.handlePopRoute();
    await settle(tester);
    expect(find.text('Add starter recipes'), findsOneWidget);
    expect(await OnboardingService.hasOfferedDefaultRecipes(), isFalse);

    await tester.tap(find.text('Bring my recipes from another app'));
    await settle(tester);
    await tester.tap(find.text('Paprika 3'));
    await settle(tester);
    expect(find.text('Export All Recipes'), findsOneWidget);
    await tester.ensureVisible(find.text('Choose the file'));
    await tester.tap(find.text('Choose the file'));
    await settle(tester);

    expect(answer, BringRecipesChoice.file);
    expect(find.text('open'), findsOneWidget);
    expect(await OnboardingService.hasOfferedDefaultRecipes(), isTrue);
    await tester.pump(const Duration(seconds: 2));
    // The fonts of the page may still be arriving.
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 500)));
    await tester.pump(const Duration(seconds: 1));
  });

  testWidgets('a phone is told to share, a computer to copy the link', (tester) async {
    tester.view.physicalSize = const Size(800, 3000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    Future<void> openInstagram() async {
      await tester.pumpWidget(app(const ImportGuidesScreen()));
      await settle(tester);
      await tester.tap(find.text('Instagram'));
      await settle(tester);
    }

    debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
    await openInstagram();
    expect(find.text('Share to Recipe Spellbook'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());

    debugDefaultTargetPlatformOverride = TargetPlatform.windows;
    await openInstagram();
    expect(find.text('Share to Recipe Spellbook'), findsNothing);
    expect(find.text('In Recipe Spellbook, click + and then Paste.'), findsOneWidget);
    debugDefaultTargetPlatformOverride = null;
  });

  test('no language says a transfer code lasts an hour, or that nobody needs an account', () {
    for (final file in Directory('lib/l10n').listSync().whereType<File>().where((f) => f.path.endsWith('.arb'))) {
      final strings = jsonDecode(file.readAsStringSync()) as Map<String, dynamic>;
      expect(strings['transferCodeExpires'], contains('15'), reason: file.path);
      expect(strings['importGuideDeviceTransferStep2Desc'], contains('15'), reason: file.path);
      expect(strings['importGuideOtherAppsSubtitle'], isNot(contains('AnyList')), reason: file.path);
      expect(strings['importGuidePickFile'], contains(strings['addSheetFile']), reason: file.path);
    }
  });
}
