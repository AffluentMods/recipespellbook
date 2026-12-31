// © 2026 Affluent Labs LLC. All rights reserved.

import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:recipespellbook/data/app_enums.dart';
import 'package:recipespellbook/database/database.dart';
import 'package:recipespellbook/l10n/app_localizations.dart';
import 'package:recipespellbook/providers/auth_provider.dart';
import 'package:recipespellbook/providers/cookbook_provider.dart';
import 'package:recipespellbook/providers/database_provider.dart';
import 'package:recipespellbook/providers/navigation_guard_provider.dart';
import 'package:recipespellbook/providers/settings_provider.dart';
import 'package:recipespellbook/providers/subscription_provider.dart';
import 'package:recipespellbook/providers/update_providers.dart';
import 'package:recipespellbook/services/app_updater.dart';
import 'package:recipespellbook/services/background_update.dart';
import 'package:recipespellbook/services/update_check_service.dart';
import 'package:recipespellbook/services/update_manifest.dart';
import 'package:recipespellbook/theme/app_theme.dart';
import 'package:recipespellbook/ui/screens/settings/about_screen.dart';
import 'package:recipespellbook/ui/shell/app_shell.dart';
import 'package:recipespellbook/ui/shell/desktop_title_bar.dart';
import 'package:recipespellbook/ui/widgets/command_palette.dart';
import 'package:recipespellbook/ui/widgets/shortcuts_cheat_sheet.dart';
import 'package:recipespellbook/ui/widgets/update_banner.dart';
import 'package:recipespellbook/ui/widgets/update_check_now.dart';
import 'package:recipespellbook/ui/widgets/update_dialog.dart';
import 'package:recipespellbook/ui/widgets/update_pill.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:window_manager/window_manager.dart';

class _NoAuth extends AuthNotifier {
  _NoAuth(super.ref);

  @override
  Future<void> initialize() async {}
}

class _NoSubscription extends SubscriptionNotifier {
  @override
  Future<void> initialize() async {}
}

class _FakeUpdateCheckService extends UpdateCheckService {
  _FakeUpdateCheckService(this._outcome);

  final UpdateCheckOutcome _outcome;
  int calls = 0;

  @override
  bool get checksForUpdates => true;

  @override
  Future<UpdateCheckOutcome> checkNow() async {
    calls++;
    return _outcome;
  }

  @override
  Future<UpdateInfo?> check() async {
    final outcome = await checkNow();
    return outcome is UpdateAvailable ? outcome.info : null;
  }
}

class _FakeAppUpdater extends AppUpdater {
  _FakeAppUpdater({
    this.eligibility,
    this.onDownload,
  });

  final UpdateEligibility? eligibility;
  final Future<File> Function(
    UpdateInfo info,
    void Function(int received, int total)? onProgress,
    UpdateCancelToken? cancel,
  )? onDownload;

  @override
  UpdateEligibility check(UpdateInfo info) {
    if (eligibility != null) return eligibility!;
    if (info.package == null) {
      return const CannotInstall(InstallBlock.noPackage);
    }
    return const CanInstall(
      InstallTarget(
        platform: UpdatePlatform.windows,
        executable: r'C:\Program Files\RecipeSpellbook\recipespellbook.exe',
        installDir: r'C:\Program Files\RecipeSpellbook',
      ),
    );
  }

  @override
  Future<File> download(
    UpdateInfo info, {
    void Function(int received, int total)? onProgress,
    UpdateCancelToken? cancel,
    bool resume = false,
    int? bytesPerSecond,
  }) async {
    if (onDownload != null) {
      return onDownload!(info, onProgress, cancel);
    }
    throw const UpdateFailure(
      UpdateFailureCode.downloadFailed,
      'Simulated download failure',
    );
  }

  @override
  Future<PreparedUpdate> prepare(
    UpdateInfo info,
    File file,
    InstallTarget target, {
    required String currentVersion,
    int? currentBuild,
    bool reopen = true,
    bool lowPriority = false,
  }) async {
    return PreparedUpdate(
      version: info.version,
      build: info.build,
      platform: target.platform,
      executable: file.path,
      arguments: const [],
      logPath: '${file.path}.log',
    );
  }

  @override
  Future<void> launch(
    PreparedUpdate prepared, {
    UpdateCancelToken? cancel,
    void Function()? onWaiting,
    Future<void> Function()? beforeStart,
  }) async {
    await beforeStart?.call();
  }
}

class _FixedBackgroundNotifier extends BackgroundUpdateNotifier {
  _FixedBackgroundNotifier(this._initial);
  final BackgroundUpdateState _initial;

  @override
  BackgroundUpdateState build() => _initial;
}

class _SpyBackgroundUpdater extends BackgroundUpdater {
  _SpyBackgroundUpdater()
      : super(
          root: () async => null,
          makeUpdater: (_) => _FakeAppUpdater(),
          running: () async => (version: '2.8.0', build: 79),
          storeBuild: false,
          platform: UpdatePlatform.windows,
        );

  int startCalls = 0;
  int foundCalls = 0;
  int turnOffCalls = 0;
  int applyAtQuitCalls = 0;

  @override
  Future<void> start() async {
    startCalls++;
  }

  @override
  Future<void> found(UpdateInfo info) async {
    foundCalls++;
  }

  @override
  Future<void> turnOff() async {
    turnOffCalls++;
  }

  @override
  Future<bool> applyAtQuit({
    Future<void> Function(PreparedUpdate prepared)? note,
    Future<void> Function()? unnote,
  }) async {
    applyAtQuitCalls++;
    return true;
  }
}

UpdateInfo _sampleUpdate({
  String version = '2.9.0',
  int build = 80,
  String? notes = 'Signed in-app desktop updates and faster recipe search.',
  bool critical = false,
  bool withPackage = true,
}) =>
    UpdateInfo(
      version: version,
      build: build,
      downloadUrl: 'https://recipespellbook.app/download',
      notes: notes,
      critical: critical,
      package: withPackage
          ? UpdatePackage(
              url: Uri.parse(
                'https://recipespellbook.app/downloads/RecipeSpellbook-Setup.exe',
              ),
              sha256: 'a' * 64,
              size: 40000000,
            )
          : null,
    );

PreparedUpdate _samplePrepared(UpdateInfo info) => PreparedUpdate(
      version: info.version,
      build: info.build,
      platform: UpdatePlatform.windows,
      executable: r'C:\temp\RecipeSpellbook-Setup.exe',
      arguments: const ['/VERYSILENT'],
      logPath: r'C:\temp\setup.log',
    );

Widget _wrapApp({
  required Widget home,
  List<Override> overrides = const [],
  Locale locale = const Locale('en'),
  ThemeData? theme,
  double textScale = 1.0,
}) {
  return ProviderScope(
    overrides: [
      inAppUpdateSupportedProvider.overrideWithValue(true),
      updateAutoCheckAllowedProvider.overrideWithValue(false),
      appVersionProvider.overrideWith((ref) async => '2.8.0'),
      appBuildNumberProvider.overrideWith((ref) async => 79),
      appVersionAndBuildProvider.overrideWith((ref) async => '2.8.0 (79)'),
      ...overrides,
    ],
    child: MaterialApp(
      locale: locale,
      theme: theme ?? AppTheme.lightTheme(AppColorTheme.spellbook),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context).copyWith(
          textScaler: TextScaler.linear(textScale),
        ),
        child: child!,
      ),
      home: home,
    ),
  );
}

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    UpdateRestart.endApp = null;
    QuitUpdate.apply = null;
  });

  group('UpdatePill', () {
    testWidgets('hidden on unsupported (Store/mobile) builds and when null', (
      tester,
    ) async {
      await tester.pumpWidget(
        _wrapApp(
          overrides: [inAppUpdateSupportedProvider.overrideWithValue(false)],
          home: const Scaffold(body: UpdatePill()),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('update-pill')), findsNothing);
      expect(find.byKey(const ValueKey('update-pill-ready')), findsNothing);
    });

    testWidgets('shows available pill and opens UpdateDialog on tap', (
      tester,
    ) async {
      final info = _sampleUpdate(version: '3.0.0');
      await tester.pumpWidget(
        _wrapApp(
          overrides: [
            appUpdaterProvider.overrideWithValue(_FakeAppUpdater()),
          ],
          home: const Scaffold(body: Center(child: UpdatePill())),
        ),
      );
      await tester.pumpAndSettle();

      final container = ProviderScope.containerOf(
        tester.element(find.byType(UpdatePill)),
      );
      container.read(availableUpdateProvider.notifier).set(info);
      await tester.pumpAndSettle();

      expect(find.byKey(const ValueKey('update-pill')), findsOneWidget);
      expect(find.text('Major update available'), findsOneWidget);

      await tester.tap(find.byKey(const ValueKey('update-pill')));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('update-dialog')), findsOneWidget);
      expect(find.text('Version 3.0.0 is available'), findsOneWidget);
    });

    testWidgets('shows quiet Update ready pill when BackgroundReady', (
      tester,
    ) async {
      final info = _sampleUpdate();
      await tester.pumpWidget(
        _wrapApp(
          overrides: [
            backgroundUpdateProvider.overrideWith(
              () => _FixedBackgroundNotifier(
                BackgroundReady(info, _samplePrepared(info), atQuit: true),
              ),
            ),
          ],
          home: const Scaffold(body: Center(child: UpdatePill())),
        ),
      );
      await tester.pumpAndSettle();

      final container = ProviderScope.containerOf(
        tester.element(find.byType(UpdatePill)),
      );
      container.read(availableUpdateProvider.notifier).set(info);
      await tester.pumpAndSettle();

      expect(find.byKey(const ValueKey('update-pill-ready')), findsOneWidget);
      expect(find.byKey(const ValueKey('update-ready-dot')), findsOneWidget);
      expect(find.text('Update ready'), findsOneWidget);
    });
  });

  group('UpdateBanner', () {
    testWidgets('shows Details, Update, Dismiss and hides on dismiss', (
      tester,
    ) async {
      Uri? openedNotes;
      final info = _sampleUpdate();
      await tester.pumpWidget(
        _wrapApp(
          overrides: [
            appUpdaterProvider.overrideWithValue(_FakeAppUpdater()),
            releaseNotesOpenerProvider.overrideWithValue((uri) async {
              openedNotes = uri;
              return true;
            }),
          ],
          home: const Scaffold(body: Column(children: [UpdateBanner()])),
        ),
      );
      await tester.pumpAndSettle();

      final container = ProviderScope.containerOf(
        tester.element(find.byType(UpdateBanner)),
      );
      container.read(availableUpdateProvider.notifier).set(info);
      container.read(updateBannerProvider.notifier).state = info;
      await tester.pumpAndSettle();

      expect(find.byKey(const ValueKey('update-banner')), findsOneWidget);
      expect(find.text('Version 2.9.0 is available'), findsOneWidget);

      await tester.tap(find.byKey(const ValueKey('update-banner-details')));
      await tester.pumpAndSettle();
      expect(
        openedNotes,
        Uri.parse('https://recipespellbook.app/changelog#v2-9-0'),
      );

      await tester.tap(find.byKey(const ValueKey('update-banner-dismiss')));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('update-banner')), findsNothing);
      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getString(kUpdateDismissedVersionKey), '2.9.0');
    });
  });

  group('UpdateDialog', () {
    testWidgets('download progress, cancel, and toggle switches work', (
      tester,
    ) async {
      final info = _sampleUpdate();
      final downloadCompleter = Completer<File>();
      void Function(int, int)? reportProgress;
      UpdateCancelToken? activeToken;

      final fakeUpdater = _FakeAppUpdater(
        onDownload: (i, onProgress, cancel) {
          reportProgress = onProgress;
          activeToken = cancel;
          return downloadCompleter.future;
        },
      );
      final fakeCheck = _FakeUpdateCheckService(UpdateAvailable(info));

      await tester.pumpWidget(
        _wrapApp(
          overrides: [
            appUpdaterProvider.overrideWithValue(fakeUpdater),
            updateCheckServiceProvider.overrideWithValue(fakeCheck),
          ],
          home: Scaffold(
            body: Builder(
              builder: (ctx) => TextButton(
                onPressed: () => showUpdateDialog(ctx, info),
                child: const Text('Open'),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();

      // Verify switches exist and persist when toggled.
      expect(find.byKey(const ValueKey('update-dialog-background')), findsOneWidget);
      expect(find.byKey(const ValueKey('update-dialog-automatic')), findsOneWidget);

      await tester.ensureVisible(find.byKey(const ValueKey('update-dialog-automatic')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('update-dialog-automatic')));
      await tester.pumpAndSettle();
      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getBool(kUpdateAutoInstallKey), true);

      // Start download and drive progress.
      await tester.tap(find.byKey(const ValueKey('update-dialog-primary')));
      await tester.pump();
      await tester.pump();

      expect(find.byKey(const ValueKey('update-dialog-progress')), findsOneWidget);
      reportProgress?.call(10000000, 40000000);
      await tester.pump();
      expect(find.text('10.0 MB of 40.0 MB'), findsOneWidget);

      // Cancel returns to offer stage.
      await tester.tap(find.byKey(const ValueKey('update-dialog-secondary')));
      expect(activeToken?.cancelled, true);
      downloadCompleter.completeError(const UpdateCancelled());
      await tester.pumpAndSettle();

      expect(find.byKey(const ValueKey('update-dialog-primary')), findsOneWidget);
      expect(find.text('Update and restart'), findsOneWidget);
    });

    testWidgets('shows download page fallback when CannotInstall', (
      tester,
    ) async {
      Uri? openedDownload;
      final info = _sampleUpdate(withPackage: false);
      await tester.pumpWidget(
        _wrapApp(
          overrides: [
            appUpdaterProvider.overrideWithValue(_FakeAppUpdater()),
            updateDownloadOpenerProvider.overrideWithValue((uri) async {
              openedDownload = uri;
              return true;
            }),
          ],
          home: Scaffold(
            body: Builder(
              builder: (ctx) => TextButton(
                onPressed: () => showUpdateDialog(ctx, info),
                child: const Text('Open'),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();

      expect(find.byKey(const ValueKey('update-dialog-blocked')), findsOneWidget);
      expect(find.text('Open download page'), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('update-dialog-primary')));
      await tester.pumpAndSettle();
      expect(openedDownload, Uri.parse('https://recipespellbook.app/download'));
    });

    testWidgets('omits download page button for packageManager installs', (
      tester,
    ) async {
      final info = _sampleUpdate();
      await tester.pumpWidget(
        _wrapApp(
          overrides: [
            appUpdaterProvider.overrideWithValue(
              _FakeAppUpdater(
                eligibility: const CannotInstall(InstallBlock.packageManager),
              ),
            ),
          ],
          home: Scaffold(
            body: Builder(
              builder: (ctx) => TextButton(
                onPressed: () => showUpdateDialog(ctx, info),
                child: const Text('Open'),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();

      expect(find.byKey(const ValueKey('update-dialog-blocked')), findsOneWidget);
      expect(find.text('Open download page'), findsNothing);
      expect(find.text('Close'), findsOneWidget);
    });

    testWidgets('shows error state and Copy details on UpdateFailure', (
      tester,
    ) async {
      final info = _sampleUpdate();
      final fakeCheck = _FakeUpdateCheckService(UpdateAvailable(info));
      await tester.pumpWidget(
        _wrapApp(
          overrides: [
            appUpdaterProvider.overrideWithValue(_FakeAppUpdater()),
            updateCheckServiceProvider.overrideWithValue(fakeCheck),
          ],
          home: Scaffold(
            body: Builder(
              builder: (ctx) => TextButton(
                onPressed: () => showUpdateDialog(ctx, info),
                child: const Text('Open'),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const ValueKey('update-dialog-primary')));
      await tester.pumpAndSettle();

      expect(find.byKey(const ValueKey('update-dialog-error')), findsOneWidget);
      expect(find.byKey(const ValueKey('update-dialog-copy-details')), findsOneWidget);
      expect(find.text('Retry'), findsOneWidget);
    });

    testWidgets('showLastUpdateResult surfaces install failure dialog with log', (
      tester,
    ) async {
      await tester.pumpWidget(
        _wrapApp(
          home: Scaffold(
            body: Consumer(
              builder: (ctx, ref, _) => TextButton(
                onPressed: () => showLastUpdateResult(
                  ctx,
                  ref,
                  const LastUpdateNotInstalled('2.9.0', 'Setup failed: exit 5'),
                ),
                child: const Text('Notify'),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Notify'));
      await tester.pumpAndSettle();

      expect(find.byKey(const ValueKey('update-not-installed')), findsOneWidget);
      expect(find.byKey(const ValueKey('update-not-installed-copy')), findsOneWidget);
    });
  });

  group('AboutScreen updates section', () {
    testWidgets('visible on desktop non-Store and hidden on Store/mobile', (
      tester,
    ) async {
      await tester.pumpWidget(
        _wrapApp(
          overrides: [inAppUpdateSupportedProvider.overrideWithValue(true)],
          home: const AboutScreen(),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('about-updates-group')), findsOneWidget);
      expect(find.byKey(const ValueKey('about-check-updates')), findsOneWidget);
      expect(find.byKey(const ValueKey('about-update-check-enabled')), findsOneWidget);
      expect(find.byKey(const ValueKey('about-update-background')), findsOneWidget);
      expect(find.byKey(const ValueKey('about-update-auto-install')), findsOneWidget);

      await tester.pumpWidget(
        _wrapApp(
          overrides: [inAppUpdateSupportedProvider.overrideWithValue(false)],
          home: const AboutScreen(),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('about-updates-group')), findsNothing);
    });
  });

  group('DesktopTitleBar + AppShell integration & resilience', () {
    GoRouter buildRouter() {
      final shellKey = GlobalKey<NavigatorState>();
      return GoRouter(
        initialLocation: '/',
        routes: [
          ShellRoute(
            navigatorKey: shellKey,
            builder: (context, state, child) =>
                AppShell(navigatorKey: shellKey, child: child),
            routes: [
              GoRoute(
                path: '/',
                pageBuilder: (_, _) => const NoTransitionPage(
                  child: Scaffold(body: Center(child: Text('Home'))),
                ),
              ),
            ],
          ),
        ],
      );
    }

    Future<ProviderContainer> pumpDesktopShell(
      WidgetTester tester, {
      required Size size,
      Locale locale = const Locale('en'),
      ThemeData? theme,
      double textScale = 1.0,
      List<Override> extraOverrides = const [],
    }) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      final windowCalls = <String>[];
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        const MethodChannel('window_manager'),
        (call) async {
          windowCalls.add(call.method);
          return call.method == 'isMaximized' ? false : null;
        },
      );
      addTearDown(
        () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
          const MethodChannel('window_manager'),
          null,
        ),
      );

      final router = buildRouter();
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            inAppUpdateSupportedProvider.overrideWithValue(true),
            updateAutoCheckAllowedProvider.overrideWithValue(false),
            appVersionProvider.overrideWith((ref) async => '2.8.0'),
            appBuildNumberProvider.overrideWith((ref) async => 79),
            authProvider.overrideWith(_NoAuth.new),
            subscriptionProvider.overrideWith((ref) => _NoSubscription()),
            shoppingBadgeCountProvider.overrideWithValue(0),
            cookbooksProvider.overrideWith(
              (ref) => Stream.value([
                Cookbook(
                  id: 'starter',
                  name: 'My Recipes',
                  createdAt: DateTime(2026),
                  updatedAt: DateTime(2026),
                ),
              ]),
            ),
            allRecipesProvider.overrideWith((ref) => Stream.value(const [])),
            favoriteRecipesProvider.overrideWith((ref) => Stream.value(const [])),
            recentRecipesProvider.overrideWith((ref) => Stream.value(const [])),
            ...extraOverrides,
          ],
          child: MaterialApp.router(
            routerConfig: router,
            locale: locale,
            theme: theme ?? AppTheme.lightTheme(AppColorTheme.spellbook),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            builder: (context, child) => MediaQuery(
              data: MediaQuery.of(context).copyWith(
                textScaler: TextScaler.linear(textScale),
              ),
              child: ShortcutsCheatSheetHost(
                child: CommandPaletteHost(
                  child: DesktopWindowFrame(child: child!),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      return ProviderScope.containerOf(tester.element(find.byType(AppShell)));
    }

    for (final width in [1024.0, 1280.0, 1920.0]) {
      for (final locale in [const Locale('en'), const Locale('de')]) {
        testWidgets(
          'zero overflow with UpdatePill + UpdateBanner at ${width.toInt()}px (${locale.languageCode})',
          (tester) async {
            final container = await pumpDesktopShell(
              tester,
              size: Size(width, 840),
              locale: locale,
              theme: width == 1280.0
                  ? AppTheme.darkTheme(AppColorTheme.spellbook)
                  : AppTheme.lightTheme(AppColorTheme.spellbook),
            );
            final info = _sampleUpdate();
            container.read(availableUpdateProvider.notifier).set(info);
            container.read(updateBannerProvider.notifier).state = info;
            await tester.pumpAndSettle();

            expect(find.byKey(const ValueKey('update-pill')), findsOneWidget);
            expect(find.byKey(const ValueKey('update-banner')), findsOneWidget);
            expect(tester.takeException(), isNull);
          },
        );
      }
    }

    testWidgets('zero overflow at 1280px with 200% text scale (DE)', (
      tester,
    ) async {
      final container = await pumpDesktopShell(
        tester,
        size: const Size(1280, 840),
        locale: const Locale('de'),
        textScale: 2.0,
      );
      final info = _sampleUpdate();
      container.read(availableUpdateProvider.notifier).set(info);
      container.read(updateBannerProvider.notifier).state = info;
      await tester.pumpAndSettle();

      expect(find.byKey(const ValueKey('update-pill')), findsOneWidget);
      expect(find.byKey(const ValueKey('update-banner')), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets(
      'window close respects unsaved editor guard and runs QuitUpdate',
      variant: TargetPlatformVariant.only(TargetPlatform.windows),
      (tester) async {
        final container = await pumpDesktopShell(
          tester,
          size: const Size(1280, 840),
        );
        var quitApplied = false;
        QuitUpdate.apply = () async {
          quitApplied = true;
          return true;
        };

        // Guard blocks closing when user cancels discard.
        container.read(unsavedEditorGuardProvider.notifier).state =
            () async => false;
        final shellState =
            tester.state(find.byType(AppShell)) as WindowListener;
        shellState.onWindowClose();
        await tester.pumpAndSettle();
        expect(quitApplied, false);

        // Once guard allows leaving, QuitUpdate runs on window close.
        container.read(unsavedEditorGuardProvider.notifier).state =
            () async => true;
        shellState.onWindowClose();
        await tester.pumpAndSettle();
        expect(quitApplied, true);
      },
    );

    testWidgets('checkForUpdatesNow handles up-to-date, refused, and available', (
      tester,
    ) async {
      final info = _sampleUpdate();
      final upToDate = _FakeUpdateCheckService(
        const UpdateCheckUpToDate('2.8.0'),
      );
      await tester.pumpWidget(
        _wrapApp(
          overrides: [
            updateCheckServiceProvider.overrideWithValue(upToDate),
          ],
          home: Scaffold(
            body: Consumer(
              builder: (ctx, ref, _) => TextButton(
                onPressed: () => checkForUpdatesNow(ctx, ref),
                child: const Text('Check'),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Check'));
      await tester.pump();
      expect(find.text("You're up to date (v2.8.0)"), findsOneWidget);
      await tester.pump(const Duration(seconds: 4));

      final available = _FakeUpdateCheckService(UpdateAvailable(info));
      await tester.pumpWidget(
        KeyedSubtree(
          key: const ValueKey('check-available'),
          child: _wrapApp(
            overrides: [
              appUpdaterProvider.overrideWithValue(_FakeAppUpdater()),
              updateCheckServiceProvider.overrideWithValue(available),
            ],
            home: Scaffold(
              body: Consumer(
                builder: (ctx, ref, _) => TextButton(
                  onPressed: () => checkForUpdatesNow(ctx, ref),
                  child: const Text('Check'),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Check'));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('update-dialog')), findsOneWidget);

      final refused = _FakeUpdateCheckService(
        const UpdateCheckFailed(refused: true),
      );
      await tester.pumpWidget(
        KeyedSubtree(
          key: const ValueKey('check-refused'),
          child: _wrapApp(
            overrides: [
              updateCheckServiceProvider.overrideWithValue(refused),
            ],
            home: Scaffold(
              body: Consumer(
                builder: (ctx, ref, _) => TextButton(
                  onPressed: () => checkForUpdatesNow(ctx, ref),
                  child: const Text('Check'),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Check'));
      await tester.pump();
      expect(
        find.text(
          'The update could not be verified with the release signing key and was refused.',
        ),
        findsOneWidget,
      );
      await tester.pump(const Duration(seconds: 4));
    });
  });

  group('UpdateBannerNotifier 6-hour throttle', () {
    test('skips automatic check within 6 hours and checks after 6 hours', () async {
      var now = DateTime.utc(2026, 12, 31, 12, 0);
      final fakeService = _FakeUpdateCheckService(
        UpdateAvailable(_sampleUpdate()),
      );

      // Recent check 2 hours ago -> throttled.
      SharedPreferences.setMockInitialValues({
        kUpdateLastCheckMsKey:
            now.subtract(const Duration(hours: 2)).millisecondsSinceEpoch,
      });
      final c1 = ProviderContainer(
        overrides: [
          inAppUpdateSupportedProvider.overrideWithValue(true),
          updateAutoCheckAllowedProvider.overrideWithValue(true),
          updateClockProvider.overrideWithValue(() => now),
          updateCheckServiceProvider.overrideWithValue(fakeService),
        ],
      );
      addTearDown(c1.dispose);
      c1.read(updateBannerProvider);
      await Future<void>.delayed(const Duration(milliseconds: 50));
      expect(fakeService.calls, 0);

      // Last check 7 hours ago -> runs check and publishes update.
      SharedPreferences.setMockInitialValues({
        kUpdateLastCheckMsKey:
            now.subtract(const Duration(hours: 7)).millisecondsSinceEpoch,
      });
      final c2 = ProviderContainer(
        overrides: [
          inAppUpdateSupportedProvider.overrideWithValue(true),
          updateAutoCheckAllowedProvider.overrideWithValue(true),
          updateClockProvider.overrideWithValue(() => now),
          updateCheckServiceProvider.overrideWithValue(fakeService),
        ],
      );
      addTearDown(c2.dispose);
      c2.read(updateBannerProvider);
      await Future<void>.delayed(const Duration(milliseconds: 50));
      expect(fakeService.calls, 1);
      expect(c2.read(availableUpdateProvider)?.version, '2.9.0');
      expect(c2.read(updateBannerProvider)?.version, '2.9.0');
    });
  });

  group('Task 218 security, shell-close, opt-out, dialog, and l10n regressions', () {
    testWidgets(
      'openUpdateDownload rejects off-host HTTPS and userinfo-spoof URLs, falls back when empty',
      (tester) async {
        final opened = <Uri>[];
        await tester.pumpWidget(
          _wrapApp(
            overrides: [
              updateDownloadOpenerProvider.overrideWithValue((uri) async {
                opened.add(uri);
                return true;
              }),
            ],
            home: Scaffold(
              body: Consumer(
                builder: (ctx, ref, _) => Column(
                  children: [
                    TextButton(
                      onPressed: () => openUpdateDownload(
                        ctx,
                        ref,
                        'https://evil.example/RecipeSpellbook-Setup.exe',
                      ),
                      child: const Text('OffHost'),
                    ),
                    TextButton(
                      onPressed: () => openUpdateDownload(
                        ctx,
                        ref,
                        'https://recipespellbook.app@evil.example/download',
                      ),
                      child: const Text('UserInfo'),
                    ),
                    TextButton(
                      onPressed: () => openUpdateDownload(ctx, ref, ''),
                      child: const Text('Empty'),
                    ),
                    TextButton(
                      onPressed: () => openUpdateDownload(
                        ctx,
                        ref,
                        'https://recipespellbook.app/download',
                      ),
                      child: const Text('Valid'),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        // Off-host HTTPS URL rejected (never passed to opener).
        await tester.tap(find.text('OffHost'));
        await tester.pump();
        expect(opened, isEmpty);
        expect(find.text('Could not open the download page.'), findsOneWidget);
        await tester.pump(const Duration(seconds: 5));

        // Userinfo-spoof URL rejected (never passed to opener).
        await tester.tap(find.text('UserInfo'));
        await tester.pump();
        expect(opened, isEmpty);
        expect(find.text('Could not open the download page.'), findsOneWidget);
        await tester.pump(const Duration(seconds: 5));

        // Empty URL falls back to kUpdateDownloadFallback.
        await tester.tap(find.text('Empty'));
        await tester.pumpAndSettle();
        expect(opened, [Uri.parse('https://recipespellbook.app/download')]);

        // Valid allowed host URL opens cleanly.
        await tester.tap(find.text('Valid'));
        await tester.pumpAndSettle();
        expect(opened, [
          Uri.parse('https://recipespellbook.app/download'),
          Uri.parse('https://recipespellbook.app/download'),
        ]);
      },
    );

    testWidgets(
      'Store build in AppShell leaves UpdateRestart.endApp null and skips window close hooks',
      variant: TargetPlatformVariant.only(TargetPlatform.windows),
      (tester) async {
        tester.view.physicalSize = const Size(1280, 840);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.reset);

        final windowCalls = <String>[];
        tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
          const MethodChannel('window_manager'),
          (call) async {
            windowCalls.add(call.method);
            return call.method == 'isMaximized' ? false : null;
          },
        );
        addTearDown(
          () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
            const MethodChannel('window_manager'),
            null,
          ),
        );

        final shellKey = GlobalKey<NavigatorState>();
        final router = GoRouter(
          initialLocation: '/',
          routes: [
            ShellRoute(
              navigatorKey: shellKey,
              builder: (context, state, child) =>
                  AppShell(navigatorKey: shellKey, child: child),
              routes: [
                GoRoute(
                  path: '/',
                  pageBuilder: (_, _) => const NoTransitionPage(
                    child: Scaffold(body: Center(child: Text('Store Home'))),
                  ),
                ),
              ],
            ),
          ],
        );

        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              inAppUpdateSupportedProvider.overrideWithValue(false),
              updateAutoCheckAllowedProvider.overrideWithValue(false),
              appVersionProvider.overrideWith((ref) async => '2.8.0'),
              appBuildNumberProvider.overrideWith((ref) async => 79),
              authProvider.overrideWith(_NoAuth.new),
              subscriptionProvider.overrideWith((ref) => _NoSubscription()),
              shoppingBadgeCountProvider.overrideWithValue(0),
              cookbooksProvider.overrideWith((ref) => Stream.value(const [])),
              allRecipesProvider.overrideWith((ref) => Stream.value(const [])),
              favoriteRecipesProvider.overrideWith((ref) => Stream.value(const [])),
              recentRecipesProvider.overrideWith((ref) => Stream.value(const [])),
            ],
            child: MaterialApp.router(
              routerConfig: router,
              theme: AppTheme.lightTheme(AppColorTheme.spellbook),
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(UpdateRestart.endApp, isNull);
        expect(windowCalls.contains('setPreventClose'), isFalse);

        // Even if onWindowClose is invoked directly, it is a no-op on Store builds.
        var quitCalled = false;
        QuitUpdate.apply = () async {
          quitCalled = true;
          return true;
        };
        final shellState =
            tester.state(find.byType(AppShell)) as WindowListener;
        shellState.onWindowClose();
        await tester.pumpAndSettle();
        expect(quitCalled, isFalse);
        expect(windowCalls.contains('destroy'), isFalse);
      },
    );

    testWidgets(
      'AppShell isolates setPreventClose failure from destroy and prevents concurrent close/update races',
      variant: TargetPlatformVariant.only(TargetPlatform.windows),
      (tester) async {
        tester.view.physicalSize = const Size(1280, 840);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.reset);

        var destroyCalls = 0;
        tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
          const MethodChannel('window_manager'),
          (call) async {
            if (call.method == 'setPreventClose') {
              throw MissingPluginException('simulated setPreventClose error');
            }
            if (call.method == 'destroy') {
              destroyCalls++;
              return null;
            }
            return call.method == 'isMaximized' ? false : null;
          },
        );
        addTearDown(
          () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
            const MethodChannel('window_manager'),
            null,
          ),
        );

        final shellKey = GlobalKey<NavigatorState>();
        final router = GoRouter(
          initialLocation: '/',
          routes: [
            ShellRoute(
              navigatorKey: shellKey,
              builder: (context, state, child) =>
                  AppShell(navigatorKey: shellKey, child: child),
              routes: [
                GoRoute(
                  path: '/',
                  pageBuilder: (_, _) => const NoTransitionPage(
                    child: Scaffold(body: Center(child: Text('Desktop Home'))),
                  ),
                ),
              ],
            ),
          ],
        );

        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              inAppUpdateSupportedProvider.overrideWithValue(true),
              updateAutoCheckAllowedProvider.overrideWithValue(false),
              appVersionProvider.overrideWith((ref) async => '2.8.0'),
              appBuildNumberProvider.overrideWith((ref) async => 79),
              authProvider.overrideWith(_NoAuth.new),
              subscriptionProvider.overrideWith((ref) => _NoSubscription()),
              shoppingBadgeCountProvider.overrideWithValue(0),
              cookbooksProvider.overrideWith((ref) => Stream.value(const [])),
              allRecipesProvider.overrideWith((ref) => Stream.value(const [])),
              favoriteRecipesProvider.overrideWith((ref) => Stream.value(const [])),
              recentRecipesProvider.overrideWith((ref) => Stream.value(const [])),
            ],
            child: MaterialApp.router(
              routerConfig: router,
              theme: AppTheme.lightTheme(AppColorTheme.spellbook),
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(UpdateRestart.endApp, isNotNull);

        // Concurrent _endAppForUpdate blocks onWindowClose and second launch mid-UAC.
        final launchGate = Completer<void>();
        var quitCalls = 0;
        QuitUpdate.apply = () async {
          quitCalls++;
          return true;
        };

        final first = UpdateRestart.endApp!(() => launchGate.future);
        // Second concurrent call is rejected cleanly.
        final second = await UpdateRestart.endApp!(() async {});
        expect(second, isFalse);

        // Window close while installer is launching is ignored.
        final shellState =
            tester.state(find.byType(AppShell)) as WindowListener;
        shellState.onWindowClose();
        await tester.pump();
        expect(quitCalls, 0);

        // Complete launch -> destroy still runs even though setPreventClose threw.
        launchGate.complete();
        expect(await first, isTrue);
        expect(destroyCalls, 1);
      },
    );

    test(
      'cold-start persisted opt-out never starts background updater or runs applyAtQuit',
      () async {
        // Case A: background download disabled in SharedPreferences before cold start.
        SharedPreferences.setMockInitialValues({
          kUpdateBackgroundDownloadKey: false,
        });
        final spyA = _SpyBackgroundUpdater();
        final cA = ProviderContainer(
          overrides: [
            inAppUpdateSupportedProvider.overrideWithValue(true),
            backgroundUpdaterProvider.overrideWithValue(spyA),
            appVersionProvider.overrideWith((ref) async => '2.8.0'),
            appBuildNumberProvider.overrideWith((ref) async => 79),
          ],
        );
        addTearDown(cA.dispose);
        // Read synchronously BEFORE async prefs _load() completes.
        cA.read(backgroundUpdateProvider);
        await cA.read(backgroundUpdateProvider.notifier).found(_sampleUpdate());
        await QuitUpdate.run();
        await Future<void>.delayed(const Duration(milliseconds: 50));

        expect(spyA.startCalls, 0);
        expect(spyA.foundCalls, 0);
        expect(spyA.applyAtQuitCalls, 0);
        expect(spyA.turnOffCalls, greaterThanOrEqualTo(1));

        // Case B: update checks disabled in SharedPreferences before cold start.
        SharedPreferences.setMockInitialValues({
          kUpdateCheckEnabledKey: false,
        });
        final spyB = _SpyBackgroundUpdater();
        final cB = ProviderContainer(
          overrides: [
            inAppUpdateSupportedProvider.overrideWithValue(true),
            backgroundUpdaterProvider.overrideWithValue(spyB),
            appVersionProvider.overrideWith((ref) async => '2.8.0'),
            appBuildNumberProvider.overrideWith((ref) async => 79),
          ],
        );
        addTearDown(cB.dispose);
        cB.read(backgroundUpdateProvider);
        await cB.read(backgroundUpdateProvider.notifier).found(_sampleUpdate());
        await QuitUpdate.run();
        await Future<void>.delayed(const Duration(milliseconds: 50));

        expect(spyB.startCalls, 0);
        expect(spyB.foundCalls, 0);
        expect(spyB.applyAtQuitCalls, 0);
        expect(spyB.turnOffCalls, greaterThanOrEqualTo(1));
      },
    );

    testWidgets(
      'showUpdateDialog re-entry guard prevents stacking a second dialog and resets on close',
      (tester) async {
        final info = _sampleUpdate();
        late BuildContext capturedCtx;
        await tester.pumpWidget(
          _wrapApp(
            overrides: [
              appUpdaterProvider.overrideWithValue(_FakeAppUpdater()),
            ],
            home: Scaffold(
              body: Builder(
                builder: (ctx) {
                  capturedCtx = ctx;
                  return const SizedBox.shrink();
                },
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        // Call showUpdateDialog twice before closing -> only ONE dialog opens.
        final first = showUpdateDialog(capturedCtx, info);
        final second = showUpdateDialog(capturedCtx, info);
        await tester.pumpAndSettle();

        expect(find.byKey(const ValueKey('update-dialog')), findsOneWidget);
        await second; // Returned immediately due to re-entry guard.

        // Close via Later -> guard clears so a subsequent call opens cleanly.
        await tester.tap(find.byKey(const ValueKey('update-dialog-tertiary')));
        await tester.pumpAndSettle();
        await first;
        expect(find.byKey(const ValueKey('update-dialog')), findsNothing);

        final third = showUpdateDialog(capturedCtx, info);
        await tester.pumpAndSettle();
        expect(find.byKey(const ValueKey('update-dialog')), findsOneWidget);

        await tester.tap(find.byKey(const ValueKey('update-dialog-tertiary')));
        await tester.pumpAndSettle();
        await third;
      },
    );

    testWidgets(
      'UpdateDialog prompts unsaved editor guard only once when guard does not change, and recovers cleanly if prefs throw',
      (tester) async {
        final info = _sampleUpdate();
        final fakeCheck = _FakeUpdateCheckService(UpdateAvailable(info));
        var guardCalls = 0;
        var launchCalls = 0;

        final tempFile = File(
          '${Directory.systemTemp.path}${Platform.pathSeparator}rsb_test_update.bin',
        );
        final fakeUpdater = _FakeAppUpdater(
          onDownload: (_, _, _) async => tempFile,
        );
        UpdateRestart.endApp = (launch) async {
          await launch();
          launchCalls++;
          return true;
        };

        await tester.pumpWidget(
          _wrapApp(
            overrides: [
              appUpdaterProvider.overrideWithValue(fakeUpdater),
              updateCheckServiceProvider.overrideWithValue(fakeCheck),
            ],
            home: Scaffold(
              body: Builder(
                builder: (ctx) => TextButton(
                  onPressed: () => showUpdateDialog(ctx, info),
                  child: const Text('Open'),
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        final container = ProviderScope.containerOf(
          tester.element(find.text('Open')),
        );
        container.read(unsavedEditorGuardProvider.notifier).state = () async {
          guardCalls++;
          return true;
        };

        await tester.tap(find.text('Open'));
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(const ValueKey('update-dialog-primary')));
        // Dialog enters restarting stage with a spinning indicator; pump frames
        // instead of pumpAndSettle.
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 50));
        await tester.pump(const Duration(milliseconds: 50));

        // Guard was prompted ONCE (not twice back-to-back) and launch ran.
        expect(guardCalls, 1);
        expect(launchCalls, 1);

        // Close dialog so next sub-case starts clean.
        await tester.pumpWidget(const SizedBox.shrink());
        await tester.pumpAndSettle();

        // Sub-case B: if updatePrefsProvider throws, dialog enters failed stage
        // cleanly instead of getting stuck in restarting with Close disabled.
        await tester.pumpWidget(
          KeyedSubtree(
            key: const ValueKey('prefs-throw-case'),
            child: _wrapApp(
              overrides: [
                appUpdaterProvider.overrideWithValue(fakeUpdater),
                updateCheckServiceProvider.overrideWithValue(fakeCheck),
                updatePrefsProvider.overrideWithValue(
                  () => Future<SharedPreferences>.error(
                    StateError('prefs unavailable'),
                  ),
                ),
              ],
              home: Scaffold(
                body: Builder(
                  builder: (ctx) => TextButton(
                    onPressed: () => showUpdateDialog(ctx, info),
                    child: const Text('OpenPrefsFail'),
                  ),
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        await tester.tap(find.text('OpenPrefsFail'));
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(const ValueKey('update-dialog-primary')));
        await tester.pumpAndSettle();

        expect(find.byKey(const ValueKey('update-dialog-error')), findsOneWidget);
        expect(find.byKey(const ValueKey('update-dialog-close')), findsOneWidget);
        await tester.tap(find.byKey(const ValueKey('update-dialog-close')));
        await tester.pumpAndSettle();
        expect(find.byKey(const ValueKey('update-dialog')), findsNothing);
      },
    );

    testWidgets(
      'Italian updatePillMajor is distinct and German diacritics render cleanly',
      (tester) async {
        final major = _sampleUpdate(version: '3.0.0');
        await tester.pumpWidget(
          _wrapApp(
            locale: const Locale('it'),
            overrides: [appUpdaterProvider.overrideWithValue(_FakeAppUpdater())],
            home: const Scaffold(body: Center(child: UpdatePill())),
          ),
        );
        await tester.pumpAndSettle();
        final itContainer = ProviderScope.containerOf(
          tester.element(find.byType(UpdatePill)),
        );
        itContainer.read(availableUpdateProvider.notifier).set(major);
        await tester.pumpAndSettle();
        expect(
          find.text('Aggiornamento principale disponibile'),
          findsOneWidget,
        );

        await tester.pumpWidget(
          KeyedSubtree(
            key: const ValueKey('de-diacritics'),
            child: _wrapApp(
              locale: const Locale('de'),
              overrides: [appUpdaterProvider.overrideWithValue(_FakeAppUpdater())],
              home: const Scaffold(body: Center(child: UpdatePill())),
            ),
          ),
        );
        await tester.pumpAndSettle();
        final deContainer = ProviderScope.containerOf(
          tester.element(find.byType(UpdatePill)),
        );
        deContainer.read(availableUpdateProvider.notifier).set(major);
        await tester.pumpAndSettle();
        expect(find.text('Großes Update verfügbar'), findsOneWidget);
      },
    );
  });
}
