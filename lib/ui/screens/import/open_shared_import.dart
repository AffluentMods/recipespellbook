import 'package:flutter/material.dart';

import '../../../database/database.dart' show Cookbook;
import '../../../l10n/app_localizations.dart';
import '../../../providers/cookbook_provider.dart' show ProviderRead;
import '../../../router/link_navigation.dart';
import '../../../services/shared_import.dart';
import '../../../utils/invite_link_parser.dart';
import '../../widgets/app_snackbar.dart';
import '../../widgets/new_recipe_dialog.dart';
import 'choose_import_cookbook.dart';

/// Imports what another app [shared] with the Add a recipe sheet. Which
/// cookbook it goes to is asked once there is a recipe to put in it.
Future<void> openSharedImport(BuildContext context, ProviderRead read, SharedImport shared) async {
  final l10n = AppLocalizations.of(context)!;

  // Our own share and invite links (a list invite shared to the app from a
  // chat) open the matching screen instead of being read as a recipe page.
  // Bare codes have no route and are read as text.
  if (shared.paths.isEmpty) {
    final route = InviteLinkParser.parseText(shared.text ?? '')?.route;
    if (route != null) return openLinkTarget(route);
  }

  final readable = await shared.withReadableFiles();
  if (!context.mounted) return;
  if (readable.isEmpty) return AppSnackbar.error(context, l10n.importFileUnreadable);

  final List<Cookbook> cookbooks;
  try {
    cookbooks = await importCookbooks(read);
  } catch (_) {
    if (context.mounted) AppSnackbar.error(context, l10n.addRecipeLinkUnreadable);
    return;
  }
  if (!context.mounted) return;
  if (cookbooks.isEmpty) return AppSnackbar.error(context, l10n.clipNoCookbook);
  await showImportDialog(context, cookbooks.first.id, shared: readable, askCookbook: cookbooks.length > 1);
}
