import 'package:flutter/material.dart';
import '../data/app_enums.dart';
import '../utils/platform_utils.dart';
import 'app_colors.dart';
import 'calm_page_transitions.dart';
import 'contrast.dart';

/// Builds ThemeData for any AppColorTheme in light or dark mode
class AppTheme {
  /// Swaps a warm display serif (Fraunces) onto the largest text roles —
  /// display, headline and titleLarge (which AppBar titles derive from) — while
  /// keeping every size, weight, colour and spacing from [base]. Body / label
  /// styles stay on the default sans for readability. Gives the app a branded,
  /// editorial "cookbook" feel without touching running text.
  static TextTheme _withDisplaySerif(TextTheme base) {
    // Swap only the family; keep each role's size / weight / colour / spacing.
    // The single variable TTF resolves its weight from fontWeight (wght axis).
    TextStyle? serif(TextStyle? s) => s?.copyWith(fontFamily: 'Fraunces');
    // Headings of pages, sheets and dialogs share one weight.
    TextStyle? heading(TextStyle? s) => serif(s)?.copyWith(fontWeight: FontWeight.w600, letterSpacing: -0.2);
    return base.copyWith(
      displayLarge: serif(base.displayLarge),
      displayMedium: serif(base.displayMedium),
      displaySmall: serif(base.displaySmall),
      headlineLarge: serif(base.headlineLarge),
      headlineMedium: serif(base.headlineMedium),
      headlineSmall: heading(base.headlineSmall),
      titleLarge: heading(base.titleLarge),
    );
  }
  /// Build a light ThemeData for the given app theme.
  /// Pass [customPalette] to override the default palette (for custom theme).
  static ThemeData lightTheme(AppColorTheme appTheme, {ThemePalette? customPalette}) {
    return _build(appTheme, Brightness.light, customPalette: customPalette);
  }

  /// Build a dark ThemeData for the given app theme.
  /// Pass [customPalette] to override the default palette (for custom theme).
  static ThemeData darkTheme(AppColorTheme appTheme, {ThemePalette? customPalette}) {
    return _build(appTheme, Brightness.dark, customPalette: customPalette);
  }

  /// Adapt a built [ThemeData] for the Kitchen Table desktop inset content
  /// page: lighter page surface (`desktopPage`), soft well cards
  /// (`desktopWell`), and raised inputs/menus (`desktopRaised`). Phone and
  /// tablet layouts never call this and keep their base surfaces untouched.
  static ThemeData forDesktopPage(ThemeData base) {
    final c = base.roles;
    final page = c.desktopPage;
    final well = c.desktopWell;
    final raised = c.desktopRaised;
    final desktopRoles = c.copyWith(
      surface: page,
      card: well,
      surfaceRaised: well,
      surfaceHigh: raised,
    );
    final scheme = base.colorScheme.copyWith(
      surface: page,
      surfaceContainerLowest: page,
      surfaceContainerLow: Color.lerp(page, well, 0.5)!,
      surfaceContainer: well,
      surfaceContainerHigh: well,
      surfaceContainerHighest: c.fill,
      onSurfaceVariant: desktopRoles.textSecondary,
      outline: desktopRoles.textTertiary,
    );
    return base.copyWith(
      scaffoldBackgroundColor: page,
      colorScheme: scheme,
      extensions: [desktopRoles],
      appBarTheme: base.appBarTheme.copyWith(backgroundColor: page),
      cardTheme: base.cardTheme.copyWith(color: well),
      dialogTheme: base.dialogTheme.copyWith(backgroundColor: raised),
      bottomSheetTheme: base.bottomSheetTheme.copyWith(backgroundColor: raised),
      popupMenuTheme: base.popupMenuTheme.copyWith(color: raised),
      inputDecorationTheme: base.inputDecorationTheme.copyWith(
        fillColor: raised,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: desktopRoles.outline),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: desktopRoles.outline),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: desktopRoles.focusBorder, width: 2),
        ),
      ),
      dropdownMenuTheme: DropdownMenuThemeData(
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: raised,
        ),
      ),
    );
  }

  static bool _keyboardFocus(Set<WidgetState> states) =>
      states.contains(WidgetState.focused) &&
      FocusManager.instance.highlightMode == FocusHighlightMode.traditional;

  static ThemeData _build(AppColorTheme appTheme, Brightness brightness, {ThemePalette? customPalette}) {
    // Midnight is always dark-themed
    final effectiveBrightness =
    appTheme.isAlwaysDark ? Brightness.dark : brightness;

    // Use original brightness (not effectiveBrightness) for palette selection.
    // This lets always-dark themes (Midnight) have distinct light/dark palettes
    // while still forcing Brightness.dark for the ColorScheme.
    final palette = customPalette ??
        (brightness == Brightness.dark
            ? appTheme.dark
            : appTheme.light);

    final isDark = effectiveBrightness == Brightness.dark;

    // ── Color hierarchy ──────────────────────────────────────────────
    // Dark mode:
    //   background (near-black) → scaffold, appbar, nav, ALL default surfaces
    //   surface (warm brown)    → ONLY cards, drawers, dialogs, bottom sheets
    //   This ensures every screen is consistently dark with lighter cards
    //   for modern, separated UI look.
    //
    // Light mode:
    //   background (tinted cream) → scaffold, appbar, nav
    //   surface (warm off-white)  → cards, elevated elements
    //   Both are tinted so no screen is ever plain white.
    // ─────────────────────────────────────────────────────────────────

    // The "elevated" color used for cards, drawers, sheets, dialogs
    final elevatedSurface = palette.surface;

    // surfaceContainer* hierarchy: steps from the page towards the quiet fill
    // (chips, secondary buttons), so a box never looks greyed out next to them.
    Color toFill(double t) => Color.lerp(palette.background, palette.secondaryContainer, t)!;
    final surfaceContainerLowest = palette.background;
    final surfaceContainerLow = toFill(isDark ? 0.2 : 0.12);
    final surfaceContainer = toFill(isDark ? 0.35 : 0.3);
    final surfaceContainerHigh = toFill(isDark ? 0.55 : 0.5);
    final surfaceContainerHighest = toFill(isDark ? 0.85 : 0.75);

    // Words on a button filled with the main colour, and the main colour used
    // as words, both have to be readable in every theme (custom ones too).
    final onPrimary = labelOn(palette.primary, palette.onPrimary);
    final roles = AppColors.fromRoles(
      brightness: effectiveBrightness,
      accent: palette.primary,
      onAccent: onPrimary,
      surface: palette.background,
      card: elevatedSurface,
      fill: palette.secondaryContainer,
      onSurface: palette.onSurface,
      destructive: readableOn(
        isDark ? const Color(0xFFF2857E) : const Color(0xFFB3261E),
        [palette.background, elevatedSurface],
      ),
    );
    // The box behind an error or a warning. Left out, Material fills it with
    // the error colour itself, and red words in it could not be read.
    final errorBox = Color.alphaBlend(roles.destructive.withValues(alpha: isDark ? 0.16 : 0.1), palette.background);

    // Where the keyboard is: a tint on rows, a ring on buttons. Only drawn
    // while keys are used, never after a touch.
    final focusTint = roles.accentText.withValues(alpha: 0.24);
    final focusRing = WidgetStateProperty.resolveWith<BorderSide?>(
      (states) => _keyboardFocus(states) ? BorderSide(color: roles.textPrimary, width: 2) : null,
    );
    final focusOverlay = WidgetStateProperty.resolveWith<Color?>(
      (states) => _keyboardFocus(states) ? focusTint : null,
    );
    final buttonText = (isDark ? ThemeData.dark() : ThemeData.light())
        .textTheme
        .labelLarge!
        .copyWith(fontSize: 15, fontWeight: FontWeight.w700);

    final pageTitle = buttonText.copyWith(
      fontFamily: 'Fraunces',
      fontSize: 24,
      fontWeight: FontWeight.w600,
      letterSpacing: -0.3,
      color: palette.onBackground,
    );

    final colorScheme = ColorScheme(
      brightness: effectiveBrightness,
      primary: palette.primary,
      onPrimary: onPrimary,
      primaryContainer: palette.primaryContainer,
      onPrimaryContainer: isDark
          ? palette.onSurface
          : palette.onBackground,
      secondary: palette.secondary,
      onSecondary: labelOn(palette.secondary, palette.onPrimary),
      secondaryContainer: palette.secondaryContainer,
      onSecondaryContainer: isDark
          ? palette.onSurface
          : palette.onBackground,
      tertiary: palette.accent,
      onTertiary: labelOn(palette.accent, palette.onPrimary),
      tertiaryContainer: isDark
          ? Color.lerp(palette.accent, Colors.black, 0.7)!
          : Color.lerp(palette.accent, Colors.white, 0.7)!,
      onTertiaryContainer: isDark
          ? palette.onSurface
          : palette.onBackground,
      error: roles.destructive,
      onError: labelOn(roles.destructive, Colors.white),
      errorContainer: errorBox,
      onErrorContainer: readableOn(roles.destructive, [errorBox]),

      // KEY CHANGE: surface = background-based so ALL M3 widgets default dark/tinted
      surface: isDark
          ? Color.lerp(palette.background, Colors.white, 0.02)!
          : palette.background,
      onSurface: palette.onSurface,
      onSurfaceVariant: roles.textSecondary,

      surfaceContainerHighest: surfaceContainerHighest,
      surfaceContainerHigh: surfaceContainerHigh,
      surfaceContainer: surfaceContainer,
      surfaceContainerLow: surfaceContainerLow,
      surfaceContainerLowest: surfaceContainerLowest,

      inverseSurface: isDark
          ? palette.onSurface
          : const Color(0xFF2E2E2E),
      onInverseSurface: isDark
          ? palette.surface
          : Colors.white,
      inversePrimary: isDark
          ? palette.primaryContainer
          : Color.lerp(palette.primary, Colors.white, 0.4)!,
      // Most screens use `outline` for small grey words and icons, so it has to
      // be readable. Hairlines take it with their own low alpha.
      outline: roles.textTertiary,
      outlineVariant: palette.onSurface.withValues(alpha: isDark ? 0.15 : 0.1),
      shadow: Colors.black,
      scrim: Colors.black,
    );

    // Desktop/web uses compact density for tighter spacing
    final density = (isDesktop || isWeb)
        ? VisualDensity.compact
        : VisualDensity.adaptivePlatformDensity;

    return ThemeData(
      useMaterial3: true,
      brightness: effectiveBrightness,
      colorScheme: colorScheme,
      visualDensity: density,
      focusColor: focusTint,
      pageTransitionsTheme: CalmPageTransitionsBuilder.theme,
      scaffoldBackgroundColor: palette.background,

      // Semantic roles beyond Material's ColorScheme: accent (= the one action
      // colour), derived surface tiers, text-contrast tiers, outline,
      // destructive, favorite. Custom themes get all tiers for free since they
      // pass their own palette through here.
      extensions: [roles],

      // ── Global circular back button — applies to ALL screens ──
      actionIconTheme: ActionIconThemeData(
        backButtonIconBuilder: (BuildContext context) {
          final cs = Theme.of(context).colorScheme;
          return Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: cs.surfaceContainerHighest.withValues(alpha: 0.5),
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.arrow_back_rounded,
              size: 20,
              color: cs.onSurface,
            ),
          );
        },
      ),

      // ── AppBar ──
      appBarTheme: AppBarTheme(
        backgroundColor: palette.background,
        foregroundColor: palette.onBackground,
        elevation: 0,
        centerTitle: false,
        surfaceTintColor: Colors.transparent,
        scrolledUnderElevation: 0.5,
        leadingWidth: 56,
        // Pages that pass a plain Text title match TouchPageTitle.
        titleTextStyle: pageTitle,
      ),

      // ── Cards — elevated warm color for clear separation from dark bg ──
      cardTheme: CardThemeData(
        color: elevatedSurface,
        elevation: 0,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      ),

      // ── Bottom navigation — matches scaffold ──
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: palette.background,
        indicatorColor: palette.primary.withValues(alpha: 0.15),
        surfaceTintColor: Colors.transparent,
      ),

      // ── Floating action button ──
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: palette.primary,
        foregroundColor: onPrimary,
        elevation: 2,
      ),

      // ── Chips — subtle elevated look ──
      chipTheme: ChipThemeData(
        backgroundColor: isDark ? surfaceContainerHigh : palette.secondaryContainer,
        labelStyle: TextStyle(color: palette.onSurface),
        side: BorderSide.none,
      ),

      // ── Dialogs — elevated surface ──
      dialogTheme: DialogThemeData(
        backgroundColor: elevatedSurface,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        titleTextStyle: pageTitle.copyWith(fontSize: 21, letterSpacing: -0.2, color: palette.onSurface),
      ),

      // ── Bottom sheet — elevated surface ──
      bottomSheetTheme: BottomSheetThemeData(
        constraints: const BoxConstraints(maxWidth: 640),
        backgroundColor: elevatedSurface,
        surfaceTintColor: Colors.transparent,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
      ),

      // ── Drawer — slightly lighter than background for depth ──
      drawerTheme: DrawerThemeData(
        backgroundColor: isDark
            ? Color.lerp(palette.background, Colors.white, 0.04)!
            : palette.surface,
        surfaceTintColor: Colors.transparent,
      ),

      // ── Elevated button ──
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: palette.primary,
          foregroundColor: onPrimary,
          elevation: 0,
          textStyle: buttonText,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        ).copyWith(side: focusRing),
      ),

      // ── Filled button ──
      // maximumSize prevents buttons from stretching full-width on web/desktop
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: palette.primary,
          foregroundColor: onPrimary,
          textStyle: buttonText,
          maximumSize: const Size(400, double.infinity),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        ).copyWith(side: focusRing),
      ),

      // ── Text button ──
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: roles.accentText,
        ).copyWith(side: focusRing),
      ),

      // ── Icon button ──
      iconButtonTheme: IconButtonThemeData(style: ButtonStyle(side: focusRing)),

      // ── Outlined button ──
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: roles.accentText,
          maximumSize: const Size(400, double.infinity),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        ).copyWith(
          side: WidgetStateProperty.resolveWith(
            (states) =>
                focusRing.resolve(states) ?? BorderSide(color: roles.accentText.withValues(alpha: 0.6)),
          ),
        ),
      ),

      // ── Input decoration ──
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: isDark
            ? surfaceContainerHigh
            : Color.lerp(palette.surface, Colors.black, 0.02),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: roles.outline),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: roles.outline),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: roles.focusBorder, width: 2),
        ),
      ),

      // ── List tile ──
      listTileTheme: ListTileThemeData(
        iconColor: palette.onSurface.withValues(alpha: 0.7),
        tileColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),

      // ── Divider ──
      dividerTheme: DividerThemeData(
        color: palette.onSurface.withValues(alpha: 0.08),
      ),

      // ── Snackbar ──
      snackBarTheme: SnackBarThemeData(
        backgroundColor: isDark
            ? surfaceContainerHighest
            : palette.onBackground,
        contentTextStyle: TextStyle(
          color: isDark ? palette.onSurface : palette.surface,
        ),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),

      // ── Switch ──
      checkboxTheme: CheckboxThemeData(overlayColor: focusOverlay),
      radioTheme: RadioThemeData(overlayColor: focusOverlay),
      switchTheme: SwitchThemeData(
        overlayColor: focusOverlay,
        thumbColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) return elevatedSurface;
          return roles.textTertiary;
        }),
        trackColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return roles.positive;
          }
          return palette.onSurface.withValues(alpha: 0.12);
        }),
      ),

      // ── Progress indicator ──
      progressIndicatorTheme: ProgressIndicatorThemeData(
        color: palette.primary,
        linearTrackColor: palette.primaryContainer,
      ),

      // ── Tab bar ──
      tabBarTheme: TabBarThemeData(
        labelColor: palette.onSurface,
        labelStyle: buttonText.copyWith(fontSize: 16),
        unselectedLabelColor: roles.textTertiary,
        unselectedLabelStyle:
            buttonText.copyWith(fontSize: 16, fontWeight: FontWeight.w500),
        indicatorColor: palette.primary,
        indicatorSize: TabBarIndicatorSize.tab,
        dividerColor: palette.onSurface.withValues(alpha: 0.1),
      ),

      // ── Text theme ──
      textTheme: _withDisplaySerif(
        (isDark ? ThemeData.dark() : ThemeData.light()).textTheme.apply(
          bodyColor: palette.onSurface,
          displayColor: palette.onBackground,
        ),
      ),

      // ── Icon theme ──
      iconTheme: IconThemeData(
        color: palette.onSurface.withValues(alpha: 0.8),
      ),

      // ── Popup menu — elevated ──
      popupMenuTheme: PopupMenuThemeData(
        color: elevatedSurface,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),

      // ── Dropdown menu ──
      dropdownMenuTheme: DropdownMenuThemeData(
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: isDark ? surfaceContainerHigh : palette.surface,
        ),
      ),
    );
  }
}