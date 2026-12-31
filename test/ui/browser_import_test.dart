import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:recipespellbook/l10n/app_localizations.dart';
import 'package:recipespellbook/services/browser_page_extract.dart';
import 'package:recipespellbook/services/shared_import.dart';
import 'package:recipespellbook/services/web_import_error.dart';
import 'package:recipespellbook/theme/app_colors.dart';
import 'package:recipespellbook/ui/screens/import/browser_import_screen.dart';
import 'package:recipespellbook/ui/widgets/new_recipe_dialog.dart';
import 'package:shared_preferences/shared_preferences.dart';

Widget _harness({
  required Widget child,
  double textScale = 1.0,
  Locale locale = const Locale('en'),
}) {
  return ProviderScope(
    child: MaterialApp(
      locale: locale,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      theme: ThemeData.light(useMaterial3: true).copyWith(
        extensions: [AppColors.of(Brightness.light)],
      ),
      builder: (context, inner) => MediaQuery(
        data: MediaQuery.of(context).copyWith(
          textScaler: TextScaler.linear(textScale),
        ),
        child: inner!,
      ),
      home: child,
    ),
  );
}

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  tearDown(() {
    debugSupportsInAppBrowserOverride = null;
  });

  group('BrowserImportScreen', () {
    testWidgets('validates URL submission and rejects unsafe URLs', (
      tester,
    ) async {
      debugSupportsInAppBrowserOverride = true;
      final navigated = <Uri>[];

      await tester.pumpWidget(
        _harness(
          child: BrowserImportScreen(
            webViewBuilder: (_) => const Center(child: Text('Stub WebView')),
            onNavigate: navigated.add,
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Browse any recipe site'), findsOneWidget);
      expect(find.text('Stub WebView'), findsNothing);

      // Unsafe scheme is rejected with error snackbar and does not navigate.
      await tester.enterText(find.byType(TextField), 'javascript:alert(1)');
      await tester.testTextInput.receiveAction(TextInputAction.go);
      await tester.pumpAndSettle();

      expect(navigated, isEmpty);
      expect(find.text('Stub WebView'), findsNothing);
      expect(
        find.text(
          'Enter a valid public website address starting with http:// or https://.',
        ),
        findsOneWidget,
      );

      // Private / localhost host is also rejected.
      await tester.enterText(find.byType(TextField), 'http://127.0.0.1:8080/r');
      await tester.testTextInput.receiveAction(TextInputAction.go);
      await tester.pumpAndSettle();

      expect(navigated, isEmpty);
      expect(find.text('Stub WebView'), findsNothing);

      // Valid bare domain normalizes to https and loads the WebView.
      await tester.enterText(
        find.byType(TextField),
        'seriouseats.com/pasta-alla-vodka',
      );
      await tester.testTextInput.receiveAction(TextInputAction.go);
      await tester.pumpAndSettle();

      expect(navigated, [Uri.parse('https://seriouseats.com/pasta-alla-vodka')]);
      expect(find.text('Stub WebView'), findsOneWidget);
      expect(
        tester.widget<TextField>(find.byType(TextField)).controller!.text,
        'https://seriouseats.com/pasta-alla-vodka',
      );

      // Allow AppSnackbar auto-dismiss timer to complete cleanly.
      await tester.pump(const Duration(seconds: 4));
      await tester.pumpAndSettle();
    });

    testWidgets('Import Recipe extracts structured recipe and pops outcome', (
      tester,
    ) async {
      debugSupportsInAppBrowserOverride = true;
      BrowserImportOutcome? result;

      final payload = jsonEncode(
        jsonEncode({
          'url': 'https://cooking.example.com/tomato-risotto',
          'title': 'Tomato Risotto',
          'jsonLd': [
            jsonEncode({
              '@context': 'https://schema.org',
              '@type': 'Recipe',
              'name': 'Roasted Tomato Risotto',
              'recipeIngredient': ['300 g Arborio rice', '1 L warm broth'],
              'recipeInstructions': ['Toast rice and add warm broth gradually.'],
            }),
          ],
          'html': '',
          'text': 'Roasted Tomato Risotto recipe text',
        }),
      );

      await tester.pumpWidget(
        _harness(
          child: Builder(
            builder: (context) => Scaffold(
              body: Center(
                child: ElevatedButton(
                  onPressed: () async {
                    result = await Navigator.of(context)
                        .push<BrowserImportOutcome>(
                      MaterialPageRoute(
                        builder: (_) => BrowserImportScreen(
                          initialUrl: 'https://cooking.example.com/tomato-risotto',
                          webViewBuilder: (_) =>
                              const Center(child: Text('Stub WebView')),
                          pageExtractor: () async => payload,
                        ),
                      ),
                    );
                  },
                  child: const Text('Launch'),
                ),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Launch'));
      await tester.pumpAndSettle();

      expect(find.text('Stub WebView'), findsOneWidget);
      await tester.tap(find.text('Import Recipe'));
      await tester.pumpAndSettle();

      expect(result, isNotNull);
      expect(result!.hasRecipes, isTrue);
      expect(result!.recipes.first.title, 'Roasted Tomato Risotto');
      expect(result!.recipes.first.ingredients, hasLength(2));
      expect(result!.sourceUrl, 'https://cooking.example.com/tomato-risotto');
    });

    testWidgets(
      'Import Recipe shows inline AI banner when no structured recipe found',
      (tester) async {
        debugSupportsInAppBrowserOverride = true;
        BrowserImportOutcome? result;

        final noRecipePayload = jsonEncode({
          'url': 'https://members.example.com/secret-chili',
          'title': 'Members Chili',
          'jsonLd': <String>[],
          'html': '<html><body><p>Story and notes without markup.</p></body></html>',
          'text':
              'This member-only page has a long paragraph describing a cozy chili without standard schema markup.',
        });

        await tester.pumpWidget(
          _harness(
            child: Builder(
              builder: (context) => Scaffold(
                body: Center(
                  child: ElevatedButton(
                    onPressed: () async {
                      result = await Navigator.of(context)
                          .push<BrowserImportOutcome>(
                        MaterialPageRoute(
                          builder: (_) => BrowserImportScreen(
                            initialUrl:
                                'https://members.example.com/secret-chili',
                            webViewBuilder: (_) =>
                                const Center(child: Text('Stub WebView')),
                            pageExtractor: () async => noRecipePayload,
                          ),
                        ),
                      );
                    },
                    child: const Text('Launch'),
                  ),
                ),
              ),
            ),
          ),
        );

        await tester.tap(find.text('Launch'));
        await tester.pumpAndSettle();

        await tester.tap(find.text('Import Recipe'));
        await tester.pumpAndSettle();

        // Still on BrowserImportScreen with inline non-blocking banner.
        expect(find.text('Stub WebView'), findsOneWidget);
        expect(find.text('Extract with AI'), findsOneWidget);
        expect(find.text('Keep browsing'), findsOneWidget);

        // Keep browsing dismisses the banner without popping the screen.
        await tester.tap(find.text('Keep browsing'));
        await tester.pumpAndSettle();
        expect(find.text('Extract with AI'), findsNothing);
        expect(find.text('Stub WebView'), findsOneWidget);

        // Trigger again and choose Extract with AI -> pops aiText outcome.
        await tester.tap(find.text('Import Recipe'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Extract with AI'));
        await tester.pumpAndSettle();

        expect(result, isNotNull);
        expect(result!.hasRecipes, isFalse);
        expect(result!.hasAiText, isTrue);
        expect(result!.aiText, contains('cozy chili'));
        expect(result!.sourceUrl, 'https://members.example.com/secret-chili');
      },
    );

    testWidgets(
      'fits narrow 360px phone at 200% text scale with zero overflow',
      (tester) async {
        debugSupportsInAppBrowserOverride = true;
        tester.view.physicalSize = const Size(360, 640);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });

        final noRecipePayload = jsonEncode({
          'url': 'https://example.com/story',
          'title': 'Story',
          'jsonLd': <String>[],
          'html': '<html><body><p>Plain article</p></body></html>',
          'text':
              'A long visible text passage without structured recipe markup so the AI extraction button appears.',
        });

        await tester.pumpWidget(
          _harness(
            textScale: 2.0,
            child: BrowserImportScreen(
              initialUrl: 'https://example.com/story',
              webViewBuilder: (_) => const Center(child: Text('Stub WebView')),
              pageExtractor: () async => noRecipePayload,
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);

        // Open the inline no-recipe banner at 360px + 200% scale too.
        await tester.tap(find.text('Import Recipe'));
        await tester.pumpAndSettle();
        expect(find.text('Extract with AI'), findsOneWidget);
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets(
      'shows scheme-appropriate URL prefix icon (https lock, http open lock, null globe)',
      (tester) async {
        debugSupportsInAppBrowserOverride = true;

        // Null initialUrl -> globe icon in the URL field.
        await tester.pumpWidget(
          _harness(
            child: BrowserImportScreen(
              webViewBuilder: (_) => const Center(child: Text('Stub WebView')),
            ),
          ),
        );
        await tester.pumpAndSettle();
        final urlField = find.byType(TextField);
        expect(
          find.descendant(of: urlField, matching: find.byIcon(Icons.public_rounded)),
          findsOneWidget,
        );
        expect(
          find.descendant(of: urlField, matching: find.byIcon(Icons.lock_outline_rounded)),
          findsNothing,
        );
        expect(
          find.descendant(of: urlField, matching: find.byIcon(Icons.lock_open_rounded)),
          findsNothing,
        );

        // Plain http:// -> open lock icon in the URL field.
        await tester.pumpWidget(
          _harness(
            child: BrowserImportScreen(
              key: const ValueKey('http-browser'),
              initialUrl: 'http://plain.example.com/recipe',
              webViewBuilder: (_) => const Center(child: Text('Stub WebView')),
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(
          find.descendant(of: urlField, matching: find.byIcon(Icons.lock_open_rounded)),
          findsOneWidget,
        );
        expect(
          find.descendant(of: urlField, matching: find.byIcon(Icons.lock_outline_rounded)),
          findsNothing,
        );
        expect(
          find.descendant(of: urlField, matching: find.byIcon(Icons.public_rounded)),
          findsNothing,
        );

        // Secure https:// -> closed padlock icon in the URL field.
        await tester.pumpWidget(
          _harness(
            child: BrowserImportScreen(
              key: const ValueKey('https-browser'),
              initialUrl: 'https://secure.example.com/recipe',
              webViewBuilder: (_) => const Center(child: Text('Stub WebView')),
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(
          find.descendant(of: urlField, matching: find.byIcon(Icons.lock_outline_rounded)),
          findsOneWidget,
        );
        expect(
          find.descendant(of: urlField, matching: find.byIcon(Icons.lock_open_rounded)),
          findsNothing,
        );
        expect(
          find.descendant(of: urlField, matching: find.byIcon(Icons.public_rounded)),
          findsNothing,
        );
      },
    );
  });

  group('Blocked / restricted site rescue sheet', () {
    testWidgets(
      'shows Open in Browser to Import when supportsInAppBrowser is true',
      (tester) async {
        debugSupportsInAppBrowserOverride = true;
        WebImportRescueAction? picked;

        await tester.pumpWidget(
          _harness(
            child: Builder(
              builder: (context) => Scaffold(
                body: Center(
                  child: ElevatedButton(
                    onPressed: () async {
                      picked = await showWebImportRescueSheet(
                        context,
                        problem: WebImportProblem.blocked,
                      );
                    },
                    child: const Text('Open Rescue'),
                  ),
                ),
              ),
            ),
          ),
        );

        await tester.tap(find.text('Open Rescue'));
        await tester.pumpAndSettle();

        expect(find.text('Site restricted direct import'), findsOneWidget);
        expect(find.text('Open in Browser to Import'), findsOneWidget);
        expect(find.text('Paste Recipe Text'), findsOneWidget);
        expect(find.text('Extract with AI'), findsOneWidget);

        await tester.tap(find.text('Open in Browser to Import'));
        await tester.pumpAndSettle();
        expect(picked, WebImportRescueAction.openInAppBrowser);
      },
    );

    testWidgets(
      'shows external Open in Browser and Web Clipper tip when supportsInAppBrowser is false',
      (tester) async {
        debugSupportsInAppBrowserOverride = false;
        WebImportRescueAction? picked;

        await tester.pumpWidget(
          _harness(
            child: Builder(
              builder: (context) => Scaffold(
                body: Center(
                  child: ElevatedButton(
                    onPressed: () async {
                      picked = await showWebImportRescueSheet(
                        context,
                        problem: WebImportProblem.needsLogin,
                      );
                    },
                    child: const Text('Open Rescue'),
                  ),
                ),
              ),
            ),
          ),
        );

        await tester.tap(find.text('Open Rescue'));
        await tester.pumpAndSettle();

        expect(find.text('This site requires signing in'), findsOneWidget);
        expect(find.text('Open in Browser'), findsOneWidget);
        expect(find.text('Open in Browser to Import'), findsNothing);
        expect(find.textContaining('Web Clipper'), findsOneWidget);
        expect(find.text('Paste Recipe Text'), findsOneWidget);
        expect(find.text('Extract with AI'), findsOneWidget);

        await tester.tap(find.text('Open in Browser'));
        await tester.pumpAndSettle();
        expect(picked, WebImportRescueAction.openExternalBrowser);
      },
    );

    testWidgets(
      'rescue sheet fits narrow 360px phone at 200% text scale with zero overflow',
      (tester) async {
        debugSupportsInAppBrowserOverride = true;
        tester.view.physicalSize = const Size(360, 640);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });

        await tester.pumpWidget(
          _harness(
            textScale: 2.0,
            child: Builder(
              builder: (context) => Scaffold(
                body: Center(
                  child: ElevatedButton(
                    onPressed: () => showWebImportRescueSheet(
                      context,
                      problem: WebImportProblem.noRecipe,
                    ),
                    child: const Text('Open Rescue'),
                  ),
                ),
              ),
            ),
          ),
        );

        await tester.tap(find.text('Open Rescue'));
        await tester.pumpAndSettle();
        expect(find.text("Couldn't read the recipe directly"), findsOneWidget);
        expect(tester.takeException(), isNull);
      },
    );
  });

  group('Add Recipe sheet Browse Web entry and rescue wiring', () {
    testWidgets('shows Browse web tile when supportsInAppBrowser is true', (
      tester,
    ) async {
      debugSupportsInAppBrowserOverride = true;

      await tester.pumpWidget(
        _harness(
          child: Builder(
            builder: (context) => Scaffold(
              body: Center(
                child: ElevatedButton(
                  onPressed: () => showImportDialog(context, 'book'),
                  child: const Text('Add'),
                ),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Add'));
      await tester.pumpAndSettle();

      expect(find.text('Browse web'), findsOneWidget);
    });

    testWidgets('hides Browse web tile when supportsInAppBrowser is false', (
      tester,
    ) async {
      debugSupportsInAppBrowserOverride = false;

      await tester.pumpWidget(
        _harness(
          child: Builder(
            builder: (context) => Scaffold(
              body: Center(
                child: ElevatedButton(
                  onPressed: () => showImportDialog(context, 'book'),
                  child: const Text('Add'),
                ),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Add'));
      await tester.pumpAndSettle();

      expect(find.text('Browse web'), findsNothing);
    });

    testWidgets('HTTP 403 opens rescue sheet from Add Recipe link import', (
      tester,
    ) async {
      debugSupportsInAppBrowserOverride = false;

      await http.runWithClient(() async {
        await tester.pumpWidget(
          _harness(
            child: Builder(
              builder: (context) => Scaffold(
                body: Center(
                  child: TextButton(
                    onPressed: () => showImportDialog(
                      context,
                      'book',
                      shared: const SharedImport(
                        text: 'https://blocked.example.com/cake',
                      ),
                    ),
                    child: const Text('Open'),
                  ),
                ),
              ),
            ),
          ),
        );

        await tester.tap(find.text('Open'));
        for (var i = 0; i < 40; i++) {
          await tester.runAsync(
            () => Future<void>.delayed(const Duration(milliseconds: 2)),
          );
          await tester.pump(const Duration(milliseconds: 200));
          if (find.text('Site restricted direct import').evaluate().isNotEmpty) {
            break;
          }
        }
        await tester.pumpAndSettle();

        expect(find.text('Site restricted direct import'), findsOneWidget);
        expect(find.text('Open in Browser'), findsOneWidget);
        expect(find.text('Paste Recipe Text'), findsOneWidget);
        expect(find.text('Extract with AI'), findsOneWidget);

        // Tapping Paste Recipe Text opens the paste sheet cleanly.
        await tester.tap(find.text('Paste Recipe Text'));
        await tester.pumpAndSettle();
        expect(find.text('Parse recipe'), findsOneWidget);
      }, () => MockClient((_) async => http.Response('Forbidden', 403)));
    });

    testWidgets(
      'JS-only empty page opens rescue sheet with in-app browser option',
      (tester) async {
        debugSupportsInAppBrowserOverride = true;

        await http.runWithClient(() async {
          await tester.pumpWidget(
            _harness(
              child: Builder(
                builder: (context) => Scaffold(
                  body: Center(
                    child: TextButton(
                      onPressed: () => showImportDialog(
                        context,
                        'book',
                        shared: const SharedImport(
                          text: 'https://spa.example.com/tacos',
                        ),
                      ),
                      child: const Text('Open'),
                    ),
                  ),
                ),
              ),
            ),
          );

          await tester.tap(find.text('Open'));
          for (var i = 0; i < 40; i++) {
            await tester.runAsync(
              () => Future<void>.delayed(const Duration(milliseconds: 2)),
            );
            await tester.pump(const Duration(milliseconds: 200));
            if (find
                .text("Couldn't read the recipe directly")
                .evaluate()
                .isNotEmpty) {
              break;
            }
          }
          await tester.pumpAndSettle();

          expect(find.text("Couldn't read the recipe directly"), findsOneWidget);
          expect(find.text('Open in Browser to Import'), findsOneWidget);
          expect(find.text('Paste Recipe Text'), findsOneWidget);
          expect(find.text('Extract with AI'), findsOneWidget);
        }, () => MockClient(
              (_) async => http.Response(
                '<!doctype html><html><body><div id="root"></div></body></html>',
                200,
                headers: {'content-type': 'text/html; charset=UTF-8'},
              ),
            ));
      },
    );
  });

  test('all 12 locales have non-empty browser import strings without long dashes', () {
    for (final locale in AppLocalizations.supportedLocales) {
      final l10n = lookupAppLocalizations(locale);
      final values = [
        l10n.addSheetBrowseWeb,
        l10n.addSheetBrowseWebSub,
        l10n.browserImportTitle,
        l10n.browserImportUrlHint,
        l10n.browserImportBackTooltip,
        l10n.browserImportForwardTooltip,
        l10n.browserImportReloadTooltip,
        l10n.browserImportGoTooltip,
        l10n.browserImportEmptyTitle,
        l10n.browserImportEmptyBody,
        l10n.browserImportHelper,
        l10n.browserImportAction,
        l10n.browserImportExtracting,
        l10n.browserImportInvalidUrl,
        l10n.browserImportNoRecipeFound,
        l10n.browserImportExtractWithAi,
        l10n.browserImportKeepBrowsing,
        l10n.browserImportUnsupported,
        l10n.webRescueTitleBlocked,
        l10n.webRescueTitleNeedsLogin,
        l10n.webRescueTitleNoRecipe,
        l10n.webRescueBodyInApp,
        l10n.webRescueBodyDesktop,
        l10n.webRescueOpenInAppBrowser,
        l10n.webRescueOpenExternalBrowser,
        l10n.webRescuePasteText,
        l10n.webRescueExtractWithAi,
        l10n.webRescueOpenBrowserFailed,
      ];
      for (final value in values) {
        expect(value.trim(), isNotEmpty, reason: 'empty in $locale');
        expect(value, isNot(contains('\u2014')), reason: 'em dash in $locale: $value');
        expect(value, isNot(contains('\u2013')), reason: 'en dash in $locale: $value');
      }
    }
  });
}
