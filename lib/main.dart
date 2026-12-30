import 'dart:async';
import 'dart:ui';
import 'package:firebase_core/firebase_core.dart';
import 'services/notification_stub.dart' if (dart.library.io) 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_native_splash/flutter_native_splash.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart' show Intl;
import 'utils/share_handler_stub.dart' if (dart.library.io) 'package:share_handler/share_handler.dart';
import 'l10n/app_localizations.dart';
import 'utils/invite_link_parser.dart';
import 'utils/pending_deep_link.dart';
import 'utils/platform_utils.dart';
import 'utils/text_scale.dart';
import 'utils/widget_links.dart';
import 'providers/auth_provider.dart';
import 'providers/database_provider.dart';
import 'providers/pantry_cooking_provider.dart' show pantryProvider;
import 'providers/settings_provider.dart';
import 'providers/subscription_provider.dart';
import 'providers/sync_provider.dart';
import 'providers/today_provider.dart';
import 'router/link_navigation.dart';
import 'router/router.dart';
import 'ui/shell/desktop_title_bar.dart';
import 'ui/widgets/command_palette.dart';
import 'ui/widgets/shortcuts_cheat_sheet.dart';
import 'package:app_links/app_links.dart';
import 'services/auto_backup_service.dart';
import 'services/feature_gate.dart';
import 'services/ingredient_suggestion_service.dart';
import 'services/notification_service.dart';
import 'services/shared_import.dart';
import 'services/photo_cleanup.dart';
import 'services/desktop_window_service.dart';
import 'services/grocery_service.dart' show kGroceryIntegrationsEnabled;
import 'services/home_widget_service.dart';
import 'services/sync_service.dart';
import 'services/transfer_service.dart';
import 'services/waiting_shares.dart';
import 'services/collab_service.dart';
import 'services/community_cookbook_updates.dart';
import 'services/photo_path_repair.dart';
import 'services/prep_reminder_service.dart';
import 'theme/app_theme.dart';
import 'ui/screens/import/open_shared_import.dart';
import 'ui/widgets/account_switch_dialog.dart';
import 'ui/widgets/app_shortcuts.dart';

/// Scroll behaviour: touch, stylus and trackpad drag-scroll everywhere. A
/// MOUSE only drags on phones/tablets — on desktop and web a mouse drag must
/// select text and drive swipe rows / drag handles instead; the wheel and
/// trackpad do the scrolling there.
class AppScrollBehavior extends MaterialScrollBehavior {
  @override
  Set<PointerDeviceKind> get dragDevices => {
    PointerDeviceKind.touch,
    PointerDeviceKind.trackpad,
    PointerDeviceKind.stylus,
    PointerDeviceKind.invertedStylus,
    if (isMobile) PointerDeviceKind.mouse,
  };
}

Future<void> main() async {
  // Global error boundary — catch uncaught async errors
  runZonedGuarded(() async {
    WidgetsBinding widgetsBinding = WidgetsFlutterBinding.ensureInitialized();

    // Catch uncaught Flutter framework errors
    FlutterError.onError = (FlutterErrorDetails details) {
      FlutterError.presentError(details);
      debugPrint('[FlutterError] ${details.exceptionAsString()}');
    };

    try {
      if (supportsFirebaseMessaging) {
        await Firebase.initializeApp();
        FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);
      }
    } catch (e) {
      debugPrint('[Firebase] Initialization failed: $e');
    }
    if (supportsNativeSplash) {
      FlutterNativeSplash.preserve(widgetsBinding: widgetsBinding);
    }

    // Desktop window management (min size, title, restore position)
    await DesktopWindowService.initialize();

    // Preload ingredient suggestions (fire-and-forget with error handling)
    try {
      IngredientSuggestionService.instance.preload();
    } catch (e) {
      debugPrint('[Init] Ingredient preload failed: $e');
    }

    runApp(const ProviderScope(child: RecipeSpellbookApp()));
  }, (error, stack) {
    debugPrint('[Uncaught] $error\n$stack');
  });
}

class RecipeSpellbookApp extends ConsumerWidget {
  const RecipeSpellbookApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colorTheme = ref.watch(appColorThemeProvider);
    final themeMode = ref.watch(themeModeProvider);
    final languageCode = ref.watch(settingsProvider.select((s) => s.languageCode));
    final textScale = ref.watch(textScaleProvider);
    final customPalettes = ref.watch(customThemePalettesProvider);

    final Locale? locale = languageCode == 'system'
        ? null
        : Locale(languageCode);

    return _AppLifecycleManager(
      child: MaterialApp.router(
        title: 'Recipe Spellbook',
        scrollBehavior: AppScrollBehavior(),
        debugShowCheckedModeBanner: false,
        localizationsDelegates: const [
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        supportedLocales: AppLocalizations.supportedLocales,
        locale: locale,
        localeResolutionCallback: (deviceLocale, supportedLocales) {
          if (locale != null) return locale;
          if (deviceLocale != null) {
            for (final supportedLocale in supportedLocales) {
              if (supportedLocale.languageCode == deviceLocale.languageCode) {
                return supportedLocale;
              }
            }
          }
          return const Locale('en');
        },
        theme: AppTheme.lightTheme(colorTheme, customPalette: customPalettes?.light),
        darkTheme: AppTheme.darkTheme(colorTheme, customPalette: customPalettes?.dark),
        themeMode: themeMode,
        routerConfig: router,
        // ── Text scale + keyboard shortcuts ──
        builder: (context, child) {
          // Dates and times written without a locale follow the app language.
          Intl.defaultLocale = Localizations.localeOf(context).toString();

          // The app's own setting comes on top of the device's text size.
          Widget result = MediaQuery(
            data: MediaQuery.of(context).copyWith(
              textScaler: AppTextScaler(MediaQuery.textScalerOf(context), textScale),
              // Apple's "Reduce Motion" is a setting of its own.
              disableAnimations: MediaQuery.disableAnimationsOf(context) || MediaQuery.of(context).reduceMotion,
            ),
            child: TodayKeeper(child: AppShortcuts(child: child!)),
          );

          final screenWidth = MediaQuery.of(context).size.width;
          final baseTheme = Theme.of(context);

          if (isDesktop) {
            // Desktop is mouse/keyboard-first: TIGHTEN controls and rows (the
            // opposite of the tablet path). Big finger-targets on a pointer UI
            // are the #1 "stretched phone" tell.
            const denseBtnPad = EdgeInsets.symmetric(horizontal: 16, vertical: 10);
            const denseBtnMin = Size(0, 38);
            result = Theme(
              data: baseTheme.copyWith(
                filledButtonTheme: FilledButtonThemeData(
                  style: (baseTheme.filledButtonTheme.style ?? const ButtonStyle()).copyWith(
                    padding: const WidgetStatePropertyAll(denseBtnPad),
                    minimumSize: const WidgetStatePropertyAll(denseBtnMin),
                  ),
                ),
                elevatedButtonTheme: ElevatedButtonThemeData(
                  style: (baseTheme.elevatedButtonTheme.style ?? const ButtonStyle()).copyWith(
                    padding: const WidgetStatePropertyAll(denseBtnPad),
                    minimumSize: const WidgetStatePropertyAll(denseBtnMin),
                  ),
                ),
                outlinedButtonTheme: OutlinedButtonThemeData(
                  style: (baseTheme.outlinedButtonTheme.style ?? const ButtonStyle()).copyWith(
                    padding: const WidgetStatePropertyAll(denseBtnPad),
                    minimumSize: const WidgetStatePropertyAll(denseBtnMin),
                  ),
                ),
                listTileTheme: baseTheme.listTileTheme.copyWith(
                  minVerticalPadding: 4,
                  contentPadding: const EdgeInsets.symmetric(horizontal: 14),
                ),
                // Screens that still use an AppBar read like the desktop
                // PageHeader: left-aligned editorial title, same inset/height.
                appBarTheme: baseTheme.appBarTheme.copyWith(
                  centerTitle: false,
                  toolbarHeight: 64,
                  titleSpacing: 28,
                  titleTextStyle: baseTheme.textTheme.headlineSmall?.copyWith(
                    fontSize: 24,
                    fontWeight: FontWeight.w600,
                    letterSpacing: -0.3,
                    color: baseTheme.colorScheme.onSurface,
                  ),
                ),
              ),
              child: result,
            );
          } else if (screenWidth >= 600) {
            // Touch tablet (not desktop): enlarge targets for fingers.
            final tabletPadding = screenWidth >= 900
                ? const EdgeInsets.symmetric(horizontal: 32, vertical: 16)
                : const EdgeInsets.symmetric(horizontal: 28, vertical: 14);
            final tabletMinSize = screenWidth >= 900
                ? const Size(88, 52)
                : const Size(80, 48);

            result = Theme(
              data: baseTheme.copyWith(
                filledButtonTheme: FilledButtonThemeData(
                  style: (baseTheme.filledButtonTheme.style ?? const ButtonStyle()).copyWith(
                    padding: WidgetStatePropertyAll(tabletPadding),
                    minimumSize: WidgetStatePropertyAll(tabletMinSize),
                  ),
                ),
                elevatedButtonTheme: ElevatedButtonThemeData(
                  style: (baseTheme.elevatedButtonTheme.style ?? const ButtonStyle()).copyWith(
                    padding: WidgetStatePropertyAll(tabletPadding),
                    minimumSize: WidgetStatePropertyAll(tabletMinSize),
                  ),
                ),
                outlinedButtonTheme: OutlinedButtonThemeData(
                  style: (baseTheme.outlinedButtonTheme.style ?? const ButtonStyle()).copyWith(
                    padding: WidgetStatePropertyAll(tabletPadding),
                    minimumSize: WidgetStatePropertyAll(tabletMinSize),
                  ),
                ),
                listTileTheme: baseTheme.listTileTheme.copyWith(
                  minVerticalPadding: screenWidth >= 900 ? 12 : 10,
                  contentPadding: EdgeInsets.symmetric(
                    horizontal: screenWidth >= 900 ? 24 : 20,
                  ),
                ),
              ),
              child: result,
            );
          }

          // Desktop: custom window chrome (title bar). Desktop + web: the
          // command palette and keyboard-shortcuts cheat sheet overlays (their
          // ⌘/Ctrl+K and ⌘/Ctrl+/ bindings live in AppShortcuts).
          if (isDesktop) {
            result = DesktopWindowFrame(child: result);
          }
          if (!isMobile) {
            result = ShortcutsCheatSheetHost(
              child: CommandPaletteHost(child: result),
            );
          }

          return result;
        },
      ),
    );
  }
}

class _AppLifecycleManager extends ConsumerStatefulWidget {
  final Widget child;
  const _AppLifecycleManager({required this.child});

  @override
  ConsumerState<_AppLifecycleManager> createState() => _AppLifecycleManagerState();
}

class _AppLifecycleManagerState extends ConsumerState<_AppLifecycleManager>
    with WidgetsBindingObserver {
  bool _initialized = false;
  Timer? _backupTimer;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    // Delay to avoid modifying providers during widget tree build
    WidgetsBinding.instance.addPostFrameCallback((_) => _initServices());
    // The home screen widgets and the Android notification channel use the
    // app's language: update them when it changes (or is first loaded).
    ref.listenManual(
      settingsProvider.select((s) => s.languageCode),
      (_, languageCode) {
        HomeWidgetService.instance.scheduleRefresh();
        if (supportsFirebaseMessaging) {
          NotificationService.instance.localizeChannels(languageCode);
        }
        // Prep reminders are written in the app's language too.
        PrepReminderService.instance.scheduleRefresh();
      },
    );
  }

  Future<void> _initServices() async {
    // 0. Start listening for deep links FIRST. A cold-start link is captured
    //    while the splash still owns navigation and handed to it, instead of
    //    waiting behind auth + RevenueCat init (which can outlast the splash).
    _initDeepLinks();
    _initShareHandler();

    // 1. Wire services to database
    ref.read(authProvider.notifier).askAboutLibrary = (user, recipes) async {
      final context = rootNavigatorKey.currentContext;
      return context == null ? null : askWhoseRecipes(context, user, recipes);
    };
    final db = ref.read(databaseProvider);
    try {
      SyncService.instance.setDatabase(db);
      TransferService.instance.setDatabase(db);
      CollabService.instance.setDatabase(db);
      CollabService.instance.load();
      // Photos saved before an iOS update point into the old app folder:
      // point them at the same files in the current one. Not awaited.
      PhotoPathRepair.run(db).catchError((Object e) {
        debugPrint('[PhotoPathRepair] failed: $e');
        return 0;
      });
      // Home screen widgets: first snapshot now, then whenever meals or the
      // shopping list change. Not awaited: the widgets can wait for auth.
      if (HomeWidgetService.isSupported) {
        HomeWidgetService.instance.start(
          db,
          languageCode: () => ref.read(settingsProvider).languageCode,
        );
      }
    } catch (e) {
      debugPrint('[Init] Wiring services failed: $e');
    }

    // 2. Restore auth session (must be first: it decides the signed-in state).
    //    It settles on signed out when the keychain cannot be read; a failure
    //    here must still let every later step run.
    try {
      await ref.read(authProvider.notifier).initialize();
    } catch (e) {
      debugPrint('[Init] Auth restore failed: $e');
    }

    // 3. Remove splash screen — show the app while the rest loads in background.
    // Unguarded: on web this removes the static HTML splash overlay from
    // index.html (which otherwise covers the app until home_screen builds);
    // on mobile/desktop it dismisses the native splash. Safe everywhere.
    FlutterNativeSplash.remove();

    _initialized = true;

    // 4. Initialize subscription + notifications (must complete before auto-sync
    //    so subscription tier is known — otherwise sync sees "free" and bails).
    await _initBackground();

    // 5. Auto-sync on launch if eligible (after subscription is resolved)
    ref.read(syncProvider.notifier).autoSync();
    // A backup that is due waits until the app has settled.
    _backupTimer = Timer(const Duration(seconds: 20), () {
      _backUpIfDue();
      if (mounted) PhotoCleanup.run(ref.read(databaseProvider));
    });

    // 6. Auto-cleanup trashed recipes older than 30 days. With Cloud Sync the
    //    sync does it, once it has heard from the other devices.
    if (!(ref.read(authProvider).isSignedIn && ref.read(subscriptionProvider).tier.hasCloudSync)) {
      ref.read(recipeDaoProvider).cleanupOldDeletedRecipes().catchError((e) {
        debugPrint('[Init] Trash cleanup failed: $e');
      });
    }

    // Another library was opened (LibrarySwitcher wires the sync services).
    ref.listenManual(databaseProvider, (_, next) {
      if (HomeWidgetService.isSupported) {
        HomeWidgetService.instance.start(next, languageCode: () => ref.read(settingsProvider).languageCode);
      }
      if (PrepReminderService.isSupported) {
        PrepReminderService.instance
            .start(next, languageCode: () => ref.read(settingsProvider).languageCode)
            .catchError((Object e) => debugPrint('[PrepReminders] start failed: $e'));
      }
      // Pages of the old library must not stay open.
      router.go('/');
    });

    // 7. Have the creators of downloaded Community cookbooks changed them?
    //    At most once a day; one request for all of them.
    CommunityCookbookUpdates(db).checkAll().catchError((Object e) {
      debugPrint('[Init] Community update check failed: $e');
      return null;
    });
  }

  // ── Deep-link handling (share / invite links) ──────────────────────
  //  app_links is the ONLY link handler: Flutter's built-in deep linking is
  //  turned off (AndroidManifest.xml flutter_deeplinking_enabled, Info.plist
  //  FlutterDeepLinkingEnabled). With both on, go_router also got every link,
  //  matched only its path (recipespellbook://s/X → "/X" → Page Not Found)
  //  and cold-start links opened twice.
  //  Every link shape is parsed by InviteLinkParser (utils/invite_link_parser.dart):
  //    /s/<code> share links, recipespellbook://import?code=, community links,
  //    /family/join/<code> family invites, recipespellbook://clip links
  //    from the browser extension (web_clipper/), which open ClipImportScreen,
  //    and home screen widget taps (recipespellbook://recipe/<id>, ://shopping,
  //    ://planner), parsed by WidgetLinks (utils/widget_links.dart).
  //  The iOS share extension opens recipespellbook://shared/<id>: WaitingShares.
  StreamSubscription<Uri>? _deepLinkSub;
  String? _lastDeepLink;
  DateTime? _lastDeepLinkAt;

  void _initDeepLinks() {
    // On web the browser URL already drives go_router; app_links would hand
    // the same URL back and open the page a second time.
    if (kIsWeb) return;
    try {
      // app_links (≥6) replays the launch link on this stream when the first
      // listener attaches, so there's no separate getInitialLink() call —
      // that would handle a cold-start link twice.
      _deepLinkSub = AppLinks().uriLinkStream.listen(
        _handleDeepLink,
        onError: (Object e) => debugPrint('[DeepLink] stream error: $e'),
      );
    } catch (e) {
      debugPrint('[DeepLink] init failed: $e');
    }
  }

  void _handleDeepLink(Uri uri) {
    // The same link can arrive twice in quick succession (e.g. iOS app +
    // scene callbacks); only act on it once.
    final now = DateTime.now();
    final key = uri.toString();
    if (key == _lastDeepLink &&
        _lastDeepLinkAt != null &&
        now.difference(_lastDeepLinkAt!) < const Duration(seconds: 3)) {
      return;
    }
    _lastDeepLink = key;
    _lastDeepLinkAt = now;

    if (uri.scheme == InviteLinkParser.customScheme && uri.host == WaitingShares.linkHost) {
      if (uri.pathSegments.isNotEmpty) unawaited(_waitingShares.opened(uri.pathSegments.first));
      return;
    }
    final target = _routeForDeepLink(uri);
    if (target == null) {
      debugPrint('[DeepLink] ignored $uri');
      return;
    }
    _navigateToLinkTarget(target);
  }

  /// In-app route for a link, or null when it isn't one of ours.
  String? _routeForDeepLink(Uri uri) {
    // Kroger OAuth redirect (grocery integration). Flutter's deep linking used
    // to be the only thing that could route this (and it dropped the host).
    if (kGroceryIntegrationsEnabled &&
        uri.scheme == InviteLinkParser.customScheme &&
        uri.host == 'kroger-callback') {
      return Uri(
        path: '/kroger-callback',
        queryParameters: uri.queryParameters.isEmpty ? null : uri.queryParameters,
      ).toString();
    }
    return WidgetLinks.routeFor(uri) ?? InviteLinkParser.parseUri(uri)?.route;
  }

  // On cold start the splash navigates Home when its intro finishes, which
  // would clobber a push here: openLinkTarget hands it the target while it
  // owns navigation. Notification taps go the same way.
  void _navigateToLinkTarget(String target) => openLinkTarget(target);

  /// Initialize subscription + notifications in background (non-blocking).
  /// These don't need to complete before the user sees the app.
  Future<void> _initBackground() async {
    try {
      final futures = <Future>[
        ref.read(subscriptionProvider.notifier).initialize(),
      ];
      if (supportsFirebaseMessaging) {
        // Prep reminders schedule through the local notifications set up
        // here, so they start once it is done (also when push failed).
        futures.add(NotificationService.instance.initialize().whenComplete(_startPrepReminders));
      }
      await Future.wait(futures);
    } catch (e) {
      debugPrint('[Init] Background init error: $e');
    }
  }

  /// The evening-before reminders to thaw, soak or marinate for planned
  /// meals (phones only). Rescheduled on every change to the pantry; the
  /// service watches meal plans and recipes itself.
  void _startPrepReminders() {
    if (!PrepReminderService.isSupported) return;
    try {
      ref.listenManual(pantryProvider, (_, _) => PrepReminderService.instance.scheduleRefresh());
      PrepReminderService.instance
          .start(ref.read(databaseProvider), languageCode: () => ref.read(settingsProvider).languageCode)
          .catchError((Object e) => debugPrint('[PrepReminders] start failed: $e'));
    } catch (e) {
      debugPrint('[PrepReminders] start failed: $e');
    }
  }

  StreamSubscription<SharedMedia>? _shareMediaSub;
  late final _waitingShares = WaitingShares(_openShared);
  SharedImport? _lastShared;
  DateTime? _lastSharedAt;

  // ── Share intent handling ──────────────────────────────────────────
  void _initShareHandler() {
    if (!supportsShareHandler) return;
    final handler = ShareHandlerPlatform.instance;

    // The app was running and something is shared to it.
    _shareMediaSub = handler.sharedMediaStream.listen(
      _handleSharedMedia,
      onError: (Object e) => debugPrint('[Share] stream error: $e'),
    );

    // The app was opened by the share. Taken once: it must not come back
    // when the screen is built again.
    handler.getInitialSharedMedia().then((media) {
      if (media == null) return null;
      _handleSharedMedia(media);
      return handler.resetInitialSharedMedia();
    }).catchError((Object e) {
      debugPrint('[Share] could not read what was shared: $e');
    });
    unawaited(_waitingShares.look());
  }

  /// Imports what was shared, the way the Add a recipe sheet does, once the
  /// splash screen is gone.
  void _handleSharedMedia(SharedMedia media) {
    final shared = SharedImport(
      text: media.content,
      paths: [
        for (final attachment in media.attachments ?? const <SharedAttachment?>[])
          if (attachment != null) attachment.path,
      ],
    );
    if (shared.isEmpty) return;
    // One share can arrive both ways.
    final now = DateTime.now();
    final last = _lastSharedAt;
    if (shared == _lastShared && last != null && now.difference(last) < const Duration(seconds: 3)) return;
    _lastShared = shared;
    _lastSharedAt = now;
    _openShared(shared);
  }

  void _openShared(SharedImport shared, [VoidCallback? opened]) {
    afterSplash(() {
      final context = rootNavigatorKey.currentState?.overlay?.context;
      if (!mounted || context == null) return;
      unawaited(openSharedImport(context, ref.read, shared));
      opened?.call();
    });
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed && _initialized) {
      // Auto-sync when app comes back to foreground
      ref.read(syncProvider.notifier).autoSync();
      _backUpIfDue();
    }
    // Home screen widgets: catch a new day on resume, and leave them current
    // (e.g. a different shopping list picked) as the app goes to the
    // background, where they are about to be seen.
    if (state == AppLifecycleState.resumed || state == AppLifecycleState.paused) {
      HomeWidgetService.instance.refresh();
    }
    if (state == AppLifecycleState.resumed) unawaited(_waitingShares.look());
    // A new day moves the two weeks of prep reminders along.
    if (state == AppLifecycleState.resumed) PrepReminderService.instance.scheduleRefresh();
  }

  void _backUpIfDue() {
    if (!mounted) return;
    AutoBackupService.instance.runIfDue(ref.read(databaseProvider),
        unlocked: ref.read(subscriptionProvider).hasFeature(GatedFeature.backups));
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _backupTimer?.cancel();
    _deepLinkSub?.cancel();
    _shareMediaSub?.cancel();
    HomeWidgetService.instance.stop();
    PrepReminderService.instance.stop();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}