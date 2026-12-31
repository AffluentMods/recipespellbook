import 'package:flutter/material.dart';

import 'app_colors.dart';
import 'contrast.dart';

/// Kitchen Table accessible meal-type colors (deeper tones so small white/cream
/// text meets WCAG AA 4.5:1+ in both light and dark modes).
abstract final class MealPalette {
  static const Color breakfastLight = Color(0xFF8A5B00);
  static const Color lunchLight = Color(0xFF0B6F67);
  static const Color dinnerLight = Color(0xFFA8431F);
  static const Color snackLight = Color(0xFF235B94);
  static const Color appetizerLight = Color(0xFF396D2E);
  static const Color dessertLight = Color(0xFF943668);
  static const Color otherLight = Color(0xFF72582C);
  static const Color onMealLight = Color(0xFFFFFAF4);

  static const Color breakfastDark = Color(0xFF7D5300);
  static const Color lunchDark = Color(0xFF0A625B);
  static const Color dinnerDark = Color(0xFF963B1B);
  static const Color snackDark = Color(0xFF1E4F82);
  static const Color appetizerDark = Color(0xFF305E26);
  static const Color dessertDark = Color(0xFF822E5B);
  static const Color otherDark = Color(0xFF634C25);
  static const Color onMealDark = Color(0xFFFFF6EE);

  /// Default accessible fill for a meal type in the given [brightness].
  static Color colorFor(String mealType, Brightness brightness) {
    final dark = brightness == Brightness.dark;
    switch (mealType.toLowerCase()) {
      case 'breakfast':
        return dark ? breakfastDark : breakfastLight;
      case 'lunch':
        return dark ? lunchDark : lunchLight;
      case 'dinner':
        return dark ? dinnerDark : dinnerLight;
      case 'snack':
        return dark ? snackDark : snackLight;
      case 'appetizer':
        return dark ? appetizerDark : appetizerLight;
      case 'dessert':
        return dark ? dessertDark : dessertLight;
      default:
        return dark ? otherDark : otherLight;
    }
  }

  /// High-contrast label color guaranteed to read (>= 4.5:1) on [mealFill].
  static Color onMealFor(Color mealFill, Brightness brightness) =>
      labelOn(mealFill, brightness == Brightness.dark ? onMealDark : onMealLight);
}

/// Hue rotations (degrees) applied to the theme accent to derive the preset
/// meal-card swatches. Kept to five so the row fits on one line beside the
/// label. Saturation/lightness stay constant (inherited from the accent) so
/// the set reads as a coherent family in every theme.
const List<int> _mealHueRotations = [0, 40, 150, 210, 280];

/// One entry in the inline meal-card colour row.
class MealSwatch {
  /// The value persisted on the meal: `'auto'`, `'rot:<deg>'`, or
  /// `'custom:AARRGGBB'`.
  final String key;

  /// Colour to paint the swatch. Null for [isAuto], which renders the current
  /// meal-type default with a reset glyph rather than a solid fill.
  final Color? color;

  final bool isAuto;

  const MealSwatch({required this.key, required this.color, this.isAuto = false});

  const MealSwatch.auto()
      : key = 'auto',
        color = null,
        isAuto = true;
}

/// The preset swatches for the meal-card colour row, derived from the active
/// theme's accent so they harmonise across all 11 built-in themes + custom in
/// light and dark modes. The first entry is always Auto (meal-type default).
List<MealSwatch> mealColorPresets(AppColors theme) {
  final base = HSLColor.fromColor(theme.accent);
  return [
    const MealSwatch.auto(),
    for (final deg in _mealHueRotations)
      MealSwatch(
        key: 'rot:$deg',
        color: base.withHue((base.hue + deg) % 360).toColor(),
      ),
  ];
}

/// Resolve a stored card-colour [key] to a concrete colour.
///
/// [autoColor] is the meal-type default returned for `null`/`'auto'` (so old
/// meals with no override render exactly as before). `'rot:<deg>'` keys re-derive
/// from the *current* theme accent, so preset picks follow theme changes;
/// `'custom:...'` keys are literal.
Color resolveMealCardColor(String? key, AppColors theme, Color autoColor) {
  if (key == null || key.isEmpty || key == 'auto') return autoColor;
  if (key.startsWith('custom:')) {
    final v = int.tryParse(key.substring(7), radix: 16);
    return v == null ? autoColor : Color(v);
  }
  if (key.startsWith('rot:')) {
    final deg = int.tryParse(key.substring(4));
    if (deg == null) return autoColor;
    final base = HSLColor.fromColor(theme.accent);
    return base.withHue((base.hue + deg) % 360).toColor();
  }
  return autoColor;
}

/// The stored key for a user-picked custom [color] (8 hex digits, ARGB).
String customColorKey(Color color) =>
    'custom:${color.toARGB32().toRadixString(16).padLeft(8, '0').toUpperCase()}';
