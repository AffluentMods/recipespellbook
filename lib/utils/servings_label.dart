/// Scale a servings string by [scale].
/// Handles formats like "4", "3-4", "6-8", "1 pizza", "~1 cup".
String scaleServingsLabel(String servings, double scale) {
  if (scale == 1.0) return servings;

  // Try to find and scale numbers in the servings string
  final numberPattern = RegExp(r'(\d+\.?\d*)');
  final matches = numberPattern.allMatches(servings);

  if (matches.isEmpty) return servings;

  String result = servings;
  // Process matches in reverse to preserve string indices
  for (final match in matches.toList().reversed) {
    final original = double.tryParse(match.group(0)!);
    if (original != null) {
      result = result.replaceRange(match.start, match.end, scaledServingsNumber(original * scale));
    }
  }
  return result;
}

/// A scaled number of servings, whole when it rounds to one ("4", not the
/// "4.0" that 6 servings scaled to a meal planned for 4 people, ×0.6667,
/// comes to), else to one decimal ("2.5").
String scaledServingsNumber(double scaled) {
  final text = scaled.toStringAsFixed(1);
  return text.endsWith('.0') ? text.substring(0, text.length - 2) : text;
}

/// A scale as text: "1.5\u00D7".
String scaleFactorLabel(double scale) {
  var s = scale.toStringAsFixed(2);
  if (s.contains('.')) s = s.replaceAll(RegExp(r'0+$'), '').replaceAll(RegExp(r'\.$'), '');
  return '$s\u00D7';
}

/// Whether [servings] names a number that can be scaled.
bool servingsCanScale(String? servings) => servings != null && RegExp(r'\d').hasMatch(servings);
