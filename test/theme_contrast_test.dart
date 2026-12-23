import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:recipespellbook/data/app_enums.dart';
import 'package:recipespellbook/theme/app_colors.dart';
import 'package:recipespellbook/theme/app_theme.dart';

/// Every theme, light and dark, has to keep its words readable: 4.5:1 for text
/// and button labels, 3:1 for the outline of a field.
void main() {
  void check(String name, ThemeData theme) {
    final c = theme.roles;
    final page = theme.scaffoldBackgroundColor;
    final card = theme.cardTheme.color!;
    void atLeast(double min, String what, Color fg, Color bg) => expect(
      contrastRatio(fg, bg),
      greaterThanOrEqualTo(min),
      reason: '$name: $what',
    );

    atLeast(4.5, 'button label', c.onAccent, c.accent);
    atLeast(
      4.5,
      'floating button label',
      theme.floatingActionButtonTheme.foregroundColor!,
      theme.floatingActionButtonTheme.backgroundColor!,
    );
    final scheme = theme.colorScheme;
    atLeast(4.5, 'main container', scheme.onPrimaryContainer, scheme.primaryContainer);
    atLeast(4.5, 'second container', scheme.onSecondaryContainer, scheme.secondaryContainer);
    atLeast(4.5, 'third container', scheme.onTertiaryContainer, scheme.tertiaryContainer);
    atLeast(4.5, 'delete button', scheme.onError, scheme.error);
    atLeast(4.5, 'words in an error box', scheme.onErrorContainer, scheme.errorContainer);
    atLeast(4.5, 'body text in an error box', c.textPrimary, scheme.errorContainer);
    atLeast(3, 'sign in an error box', scheme.error, scheme.errorContainer);
    atLeast(4.5, 'snack bar', theme.snackBarTheme.contentTextStyle!.color!, theme.snackBarTheme.backgroundColor!);
    final fields = theme.inputDecorationTheme;
    final typing = (fields.focusedBorder! as OutlineInputBorder).borderSide.color;
    atLeast(3, 'field being typed in, from its fill', typing, fields.fillColor!);
    atLeast(3, 'field being typed in, from the page', typing, page);
    atLeast(3, 'field being typed in, from a card', typing, card);
    atLeast(4.5, 'words in a field', c.textPrimary, fields.fillColor!);
    atLeast(4.5, 'hint in a field', scheme.onSurfaceVariant, fields.fillColor!);
    for (final ground in [page, card]) {
      atLeast(4.5, 'body text', c.textPrimary, ground);
      atLeast(4.5, 'secondary text', c.textSecondary, ground);
      atLeast(4.5, 'faint text', c.textTertiary, ground);
      atLeast(4.5, 'colorScheme.outline', theme.colorScheme.outline, ground);
      atLeast(4.5, 'accent text', c.accentText, ground);
      atLeast(4.5, 'delete text', c.destructive, ground);
      atLeast(3, 'field outline', c.outline, ground);
      atLeast(3, 'field being typed in', c.focusBorder, ground);
      atLeast(4.5, 'error text', theme.colorScheme.error, ground);
      atLeast(4.5, 'quiet words', theme.colorScheme.onSurfaceVariant, ground);
      for (final hue in [Colors.orange, Colors.green, Colors.red, Colors.blue, Colors.amber, Colors.teal]) {
        atLeast(4.5, 'words in $hue', c.readable(hue), ground);
        atLeast(4.5, 'words in $hue on its tint', c.readable(hue), Color.lerp(ground, hue, 0.15)!);
      }
      atLeast(3, 'switch on', c.positive, ground);
    }
  }

  for (final t in AppColorTheme.values) {
    test('${t.name} is readable in light and dark', () {
      check('${t.name} light', AppTheme.lightTheme(t));
      check('${t.name} dark', AppTheme.darkTheme(t));
    });
  }

  test('a custom theme made of awkward colours is still readable', () {
    const picks = [
      (Color(0xFFFFFFFF), Color(0xFFFFEB3B)),
      (Color(0xFFFFF59D), Color(0xFFFFC107)),
      (Color(0xFF000000), Color(0xFF1A237E)),
      (Color(0xFF263238), Color(0xFF37474F)),
    ];
    for (final (bg, primary) in picks) {
      final dark = bg.computeLuminance() < 0.5;
      final palette = ThemePalette.deriveFrom(
        bg: bg,
        primary: primary,
        accent: primary,
        isDark: dark,
      );
      check(
        'custom $bg',
        dark
            ? AppTheme.darkTheme(AppColorTheme.custom, customPalette: palette)
            : AppTheme.lightTheme(AppColorTheme.custom, customPalette: palette),
      );
    }
  });
}
