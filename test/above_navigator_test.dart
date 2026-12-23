// The command palette and the window's title bar sit above the Navigator, so
// they have no overlay unless they bring their own: without one the palette's
// search field throws when it is focused, and the bar's tooltips throw.
import 'dart:ui' as ui;

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:recipespellbook/l10n/app_localizations.dart';
import 'package:recipespellbook/providers/database_provider.dart';
import 'package:recipespellbook/ui/screens/onboarding/book_intro_screen.dart';
import 'package:recipespellbook/ui/shell/desktop_title_bar.dart';
import 'package:recipespellbook/ui/widgets/command_palette.dart';

Widget _app({required Widget home, required TransitionBuilder builder}) => ProviderScope(
      overrides: [
        recentRecipesProvider.overrideWith((ref) => Stream.value(const [])),
        allRecipesProvider.overrideWith((ref) => Stream.value(const [])),
      ],
      child: MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        builder: builder,
        home: home,
      ),
    );

void main() {
  testWidgets('the command palette takes typing, selecting and a right click', (tester) async {
    await tester.pumpWidget(_app(
      home: const Scaffold(),
      builder: (context, child) => CommandPaletteHost(child: child!),
    ));
    final container = ProviderScope.containerOf(tester.element(find.byType(CommandPaletteHost)));
    container.read(commandPaletteOpenProvider.notifier).state = true;
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);

    // It covers the window, not just its own panel.
    expect(tester.getSize(find.byType(BackdropFilter).first), tester.getSize(find.byType(CommandPaletteHost)));

    final field = find.byType(TextField);
    await tester.enterText(field, 'shop');
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);

    await tester.tapAt(tester.getTopLeft(field) + const Offset(20, 12), buttons: kSecondaryButton);
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.byType(AdaptiveTextSelectionToolbar), findsOneWidget);

    container.read(commandPaletteOpenProvider.notifier).state = false;
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(field, findsNothing);
  }, variant: TargetPlatformVariant.desktop());

  testWidgets('the window buttons show their tooltips and the page stays clickable', (tester) async {
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      const MethodChannel('window_manager'),
      (call) async => call.method == 'isMaximized' ? false : null,
    );
    var taps = 0;
    await tester.pumpWidget(_app(
      home: Scaffold(body: Align(alignment: Alignment.topLeft, child: TextButton(onPressed: () => taps++, child: const Text('Page')))),
      builder: (context, child) => DesktopWindowFrame(child: child!),
    ));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);

    // The page starts right under the bar and fills the rest of the window.
    final window = tester.getRect(find.byType(DesktopWindowFrame));
    expect(tester.getRect(find.byType(Scaffold)), Rect.fromLTRB(0, kDesktopTitleBarHeight, window.right, window.bottom));
    expect(tester.getRect(find.byType(DesktopTitleBar)), Rect.fromLTWH(0, 0, window.width, kDesktopTitleBarHeight));

    await tester.tap(find.text('Page'));
    expect(taps, 1);

    final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    addTearDown(mouse.removePointer);
    await mouse.addPointer(location: window.center);
    await mouse.moveTo(tester.getCenter(find.byIcon(Icons.close_rounded)));
    await tester.pump(const Duration(seconds: 1));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    final l10n = AppLocalizations.of(tester.element(find.byType(Scaffold)))!;
    expect(find.text(l10n.windowClose), findsOneWidget);
  });

  testWidgets('the first screen\'s glow looks like a plain round gradient', (tester) async {
    const size = Size(400, 700);
    const gradient = RadialGradient(
      center: Alignment(0, -0.2),
      radius: 1.35,
      colors: [Color(0xFFFFFFFF), Color(0xFF808080), Color(0xFF000000)],
      stops: [0.0, 0.55, 1.0],
    );
    Future<List<int>> pixels(void Function(Canvas) paint) async {
      final recorder = ui.PictureRecorder();
      paint(Canvas(recorder));
      final image = await recorder.endRecording().toImage(size.width.toInt(), size.height.toInt());
      return (await image.toByteData())!.buffer.asUint8List();
    }

    await tester.runAsync(() async {
      final plain = await pixels((c) => c.drawRect(Offset.zero & size, Paint()..shader = gradient.createShader(Offset.zero & size)));
      final glow = await pixels((c) => const PageGlowPainter(gradient).paint(c, size));
      var most = 0;
      for (var i = 0; i < plain.length; i++) {
        final d = (plain[i] - glow[i]).abs();
        if (d > most) most = d;
      }
      expect(most, lessThanOrEqualTo(2));
    });
  });
}
