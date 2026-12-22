import '../data/localized_units.dart';
import '../database/database.dart' show Ingredient;
import 'ingredient_utils.dart' show parseAmountRange, scaleQuantityString;

/// The units a recipe is read in: as written, US or metric.
enum UnitConversion { none, toImperial, toMetric }

/// Metric to US amounts and back, the way a cook would write them.
class UnitConverter {
  UnitConverter._();

  static const Map<String, _ConversionRule> _metricToImperial = {
    'ml': _ConversionRule('fl oz', 0.033814),
    'milliliter': _ConversionRule('fl oz', 0.033814),
    'milliliters': _ConversionRule('fl oz', 0.033814),
    'l': _ConversionRule('qt', 1.05669),
    'liter': _ConversionRule('qt', 1.05669),
    'liters': _ConversionRule('qt', 1.05669),
    'g': _ConversionRule('oz', 0.035274),
    'gram': _ConversionRule('oz', 0.035274),
    'grams': _ConversionRule('oz', 0.035274),
    'kg': _ConversionRule('lb', 2.20462),
    'kilogram': _ConversionRule('lb', 2.20462),
    'kilograms': _ConversionRule('lb', 2.20462),
    'cm': _ConversionRule('in', 0.393701),
    'mm': _ConversionRule('in', 0.0393701),
  };
  static const Map<String, _ConversionRule> _imperialToMetric = {
    'oz': _ConversionRule('g', 28.3495),
    'ounce': _ConversionRule('g', 28.3495),
    'ounces': _ConversionRule('g', 28.3495),
    'lb': _ConversionRule('kg', 0.453592),
    'lbs': _ConversionRule('kg', 0.453592),
    'pound': _ConversionRule('kg', 0.453592),
    'pounds': _ConversionRule('kg', 0.453592),
    'cup': _ConversionRule('ml', 236.588),
    'cups': _ConversionRule('ml', 236.588),
    'fl oz': _ConversionRule('ml', 29.5735),
    'qt': _ConversionRule('l', 0.946353),
    'quart': _ConversionRule('l', 0.946353),
    'quarts': _ConversionRule('l', 0.946353),
    'gal': _ConversionRule('l', 3.78541),
    'gallon': _ConversionRule('l', 3.78541),
    'gallons': _ConversionRule('l', 3.78541),
    'tsp': _ConversionRule('ml', 4.92892),
    'teaspoon': _ConversionRule('ml', 4.92892),
    'teaspoons': _ConversionRule('ml', 4.92892),
    'tbsp': _ConversionRule('ml', 14.7868),
    'tablespoon': _ConversionRule('ml', 14.7868),
    'tablespoons': _ConversionRule('ml', 14.7868),
    'in': _ConversionRule('cm', 2.54),
    'inch': _ConversionRule('cm', 2.54),
    'inches': _ConversionRule('cm', 2.54),
    'pt': _ConversionRule('ml', 473.176),
    'pint': _ConversionRule('ml', 473.176),
    'pints': _ConversionRule('ml', 473.176),
  };

  static ({String amount, String unit}) convert(
      String amount, String unit, UnitConversion mode,
      ) {
    if (mode == UnitConversion.none || unit.isEmpty) {
      return (amount: amount, unit: unit);
    }

    final rules = mode == UnitConversion.toImperial
        ? _metricToImperial
        : _imperialToMetric;

    final unitLower = unit.toLowerCase().trim();
    final rule = rules[unitLower];
    if (rule == null) return (amount: amount, unit: unit);

    // Converting is scaling by the rule's factor, so the amount is read by the
    // same reader scaling uses. It knows fractions, mixed numbers and ranges
    // ("½", "1 1/2", "1-2"). It only asks for a number to be written when it
    // could read one, so an amount like "a few" keeps its own unit.
    var understood = false;
    final (converted, _) = scaleQuantityString(amount, unit, rule.factor,
        format: (value) {
      understood = true;
      return _formatConverted(value);
    });
    if (!understood) return (amount: amount, unit: unit);

    return (amount: converted, unit: rule.targetUnit);
  }

  /// Format a converted amount with precision that scales to its size, so a
  /// tiny weight (1 g is 0.035 oz) shows "0.035" instead of rounding to "0.0".
  /// Trailing zeros are trimmed so normal values stay clean ("0.4", not "0.40").
  static String _formatConverted(double v) {
    if (v >= 10) return v.round().toString();
    final int decimals = v >= 1
        ? 1
        : v >= 0.1
            ? 2
            : v >= 0.01
                ? 3
                : 4;
    var s = v.toStringAsFixed(decimals);
    if (s.contains('.')) {
      s = s.replaceAll(RegExp(r'0+$'), '').replaceAll(RegExp(r'\.$'), '');
    }
    return s;
  }
}

class _ConversionRule {
  final String targetUnit;
  final double factor;
  const _ConversionRule(this.targetUnit, this.factor);
}

/// The amount and unit of an ingredient as a page shows them: scaled,
/// then in the units the reader chose, then in the app's language when
/// [units] is given. The recipe page, cooking mode and print share it, so
/// one recipe never reads in grams here and in cups there.
({String amount, String unit}) shownQuantity(
  String? amount,
  String? unit, {
  double scale = 1.0,
  UnitConversion conversion = UnitConversion.none,
  LocalizedUnits? units,
}) {
  var a = (amount ?? '').trim();
  var u = (unit ?? '').trim();
  if (scale != 1.0 && a.isNotEmpty) (a, u) = scaleQuantityString(a, u, scale);
  final converted = UnitConverter.convert(a, u, conversion);
  a = converted.amount;
  u = converted.unit;
  if (units != null && u.isNotEmpty) {
    // "1-2 cups" and "1 ½ cups", but "½ cup": the top of the amount
    // decides.
    final top = parseAmountRange(a)?.$2 ?? 1.0;
    u = units.localizeUnit(u, top > 1 ? 2.0 : 1.0);
  }
  return (amount: a, unit: u);
}

/// What was written beside the ingredient ("softened"), or null. A section
/// header keeps its mark in the same field, and is no note.
String? ingredientNote(Ingredient ingredient) {
  final note = ingredient.notes?.trim() ?? '';
  if (note.isEmpty || note == '__header__') return null;
  if (ingredient.name.toLowerCase().contains('(${note.toLowerCase()})')) return null;
  return note;
}

/// The name with its note: "butter (softened)".
String ingredientNameWithNote(Ingredient ingredient) {
  final note = ingredientNote(ingredient);
  return note == null ? ingredient.name : '${ingredient.name} ($note)';
}

/// "2 cups butter (softened)", as [shownQuantity] shows the amount.
String shownIngredient(
  Ingredient ingredient, {
  double scale = 1.0,
  UnitConversion conversion = UnitConversion.none,
  LocalizedUnits? units,
}) {
  final q = shownQuantity(ingredient.amount, ingredient.unit, scale: scale, conversion: conversion, units: units);
  return [
    if (q.amount.isNotEmpty) q.amount,
    if (q.unit.isNotEmpty) q.unit,
    ingredientNameWithNote(ingredient),
  ].join(' ');
}
