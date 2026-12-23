// Picking categories in another language and with large text.
import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:recipespellbook/data/course_category_data.dart';
import 'package:recipespellbook/database/database.dart';
import 'package:recipespellbook/l10n/app_localizations.dart';
import 'package:recipespellbook/providers/database_provider.dart';
import 'package:recipespellbook/ui/widgets/taxonomy_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  late AppDatabase db;

  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 6; i++) {
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 10)));
      await tester.pump(const Duration(milliseconds: 120));
    }
  }

  Future<void> open(
    WidgetTester tester, {
    required String language,
    required void Function(BuildContext, WidgetRef) onOpen,
    double textScale = 1,
  }) async {
    SharedPreferences.setMockInitialValues({});
    tester.view.physicalSize = const Size(320, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    db = AppDatabase.forTesting(NativeDatabase.memory());
    await tester.pumpWidget(ProviderScope(
      overrides: [databaseProvider.overrideWithValue(db)],
      child: MaterialApp(
        locale: Locale(language),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(textScale)),
          child: child!,
        ),
        home: Scaffold(
          body: Consumer(
            builder: (context, ref, _) =>
                TextButton(onPressed: () => onOpen(context, ref), child: const Text('open')),
          ),
        ),
      ),
    ));
    await tester.tap(find.text('open'));
    await settle(tester);
  }

  Future<void> done(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox());
    await settle(tester);
    await tester.runAsync(() => db.close().timeout(const Duration(seconds: 1), onTimeout: () {}));
  }

  testWidgets('the English name finds a built-in course instead of offering a second one', (tester) async {
    final l10n = lookupAppLocalizations(const Locale('es'));
    final breakfast = CourseData.courses.firstWhere((c) => c.name == 'Breakfast');
    await open(tester, language: 'es', onOpen: (context, ref) => showCoursePickerDialog(context, ref, null));
    await tester.enterText(find.byType(TextField), breakfast.name);
    await tester.pump();
    expect(find.text(l10n.mealTypeBreakfast), findsWidgets);
    expect(find.byIcon(Icons.add), findsNothing);
    // Something new can still be made.
    await tester.enterText(find.byType(TextField), 'Zzyx');
    await tester.pump();
    expect(find.byIcon(Icons.add), findsOneWidget);
    await done(tester);
  });

  for (final language in ['en', 'de', 'ru']) {
    testWidgets('the buttons of the category sheet fit with large text on a small phone, $language', (tester) async {
      await open(
        tester,
        language: language,
        textScale: 2,
        onOpen: (context, ref) => showMultiCategoryPickerDialog(
            context, ref, [for (final c in CategoryData.categories.take(12)) c.id]),
      );
      final l10n = lookupAppLocalizations(Locale(language));
      expect(tester.takeException(), isNull);
      expect(find.text(l10n.actionClear), findsOneWidget);
      expect(find.text(l10n.doneWithCount(12)), findsOneWidget);
      await done(tester);
    });
  }
}
