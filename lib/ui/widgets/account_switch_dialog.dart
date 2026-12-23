import 'package:flutter/material.dart';

import '../../l10n/app_localizations.dart';
import '../../providers/library_provider.dart';
import '../../services/auth_service.dart';
import '../../theme/app_colors.dart';
import '../../theme/tokens.dart';
import 'app_controls.dart';

/// Another account signed in on a device that holds [recipes] recipes of
/// somebody else, or with none other things of theirs. Null when the question is closed without an answer.
Future<LibraryChoice?> askWhoseRecipes(BuildContext context, AuthUser user, int recipes) {
  final l10n = AppLocalizations.of(context)!;
  return showDialog<LibraryChoice>(
    context: context,
    barrierDismissible: false,
    builder: (ctx) {
      final c = ctx.appColors;
      Widget choice(Widget row) => Material(
            color: c.surface,
            borderRadius: Radii.xlAll,
            clipBehavior: Clip.antiAlias,
            child: row,
          );
      return AlertDialog(
        title: Text(recipes == 0 ? l10n.accountSwitchOtherTitle : l10n.accountSwitchTitle),
        scrollable: true,
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(recipes == 0 ? l10n.accountSwitchOtherBody : l10n.accountSwitchBody(recipes),
                style: TextStyle(fontSize: 15, height: 1.4, color: c.textSecondary)),
            const SizedBox(height: Space.lg),
            // First, as the one that cannot mix two people's recipes.
            choice(
              TouchRow(
                icon: Icons.folder_shared_outlined,
                title: l10n.accountSwitchSeparate,
                subtitle: recipes == 0 ? l10n.accountSwitchOtherSeparate : l10n.accountSwitchSeparateDetail,
                chevron: false,
                onTap: () => Navigator.pop(ctx, LibraryChoice.separate),
              ),
            ),
            const SizedBox(height: Space.sm),
            choice(
              TouchRow(
                icon: Icons.library_add_outlined,
                title: recipes == 0 ? l10n.accountSwitchOtherAdd : l10n.accountSwitchAdd,
                subtitle: recipes == 0 ? l10n.accountSwitchOtherAddDetail : l10n.accountSwitchAddDetail,
                chevron: false,
                onTap: () => Navigator.pop(ctx, LibraryChoice.add),
              ),
            ),
          ],
        ),
        actions: [TextButton(onPressed: () => Navigator.pop(ctx), child: Text(l10n.actionCancel))],
      );
    },
  );
}
