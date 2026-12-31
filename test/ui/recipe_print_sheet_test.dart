import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:recipespellbook/data/app_enums.dart';
import 'package:recipespellbook/l10n/app_localizations.dart';
import 'package:recipespellbook/services/cookbook_pdf_service.dart';
import 'package:recipespellbook/theme/app_theme.dart';
import 'package:recipespellbook/ui/widgets/recipe_print_sheet.dart';
import 'package:shared_preferences/shared_preferences.dart';

Widget _harness({
  required Widget child,
  double textScale = 1.0,
  Locale? locale,
}) {
  return MaterialApp(
    theme: AppTheme.lightTheme(AppColorTheme.values.first),
    locale: locale,
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    builder: (context, widget) => MediaQuery(
      data: MediaQuery.of(context).copyWith(
        textScaler: TextScaler.linear(textScale),
      ),
      child: widget!,
    ),
    home: Scaffold(body: child),
  );
}

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('defaults to includePhoto=true and regional paper, persists changes across opens', (tester) async {
    RecipePrintOptions? firstResult;
    RecipePrintOptions? secondResult;

    await tester.pumpWidget(
      _harness(
        child: Builder(
          builder: (context) => Column(
            children: [
              ElevatedButton(
                onPressed: () async {
                  firstResult = await showRecipePrintOptionsSheet(
                    context,
                    recipeTitle: 'Roasted Carrots',
                    countryCode: 'US',
                  );
                },
                child: const Text('Open 1'),
              ),
              ElevatedButton(
                onPressed: () async {
                  secondResult = await showRecipePrintOptionsSheet(
                    context,
                    recipeTitle: 'Roasted Carrots',
                    countryCode: 'US',
                  );
                },
                child: const Text('Open 2'),
              ),
            ],
          ),
        ),
      ),
    );

    await tester.tap(find.text('Open 1'));
    await tester.pumpAndSettle();

    // Defaults: Include photo ON, Letter selected for US.
    final switchTile = tester.widget<SwitchListTile>(find.byType(SwitchListTile));
    expect(switchTile.value, isTrue);
    final seg = tester.widget<SegmentedButton<CookbookPdfPaper>>(
      find.byType(SegmentedButton<CookbookPdfPaper>),
    );
    expect(seg.selected, {CookbookPdfPaper.letter});

    // Toggle photo OFF and switch paper to A4, then tap Print.
    await tester.tap(find.byType(SwitchListTile));
    await tester.pumpAndSettle();
    await tester.tap(find.text('A4'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Print'));
    await tester.pumpAndSettle();

    expect(
      firstResult,
      const RecipePrintOptions(includePhoto: false, paper: CookbookPdfPaper.a4),
    );

    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getBool(kRecipePrintIncludePhotoKey), isFalse);
    expect(prefs.getString(kRecipePrintPaperKey), 'a4');

    // Reopen: restored choices stay OFF and A4.
    await tester.tap(find.text('Open 2'));
    await tester.pumpAndSettle();

    final restoredSwitch = tester.widget<SwitchListTile>(find.byType(SwitchListTile));
    expect(restoredSwitch.value, isFalse);
    final restoredSeg = tester.widget<SegmentedButton<CookbookPdfPaper>>(
      find.byType(SegmentedButton<CookbookPdfPaper>),
    );
    expect(restoredSeg.selected, {CookbookPdfPaper.a4});

    await tester.tap(find.widgetWithText(FilledButton, 'Print'));
    await tester.pumpAndSettle();
    expect(
      secondResult,
      const RecipePrintOptions(includePhoto: false, paper: CookbookPdfPaper.a4),
    );
  });

  testWidgets('cancelling returns null and does not overwrite saved prefs', (tester) async {
    SharedPreferences.setMockInitialValues({
      kRecipePrintIncludePhotoKey: true,
      kRecipePrintPaperKey: 'letter',
    });

    var opened = false;
    RecipePrintOptions? result;

    await tester.pumpWidget(
      _harness(
        child: Builder(
          builder: (context) => ElevatedButton(
            onPressed: () async {
              opened = true;
              result = await showRecipePrintOptionsSheet(
                context,
                countryCode: 'US',
              );
            },
            child: const Text('Open'),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();
    expect(opened, isTrue);

    // Toggle both controls, then cancel.
    await tester.tap(find.byType(SwitchListTile));
    await tester.pumpAndSettle();
    await tester.tap(find.text('A4'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(TextButton, 'Cancel'));
    await tester.pumpAndSettle();

    expect(result, isNull);
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getBool(kRecipePrintIncludePhotoKey), isTrue);
    expect(prefs.getString(kRecipePrintPaperKey), 'letter');
  });

  testWidgets('renders with zero overflow at 360px 200% text scale and desktop width', (tester) async {
    // Phone 360px at 200% text scale.
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      _harness(
        textScale: 2.0,
        locale: const Locale('de'),
        child: const RecipePrintSheet(
          recipeTitle: 'Dry-Brined Roast Chicken over Schmaltzy Sourdough',
          countryCode: 'DE',
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);

    // Desktop 1280px via adaptive dialog.
    tester.view.physicalSize = const Size(1280, 800);
    await tester.pumpWidget(
      _harness(
        child: Builder(
          builder: (context) => ElevatedButton(
            onPressed: () => showRecipePrintOptionsSheet(
              context,
              recipeTitle: 'Roasted Carrots',
              countryCode: 'DE',
            ),
            child: const Text('Open Desktop'),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Open Desktop'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.byType(RecipePrintSheet), findsOneWidget);
  });
}
