import 'package:flutter/material.dart';

import 'contrast.dart';

/// Shift a colour's lightness: lighten in dark mode, darken in light mode.
/// Used to derive the raised/high surface tiers from a single base surface so
/// every theme (including the user-built custom theme) gets consistent tiers.
Color _shiftLightness(Color c, Brightness brightness, double amount) {
  final hsl = HSLColor.fromColor(c);
  final l = brightness == Brightness.dark
      ? (hsl.lightness + amount).clamp(0.0, 1.0)
      : (hsl.lightness - amount).clamp(0.0, 1.0);
  return hsl.withLightness(l).toColor();
}

/// Semantic colour roles beyond Material's [ColorScheme]. Widgets read these
/// through `context.appColors` and MUST NOT hardcode colours.
///
/// Design intent:
///  - [accent] has exactly one meaning: primary action / selected state.
///  - surfaces are a three-tier system derived from one base surface.
///  - text is three contrast tiers derived from one on-surface colour.
///  - [favorite] is a fixed red across every theme (incl. custom).
@immutable
class AppColors extends ThemeExtension<AppColors> {
  /// Primary action / selected state. The ONLY role that should be a solid
  /// accent fill or accent border.
  final Color accent;
  final Color onAccent;

  /// The accent when it is WORDS or a small icon on the page: links, text
  /// buttons, the selected tab. Same hue as [accent], moved until it reads at
  /// 4.5:1 on both the page and a card. Never use it as a fill.
  final Color accentText;

  /// "On" and "done": switches, ticks. Kept apart from [accent] so orange (or
  /// whatever the theme uses) only ever means the main action or the selection.
  final Color positive;

  /// Page background.
  final Color surface;

  /// A soft card on the page: no outline, no shadow.
  final Color card;

  /// Quiet fill: chips, secondary buttons, empty photo slots.
  final Color fill;

  /// Grouping containers (cards, sections) — a step up from [surface].
  final Color surfaceRaised;

  /// Interactive elements / inputs — a further step up.
  final Color surfaceHigh;

  /// 100% text.
  final Color textPrimary;

  /// Secondary text, section labels. Always readable (at least 4.5:1).
  final Color textSecondary;

  /// Metadata, captions, decorative icons. Always readable (at least 4.5:1).
  final Color textTertiary;

  /// Border for INTERACTIVE elements only (inputs, outlined buttons).
  final Color outline;

  /// Destructive actions (delete).
  final Color destructive;

  /// Fixed red for the favorited heart in EVERY theme, incl. the custom theme.
  /// Intentionally NOT exposed in the custom theme builder.
  final Color favorite;

  const AppColors({
    required this.accent,
    required this.onAccent,
    required this.accentText,
    required this.positive,
    required this.surface,
    required this.card,
    required this.fill,
    required this.surfaceRaised,
    required this.surfaceHigh,
    required this.textPrimary,
    required this.textSecondary,
    required this.textTertiary,
    required this.outline,
    required this.destructive,
    required this.favorite,
  });

  /// Build the full role set from a few authored inputs, deriving surface tiers
  /// and text tiers so no theme hand-authors them.
  factory AppColors.fromRoles({
    required Brightness brightness,
    required Color accent,
    required Color onAccent,
    required Color surface,
    required Color onSurface,
    required Color destructive,
    Color? card,
    Color? fill,
  }) {
    final grounds = [surface, ?card, ?fill];
    final muted = mutedText(onSurface, grounds);
    return AppColors(
      accent: accent,
      onAccent: onAccent,
      accentText: readableOn(accent, [
        ...grounds,
        // Selected rows and pills are tinted with the accent itself.
        Color.lerp(surface, accent, 0.14)!,
      ]),
      positive: readableOn(
        brightness == Brightness.dark
            ? const Color(0xFFA5C49A)
            : const Color(0xFF4E6B45),
        grounds,
      ),
      surface: surface,
      card: card ?? surface,
      fill: fill ?? _shiftLightness(surface, brightness, 0.05),
      surfaceRaised: _shiftLightness(surface, brightness, 0.05),
      surfaceHigh: _shiftLightness(surface, brightness, 0.10),
      textPrimary: onSurface,
      textSecondary: mutedText(onSurface, grounds, strength: 0.8),
      textTertiary: muted,
      outline: mutedText(onSurface, grounds, strength: 0.4, target: 3),
      destructive: destructive,
      favorite: brightness == Brightness.dark
          ? const Color(0xFFE53935)
          : const Color(0xFFD32F2F),
    );
  }

  /// The edge of a text field being typed in: the accent, moved until it stands
  /// out (3:1) from the page, a card and the field's own fill.
  Color get focusBorder => readableOn(accent, [surface, card, fill], target: 3);

  /// A colour that means something of its own (a macro, a warning, a match) as
  /// words or a small icon: the same hue, moved until it reads on the page, on
  /// a card and on a light tint of itself.
  Color readable(Color color) => readableOn(color, [
    for (final ground in [surface, card]) ...[
      ground,
      Color.lerp(ground, color, 0.15)!,
    ],
  ]);

  /// Sensible fallback used only when the extension isn't found on the theme.
  static AppColors of(Brightness brightness) {
    final dark = brightness == Brightness.dark;
    return AppColors.fromRoles(
      brightness: brightness,
      accent: dark ? const Color(0xFFEA943A) : const Color(0xFFD4782A),
      onAccent: const Color(0xFF1A1208),
      surface: dark ? const Color(0xFF1A140E) : const Color(0xFFFCEEDE),
      onSurface: dark ? const Color(0xFFF0E7DC) : const Color(0xFF3A2E24),
      destructive: dark ? const Color(0xFFCF6679) : const Color(0xFFB00020),
    );
  }

  @override
  AppColors copyWith({
    Color? accent,
    Color? onAccent,
    Color? accentText,
    Color? positive,
    Color? surface,
    Color? card,
    Color? fill,
    Color? surfaceRaised,
    Color? surfaceHigh,
    Color? textPrimary,
    Color? textSecondary,
    Color? textTertiary,
    Color? outline,
    Color? destructive,
    Color? favorite,
  }) {
    return AppColors(
      accent: accent ?? this.accent,
      onAccent: onAccent ?? this.onAccent,
      accentText: accentText ?? this.accentText,
      positive: positive ?? this.positive,
      surface: surface ?? this.surface,
      card: card ?? this.card,
      fill: fill ?? this.fill,
      surfaceRaised: surfaceRaised ?? this.surfaceRaised,
      surfaceHigh: surfaceHigh ?? this.surfaceHigh,
      textPrimary: textPrimary ?? this.textPrimary,
      textSecondary: textSecondary ?? this.textSecondary,
      textTertiary: textTertiary ?? this.textTertiary,
      outline: outline ?? this.outline,
      destructive: destructive ?? this.destructive,
      favorite: favorite ?? this.favorite,
    );
  }

  @override
  AppColors lerp(ThemeExtension<AppColors>? other, double t) {
    if (other is! AppColors) return this;
    Color l(Color a, Color b) => Color.lerp(a, b, t)!;
    return AppColors(
      accent: l(accent, other.accent),
      onAccent: l(onAccent, other.onAccent),
      accentText: l(accentText, other.accentText),
      positive: l(positive, other.positive),
      surface: l(surface, other.surface),
      card: l(card, other.card),
      fill: l(fill, other.fill),
      surfaceRaised: l(surfaceRaised, other.surfaceRaised),
      surfaceHigh: l(surfaceHigh, other.surfaceHigh),
      textPrimary: l(textPrimary, other.textPrimary),
      textSecondary: l(textSecondary, other.textSecondary),
      textTertiary: l(textTertiary, other.textTertiary),
      outline: l(outline, other.outline),
      destructive: l(destructive, other.destructive),
      favorite: l(favorite, other.favorite),
    );
  }
}

/// Convenient access to the app's semantic roles: `context.appColors.accent`.
extension AppColorsContext on BuildContext {
  AppColors get appColors =>
      Theme.of(this).extension<AppColors>() ??
      AppColors.of(Theme.of(this).brightness);
}

/// Same roles from a [ThemeData] already in hand: `theme.accentText`.
extension AppColorsTheme on ThemeData {
  AppColors get roles => extension<AppColors>() ?? AppColors.of(brightness);
  Color get accentText => roles.accentText;

  /// See [AppColors.readable].
  Color readable(Color color) => roles.readable(color);
}
