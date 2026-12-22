import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../l10n/app_localizations.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/tokens.dart';
import '../../../utils/responsive_utils.dart';
import '../../widgets/app_controls.dart';
import '../../widgets/new_recipe_dialog.dart';
import 'import_guides_screen.dart';

/// What the user decided on the Bring my recipes page.
enum BringRecipesChoice { file, transfer }

/// "Bring my recipes from another app": the recipe apps, each with the steps
/// to get the recipes out of it, and the file picker. Null when the user goes
/// back without choosing anything.
Future<BringRecipesChoice?> showBringRecipes(BuildContext context) =>
    Navigator.of(context).push<BringRecipesChoice>(MaterialPageRoute(builder: (_) => const BringRecipesScreen()));

/// Goes on with [choice] from [context], a page that stays open.
Future<void> followBringRecipesChoice(BuildContext context, BringRecipesChoice choice, String cookbookId) async {
  switch (choice) {
    case BringRecipesChoice.file:
      await showImportDialog(context, cookbookId, pickFile: true);
    case BringRecipesChoice.transfer:
      await context.push('/transfer');
  }
}

class BringRecipesScreen extends StatelessWidget {
  const BringRecipesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final c = context.appColors;

    Future<void> steps(String id) async {
      final picked = await openImportGuideForFile(context, id);
      if (picked && context.mounted) Navigator.of(context).pop(BringRecipesChoice.file);
    }

    return Scaffold(
      backgroundColor: c.surface,
      appBar: touchAppBar(context, l10n.bringRecipesTitle),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(Space.md, Space.sm, Space.md, Space.huge),
        children: [
          Responsive.constrainWidth(
            context,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                TouchGroup(
                  margin: EdgeInsets.zero,
                  children: [
                    TouchRow(
                      icon: Icons.folder_open_rounded,
                      title: l10n.bringRecipesHaveFile,
                      onTap: () => Navigator.of(context).pop(BringRecipesChoice.file),
                    ),
                    TouchRow(
                      icon: Icons.devices_rounded,
                      title: l10n.bringRecipesOtherDevice,
                      onTap: () => Navigator.of(context).pop(BringRecipesChoice.transfer),
                    ),
                  ],
                ),
                GroupLabel(
                  l10n.bringRecipesQuestion,
                  large: true,
                  padding: const EdgeInsets.fromLTRB(Space.sm, Space.xxl, Space.sm, Space.sm),
                ),
                TouchGroup(
                  margin: EdgeInsets.zero,
                  children: [
                    for (final app in recipeAppGuides(l10n))
                      TouchRow(icon: app.icon, title: app.title, onTap: () => steps(app.id)),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
