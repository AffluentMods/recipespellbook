import 'dart:convert';
import '../../utils/io_stub.dart' if (dart.library.io) 'dart:io';
import 'package:flutter/material.dart' hide Step;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_provider/path_provider.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:share_plus/share_plus.dart';
import '../../data/localized_units.dart';
import '../../database/database.dart';
import '../../l10n/app_localizations.dart';
import '../../providers/database_provider.dart';
import '../../providers/settings_provider.dart';
import '../../services/auth_service.dart';
import '../../services/family_service.dart';
import '../../services/recipe_print_service.dart';
import '../../services/share_snapshot.dart';
import '../../services/share_file.dart';
import '../../providers/auth_provider.dart';
import '../../theme/app_colors.dart';
import '../../utils/duration_format.dart' show formatDurationMinutes;
import 'app_snackbar.dart';
import 'recipe_print_sheet.dart';
import 'share_link_dialogs.dart';
import '../../utils/responsive_utils.dart';
import '../../utils/share_origin.dart';
import '../../utils/friendly_error.dart';
import 'sheet_chrome.dart';
import 'app_controls.dart';
import '../../theme/tokens.dart';

/// Shows a share sheet for a recipe with multiple options
void showRecipeShareSheet(
    BuildContext context,
    WidgetRef ref,
    Recipe recipe,
    ) {
  Responsive.showAdaptiveSheet(
    context,
    builder: (ctx) => _RecipeShareSheet(recipe: recipe, ref: ref, pageContext: context),
  );
}

class _RecipeShareSheet extends StatelessWidget {
  final Recipe recipe;
  final WidgetRef ref;

  /// The page that opened the sheet. Options close the sheet first, so its
  /// own context is gone by the time they ask a question or report an error.
  final BuildContext pageContext;

  const _RecipeShareSheet({required this.recipe, required this.ref, required this.pageContext});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.only(bottom: Space.xl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SheetTitle(l10n.shareRecipe, subtitle: recipe.title),
            const SizedBox(height: Space.sm),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: Space.md),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _ShareOption(
                    icon: Icons.link,
                    label: l10n.shareLink,
                    onTap: () => _shareLink(context),
                  ),
                  _ShareOption(
                    icon: Icons.text_fields,
                    label: l10n.shareAsText,
                    onTap: () => _shareAsText(context),
                  ),
                  _ShareOption(
                    icon: Icons.file_copy,
                    label: l10n.shareAsFile,
                    onTap: () => _exportRecipe(context),
                  ),
                  _ShareOption(
                    icon: Icons.picture_as_pdf,
                    label: l10n.shareDocument,
                    onTap: () => _shareAsDocument(context),
                  ),
                  _ShareOption(
                    icon: Icons.print,
                    label: l10n.sharePrint,
                    onTap: () => _printRecipe(context),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _shareLink(BuildContext context) async {
    final l10n = AppLocalizations.of(context)!;

    // A share link needs an account (it hosts a 24h copy of the recipe). If the
    // user isn't signed in, prompt sign-in — not a useless title-only share.
    if (!AuthService.instance.isSignedIn) {
      _promptSignIn(context);
      return;
    }

    final origin = shareOrigin(context);
    Navigator.pop(context);
    final linked = await ref.read(recipeDaoProvider).getLinkedRecipes(recipe.id);
    if (!pageContext.mounted) return;
    final includeNotes = await askOneTimeLink(
      pageContext,
      hasNotes: [recipe, ...linked].any((r) => r.notes?.trim().isNotEmpty ?? false),
    );
    if (includeNotes == null) return;
    await _createAndShareLink(l10n, origin, includeNotes);
  }

  /// Makes the link and opens the share sheet with it. When it cannot be
  /// made, says so and offers to try again or to share the recipe as text,
  /// instead of quietly sharing only its title.
  Future<void> _createAndShareLink(AppLocalizations l10n, Rect? origin, bool includeNotes) async {
    // Loading shows on the ROOT overlay and dismiss() is context-independent
    // (static), so it is shown from the page and never guarded on mounted.
    AppSnackbar.loading(pageContext, l10n.generatingLink);

    ShareLinkInfo? link;
    var photosLeftOut = 0;
    try {
      // Photos go up a few at a time; ones not up in time are left out, so
      // a slow connection costs photos, not the link.
      final snapshot = await ShareSnapshotBuilder(ref.read(databaseProvider), includeNotes: includeNotes).recipe(recipe);
      photosLeftOut = snapshot.photosLeftOut;
      link = await FamilyService.instance
          .createShareLink('recipe', recipe.id, snapshot: snapshot.data)
          .timeout(const Duration(seconds: 20));
    } catch (e) {
      debugPrint('[Share] link generation failed: $e');
    } finally {
      // dismiss() does not use the context: the spinner must go even when
      // the page has closed meanwhile.
      // ignore: use_build_context_synchronously
      AppSnackbar.dismiss(pageContext);
    }

    if (link != null) {
      // share_plus rejects uri + text together — send the link inside the text
      // so the title comes along with it.
      await SharePlus.instance.share(ShareParams(
        text: '${recipe.title}\n${link.url}',
        subject: recipe.title,
        sharePositionOrigin: origin,
      ));
      if (photosLeftOut > 0 && pageContext.mounted) {
        AppSnackbar.info(pageContext, l10n.shareLinkPhotosLeftOut(photosLeftOut));
      }
      return;
    }

    if (!pageContext.mounted) return;
    final choice = await showDialog<_LinkFailedChoice>(
      context: pageContext,
      builder: (ctx) {
        final dl10n = AppLocalizations.of(ctx)!;
        return AlertDialog(
          icon: const Icon(Icons.link_off_rounded),
          title: Text(dl10n.shareLinkFailedTitle),
          content: Text(dl10n.shareLinkFailedBody),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: Text(dl10n.actionCancel)),
            TextButton(
              onPressed: () => Navigator.pop(ctx, _LinkFailedChoice.text),
              child: Text(dl10n.shareLinkShareAsText),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(ctx, _LinkFailedChoice.retry),
              child: Text(dl10n.actionRetry),
            ),
          ],
        );
      },
    );
    switch (choice) {
      case _LinkFailedChoice.retry:
        await _createAndShareLink(l10n, origin, includeNotes);
      case _LinkFailedChoice.text:
        await _shareText(l10n, origin);
      case null:
        break;
    }
  }

  /// Prompt sign-in (Google / Apple) so the user can create a share link.
  void _promptSignIn(BuildContext context) {
    final authNotifier = ref.read(authProvider.notifier);
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context)!;
    Responsive.showAdaptiveSheet(
      context,
      builder: (ctx) => Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SheetHandle(top: 0),
            const SizedBox(height: 24),
            Icon(Icons.ios_share, size: 48, color: theme.accentText),
            const SizedBox(height: 16),
            Text(l10n.signInToContinue, style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Text(l10n.shareSignInRequired,
                style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                textAlign: TextAlign.center),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: () async { Navigator.pop(ctx); await authNotifier.signInWithGoogle(); },
                icon: const Text('G', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                label: Text(l10n.continueWithGoogle),
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
              ),
            ),
            if (isAppleSignInAvailable) ...[
              const SizedBox(height: 10),
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: () async { Navigator.pop(ctx); await authNotifier.signInWithApple(); },
                  icon: const Icon(Icons.apple, size: 22),
                  label: Text(l10n.continueWithApple),
                  style: FilledButton.styleFrom(
                    backgroundColor: theme.brightness == Brightness.dark ? Colors.white : Colors.black,
                    foregroundColor: theme.brightness == Brightness.dark ? Colors.black : Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                ),
              ),
            ],
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }

  Future<void> _shareAsText(BuildContext context) async {
    final l10n = AppLocalizations.of(context)!;
    final origin = shareOrigin(context);
    Navigator.pop(context);
    await _shareText(l10n, origin);
  }

  /// Shares the whole recipe as text (with its linked recipes).
  Future<void> _shareText(AppLocalizations l10n, Rect? origin) async {
    final dao = ref.read(recipeDaoProvider);
    final ingredients = await dao.getIngredientsForRecipe(recipe.id);
    final steps = await dao.getStepsForRecipe(recipe.id);
    final linkedRecipes = await dao.getLinkedRecipes(recipe.id);

    final buffer = StringBuffer();
    buffer.writeln('\u{1F4D6} ${recipe.title}');
    buffer.writeln();

    if (recipe.description != null && recipe.description!.isNotEmpty) {
      buffer.writeln(recipe.description);
      buffer.writeln();
    }

    if (recipe.servings != null || recipe.prepTimeMinutes != null || recipe.cookTimeMinutes != null) {
      final meta = <String>[];
      if (recipe.servings != null) meta.add(l10n.shareServings(int.tryParse(recipe.servings!.toString()) ?? 0));
      if (recipe.prepTimeMinutes != null) meta.add(l10n.sharePrep(recipe.prepTimeMinutes!));
      if (recipe.cookTimeMinutes != null) meta.add(l10n.shareCook(recipe.cookTimeMinutes!));
      buffer.writeln(meta.join(' | '));
      buffer.writeln();
    }

    if (ingredients.isNotEmpty) {
      buffer.writeln('\u{1F955} ${l10n.ingredientsTitle}:');
      for (final ing in ingredients) {
        final parts = <String>[];
        if (ing.amount != null) parts.add(ing.amount!);
        if (ing.unit != null) parts.add(ing.unit!);
        parts.add(ing.name);
        buffer.writeln('\u2022 ${parts.join(' ')}');
      }
      buffer.writeln();
    }

    if (steps.isNotEmpty) {
      buffer.writeln('\u{1F4DD} ${l10n.instructionsTitle}:');
      for (var i = 0; i < steps.length; i++) {
        buffer.writeln('${i + 1}. ${steps[i].instruction}');
      }
      buffer.writeln();
    }

    if (recipe.notes != null && recipe.notes!.isNotEmpty) {
      buffer.writeln('\u{1F4A1} ${l10n.notesTitle}:');
      buffer.writeln(recipe.notes);
      buffer.writeln();
    }

    // Include linked recipes
    if (linkedRecipes.isNotEmpty) {
      buffer.writeln('─────────────────────');
      buffer.writeln('\u{1F517} ${l10n.pdfLinkedRecipes}:');
      buffer.writeln();
      for (final linked in linkedRecipes) {
        buffer.writeln('\u{1F4D6} ${linked.title}');
        final linkedIngs = await dao.getIngredientsForRecipe(linked.id);
        final linkedSteps = await dao.getStepsForRecipe(linked.id);
        if (linkedIngs.isNotEmpty) {
          buffer.writeln('\u{1F955} ${l10n.ingredientsTitle}:');
          for (final ing in linkedIngs) {
            final parts = <String>[];
            if (ing.amount != null) parts.add(ing.amount!);
            if (ing.unit != null) parts.add(ing.unit!);
            parts.add(ing.name);
            buffer.writeln('\u2022 ${parts.join(' ')}');
          }
        }
        if (linkedSteps.isNotEmpty) {
          buffer.writeln('\u{1F4DD} ${l10n.instructionsTitle}:');
          for (var i = 0; i < linkedSteps.length; i++) {
            buffer.writeln('${i + 1}. ${linkedSteps[i].instruction}');
          }
        }
        buffer.writeln();
      }
    }

    buffer.writeln(l10n.shareFromApp);

    await SharePlus.instance.share(ShareParams(
      text: buffer.toString(),
      subject: recipe.title,
      sharePositionOrigin: origin,
    ));
  }

  Future<pw.Document> _buildPrintPdf(
    AppLocalizations l10n,
    RecipePrintOptions options,
  ) async {
    final dao = ref.read(recipeDaoProvider);
    final ingredients = await dao.getIngredientsForRecipe(recipe.id);
    final steps = await dao.getStepsForRecipe(recipe.id);
    final linkedRecipes = await dao.getLinkedRecipes(recipe.id);
    final linkedData = <PrintableLinkedRecipe>[];
    for (final linked in linkedRecipes) {
      final ings = await dao.getIngredientsForRecipe(linked.id);
      final sts = await dao.getStepsForRecipe(linked.id);
      linkedData.add((recipe: linked, ingredients: ings, steps: sts));
    }

    final settings = ref.read(settingsProvider);
    return RecipePrintService.buildDocument(
      recipe: recipe,
      ingredients: ingredients,
      steps: steps,
      units: LocalizedUnits(l10n),
      formatTime: (minutes) => formatDurationMinutes(l10n, minutes) ?? '',
      formatServes: l10n.printLabelServes,
      includeImage: options.includePhoto,
      pageFormat: options.paper.pageFormat,
      columnarLayout: settings.ingredientLayout == IngredientLayout.columnar,
      languageCode: l10n.localeName,
      linkedRecipes: linkedData,
      labels: {
        'ingredients': l10n.printLabelIngredients,
        'instructions': l10n.printLabelInstructions,
        'notes': l10n.printLabelNotes,
        'prep': l10n.printLabelPrep,
        'cook': l10n.printLabelCook,
        'footer': l10n.printLabelFooter,
        'page': l10n.printLabelPage,
        'of': l10n.printLabelOf,
      },
    );
  }

  Future<void> _shareAsDocument(BuildContext context) async {
    final l10n = AppLocalizations.of(context)!;
    final origin = shareOrigin(context);
    Navigator.pop(context);
    if (!pageContext.mounted) return;

    final options = await showRecipePrintOptionsSheet(
      pageContext,
      actionLabel: l10n.shareDocument,
      actionIcon: Icons.picture_as_pdf_outlined,
      recipeTitle: recipe.title,
    );
    if (options == null || !pageContext.mounted) return;

    AppSnackbar.info(pageContext, l10n.shareCreatingDocument);

    try {
      final pdf = await _buildPrintPdf(l10n, options);

      final dir = await getTemporaryDirectory();
      final rawName = recipe.title
          .replaceAll(RegExp(r'[^\w\s-]'), '')
          .replaceAll(' ', '_')
          .toLowerCase();
      final filename = rawName.isEmpty ? 'recipe' : rawName;
      final file = File('${dir.path}/$filename.pdf');
      await file.writeAsBytes(await pdf.save());

      final outcome = await shareOrSaveFile(
        file.path,
        subject: recipe.title,
        sharePositionOrigin: origin,
      );
      if (outcome == FileShareOutcome.saved && pageContext.mounted) {
        AppSnackbar.success(pageContext, l10n.successSaved);
      }
    } catch (e) {
      if (pageContext.mounted) {
        AppSnackbar.error(pageContext, friendlyError(l10n, e));
      }
    }
  }

  Future<void> _printRecipe(BuildContext context) async {
    final l10n = AppLocalizations.of(context)!;
    Navigator.pop(context);
    if (!pageContext.mounted) return;

    final options = await showRecipePrintOptionsSheet(
      pageContext,
      actionLabel: l10n.printRecipe,
      recipeTitle: recipe.title,
    );
    if (options == null || !pageContext.mounted) return;

    try {
      final pdf = await _buildPrintPdf(l10n, options);

      await Printing.layoutPdf(
        onLayout: (_) => pdf.save(),
        name: '${recipe.title}.pdf',
        format: options.paper.pageFormat,
      );
    } catch (e) {
      if (pageContext.mounted) {
        AppSnackbar.error(pageContext, friendlyError(l10n, e));
      }
    }
  }

  Future<void> _exportRecipe(BuildContext context) async {
    final origin = shareOrigin(context);
    Navigator.pop(context);

    final dao = ref.read(recipeDaoProvider);
    final linkedRecipes = await dao.getLinkedRecipes(recipe.id);

    // If there are linked recipes, ask the user what to export (from the
    // page: the sheet is closed by now)
    bool includeLinked = false;
    if (linkedRecipes.isNotEmpty && pageContext.mounted) {
      final linkedNames = linkedRecipes.map((r) => r.title).join(', ');
      includeLinked = await showDialog<bool>(
        context: pageContext,
        builder: (ctx) {
          final theme = Theme.of(ctx);
          return AlertDialog(
            title: Text(AppLocalizations.of(ctx)!.exportLinkedTitle),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(AppLocalizations.of(ctx)!.exportLinkedBody(linkedRecipes.length)),
                const SizedBox(height: 8),
                Text(
                  linkedNames,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                    color: ctx.appColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 12),
                Text(AppLocalizations.of(ctx)!.exportLinkedQuestion),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx, false),
                child: Text(AppLocalizations.of(ctx)!.exportOnlyRecipe(recipe.title)),
              ),
              FilledButton(
                onPressed: () => Navigator.pop(ctx, true),
                child: Text(AppLocalizations.of(ctx)!.exportLinkedAll),
              ),
            ],
          );
        },
      ) ?? false;
    }

    if (!pageContext.mounted) return;

    final ingredients = await dao.getIngredientsForRecipe(recipe.id);
    final steps = await dao.getStepsForRecipe(recipe.id);

    // Build ingredient link map: ingredient name -> linked recipe title
    final ingredientLinks = await dao.getIngredientLinksMap(recipe.id);
    final ingredientLinkNames = <String, List<String>>{};
    if (includeLinked) {
      for (final entry in ingredientLinks.entries) {
        final ingId = entry.key;
        final ing = ingredients.where((i) => i.id == ingId).firstOrNull;
        if (ing != null) {
          ingredientLinkNames[ing.name] = entry.value.map((li) => li.recipe.title).toList();
        }
      }
    }

    Map<String, dynamic> buildRecipeData(Recipe r, List<Ingredient> ings, List<Step> stps) {
      return {
        'title': r.title,
        'description': r.description,
        'servings': r.servings,
        'prepTimeMinutes': r.prepTimeMinutes,
        'cookTimeMinutes': r.cookTimeMinutes,
        'sourceUrl': r.sourceUrl,
        'courseId': r.courseId,
        'categoryId': r.categoryId,
        'rating': r.rating,
        'notes': r.notes,
        'nutritionJson': r.nutritionJson,
        'ingredients': ings.map((i) => {
          'amount': i.amount,
          'unit': i.unit,
          'name': i.name,
          'notes': i.notes,
        }).toList(),
        'instructions': stps.map((s) {
          String? imagePath;
          int? duration;
          try {
            imagePath = s.imagePath;
            duration = s.durationMinutes;
          } catch (e) {
            imagePath = null;
            duration = null;
          }
          return {
            'instruction': s.instruction,
            'imagePath': imagePath,
            'durationMinutes': duration,
            'notes': s.notes,
          };
        }).toList(),
      };
    }

    final mainData = buildRecipeData(recipe, ingredients, steps);

    // Add linking info — maps ingredient names to linked recipe titles
    if (includeLinked && ingredientLinkNames.isNotEmpty) {
      mainData['ingredientLinks'] = ingredientLinkNames;
    }

    // Build final export data
    dynamic exportData;
    if (includeLinked && linkedRecipes.isNotEmpty) {
      // Export as array: main recipe + all linked recipes
      final allRecipes = <Map<String, dynamic>>[mainData];
      for (final linked in linkedRecipes) {
        final linkedIngs = await dao.getIngredientsForRecipe(linked.id);
        final linkedSteps = await dao.getStepsForRecipe(linked.id);
        allRecipes.add(buildRecipeData(linked, linkedIngs, linkedSteps));
      }
      exportData = {
        'recipes': allRecipes,
        'links': ingredientLinkNames,
        'exportedFrom': 'Recipe Spellbook',
        'exportDate': DateTime.now().toIso8601String(),
        'version': '3.0',
      };
    } else {
      mainData['exportedFrom'] = 'Recipe Spellbook';
      mainData['exportDate'] = DateTime.now().toIso8601String();
      mainData['version'] = '2.0';
      exportData = mainData;
    }

    final json = const JsonEncoder.withIndent('  ').convert(exportData);

    final dir = await getTemporaryDirectory();
    final filename = recipe.title.replaceAll(RegExp(r'[^\w\s-]'), '').replaceAll(' ', '_').toLowerCase();
    final file = File('${dir.path}/$filename.json');
    await file.writeAsString(json);

    final outcome = await shareOrSaveFile(file.path,
        subject: recipe.title, sharePositionOrigin: origin);
    if (outcome == FileShareOutcome.saved && pageContext.mounted) {
      AppSnackbar.success(pageContext, AppLocalizations.of(pageContext)!.successSaved);
    }
  }
}

/// What to do when a share link could not be made.
enum _LinkFailedChoice { retry, text }

class _ShareOption extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _ShareOption({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.appColors;

    // Equal shares of the width: five fit a phone, whatever the words.
    return Expanded(
      child: Clickable(
        onTap: onTap,
        builder: (context, _) => Column(
          children: [
            Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(color: c.fill, shape: BoxShape.circle),
              child: Icon(icon, color: c.textPrimary, size: 24),
            ),
            const SizedBox(height: Space.sm),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 2),
              child: Text(
                label,
                style: TextStyle(fontSize: 13, height: 1.25, fontWeight: FontWeight.w500, color: c.textPrimary),
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
