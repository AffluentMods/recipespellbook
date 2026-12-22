// What a line of the recipe editor is stored as, how an ingredient is shown
// (note, units, amounts), and which links count as a video link.
import 'dart:ui' show Locale;

import 'package:flutter_test/flutter_test.dart';
import 'package:recipespellbook/data/localized_units.dart';
import 'package:recipespellbook/database/database.dart';
import 'package:recipespellbook/l10n/app_localizations.dart';
import 'package:recipespellbook/utils/ingredient_line.dart';
import 'package:recipespellbook/utils/servings_label.dart';
import 'package:recipespellbook/utils/unit_conversion.dart';
import 'package:recipespellbook/utils/video_link.dart';

Ingredient _ing(String name, {String? amount, String? unit, String? notes}) =>
    Ingredient(id: 'i', recipeId: 'r', sortOrder: 0, name: name, amount: amount, unit: unit, notes: notes);

void main() {
  test('a typed line comes apart in every way cooks write it', () {
    (String?, String?, String, String?) fields(String line) {
      final f = splitIngredientLine(line);
      return (f.amount, f.unit, f.name, f.notes);
    }

    // The way an import stores it: amounts as fractions, units in one form.
    expect(fields('1,5 kg Mehl'), ('1 ½', 'kg', 'Mehl', null));
    expect(fields('1-2 tbsp olive oil'), ('1-2', 'tbsp', 'olive oil', null));
    expect(fields('2 EL Öl'), ('2', 'EL', 'Öl', null));
    expect(fields('1 TL Salz'), ('1', 'TL', 'Salz', null));
    expect(fields('2 cups butter (softened)'), ('2', 'cup', 'butter', 'softened'));
    expect(fields('salt'), (null, null, 'salt', null));
    expect(fields('salt (to taste)'), (null, null, 'salt', 'to taste'));
    expect(fields('- 3 eggs'), ('3', null, 'eggs', null));
  });

  test('a stored ingredient read back from its own line is the same', () {
    for (final ing in [
      _ing('flour', amount: '1 ½', unit: 'cup'),
      _ing('butter', amount: '200', unit: 'g', notes: 'softened'),
      _ing('eggs', amount: '3'),
      _ing('salt', notes: 'to taste'),
    ]) {
      final f = splitIngredientLine(ingredientLineText(ing));
      expect((f.amount, f.unit, f.name, f.notes), (ing.amount, ing.unit, ing.name, ing.notes),
          reason: ingredientLineText(ing));
    }
  });

  test('a pasted list is one line each, without bullets', () {
    expect(pastedIngredientLines('- 2 eggs\r\n\r\n* 1 cup milk\nsalt\n'), ['2 eggs', '1 cup milk', 'salt']);
  });

  test('amounts are scaled, then shown in the chosen units and language', () {
    final butter = _ing('butter', amount: '4', unit: 'oz', notes: 'softened');
    expect(shownIngredient(butter), '4 oz butter (softened)');
    expect(shownIngredient(butter, conversion: UnitConversion.toMetric), '113 g butter (softened)');
    expect(shownIngredient(butter, scale: 2, conversion: UnitConversion.toMetric), '227 g butter (softened)');
    expect(ingredientNote(_ing('Sauce', notes: '__header__')), isNull);
    expect(ingredientNote(_ing('butter (softened)', notes: 'softened')), isNull);
    expect(
      shownQuantity('2', 'cups', units: LocalizedUnits(lookupAppLocalizations(const Locale('de')))).unit,
      isNot('cups'),
    );
  });

  test('a scale is never shown as 0.6667x', () {
    expect(scaleFactorLabel(0.6667), '0.67\u00D7');
    expect(scaleFactorLabel(1.5), '1.5\u00D7');
    expect(scaleFactorLabel(2), '2\u00D7');
    expect(scaleServingsLabel('6', 0.6667), '4');
    expect(servingsCanScale('a crowd'), isFalse);
  });

  test('a video link is a web address and nothing else', () {
    expect(videoLinkOf('https://www.youtube.com/watch?v=abc').toString(), 'https://www.youtube.com/watch?v=abc');
    expect(videoLinkOf(' youtu.be/abc ').toString(), 'https://youtu.be/abc');
    for (final bad in [null, '', 'my video', 'javascript:alert(1)', 'file:///etc/passwd', 'intent://x.y', 'tel:123', 'video']) {
      expect(videoLinkOf(bad), isNull, reason: '$bad');
    }
    expect(videoSiteOf(Uri.parse('https://www.YouTube.com/x')), 'youtube.com');
  });
}
