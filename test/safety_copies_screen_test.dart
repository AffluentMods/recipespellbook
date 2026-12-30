// The question before going back to a safety copy: what was added since, and
// whether that goes to the trash. What the choice does to a library is in
// going_back_remove_added_test.dart; here a stand-in takes the calls.
//
// Pictures of the question, for looking at:
//   flutter test test/safety_copies_screen_test.dart --dart-define=PICTURES=<folder>
import 'dart:async';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:recipespellbook/data/app_enums.dart';
import 'package:recipespellbook/database/going_back.dart' show Added;
import 'package:recipespellbook/database/safety_copies.dart';
import 'package:recipespellbook/l10n/app_localizations.dart';
import 'package:recipespellbook/l10n/app_localizations_en.dart';
import 'package:recipespellbook/providers/auth_provider.dart';
import 'package:recipespellbook/providers/library_provider.dart';
import 'package:recipespellbook/providers/subscription_provider.dart';
import 'package:recipespellbook/services/auth_service.dart';
import 'package:recipespellbook/services/revenuecat_service.dart';
import 'package:recipespellbook/theme/app_theme.dart';
import 'package:recipespellbook/ui/screens/settings/safety_copies_screen.dart';

import 'page_support.dart';

typedef _Added = ({int cookbooks, int recipes});

class _Library extends LibrarySwitcher {
  _Library(super.ref, this.added, this.outcome);
  final Future<_Added?> Function() added;

  /// Made up, as many as [added] says.
  Added? _ids(_Added? count) => count == null
      ? null
      : (
          cookbooks: {for (var i = 0; i < count.cookbooks; i++) 'cookbook$i'},
          recipes: {for (var i = 0; i < count.recipes; i++) 'recipe$i'},
        );
  final Future<WentBack> Function() outcome;
  int asked = 0;

  /// The removeAdded of every time it went back.
  final went = <bool>[];

  /// What it was told the user has seen, each time.
  final shown = <_Added?>[];

  @override
  Future<Added?> addedSince(SafetyCopy copy) async {
    asked++;
    return _ids(await added());
  }

  @override
  Future<WentBack> goBackTo(SafetyCopy copy, {Added? shown, bool removeAdded = false}) {
    went.add(removeAdded);
    this.shown.add(shown == null ? null : (cookbooks: shown.cookbooks.length, recipes: shown.recipes.length));
    return outcome();
  }
}

class _Auth extends AuthNotifier {
  _Auth(super.ref, bool signedIn) {
    if (signedIn) state = const AuthState(user: AuthUser(id: 'me', email: 'me@example.com'), jwt: 'jwt');
  }
}

void main() {
  final en = AppLocalizationsEn();
  late _Library lib;

  Future<void> onPage(
    WidgetTester tester, {
    _Added? added,
    Future<_Added?> Function()? answer,
    bool syncs = false,
    Future<WentBack> Function()? outcome,
    Widget page = const SafetyCopiesScreen(),
    Size size = phone,
    double scale = 1,
    Locale locale = const Locale('en'),
    ThemeData? theme,
    required Future<void> Function() body,
  }) =>
      withPage(tester, page,
          size: size,
          scale: scale,
          locale: locale,
          theme: theme,
          signedIn: syncs,
          overrides: [
            libraryProvider.overrideWith((ref) => lib = _Library(ref, answer ?? () async => added, outcome ?? () async => WentBack.yes)),
            authProvider.overrideWith((ref) => _Auth(ref, syncs)),
            currentTierProvider.overrideWithValue(syncs ? SubscriptionTier.premium : SubscriptionTier.free),
          ],
          body: () async {
            await body();
            // The message at the top goes away by itself.
            await tester.pump(const Duration(seconds: 3));
            await settle(tester);
          });

  Future<void> ask(WidgetTester tester) async {
    await tester.tap(find.byType(TextButton).first);
    await settle(tester);
    expect(find.byType(AlertDialog), findsOneWidget);
  }

  Future<void> tap(WidgetTester tester, Finder what) async {
    await tester.ensureVisible(what);
    await tester.pump();
    await tester.tap(what);
    await settle(tester);
  }

  final box = find.byType(CheckboxListTile);
  final goBack = find.widgetWithText(FilledButton, en.safetyCopyUse);

  for (final syncs in [false, true]) {
    final how = syncs ? 'with Cloud Sync' : 'without Cloud Sync';

    for (final (what, answer) in <(String, Future<_Added?> Function())>[
      ('nothing added', () async => (cookbooks: 0, recipes: 0)),
      ('an unreadable copy', () async => null),
      ('a count that fails', () async => throw StateError('locked')),
    ]) {
      testWidgets('$what, $how: the question has no box', (tester) async {
        await onPage(tester, answer: answer, syncs: syncs, body: () async {
          await ask(tester);
          expect(box, findsNothing);
          expect(find.textContaining('Added since then'), findsNothing);
          expect(find.text(en.safetyCopyAddedLeft), findsNothing);
          expect(find.text(en.safetyCopyUseSync), syncs ? findsOneWidget : findsNothing);
          await tap(tester, goBack);
          expect(lib.went, [false]);
          expect(find.text(en.safetyCopyUsed), findsOneWidget);
        });
      });
    }

    testWidgets('added, $how, box left off: nothing goes to the trash', (tester) async {
      await onPage(tester, added: (cookbooks: 2, recipes: 12), syncs: syncs, body: () async {
        await ask(tester);
        expect(find.text('Added since then: 2 cookbooks and 12 recipes.'), findsOneWidget);
        expect(find.text('Move them to the trash'), findsOneWidget);
        expect(find.text(en.safetyCopyMoveAddedDetail), findsOneWidget);
        expect(tester.widget<CheckboxListTile>(box).value, isFalse);
        expect(find.text(en.safetyCopyUseSync), syncs ? findsOneWidget : findsNothing);
        expect(find.text(en.safetyCopyAddedLeft), syncs ? findsNothing : findsOneWidget);
        await tap(tester, goBack);
        expect(lib.went, [false]);
        expect(find.text(en.safetyCopyUsed), findsOneWidget);
      });
    });

    testWidgets('added, $how, box on: they go to the trash, and the words say so', (tester) async {
      await onPage(tester, added: (cookbooks: 1, recipes: 1), syncs: syncs, body: () async {
        await ask(tester);
        expect(find.text('Added since then: 1 cookbook and 1 recipe.'), findsOneWidget);
        await tap(tester, box);
        expect(tester.widget<CheckboxListTile>(box).value, isTrue);
        expect(find.text(en.safetyCopyUseSync), findsNothing);
        expect(find.text(en.safetyCopyAddedLeft), findsNothing);
        expect(find.text(en.safetyCopyUseSyncTrash), syncs ? findsOneWidget : findsNothing);
        await tap(tester, goBack);
        expect(lib.went, [true]);
        expect(find.text(en.safetyCopyUsedTrash), findsOneWidget);
      });
    });
  }

  testWidgets('a zero is left out', (tester) async {
    await onPage(tester, added: (cookbooks: 0, recipes: 3), body: () async {
      await ask(tester);
      expect(find.text('Added since then: 3 recipes.'), findsOneWidget);
      expect(find.textContaining('cookbook'), findsNothing);
    });
    await onPage(tester, added: (cookbooks: 1, recipes: 0), body: () async {
      await ask(tester);
      expect(find.text('Added since then: 1 cookbook.'), findsOneWidget);
      expect(find.text('Move it to the trash'), findsOneWidget);
    });
  });

  testWidgets('Cancel does nothing, also with the box on', (tester) async {
    await onPage(tester, added: (cookbooks: 1, recipes: 4), body: () async {
      await ask(tester);
      await tap(tester, box);
      await tap(tester, find.text(en.actionCancel));
      expect(find.byType(AlertDialog), findsNothing);
      expect(lib.went, isEmpty);
      // It can be asked again, and starts with the box off.
      await ask(tester);
      expect(tester.widget<CheckboxListTile>(box).value, isFalse);
    });
  });

  group('when more was added while the question was open', () {
    /// First 1 and 4, then 2 and 9.
    Future<void> asksAgain(WidgetTester tester, Future<void> Function() then,
        {Future<_Added?> Function()? later, bool ticked = true}) async {
      final counts = [() async => (cookbooks: 1, recipes: 4), later ?? () async => (cookbooks: 2, recipes: 9)];
      final outcomes = [WentBack.addedChanged, WentBack.yes];
      await onPage(tester,
          answer: () => counts.removeAt(0)(), outcome: () async => outcomes.removeAt(0), body: () async {
        await ask(tester);
        expect(find.text(en.safetyCopyAddedChanged), findsNothing);
        if (ticked) await tap(tester, box);
        await tap(tester, goBack);
        await then();
      });
    }

    for (final ticked in [true, false]) {
      testWidgets('it asks again with the new count, box ${ticked ? 'on' : 'off'}', (tester) async {
        await asksAgain(tester, ticked: ticked, () async {
          expect(find.byType(AlertDialog), findsOneWidget);
          expect(find.text(en.safetyCopyAddedChanged), findsOneWidget);
          expect(find.text('Added since then: 2 cookbooks and 9 recipes.'), findsOneWidget);
          expect(find.textContaining('1 cookbook'), findsNothing);
          expect(tester.widget<CheckboxListTile>(box).value, ticked, reason: 'as the user left it');
          expect(find.text(en.safetyCopyUsed), findsNothing);
          expect(find.text(en.safetyCopyUsedTrash), findsNothing);
          await tap(tester, goBack);
          expect(find.byType(AlertDialog), findsNothing);
          expect(lib.went, [ticked, ticked]);
          expect(lib.shown, [(cookbooks: 1, recipes: 4), (cookbooks: 2, recipes: 9)]);
          expect(find.text(ticked ? en.safetyCopyUsedTrash : en.safetyCopyUsed), findsOneWidget);
        });
      });
    }

    testWidgets('Cancel then leaves everything as it is', (tester) async {
      await asksAgain(tester, () async {
        await tap(tester, find.text(en.actionCancel));
        expect(find.byType(AlertDialog), findsNothing);
        expect(lib.went, [true]);
        expect(find.byType(LinearProgressIndicator), findsNothing);
        expect(tester.widget<TextButton>(find.byType(TextButton).first).onPressed, isNotNull);
      });
    });

    testWidgets('leaving the page while it counts again is fine', (tester) async {
      final slow = Completer<_Added?>();
      await asksAgain(tester, later: () => slow.future, () async {
        expect(find.byType(AlertDialog), findsNothing);
        expect(find.byType(LinearProgressIndicator), findsOneWidget);
        await tester.pumpWidget(const SizedBox());
        slow.complete((cookbooks: 2, recipes: 9));
        await tester.pump();
        expect(tester.takeException(), isNull);
      });
    });

    for (final locale in AppLocalizations.supportedLocales) {
      testWidgets('it fits a narrow phone with large text, ${locale.languageCode}', (tester) async {
        final outcomes = [WentBack.addedChanged, WentBack.yes];
        final found = await overflowsDuring(() => onPage(tester,
            added: (cookbooks: 21, recipes: 1234),
            syncs: true,
            size: const Size(320, 640),
            scale: 2,
            outcome: () async => outcomes.removeAt(0),
            locale: locale, body: () async {
          await ask(tester);
          await tap(tester, box);
          await tap(tester, find.byType(FilledButton));
          final l10n = await AppLocalizations.delegate.load(locale);
          expect(find.text(l10n.safetyCopyAddedChanged), findsOneWidget);
          await tap(tester, find.byType(FilledButton));
          expect(lib.went, [true, true]);
        }));
        expect(found, isEmpty);
      });
    }
  });

  // The message and its icon at the top of the page. The plain one at the
  // bottom, for when the page is gone, has no icon.
  final outcomes = <(String, Future<WentBack> Function(), String, IconData)>[
    ('it worked', () async => WentBack.yes, en.safetyCopyUsedTrash, Icons.check_circle_rounded),
    ('it did not work', () async => WentBack.no, en.safetyCopyFailed, Icons.error_rounded),
    ('it threw', () async => throw StateError('locked'), en.safetyCopyFailed, Icons.error_rounded),
    ('the trash did not work', () async => WentBack.addedNotTrashed, en.safetyCopyAddedNotTrashed, Icons.warning_rounded),
  ];
  final messages = {en.safetyCopyUsed, for (final (_, _, message, _) in outcomes) message};
  void saysOnly(String message) {
    for (final m in messages) {
      expect(find.text(m), m == message ? findsOneWidget : findsNothing, reason: m);
    }
  }

  for (final (what, outcome, message, icon) in outcomes) {
    testWidgets('$what: the message says that and nothing else', (tester) async {
      await onPage(tester, added: (cookbooks: 1, recipes: 4), outcome: outcome, body: () async {
        await ask(tester);
        await tap(tester, box);
        await tap(tester, goBack);
        expect(lib.went, [true]);
        saysOnly(message);
        expect(find.byIcon(icon), findsOneWidget);
        expect(find.byType(LinearProgressIndicator), findsNothing);
      });
    });

    testWidgets('$what, and the page is gone by then: the message still comes', (tester) async {
      final slow = Completer<void>();
      final open = ValueNotifier(true);
      addTearDown(open.dispose);
      await onPage(tester,
          added: (cookbooks: 1, recipes: 4),
          outcome: () => slow.future.then((_) => outcome()),
          page: ValueListenableBuilder(
              valueListenable: open,
              builder: (_, here, _) => here ? const SafetyCopiesScreen() : const Scaffold()), body: () async {
        await ask(tester);
        await tap(tester, box);
        await tap(tester, goBack);
        open.value = false;
        await settle(tester);
        expect(find.byType(SafetyCopiesScreen), findsNothing);
        slow.complete();
        await settle(tester);
        saysOnly(message);
        expect(find.widgetWithText(SnackBar, message), findsOneWidget);
      });
    });
  }

  testWidgets('it shows that it counts, and a double tap asks once', (tester) async {
    final slow = Completer<_Added?>();
    await onPage(tester, answer: () => slow.future, body: () async {
      final button = find.byType(TextButton).first;
      await tester.tap(button);
      await tester.tap(button, warnIfMissed: false);
      await tester.pump();
      expect(find.byType(LinearProgressIndicator), findsOneWidget);
      expect(tester.widget<TextButton>(button).onPressed, isNull);
      expect(find.byType(AlertDialog), findsNothing);
      slow.complete((cookbooks: 0, recipes: 2));
      await settle(tester);
      expect(find.byType(AlertDialog), findsOneWidget);
      expect(find.byType(LinearProgressIndicator), findsNothing);
      expect(lib.asked, 1);
    });
  });

  testWidgets('leaving the page while it counts is fine', (tester) async {
    final slow = Completer<_Added?>();
    await onPage(tester, answer: () => slow.future, body: () async {
      await tester.tap(find.byType(TextButton).first);
      await tester.pump();
      await tester.pumpWidget(const SizedBox());
      slow.complete((cookbooks: 0, recipes: 2));
      await tester.pump();
      expect(tester.takeException(), isNull);
    });
  });

  for (final locale in AppLocalizations.supportedLocales) {
    testWidgets('it fits a narrow phone with large text, ${locale.languageCode}', (tester) async {
      for (final syncs in [false, true]) {
        final found = await overflowsDuring(() => onPage(tester,
            added: (cookbooks: 21, recipes: 1234),
            syncs: syncs,
            size: const Size(320, 640),
            scale: 2,
            outcome: () async => WentBack.addedNotTrashed,
            locale: locale, body: () async {
          await ask(tester);
          await tap(tester, box);
          expect(tester.widget<CheckboxListTile>(box).value, isTrue);
          await tap(tester, find.byType(FilledButton));
          expect(lib.went, [true]);
          final l10n = await AppLocalizations.delegate.load(locale);
          expect(find.text(l10n.safetyCopyAddedNotTrashed), findsOneWidget);
        }));
        expect(found, isEmpty);
      }
    });
  }

  testWidgets('a screen reader says the box, its state and its small line, and can tick it', (tester) async {
    final handle = tester.ensureSemantics();
    await onPage(tester, added: (cookbooks: 2, recipes: 12), syncs: true, body: () async {
      await ask(tester);
      Matcher says({required bool ticked}) => matchesSemantics(
            label: 'Move them to the trash\n${en.safetyCopyMoveAddedDetail}',
            hasCheckedState: true,
            isChecked: ticked,
            hasEnabledState: true,
            isEnabled: true,
            isFocusable: true,
            hasTapAction: true,
            hasFocusAction: true,
            hasSelectedState: true,
          );
      expect(tester.getSemantics(box), says(ticked: false));
      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      tester.semantics.performAction(find.semantics.byLabel(RegExp('^Move them')), SemanticsAction.tap);
      await settle(tester);
      expect(tester.getSemantics(box), says(ticked: true));
    });
    handle.dispose();
  });

  test('numbers take the right form', () async {
    Future<AppLocalizations> of(String language) => AppLocalizations.delegate.load(Locale(language));
    final ru = await of('ru'), pl = await of('pl');
    expect([for (final n in [1, 3, 5, 21, 112]) ru.safetyCopyAddedCookbooks(n).split(': ').last], [
      '1 кулинарная книга.', '3 кулинарные книги.', '5 кулинарных книг.', '21 кулинарная книга.', '112 кулинарных книг.',
    ]);
    expect([for (final n in [1, 3, 5, 21, 22]) pl.safetyCopyAddedRecipes(n).split(': ').last],
        ['1 przepis.', '3 przepisy.', '5 przepisów.', '21 przepisów.', '22 przepisy.']);
    for (final locale in AppLocalizations.supportedLocales) {
      final l10n = await AppLocalizations.delegate.load(locale);
      final both = l10n.safetyCopyAddedBoth(7, 34);
      expect(both, allOf(contains('7'), contains('34')));
    }
  });

  const pictures = String.fromEnvironment('PICTURES');
  for (final (device, size) in [('phone', phone), ('desktop', desktop)]) {
    for (final dark in [false, true]) {
      testWidgets('picture: $device, ${dark ? 'dark' : 'light'}', skip: pictures.isEmpty, (tester) async {
        final shadows = debugDisableShadows;
        debugDisableShadows = false;
        WidgetsApp.debugAllowBannerOverride = false;
        const theme = AppColorTheme.values;
        for (final syncs in [false, true]) {
          await onPage(tester,
              added: (cookbooks: 2, recipes: 12),
              outcome: () async => WentBack.addedChanged,
              syncs: syncs,
              size: size,
              theme: dark ? AppTheme.darkTheme(theme.first) : AppTheme.lightTheme(theme.first), body: () async {
            Future<void> save(String state) => tester.runAsync(() async {
                  final view = tester.binding.renderViews.first;
                  final image = await (view.debugLayer! as OffsetLayer).toImage(Offset.zero & view.size, pixelRatio: 2);
                  final png = (await image.toByteData(format: ui.ImageByteFormat.png))!;
                  image.dispose();
                  File('$pictures/$device-${dark ? 'dark' : 'light'}-${syncs ? 'sync' : 'nosync'}-$state.png')
                      .writeAsBytesSync(png.buffer.asUint8List());
                });
            await ask(tester);
            await save('off');
            await tap(tester, box);
            await save('on');
            await tap(tester, goBack);
            await save('again');
            await tap(tester, find.text(en.actionCancel));
          });
        }
        debugDisableShadows = shadows;
        WidgetsApp.debugAllowBannerOverride = true;
      });
    }
  }
}
