import 'package:flutter/material.dart';

import '../../../database/database.dart';
import '../../../l10n/app_localizations.dart';
import '../../../providers/cookbook_provider.dart';
import '../../../providers/database_provider.dart';
import '../book_scan/book_scan_entry.dart' show canAddRecipesTo;
import '../book_scan/book_scan_widgets.dart' show showScanCookbookPicker;

/// The cookbook a recipe that came from outside the app goes to: the only
/// one recipes can be added to, or the one the user picks. [id] is null when
/// the user backs out, and when there is [none] to add to.
Future<({String? id, bool none})> chooseImportCookbook(
  BuildContext context,
  ProviderRead read, {
  required String message,
}) async {
  final l10n = AppLocalizations.of(context)!;
  final cookbooks = [
    for (final cookbook in await read(cookbookDaoProvider).getAllCookbooks())
      if (canAddRecipesTo(cookbook.id)) cookbook,
  ];
  if (cookbooks.isEmpty) return (id: null, none: true);
  if (cookbooks.length == 1) return (id: cookbooks.single.id, none: false);
  if (!context.mounted) return (id: null, none: false);

  // The cookbook open in the app comes first.
  String? current;
  try {
    current = read(selectedCookbookIdProvider);
  } catch (_) {}
  final ordered = <Cookbook>[
    ...cookbooks.where((c) => c.id == current),
    ...cookbooks.where((c) => c.id != current),
  ];
  final chosen = await showScanCookbookPicker(
    context,
    cookbooks: ordered,
    title: l10n.clipChooseCookbookTitle,
    message: message,
  );
  return (id: chosen?.id, none: false);
}
