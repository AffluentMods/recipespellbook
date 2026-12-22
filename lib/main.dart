import 'dart:async';
import 'dart:ui';
import 'package:firebase_core/firebase_core.dart';
import 'services/notification_stub.dart' if (dart.library.io) 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_native_splash/flutter_native_splash.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'utils/share_handler_stub.dart' if (dart.library.io) 'package:share_handler/share_handler.dart';
import 'l10n/app_localizations.dart';
import 'utils/invite_link_parser.dart';
import 'utils/platform_utils.dart';
import 'utils/widget_links.dart';
import 'providers/auth_provider.dart';
import 'providers/cookbook_provider.dart';
import 'providers/database_provider.dart';
import 'providers/pantry_cooking_provider.dart' show pantryProvider;
import 'providers/settings_provider.dart';
import 'providers/subscription_provider.dart';
import 'providers/sync_provider.dart';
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
import 'services/ocr_service.dart';
import 'services/photo_cleanup.dart';
import 'services/recipe_import_engine.dart';
import 'services/video_recipe_import.dart';
import 'services/desktop_window_service.dart';
import 'services/grocery_service.dart' show kGroceryIntegrationsEnabled;
import 'services/home_widget_service.dart';
import 'services/sync_service.dart';
import 'services/transfer_service.dart';
import 'services/collab_service.dart';
import 'services/community_cookbook_updates.dart';
import 'services/photo_path_repair.dart';
import 'services/prep_reminder_service.dart';
import 'theme/app_theme.dart';
import 'ui/screens/import/import_preview_screen.dart';
import 'ui/screens/import/video_import_ui.dart';
import 'ui/widgets/account_switch_dialog.dart';
import 'ui/widgets/app_shortcuts.dart';
import 'ui/widgets/new_recipe_dialog.dart' show friendlyImportError;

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
          Widget result = MediaQuery(
            data: MediaQuery.of(context).copyWith(
              textScaler: TextScaler.linear(textScale),
            ),
            child: AppShortcuts(child: child!),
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
            result = Column(
              children: [
                const DesktopTitleBar(),
                Expanded(child: result),
              ],
            );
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

    // 7. Wire up share intent handling
    _initShareHandler();

    // 8. Have the creators of downloaded Community cookbooks changed them?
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

  // ── Share intent handling ──────────────────────────────────────────
  void _initShareHandler() {
    if (!supportsShareHandler) return;
    final handler = ShareHandlerPlatform.instance;

    // Cold start — app was launched via share
    handler.getInitialSharedMedia().then((SharedMedia? media) {
      if (mounted && media != null) _handleSharedMedia(media);
    });

    // Warm start — app already running, user shares to it
    _shareMediaSub = handler.sharedMediaStream.listen((SharedMedia media) {
      if (mounted) _handleSharedMedia(media);
    });
  }

  void _handleSharedMedia(SharedMedia media) {
    // 1. Check for shared images (photos of recipes)
    if (media.attachments != null && media.attachments!.isNotEmpty) {
      final imagePaths = <String>[];
      for (final a in media.attachments!) {
        if (a != null && _isImagePath(a.path)) {
          imagePaths.add(a.path);
        }
      }
      if (imagePaths.isNotEmpty) {
        _importFromSharedImages(imagePaths);
        return;
      }
    }

    // 2. Check for shared text/URL
    final content = media.content?.trim();
    if (content != null && content.isNotEmpty) {
      // Our own share / invite links (e.g. a list invite shared to the app
      // from a chat) open the matching screen instead of being scraped as a
      // recipe page. Bare codes (route == null) fall through to text import.
      final inviteRoute = InviteLinkParser.parseText(content)?.route;
      if (inviteRoute != null) {
        _navigateToLinkTarget(inviteRoute);
        return;
      }

      final url = _extractUrl(content);
      if (url != null) {
        _importFromSharedUrl(url);
        return;
      }

      // Non-URL text — try to parse as a recipe
      _importFromSharedText(content);
    }
  }

  bool _isImagePath(String path) {
    final lower = path.toLowerCase();
    return lower.endsWith('.jpg') || lower.endsWith('.jpeg') ||
           lower.endsWith('.png') || lower.endsWith('.heic') ||
           lower.endsWith('.webp') || lower.endsWith('.bmp');
  }

  /// Process shared images through OCR and navigate to preview.
  Future<void> _importFromSharedImages(List<String> imagePaths) async {
    final nav = rootNavigatorKey.currentState;
    if (nav == null) return;

    final cookbookAsync = ref.read(selectedCookbookProvider);
    final cookbookId = cookbookAsync.valueOrNull?.id ?? 'starter';
    final l10n = AppLocalizations.of(nav.context)!;

    // Show loading overlay
    showDialog(
      context: nav.context,
      barrierDismissible: false,
      builder: (_) => PopScope(
        canPop: false,
        child: Center(
          child: Card(
            margin: const EdgeInsets.all(32),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const CircularProgressIndicator(),
                  const SizedBox(height: 16),
                  Text(l10n.importingRecipe, style: const TextStyle(fontWeight: FontWeight.w500)),
                ],
              ),
            ),
          ),
        ),
      ),
    );

    try {
      final ocrResult = await OcrService.instance.processMultipleImages(imagePaths);

      // Dismiss loading
      if (nav.canPop()) nav.pop();

      if (ocrResult.isEmpty) {
        final ctx = nav.context;
        if (ctx.mounted) {
          ScaffoldMessenger.of(ctx).showSnackBar(
            SnackBar(
              content: Text(l10n.scanNoTextImage),
              backgroundColor: Colors.orange,
            ),
          );
        }
        return;
      }

      final recipe = RecipeImportEngine.parseOcrText(ocrResult.text);
      recipe.parseConfidence = ocrResult.confidence;
      recipe.rawOcrText = ocrResult.text;

      nav.push(
        MaterialPageRoute(
          fullscreenDialog: true,
          builder: (_) => ImportPreviewScreen(
            recipes: [recipe],
            cookbookId: cookbookId,
            sourceText: ocrResult.text,
          ),
        ),
      );
    } catch (e) {
      if (nav.canPop()) nav.pop();
      final ctx = nav.context;
      if (ctx.mounted) {
        ScaffoldMessenger.of(ctx).showSnackBar(
          SnackBar(
            content: Text(l10n.failedToImport(e.toString().replaceFirst("Exception: ", ""))),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  /// Process shared text as a recipe and navigate to preview.
  Future<void> _importFromSharedText(String text) async {
    final nav = rootNavigatorKey.currentState;
    if (nav == null) return;

    final cookbookAsync = ref.read(selectedCookbookProvider);
    final cookbookId = cookbookAsync.valueOrNull?.id ?? 'starter';

    final recipe = RecipeImportEngine.parseFromText(text);

    // Only proceed if we found something useful
    if (recipe.ingredients.isEmpty && recipe.instructions.isEmpty && recipe.title == 'Untitled Recipe') {
      return; // Not a recipe, ignore
    }

    nav.push(
      MaterialPageRoute(
        fullscreenDialog: true,
        builder: (_) => ImportPreviewScreen(
          recipes: [recipe],
          cookbookId: cookbookId,
          sourceText: text,
        ),
      ),
    );
  }

  /// Parses a shared URL and navigates directly to ImportPreviewScreen.
  Future<void> _importFromSharedUrl(String url) async {
    final nav = rootNavigatorKey.currentState;
    if (nav == null) return;

    // Ensure https prefix
    String finalUrl = url;
    if (!url.startsWith('http://') && !url.startsWith('https://')) {
      finalUrl = 'https://$url';
    }

    // Get the active cookbook ID
    final cookbookAsync = ref.read(selectedCookbookProvider);
    final cookbookId = cookbookAsync.valueOrNull?.id ?? 'starter';

    // Show a loading overlay
    final l10n = AppLocalizations.of(nav.context)!;
    showDialog(
      context: nav.context,
      barrierDismissible: false,
      builder: (_) => PopScope(
        canPop: false,
        child: Center(
          child: Card(
            margin: const EdgeInsets.all(32),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const CircularProgressIndicator(),
                  const SizedBox(height: 16),
                  Text(l10n.importingRecipe, style: const TextStyle(fontWeight: FontWeight.w500))
                ],
              ),
            ),
          ),
        ),
      ),
    );

    // A cooking video shared from YouTube, TikTok or Instagram: the recipe is
    // in the text that comes with it.
    final video = VideoLink.parse(finalUrl);
    if (video != null && await _importSharedVideo(nav, video, cookbookId, l10n)) return;

    try {
      final recipe = await RecipeImportEngine.parseFromUrl(finalUrl);

      // Dismiss loading dialog
      if (nav.canPop()) nav.pop();

      // Navigate to preview screen
      nav.push(
        MaterialPageRoute(
          fullscreenDialog: true,
          builder: (_) => ImportPreviewScreen(
            recipes: [recipe],
            cookbookId: cookbookId,
            sourceUrl: finalUrl,
          ),
        ),
      );
    } catch (e) {
      // Dismiss loading dialog
      if (nav.canPop()) nav.pop();

      // Show error snackbar: why, in the user's language.
      final ctx = nav.context;
      if (ctx.mounted) {
        ScaffoldMessenger.of(ctx).showSnackBar(
          SnackBar(
            content: Text(friendlyImportError(e, l10n)),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  /// Reads the recipe of a shared video link and opens the preview, or
  /// offers the AI import when the video's text holds no recipe the text
  /// importer can find. The loading dialog is up when this is called, and
  /// closed here. Returns false, with the dialog still up, for a short link
  /// that turned out not to lead to a video: that is read as any page.
  Future<bool> _importSharedVideo(
    NavigatorState nav,
    VideoLink video,
    String cookbookId,
    AppLocalizations l10n,
  ) async {
    VideoImportResult? result;
    String? failure;
    try {
      result = await VideoRecipeImporter().import(video);
    } on VideoImportException catch (e) {
      if (e.failure == VideoImportFailure.notAVideo) return false;
      failure = videoImportErrorMessage(l10n, e);
    } catch (e) {
      debugPrint('[Import] Shared video import failed: $e');
      failure = l10n.videoImportUnreadable;
    }
    // The loading dialog.
    if (nav.canPop()) nav.pop();

    final found = result;
    final recipe = found?.recipe;
    if (found != null && recipe != null) {
      nav.push(
        MaterialPageRoute(
          fullscreenDialog: true,
          builder: (_) => ImportPreviewScreen(
            recipes: [recipe],
            cookbookId: cookbookId,
            sourceUrl: found.video.link.url,
            videoTextSource: found.source,
          ),
        ),
      );
      return true;
    }
    final ctx = nav.context;
    if (found != null && found.hasTextForAi) {
      if (ctx.mounted && await askForVideoAiImport(ctx)) nav.push(videoAiImportRoute(found, cookbookId));
      return true;
    }
    if (ctx.mounted) {
      ScaffoldMessenger.of(ctx).showSnackBar(
        SnackBar(
          content: Text(failure ?? l10n.videoImportNoRecipe),
          backgroundColor: Colors.red,
        ),
      );
    }
    return true;
  }

  /// Extracts the first URL from shared text.
  /// Handles cases like "Check out this recipe! https://example.com/recipe"
  String? _extractUrl(String text) {
    final urlPattern = RegExp(
      r'https?://[^\s<>"{}|\\^`\[\]]+',
      caseSensitive: false,
    );
    final match = urlPattern.firstMatch(text);
    return match?.group(0);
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