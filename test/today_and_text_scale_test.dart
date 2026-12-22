// The day moves on at midnight and when the app comes back, and text follows
// the device's size as well as the app's.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:recipespellbook/providers/today_provider.dart';
import 'package:recipespellbook/ui/screens/planner/planner_screen.dart' show selectedPlannerDateProvider;
import 'package:recipespellbook/utils/text_scale.dart';

void main() {
  test('the device size and the app size multiply, up to twice', () {
    expect(const AppTextScaler(TextScaler.noScaling, 1).scale(16), 16);
    expect(const AppTextScaler(TextScaler.linear(1.3), 1.2).scale(10), closeTo(15.6, 0.001));
    expect(const AppTextScaler(TextScaler.linear(2), 1.3).scale(10), 20);
    expect(const AppTextScaler(TextScaler.linear(3), 0.8).scale(10), 20);
    expect(const AppTextScaler(TextScaler.linear(2), 1), const AppTextScaler(TextScaler.linear(2), 1));
  });

  Future<ProviderContainer> open(WidgetTester tester, DateTime Function() clock) async {
    final container = ProviderContainer(overrides: [clockProvider.overrideWithValue(clock)]);
    addTearDown(container.dispose);
    await tester.pumpWidget(UncontrolledProviderScope(
      container: container,
      child: TodayKeeper(
        child: Directionality(
          textDirection: TextDirection.ltr,
          child: Consumer(builder: (context, ref, _) => Text('day ${ref.watch(todayProvider).day}')),
        ),
      ),
    ));
    return container;
  }

  testWidgets('midnight brings the new day, and the planner follows it', (tester) async {
    var now = DateTime(2026, 11, 2, 23, 59);
    final container = await open(tester, () => now);
    expect(container.read(selectedPlannerDateProvider), DateTime(2026, 11, 2));
    expect(find.text('day 2'), findsOneWidget);
    now = DateTime(2026, 11, 3, 0, 0, 1);
    await tester.pump(const Duration(seconds: 62));
    await tester.pump();
    expect(find.text('day 3'), findsOneWidget);
    expect(container.read(selectedPlannerDateProvider), DateTime(2026, 11, 3));
  });

  testWidgets('coming back to the app does too, but a day the user chose stays', (tester) async {
    var now = DateTime(2026, 11, 2, 20);
    final container = await open(tester, () => now);
    container.read(selectedPlannerDateProvider.notifier).state = DateTime(2026, 11, 20);
    now = DateTime(2026, 11, 4, 8);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pump();
    expect(find.text('day 4'), findsOneWidget);
    expect(container.read(selectedPlannerDateProvider), DateTime(2026, 11, 20));
  });
}
