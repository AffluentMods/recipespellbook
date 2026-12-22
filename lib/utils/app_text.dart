import 'dart:ui';

import '../l10n/app_localizations.dart';

/// The app's words for code that has no BuildContext: the first cookbook,
/// share subjects, names of imported things. Widgets use AppLocalizations.of.
class AppText {
  AppText._();

  /// The language chosen in the settings, 'system' for the device's. Kept up
  /// to date by the settings provider.
  static String languageCode = 'system';

  static AppLocalizations get current =>
      lookupAppLocalizations(resolveLocale(languageCode, PlatformDispatcher.instance.locale));

  /// The app language for a language setting ('system' follows
  /// [platformLocale]); English when the app does not have it.
  static Locale resolveLocale(String languageCode, Locale platformLocale) {
    final wanted = languageCode == 'system' ? platformLocale.languageCode : languageCode;
    for (final l in AppLocalizations.supportedLocales) {
      if (l.languageCode == wanted) return l;
    }
    return const Locale('en');
  }

  /// [text] in every language of the app.
  static Set<String> inEveryLanguage(String Function(AppLocalizations l10n) text) =>
      {for (final l in AppLocalizations.supportedLocales) text(lookupAppLocalizations(l))};
}

/// The name to show for a shopping list: the built-in one is stored as
/// "Shopping List" in every language until somebody renames it.
String shownListName(AppLocalizations l10n, String id, String name) =>
    name == 'Shopping List' && id.split('~').first == 'list_default' ? l10n.defaultShoppingListName : name;

/// Whether [typed] is the word that confirms deleting everything: the one the
/// app shows in its language, or DELETE.
bool isDeleteWord(AppLocalizations l10n, String typed) {
  final word = typed.trim().toUpperCase();
  return word == 'DELETE' || word == l10n.typeDeleteHint.toUpperCase();
}
