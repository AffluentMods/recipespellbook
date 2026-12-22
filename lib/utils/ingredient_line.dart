/// One line of the recipe editor's ingredient list and the fields a recipe
/// stores it in.
library;

import '../database/database.dart' show Ingredient;
import '../services/imported_recipe_saver.dart' show ImportedRecipeSaver;
import 'ingredient_utils.dart' show parseIngredient, stripListMarker;

typedef IngredientFields = ({String? amount, String? unit, String name, String? notes});

/// The stored ingredient as the one line the editor shows.
String ingredientLineText(Ingredient ingredient) => [
      if ((ingredient.amount ?? '').isNotEmpty) ingredient.amount!,
      if ((ingredient.unit ?? '').isNotEmpty) ingredient.unit!,
      ingredient.name,
      if ((ingredient.notes ?? '').isNotEmpty) '(${ingredient.notes})',
    ].join(' ');

/// The note behind a name: "butter (softened)".
final _trailingNote = RegExp(r'^(.*\S)\s*\(([^()]+)\)$');

/// German spoons are written in capitals; the parser hands units back in
/// lower case.
const _spoons = {'el': 'EL', 'tl': 'TL'};

/// What a typed line is stored as. Read by the parser everything else in the
/// app uses, so "1,5 kg Mehl", "1-2 tbsp oil" and "2 EL Öl" come apart the
/// same way here as in an import. A line it cannot take apart cleanly stays
/// whole as the name.
IngredientFields splitIngredientLine(String line) {
  final text = stripListMarker(line).trim();
  final parsed = parseIngredient(text, ranges: true);
  final split = ImportedRecipeSaver.comesApart(text, parsed);
  var name = split ? parsed.name.trim() : text;
  String? note;
  final behind = _trailingNote.firstMatch(name);
  if (behind != null) {
    name = behind.group(1)!;
    note = behind.group(2)!.trim();
    if (note.isEmpty) note = null;
  }
  return (
    amount: split ? parsed.amountText : null,
    unit: split ? _spoons[parsed.unit] ?? parsed.unit : null,
    name: name,
    notes: note,
  );
}

/// The lines of a pasted list, without bullets and blank lines.
List<String> pastedIngredientLines(String text) => [
      for (final line in text.split(RegExp(r'\r\n|\r|\n')))
        if (line.trim().isNotEmpty) stripListMarker(line).trim(),
    ];
