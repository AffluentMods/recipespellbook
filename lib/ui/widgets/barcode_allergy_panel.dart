import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/allergen_data.dart';
import '../../l10n/app_localizations.dart';
import '../../providers/settings_provider.dart';
import '../../services/product_allergy_check.dart';
import '../../theme/app_colors.dart';
import '../../theme/tokens.dart';

/// What a scanned product means for the allergies the user set. Nothing at
/// all without allergies set.
class BarcodeAllergyPanel extends ConsumerWidget {
  const BarcodeAllergyPanel({
    super.key,
    this.name,
    this.ingredients = const [],
    this.allergensTags = const [],
    this.tracesTags = const [],
  });

  final String? name;
  final List<String> ingredients;
  final List<String> allergensTags;
  final List<String> tracesTags;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final allergies = ref.watch(settingsProvider.select((s) => s.allergens));
    if (allergies.isEmpty) return const SizedBox.shrink();
    final l10n = AppLocalizations.of(context)!;
    final check = checkProductAllergies(
      name: name,
      ingredients: ingredients,
      allergensTags: allergensTags,
      tracesTags: tracesTags,
      among: allergies,
      appLanguage: Localizations.localeOf(context).languageCode,
    );
    String names(List<Allergen> allergens) => allergens.map((a) => a.getLocalizedName(l10n)).join(', ');

    final found = check.contains.isNotEmpty || check.traces.isNotEmpty;
    final scheme = Theme.of(context).colorScheme;
    final colors = context.appColors;
    final onColor = found ? scheme.onErrorContainer : colors.textSecondary;
    return Container(
      margin: const EdgeInsets.only(top: Space.lg),
      padding: const EdgeInsets.all(Space.md),
      decoration: BoxDecoration(
        color: found ? scheme.errorContainer : scheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(12),
        border: found ? Border.all(color: scheme.error) : null,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            found
                ? Icons.warning_amber_rounded
                : check.complete
                    ? Icons.check_circle_outline
                    : Icons.help_outline,
            size: 20,
            color: onColor,
          ),
          const SizedBox(width: Space.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (check.contains.isNotEmpty)
                  Text(
                    l10n.barcodeAllergyContains(names(check.contains)),
                    style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: onColor),
                  ),
                if (check.traces.isNotEmpty)
                  Text(
                    l10n.barcodeAllergyTraces(names(check.traces)),
                    style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: onColor),
                  ),
                if (!found || !check.complete)
                  Text(
                    found
                        ? l10n.allergyPartlyChecked
                        : check.complete
                            ? l10n.barcodeAllergyNone
                            : l10n.barcodeAllergyUnknown,
                    style: TextStyle(fontSize: 13, color: onColor),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
