// Less movement when the device asks for it, a keyboard that reaches every
// control, and small controls a finger can hit.
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:recipespellbook/data/app_enums.dart';
import 'package:recipespellbook/l10n/app_localizations.dart';
import 'package:recipespellbook/theme/app_theme.dart';
import 'package:recipespellbook/theme/calm_page_transitions.dart';
import 'package:recipespellbook/ui/screens/community/community_screen.dart';
import 'package:recipespellbook/ui/screens/onboarding/book_intro_screen.dart';
import 'package:recipespellbook/ui/widgets/app_controls.dart';
import 'package:recipespellbook/ui/widgets/color_picker_dialog.dart';
import 'package:recipespellbook/ui/widgets/tap_area.dart';

Widget _app(Widget home, {bool calm = false, bool reader = false}) => ProviderScope(
      child: MaterialApp(
        theme: AppTheme.lightTheme(AppColorTheme.values.first),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context).copyWith(disableAnimations: calm, accessibleNavigation: reader),
          child: child!,
        ),
        home: home,
      ),
    );

double _page(WidgetTester tester) =>
    tester.widget<PageView>(find.byType(PageView)).controller!.page!;

void main() {
  group('the first-run book', () {
    // Its lettering is fetched from the web, which a test cannot do.
    final originalReport = reportTestException;
    setUpAll(() => reportTestException = (details, description) {
          if (!details.exception.toString().contains('Failed to load font')) originalReport(details, description);
        });
    tearDownAll(() => reportTestException = originalReport);

    Future<void> open(WidgetTester tester, {bool calm = false, bool reader = false}) async {
      await tester.pumpWidget(_app(const BookIntroScreen(), calm: calm, reader: reader));
      await tester.pump(const Duration(milliseconds: 100));
      await tester.pump(const Duration(seconds: 1));
    }

    Future<void> leave(WidgetTester tester) async {
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 3));
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 50)));
      await tester.pump();
    }

    Future<void> wait(WidgetTester tester) async {
      await tester.pump(const Duration(seconds: 5));
      await tester.pump(const Duration(milliseconds: 700));
    }

    testWidgets('turns its pages while nobody touches it', (tester) async {
      await open(tester);
      expect(_page(tester), 0);
      await wait(tester);
      expect(_page(tester), greaterThan(0));
      await leave(tester);
    });

    for (final (name, calm, reader) in [('less movement is asked for', true, false), ('a screen reader is on', false, true)]) {
      testWidgets('stays on its page when $name', (tester) async {
        await open(tester, calm: calm, reader: reader);
        await wait(tester);
        await wait(tester);
        expect(_page(tester), 0);
        await tester.tap(find.bySemanticsLabel('Next page'));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 700));
        expect(_page(tester), 1, reason: 'the arrow still turns it');
        await leave(tester);
      });
    }

    testWidgets('stops turning once it is touched', (tester) async {
      await open(tester);
      final finger = await tester.startGesture(tester.getCenter(find.byType(PageView)));
      await tester.pump();
      await finger.up();
      await wait(tester);
      await wait(tester);
      expect(_page(tester), 0);
      await leave(tester);
    });
  });

  group('page transitions', () {
    Future<Rect> halfway(WidgetTester tester, {required bool calm}) async {
      await tester.pumpWidget(_app(const Scaffold(body: Text('first')), calm: calm));
      tester.state<NavigatorState>(find.byType(Navigator)).push(
            MaterialPageRoute<void>(builder: (_) => const Scaffold(key: Key('second'))),
          );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      final box = tester.renderObject<RenderBox>(find.byKey(const Key('second'), skipOffstage: false));
      final rect = MatrixUtils.transformRect(box.getTransformTo(null), Offset.zero & box.size);
      await tester.pumpAndSettle();
      return rect;
    }

    for (final platform in [TargetPlatform.android, TargetPlatform.iOS, TargetPlatform.windows]) {
      testWidgets('a page fades in without moving on ${platform.name} when asked', (tester) async {
        expect((await halfway(tester, calm: true)).topLeft, Offset.zero);
      }, variant: TargetPlatformVariant.only(platform));
    }

    testWidgets('and moves otherwise', (tester) async {
      expect((await halfway(tester, calm: false)).left, isNot(0));
    }, variant: TargetPlatformVariant.only(TargetPlatform.iOS));

    test('every platform has one', () {
      for (final platform in TargetPlatform.values) {
        expect(
          CalmPageTransitionsBuilder.theme.builders[platform],
          const PageTransitionsTheme().builders[platform] == null ? isNull : isA<CalmPageTransitionsBuilder>(),
        );
      }
    });
  });

  group('a keyboard', () {
    testWidgets('reaches a Clickable, shows where it is and presses it', (tester) async {
      var taps = 0;
      await tester.pumpWidget(_app(Scaffold(
        body: Clickable(onTap: () => taps++, tooltip: 'Red', selected: true, builder: (_, _) => const SizedBox.square(dimension: 40)),
      )));
      Border? ring() => (tester
              .widget<DecoratedBox>(find.descendant(of: find.byType(Clickable), matching: find.byType(DecoratedBox)).first)
              .decoration as BoxDecoration)
          .border as Border?;
      expect(ring(), isNull);
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      expect(ring()!.top.width, 2);
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.sendKeyEvent(LogicalKeyboardKey.space);
      expect(taps, 2);
      expect(
        tester.getSemantics(find.byType(Clickable)),
        matchesSemantics(
          isButton: true, hasSelectedState: true, isSelected: true, isFocusable: true, isFocused: true, //
          hasTapAction: true, hasFocusAction: true, tooltip: 'Red',
        ),
      );
    });

    testWidgets('picks one of a few choices', (tester) async {
      var chosen = 1;
      await tester.pumpWidget(_app(Scaffold(
        body: StatefulBuilder(
          builder: (context, setState) => TouchSegmented<int>(
            segments: const [TouchSegment(value: 1, label: 'One'), TouchSegment(value: 2, label: 'Two')],
            selected: chosen,
            onChanged: (v) => setState(() => chosen = v),
          ),
        ),
      )));
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.sendKeyEvent(LogicalKeyboardKey.space);
      await tester.pumpAndSettle();
      expect(chosen, 2);
    });

    testWidgets('closes a dialog and a sheet with Escape', (tester) async {
      late BuildContext at;
      await tester.pumpWidget(_app(Scaffold(body: Builder(builder: (context) {
        at = context;
        return const SizedBox();
      }))));
      showDialog<void>(context: at, builder: (_) => const AlertDialog(title: Text('A question')));
      await tester.pumpAndSettle();
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();
      expect(find.text('A question'), findsNothing);
      showModalBottomSheet<void>(context: at, builder: (_) => const Text('A sheet'));
      await tester.pumpAndSettle();
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();
      expect(find.text('A sheet'), findsNothing);
    });

    testWidgets('changes the hue in the colour picker', (tester) async {
      late BuildContext at;
      await tester.pumpWidget(_app(Scaffold(body: Builder(builder: (context) {
        at = context;
        return const SizedBox();
      }))));
      showColorPickerDialog(at, initialColor: const Color(0xFFFF0000));
      await tester.pumpAndSettle();
      String hex() => tester.widget<TextField>(find.byType(TextField)).controller!.text;
      final before = hex();
      final hue = find.bySemanticsLabel('Hue');
      expect(hue, findsOneWidget);
      Focus.of(tester.element(find.descendant(of: hue, matching: find.byType(GestureDetector)).first)).requestFocus();
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      await tester.pump();
      expect(hex(), isNot(before));
    });
  });

  testWidgets('a rating is read out as so many of five', (tester) async {
    await tester.pumpWidget(_app(const Scaffold(body: StarRating(rating: 4))));
    expect(find.bySemanticsLabel(RegExp('4.* out of 5 stars')), findsOneWidget);
  });

  group('TapArea', () {
    testWidgets('takes a touch just beside a small control, and no room', (tester) async {
      var taps = 0;
      await tester.pumpWidget(_app(Scaffold(
        body: Center(
          child: SizedBox.square(
            dimension: 200,
            child: Center(child: TapArea(child: GestureDetector(onTap: () => taps++, child: const SizedBox.square(dimension: 20, child: ColoredBox(color: Colors.red))))),
          ),
        ),
      )));
      final middle = tester.getCenter(find.byType(TapArea));
      expect(tester.getSize(find.byType(TapArea)), const Size.square(20));
      await tester.tapAt(middle);
      await tester.tapAt(middle + const Offset(22, 0));
      await tester.tapAt(middle + const Offset(-22, -22));
      expect(taps, 3);
      await tester.tapAt(middle + const Offset(26, 0));
      expect(taps, 3);
      expect(tester.getSemantics(find.byType(TapArea)).rect.size, const Size.square(48));
    });
  });
}
