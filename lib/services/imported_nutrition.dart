import 'dart:convert';

import '../data/nutrition_data.dart';

/// Reads the nutrition facts of a web page or of another app's export into
/// the app's own nutrition format, so they show in the nutrition card and not
/// as a line of text in the notes.
///
/// Every value is for one serving, which is how sites and apps print them,
/// and is stored that way: without a servings count.
class ImportedNutrition {
  ImportedNutrition._();

  /// The facts of a schema.org NutritionInformation [data], or null when it
  /// holds none that can be read.
  static String? fromSchema(Object? data) {
    if (data is List && data.isNotEmpty) data = data.first;
    if (data is! Map) return null;
    final facts = data;
    String? text(String key) {
      final value = facts[key];
      if (value is num) return '$value';
      return value is String && value.trim().isNotEmpty ? value.trim() : null;
    }

    final values = <String, double>{};
    _schemaKeys.forEach((key, name) {
      final amount = _amountIn(text(key) ?? '');
      final value = amount == null ? null : _convert(name, amount.$1, amount.$2);
      if (value != null) values[name] = value;
    });
    final serving = text('servingSize');
    // A label for 100 g says nothing about a serving of this recipe.
    if (serving != null && _per100.hasMatch(serving)) return null;
    return _json(values, serving);
  }

  /// The facts in [text] as a person or an app wrote them ("Calories: 320",
  /// "Fat: 9g", "27g fat, 36g protein"). `complete` is true when every part
  /// of the text was understood, so nothing is lost when the text is not
  /// kept. Null when it holds no facts, or facts that are not for a serving.
  static ({String json, bool complete})? fromText(String? text) {
    if (text == null || text.trim().isEmpty || text.length > 2000) return null;
    if (_per100.hasMatch(text) || _wholeRecipe.hasMatch(text)) return null;
    final values = <String, double>{};
    String? serving;
    var complete = true;
    for (final raw in text.split(_separator)) {
      var part = raw.replaceAll(_perServing, ' ').trim();
      while (part.startsWith(':') || part.startsWith('-')) {
        part = part.substring(1).trimLeft();
      }
      if (part.isEmpty || _shareOfFat.hasMatch(part)) continue;
      final size = _servingSize.firstMatch(part);
      if (size != null) {
        serving ??= size.group(1)!.trim();
        continue;
      }
      var fact = _factIn(part);
      // "1 piece: 503 calories", or the other way round.
      final colon = part.indexOf(': ');
      if (fact == null && colon > 0) {
        final before = part.substring(0, colon).trim();
        final after = part.substring(colon + 2).trim();
        final first = _factIn(before);
        fact = first ?? _factIn(after);
        if (fact != null) serving ??= first == null ? before : after;
      }
      if (fact == null) {
        complete = false;
      } else {
        final (name, value) = fact;
        values.putIfAbsent(name, () => value);
      }
    }
    final json = _json(values, serving);
    return json == null ? null : (json: json, complete: complete);
  }

  /// The facts of a table row or form that names each one: [values] by the
  /// names in [NutritionData.toJson], as written ("9 g", "320").
  static String? fromValues(Map<String, String?> values, {String? servingSize}) {
    final read = <String, double>{};
    values.forEach((name, text) {
      final amount = _amountIn(text ?? '');
      final value = amount == null ? null : _convert(name, amount.$1, amount.$2);
      if (value != null) read[name] = value;
    });
    return _json(read, servingSize);
  }

  static String? _json(Map<String, double> values, String? serving) {
    // An app that writes its empty fields as zeros has no facts at all.
    if (values.values.every((value) => value == 0)) return null;
    final facts = NutritionData(
      calories: values['calories'],
      protein: values['protein'],
      carbohydrates: values['carbohydrates'],
      fat: values['fat'],
      fiber: values['fiber'],
      sugar: values['sugar'],
      saturatedFat: values['saturatedFat'],
      transFat: values['transFat'],
      sodium: values['sodium'],
      potassium: values['potassium'],
      calcium: values['calcium'],
      iron: values['iron'],
      cholesterol: values['cholesterol'],
      servingSize: serving != null && serving.isNotEmpty && serving.length <= 60 ? serving : null,
    );
    return facts.hasAnyData ? jsonEncode(facts.toJson()) : null;
  }

  static const _schemaKeys = {
    'calories': 'calories',
    'proteinContent': 'protein',
    'carbohydrateContent': 'carbohydrates',
    'fatContent': 'fat',
    'fiberContent': 'fiber',
    'sugarContent': 'sugar',
    'saturatedFatContent': 'saturatedFat',
    'transFatContent': 'transFat',
    'sodiumContent': 'sodium',
    'cholesterolContent': 'cholesterol',
  };

  /// What a fact is called, longest names first where one holds another.
  static const _labels = {
    'saturated fat': 'saturatedFat',
    'saturates': 'saturatedFat',
    'sat fat': 'saturatedFat',
    'sat. fat': 'saturatedFat',
    'trans fat': 'transFat',
    'total fat': 'fat',
    'fat': 'fat',
    'calories': 'calories',
    'calorie': 'calories',
    'energy': 'calories',
    'kcal': 'calories',
    'cal': 'calories',
    'total carbohydrates': 'carbohydrates',
    'total carbohydrate': 'carbohydrates',
    'total carbs': 'carbohydrates',
    'carbohydrates': 'carbohydrates',
    'carbohydrate': 'carbohydrates',
    'carbs': 'carbohydrates',
    'carb': 'carbohydrates',
    'dietary fiber': 'fiber',
    'dietary fibre': 'fiber',
    'fiber': 'fiber',
    'fibre': 'fiber',
    'total sugars': 'sugar',
    'sugars': 'sugar',
    'sugar': 'sugar',
    'protein': 'protein',
    'sodium': 'sodium',
    'cholesterol': 'cholesterol',
    'potassium': 'potassium',
    'calcium': 'calcium',
    'iron': 'iron',
  };

  static const _inMilligrams = {'sodium', 'cholesterol', 'potassium', 'calcium', 'iron'};

  static final _separator = RegExp(r'[\n\r;|()\u2022]|,(?!\d)|\.\s');
  static final _perServing = RegExp(
      r'\bper (?:serving|portion|person)\b|\b(?:each )?serving (?:contains|provides):?|\bnutrition(?:al)?(?: facts| info(?:rmation)?)?:?|\bamount\b:?',
      caseSensitive: false);
  static final _shareOfFat = RegExp(r'^\d{1,3}\s?% (?:of )?calories from fat$', caseSensitive: false);
  static final _servingSize = RegExp(r'^servings? size:?\s*(\S.*)$', caseSensitive: false);
  static final _per100 = RegExp(r'\b100\s?(?:g|gr|grams?|ml)\b', caseSensitive: false);
  static final _wholeRecipe = RegExp(r'\b(?:whole|entire|full|total) (?:recipe|batch|dish)\b|\bper recipe\b', caseSensitive: false);

  static const _number = r'(\d{1,6}(?:[.,]\d{1,3})?)';
  static const _unit = r'(kcal|kj|cal(?:ories)?|mg|mcg|g|grams?)?';
  static final _amount = RegExp('$_number\\s{0,3}$_unit(?![a-z])', caseSensitive: false);
  static final _labelFirst = RegExp('^([a-z][a-z. ]{2,24}?)\\s{0,3}[:=]?\\s{0,3}$_number\\s{0,3}$_unit(?:\\s{0,3}\\(?\\d{1,3}\\s?%\\)?)?\$',
      caseSensitive: false);
  static final _amountFirst =
      RegExp('^$_number\\s{0,3}(kcal|kj|mg|mcg|g|grams?)?\\s{0,3}(?:of )?([a-z][a-z. ]{2,24}?):?\$', caseSensitive: false);
  static final _energyOnly = RegExp('^$_number\\s{0,3}(kcal|kj|cals?|calories)\$', caseSensitive: false);

  static (String, double)? _factIn(String part) {
    final energy = _energyOnly.firstMatch(part);
    if (energy != null) return _fact('calories', energy.group(1)!, energy.group(2));
    final labelled = _labelFirst.firstMatch(part);
    if (labelled != null) return _fact(_labels[_plain(labelled.group(1)!)], labelled.group(2)!, labelled.group(3));
    final amount = _amountFirst.firstMatch(part);
    if (amount != null) return _fact(_labels[_plain(amount.group(3)!)], amount.group(1)!, amount.group(2));
    return null;
  }

  static (String, double)? _fact(String? name, String number, String? unit) {
    if (name == null) return null;
    final value = _convert(name, _parse(number), unit);
    return value == null ? null : (name, value);
  }

  static String _plain(String label) => label.trim().toLowerCase().replaceAll(RegExp(r'\s+'), ' ');

  static (double, String?)? _amountIn(String text) {
    final found = _amount.firstMatch(text);
    return found == null ? null : (_parse(found.group(1)!), found.group(2));
  }

  /// "9,5" is nine and a half, "1,234" is over a thousand.
  static double _parse(String number) =>
      double.parse(RegExp(r'^[1-9]\d*,\d{3}$').hasMatch(number) ? number.replaceFirst(',', '') : number.replaceFirst(',', '.'));

  /// [amount] in the unit the app keeps [name] in, or null when it is more
  /// than a serving of food can hold.
  static double? _convert(String name, double amount, String? unit) {
    final u = unit?.toLowerCase() ?? '';
    var value = amount;
    if (name == 'calories') {
      if (u == 'kj') value = amount / 4.184;
    } else if (_inMilligrams.contains(name)) {
      if (u.startsWith('g')) value = amount * 1000;
      if (u == 'mcg') value = amount / 1000;
    } else {
      if (u == 'mg') value = amount / 1000;
      if (u == 'mcg') value = amount / 1000000;
    }
    if (value > (name == 'calories' ? 20000 : 100000)) return null;
    return (value * 100).roundToDouble() / 100;
  }
}
