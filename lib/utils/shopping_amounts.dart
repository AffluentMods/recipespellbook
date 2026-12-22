/// Adding up what a shopping list needs of one food, and deciding which lines
/// are the same food.
library;

import 'ingredient_utils.dart';
import 'text_normalize.dart';

/// "2 cups", "1-2 tbsp", "1 pinch", or just a food without an amount.
typedef AmountAndUnit = ({String amount, String unit});

const _gramsPer = {'g': 1.0, 'kg': 1000.0, 'oz': 28.3495, 'lb': 453.592};
const _mlPer = {
  'ml': 1.0, 'cl': 10.0, 'dl': 100.0, 'l': 1000.0, //
  'tsp': 5.0, 'tbsp': 15.0, 'fl oz': 30.0, 'cup': 240.0, 'pint': 480.0, 'quart': 960.0, 'gallon': 3840.0,
};
const _metric = {'g', 'kg', 'ml', 'cl', 'dl', 'l'};

class _Sum {
  _Sum(this.scale);

  /// Null when only the same unit goes in here.
  final Map<String, double>? scale;

  double low = 0, high = 0;

  /// The units that went in, with the ways each was written.
  final written = <String, Set<String>>{};
}

/// Adds amounts of one food. Weights go with weights and volumes with
/// volumes, metric stays metric, and what cannot be added is listed beside it:
/// "100 g + 2 tbsp". An ounce is a weight; the volume is the fluid ounce.
String addAmounts(Iterable<AmountAndUnit> amounts) {
  final said = amounts.where((a) => a.amount.trim().isNotEmpty || a.unit.trim().isNotEmpty).toList();
  // Nothing to add: as it was written, "1/2 cup".
  if (said.length == 1) return '${said.single.amount.trim()} ${said.single.unit.trim()}'.trim();
  final sums = <String, _Sum>{};
  final unreadable = <String>[];
  for (final entry in amounts) {
    final amount = entry.amount.trim();
    final unit = entry.unit.trim();
    if (amount.isEmpty) {
      // "pinch" without a number is worth saying once.
      if (unit.isNotEmpty && !unreadable.contains(unit)) unreadable.add(unit);
      continue;
    }
    final bounds = readAmount(amount, unit);
    if (bounds == null) {
      unreadable.add(unit.isEmpty ? amount : '$amount $unit');
      continue;
    }
    final plain = _plainUnit(unit);
    final scale = _gramsPer.containsKey(plain)
        ? _gramsPer
        : _mlPer.containsKey(plain)
            ? _mlPer
            : null;
    final key = identical(scale, _gramsPer) ? 'weight' : (scale == null ? 'unit $plain' : 'volume');
    final sum = sums[key] ??= _Sum(scale);
    sum.low += bounds.$1 * (scale?[plain] ?? 1);
    sum.high += bounds.$2 * (scale?[plain] ?? 1);
    (sum.written[plain] ??= {}).add(unit);
  }
  return [for (final sum in sums.values) _write(sum), ...unreadable].join(' + ');
}

String _plainUnit(String unit) {
  final plain = normalizeUnit(unit);
  // "can" and "cans", "slice" and "slices".
  return plain.length > 3 && plain.endsWith('s') && !plain.endsWith('ss') ? plain.substring(0, plain.length - 1) : plain;
}

String _write(_Sum sum) {
  final units = sum.written.keys.toList();
  final scale = sum.scale;
  var unit = units.first;
  if (scale != null && units.length > 1) {
    if (units.any(_metric.contains)) {
      unit = identical(scale, _gramsPer) ? 'g' : 'ml';
    } else {
      // The biggest of the units used that still gives a tidy number.
      units.sort((a, b) => scale[b]!.compareTo(scale[a]!));
      unit = units.firstWhere((u) => isCleanAmount(sum.high / scale[u]!), orElse: () => units.last);
    }
  }
  final low = sum.low / (scale?[unit] ?? 1);
  final high = sum.high / (scale?[unit] ?? 1);
  if (high - low > 1e-9) {
    return '${_number(low, unit)}-${_number(high, unit)} ${_unitFor(sum, unit, high)}'.trim();
  }
  final written = _unitFor(sum, unit, high);
  if (written.isEmpty) return formatAmount(high);
  // One unit all along stays that unit: never "4 tbsp" into "1/4 cup".
  final (amount, scaled) =
      units.length > 1 || _metric.contains(unit) ? formatScaledWithUnit(_rounded(high, unit), written) : (formatAmount(high), written);
  return '$amount $scaled';
}

double _rounded(double value, String unit) => unit == 'g' || unit == 'ml' ? value.roundToDouble() : value;

String _number(double value, String unit) => formatAmount(value < 1 ? value : _rounded(value, unit));

const _spelledPlurals = {'cup', 'pint', 'quart', 'gallon'};

/// The unit the way it was written, "can" or "cans" to go with the amount.
String _unitFor(_Sum sum, String unit, double amount) {
  final ways = (sum.written[unit]?.toList() ?? [unit])..sort((a, b) => a.length.compareTo(b.length));
  return _spelled(amount > 1 ? ways.last : ways.first, amount);
}

String _spelled(String unit, double amount) {
  final lower = unit.toLowerCase();
  if (amount > 1) return _spelledPlurals.contains(lower) ? '${lower}s' : unit;
  return lower.endsWith('s') && _spelledPlurals.contains(lower.substring(0, lower.length - 1))
      ? lower.substring(0, lower.length - 1)
      : unit;
}

/// "2 cups flour" from its parts.
String shoppingLabel(Iterable<AmountAndUnit> amounts, String name) {
  final total = addAmounts(amounts);
  return total.isEmpty ? name : '$total $name';
}

/// Reads a label back: "2 cups flour", but also the "100 g + 2 tbsp butter"
/// that [shoppingLabel] writes.
({List<AmountAndUnit> amounts, String name}) parseShoppingLabel(String label) {
  final parts = label.split(' + ');
  final last = parseIngredient(parts.last, ranges: true);
  if (parts.length > 1 && last.amount != null) {
    final before = [for (final part in parts.take(parts.length - 1)) _amountOnly(part)];
    if (before.every((a) => a != null)) {
      return (amounts: [...before.nonNulls, _amountOf(last)], name: last.name);
    }
  }
  final parsed = parseIngredient(label, ranges: true);
  return (
    amounts: [if (parsed.amountText != null || parsed.unit != null) _amountOf(parsed)],
    name: parsed.name,
  );
}

AmountAndUnit _amountOf(ParsedIngredient parsed) => (
      amount: parsed.amountText ?? '',
      unit: _spelled(parsed.unit ?? '', parsed.amountMax ?? parsed.amount ?? 0),
    );

AmountAndUnit? _amountOnly(String text) {
  final parsed = parseIngredient('$text x', ranges: true);
  return parsed.amount == null || parsed.name != 'x' ? null : _amountOf(parsed);
}

// Ways a food is sold that make it another thing to buy.
final _ground = RegExp(r'\b(ground|minced|mince)\b');
final _meat = RegExp(r'\b(beef|pork|lamb|turkey|chicken|veal|meat|bison|venison|sausage)\b');
final _dried = RegExp(r'\b(dried|dry|sun-dried|dehydrated|powdered)\b');
final _frozen = RegExp(r'\bfrozen\b');
final _canned = RegExp(r'\b(canned|tinned)\b');
final _dryDrink = RegExp(r'\bdry\s+(\w+\s+)?(wine|sherry|vermouth|cider|white|red)\b');
final _peppercorn = RegExp(r'\b(black|white)\s+pepper\b');
const _canUnits = {'can', 'cans', 'tin', 'tins', 'dose', 'dosen', 'lata', 'latas', 'boite', 'boites', 'puszka', 'blik'};

/// Foods that come in cans anyway: "1 can coconut milk" is coconut milk.
final _alwaysPacked =
    RegExp(r'\b(milk|sauce|paste|soup|broth|stock|puree|passata|beer|cola|soda|condensed|evaporated|chickpeas|beans)\b');

/// The same for every line that is the same thing to buy. Ground beef is not
/// beef, dried thyme is not thyme, and frozen peas and canned tomatoes are
/// not the fresh ones.
String shoppingMergeKey(String name, {String unit = ''}) {
  final folded = foldAccents(name);
  var base = foldAccents(normalizeIngredientName(name.replaceAll(RegExp(r'\b(tinned|dry)\b', caseSensitive: false), ' ')));
  base = base.replaceAll(RegExp(r'\s+'), ' ').trim();
  if (base.isEmpty) base = folded.trim();
  final states = [
    if (_ground.hasMatch(folded) &&
        !_peppercorn.hasMatch(folded) &&
        (folded.contains(RegExp(r'\bground\b')) || _meat.hasMatch(folded)))
      'ground',
    if (_dried.hasMatch(folded) && !_dryDrink.hasMatch(folded)) 'dried',
    if (_frozen.hasMatch(folded)) 'frozen',
    if (_canned.hasMatch(folded) || (_canUnits.contains(foldAccents(unit)) && !_alwaysPacked.hasMatch(folded))) 'canned',
  ];
  return [_singular(base), ...states].join('|');
}

String _singular(String name) {
  if (name.length < 4) return name;
  if (name.endsWith('oes')) return name.substring(0, name.length - 2);
  if (name.endsWith('ies') && name.length > 5) return '${name.substring(0, name.length - 3)}y';
  if (name.endsWith('s') && !name.endsWith('ss') && !name.endsWith('us') && !name.endsWith('is')) {
    return name.substring(0, name.length - 1);
  }
  return name;
}

/// The aisle for a line of a list, "1 tsp pepper" as well as "pepper". What
/// the user taught the app goes by the food, whatever the amount.
String shoppingAisleFor(String label, {Map<String, String>? userMappings}) {
  final name = parseShoppingLabel(label).name;
  final learned = userMappings?[aisleMemoryKey(label)] ?? userMappings?[name.toLowerCase().trim()];
  if (learned != null) return canonicalCategoryId(learned);
  return getShoppingCategory(label);
}

/// Under which name the aisle of a line is remembered.
String aisleMemoryKey(String label) => normalizeIngredientName(parseShoppingLabel(label).name);

/// [suggestion] in place of the food in what was [typed], so the amount in
/// front stays as it is: "1/2 cup flo" becomes "1/2 cup flour".
String withSuggestion(String typed, String suggestion) {
  final (:amounts, :name) = parseShoppingLabel(typed);
  if (amounts.isEmpty) return suggestion;
  final at = typed.toLowerCase().lastIndexOf(name.toLowerCase());
  return at <= 0 ? shoppingLabel(amounts, suggestion) : '${typed.substring(0, at)}$suggestion'.trim();
}

/// The food in what was [typed], to look up suggestions for.
String foodInTyped(String typed) => parseShoppingLabel(typed).name;

final _checkMark = RegExp(r'^(?:[\u2022*>\u2192\u2610-\u2612\u2713\u2714]|[-\u2013\u2014](?=\s)|\[[ xX]?\])\s*');
final _listNumber = RegExp(r'^\d+(?:\)|\.(?!\d))\s*');

/// The items of a pasted or scanned list, one a line, without bullets, check
/// boxes and list numbers. "1.5 cups milk" has no list number.
List<String> shoppingLinesFrom(String text) {
  return [
    for (final raw in text.split(RegExp(r'[\n\r]+')))
      if (_listItem(raw) case final line when line.length > 1) line,
  ];
}

String _listItem(String raw) {
  var line = raw.trim();
  if (line.startsWith(RegExp(r'-\S'))) line = line.substring(1);
  for (var i = 0; i < 3; i++) {
    final shorter = line.replaceFirst(_checkMark, '').replaceFirst(_listNumber, '').trim();
    if (shorter == line) break;
    line = shorter;
  }
  return line;
}
