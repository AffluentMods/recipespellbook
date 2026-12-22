// The planner's day folds hours with nothing planned into one line, so a day
// of three meals fits a phone. Tapping the line opens its hours, each still
// offering a meal at that time; another day starts folded again.
import 'package:drift/drift.dart' as drift;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:recipespellbook/data/app_enums.dart';
import 'package:recipespellbook/database/database.dart';
import 'package:recipespellbook/l10n/app_localizations.dart';
import 'package:recipespellbook/providers/database_provider.dart';
import 'package:recipespellbook/theme/app_theme.dart';
import 'package:recipespellbook/ui/screens/planner/planner_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<void> _settle(WidgetTester tester, {int rounds = 4}) async {
  for (var i = 0; i < rounds; i++) {
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 5)));
    await tester.pump(const Duration(milliseconds: 200));
  }
}

void main() {
  drift.driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  // Clock labels carry a narrow no-break space before AM and PM.
  Finder label(String text) => find.byWidgetPredicate(
        (w) => w is Text && (w.data ?? '').replaceAll('\u202f', ' ') == text,
      );

  testWidgets('empty hours fold into one line and open on tap', (tester) async {
    tester.view.physicalSize = const Size(500, 1400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    SharedPreferences.setMockInitialValues({});
    final day = DateTime(2026, 11, 17);
    final db = (await tester.runAsync(() async {
      final db = AppDatabase.forTesting(NativeDatabase.memory());
      for (final (id, hour, minute) in [('Porridge', 9, 0), ('Soup', 14, 30)]) {
        await db.into(db.mealPlans).insert(MealPlansCompanion.insert(
              id: id,
              date: day,
              time: drift.Value(DateTime(2026, 11, 17, hour, minute)),
              customMeal: drift.Value(id),
            ));
      }
      return db;
    }))!;
    final container = ProviderContainer(overrides: [
      databaseProvider.overrideWithValue(db),
      selectedPlannerDateProvider.overrideWith((ref) => day),
    ]);
    final router = GoRouter(routes: [GoRoute(path: '/', builder: (_, _) => const PlannerScreen())]);
    await tester.pumpWidget(UncontrolledProviderScope(
      container: container,
      child: MaterialApp.router(
        routerConfig: router,
        theme: AppTheme.lightTheme(AppColorTheme.values.first),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
      ),
    ));
    await _settle(tester);

    expect(label('6:00 AM ... 8:00 AM'), findsOneWidget);
    expect(label('9:00 AM'), findsOneWidget, reason: 'beside the porridge');
    expect(label('10:00 AM ... 1:00 PM'), findsOneWidget);
    expect(label('2:30 PM'), findsOneWidget, reason: 'the meal\'s own time');
    expect(label('3:00 PM ... 10:00 PM'), findsOneWidget);
    expect(label('11:00 AM'), findsNothing);

    await tester.tap(label('10:00 AM ... 1:00 PM'));
    await _settle(tester, rounds: 2);
    for (final hour in ['10:00 AM', '11:00 AM', '12:00 PM', '1:00 PM']) {
      expect(label(hour), findsOneWidget);
    }
    expect(label('3:00 PM ... 10:00 PM'), findsOneWidget, reason: 'the others stay folded');

    // An empty day keeps the usual meal times, folded around them.
    container.read(selectedPlannerDateProvider.notifier).state = DateTime(2026, 11, 18);
    await _settle(tester);
    for (final row in ['6:00 AM ... 7:00 AM', '8:00 AM', '9:00 AM ... 11:00 AM', '12:00 PM', '1:00 PM ... 5:00 PM', '6:00 PM']) {
      expect(label(row), findsOneWidget);
    }

    container.read(selectedPlannerDateProvider.notifier).state = day;
    await _settle(tester);
    expect(label('10:00 AM ... 1:00 PM'), findsOneWidget, reason: 'folded again');
    expect(tester.takeException(), isNull);

    await tester.pumpWidget(const SizedBox());
    container.dispose();
    router.dispose();
    await _settle(tester);
    await tester.runAsync(() => db.close().timeout(const Duration(seconds: 2), onTimeout: () {}));
  });
}
