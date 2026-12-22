import 'package:flutter/painting.dart';

/// WCAG relative-contrast ratio between two opaque colours (1..21).
double contrastRatio(Color a, Color b) {
  final la = a.computeLuminance();
  final lb = b.computeLuminance();
  final hi = la > lb ? la : lb;
  final lo = la > lb ? lb : la;
  return (hi + 0.05) / (lo + 0.05);
}

double _worst(Color fg, List<Color> grounds) =>
    grounds.map((g) => contrastRatio(fg, g)).reduce((a, b) => a < b ? a : b);

/// [fg] unchanged if it already reads at [target] on every one of [grounds],
/// otherwise the same hue moved lighter or darker until it does.
Color readableOn(Color fg, List<Color> grounds, {double target = 4.5}) {
  if (_worst(fg, grounds) >= target) return fg;
  final light =
      grounds.map((g) => g.computeLuminance()).reduce((a, b) => a + b) /
          grounds.length >
      0.18;
  var hsl = HSLColor.fromColor(fg);
  while (light ? hsl.lightness > 0 : hsl.lightness < 1) {
    hsl = hsl.withLightness(
      (hsl.lightness + (light ? -0.01 : 0.01)).clamp(0.0, 1.0),
    );
    if (_worst(hsl.toColor(), grounds) >= target) break;
  }
  return hsl.toColor();
}

/// A quieter [ink]: mixed into the first of [grounds], but never so far that it
/// stops being readable on any of them. Opaque, so it is the same on a card.
Color mutedText(
  Color ink,
  List<Color> grounds, {
  double strength = 0.68,
  double target = 4.6,
}) {
  for (var t = strength; t < 1; t += 0.02) {
    final c = Color.lerp(grounds.first, ink, t)!;
    if (_worst(c, grounds) >= target) return c;
  }
  return ink;
}

/// The label colour for a button filled with [fill]: the theme's own choice when
/// it reads, otherwise a near-black or white, whichever reads better.
Color labelOn(Color fill, Color preferred) {
  if (contrastRatio(preferred, fill) >= 4.5) return preferred;
  const white = Color(0xFFFFFFFF);
  final hue = HSLColor.fromColor(fill);
  final ink = readableOn(
    hue.withSaturation(hue.saturation * 0.6).withLightness(0.08).toColor(),
    [fill],
  );
  return contrastRatio(ink, fill) >= contrastRatio(white, fill) ? ink : white;
}
