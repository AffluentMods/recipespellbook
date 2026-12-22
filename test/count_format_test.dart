// Counts in the Community are written the way the language writes numbers.
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:recipespellbook/l10n/app_localizations.dart';

void main() {
  test('big counts are grouped for the language', () {
    final en = lookupAppLocalizations(const Locale('en'));
    final de = lookupAppLocalizations(const Locale('de'));
    expect(en.countSaves(1280), '1,280 saves');
    expect(en.countFollowers(12500), '12,500 followers');
    expect(en.countRecipes(1072), '1,072 recipes');
    expect(de.countSaves(1280), contains('1.280'));
    expect(en.countSaves(1), '1 save');
    expect(en.countRecipes(0), 'No recipes');
  });
}
