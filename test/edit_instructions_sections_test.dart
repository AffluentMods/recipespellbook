// The instructions editor with section headings among the steps.
//
// A step under a heading was laid out in a row stretched to the height of a
// list that has none, so the whole Instructions tab failed to lay out: nothing
// in it could be tapped, edited or scrolled. Pasted recipes hit it most, since
// "Prepare the dough" style lines are imported as headings.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:recipespellbook/l10n/app_localizations.dart';
import 'package:recipespellbook/ui/widgets/recipe_edit_instructions.dart';
import 'package:shared_preferences/shared_preferences.dart';

List<EditableStep> _steps() => [
      EditableStep(id: 'a', instruction: 'Keep the garlic paste in the fridge.'),
      EditableStep(id: 'h1', instruction: 'Prepare the Dough', isHeader: true),
      EditableStep(
        id: 'b',
        instruction: 'Add softened butter and continue kneading until the dough '
            'becomes smooth, elastic, and passes the windowpane test.',
      ),
      EditableStep(id: 'c', instruction: 'Add salt and knead.'),
      EditableStep(id: 'h2', instruction: 'Bake', isHeader: true),
      for (var i = 0; i < 12; i++) EditableStep(id: 'd$i', instruction: 'Bake step $i'),
    ];

Future<List<EditableStep>> _pump(WidgetTester tester, {TextDirection direction = TextDirection.ltr}) async {
  // Wide, because the test font is about twice as wide as a real one.
  tester.view.physicalSize = const Size(700, 800);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);
  final steps = _steps();
  await tester.pumpWidget(ProviderScope(
    child: MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Directionality(
        textDirection: direction,
        child: Scaffold(
          body: StatefulBuilder(
            // Laid out as in the recipe editor's Instructions tab.
            builder: (context, setState) => SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  InstructionsEditor(
                    steps: steps,
                    onStepsChanged: (s) => setState(() {
                      final copy = List.of(s);
                      steps
                        ..clear()
                        ..addAll(copy);
                    }),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    ),
  ));
  await tester.pump();
  return steps;
}

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  testWidgets('steps under a heading can be tapped and edited', (tester) async {
    final steps = await _pump(tester);
    expect(tester.takeException(), isNull);

    final field = find.widgetWithText(TextField, 'Add salt and knead.');
    await tester.tap(field);
    await tester.pump();
    expect(tester.widget<TextField>(field).focusNode!.hasFocus, isTrue);
    await tester.enterText(field, 'Add salt.');
    await tester.pump();
    expect(steps.firstWhere((s) => s.id == 'c').instruction, 'Add salt.');

    await tester.enterText(find.widgetWithText(TextField, 'Prepare the Dough'), 'Dough');
    await tester.pump();
    expect(steps.firstWhere((s) => s.id == 'h1').instruction, 'Dough');
  });

  testWidgets('the tab scrolls down to the add buttons, which work', (tester) async {
    final steps = await _pump(tester);
    final before = steps.length;
    final add = find.text('Add step');
    expect(tester.getTopLeft(add).dy, greaterThan(800), reason: 'below the last step, not over the first');
    await tester.drag(find.byType(SingleChildScrollView), const Offset(0, -3000));
    await tester.pump(const Duration(seconds: 1));
    await tester.tap(add);
    await tester.pump();
    expect(steps.length, before + 1);
    expect(tester.takeException(), isNull);
  });

  testWidgets('a step shows what can be done to it once it is tapped, and doing it keeps the step open', (tester) async {
    final steps = await _pump(tester);
    expect(find.text('Duplicate'), findsNothing);

    await tester.tap(find.widgetWithText(TextField, 'Add salt and knead.'));
    await tester.pump();
    expect(find.text('Photo'), findsOneWidget);

    final before = steps.length;
    await tester.tap(find.text('Duplicate'));
    await tester.pump();
    expect(steps.length, before + 1);
    expect(find.text('Duplicate'), findsOneWidget);
    expect(tester.takeException(), isNull);
  }, variant: TargetPlatformVariant.all());
}
