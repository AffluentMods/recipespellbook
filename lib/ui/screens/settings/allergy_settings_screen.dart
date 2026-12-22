import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../data/allergen_data.dart';
import '../../../l10n/app_localizations.dart';
import '../../../providers/database_provider.dart';
import '../../../providers/settings_provider.dart';
import '../../../utils/responsive_utils.dart';
import '../../widgets/app_snackbar.dart';
import '../../widgets/recipe_image.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/tokens.dart';
import '../../widgets/app_controls.dart';

/// Provider for dismissed allergy warnings
/// Stores recipe IDs where user has permanently dismissed warnings
final dismissedAllergyWarningsProvider = StateNotifierProvider<DismissedAllergyWarningsNotifier, Map<String, Set<Allergen>>>((ref) {
  return DismissedAllergyWarningsNotifier();
});

class DismissedAllergyWarningsNotifier extends StateNotifier<Map<String, Set<Allergen>>> {
  static const _storageKey = 'dismissed_allergy_warnings';

  DismissedAllergyWarningsNotifier() : super({}) {
    _loadFromStorage();
  }

  Future<void> _loadFromStorage() async {
    final prefs = await SharedPreferences.getInstance();
    final stored = prefs.getStringList(_storageKey) ?? [];

    final Map<String, Set<Allergen>> loaded = {};
    for (final entry in stored) {
      final parts = entry.split('|');
      if (parts.length == 2) {
        final recipeId = parts[0];
        final allergenNames = parts[1].split(',');
        loaded[recipeId] = allergenNames
            .map((name) => Allergen.values.firstWhere(
              (a) => a.name == name,
          orElse: () => Allergen.milk,
        ))
            .toSet();
      }
    }
    state = loaded;
  }

  Future<void> _saveToStorage() async {
    final prefs = await SharedPreferences.getInstance();
    final entries = state.entries.map((e) {
      final allergenNames = e.value.map((a) => a.name).join(',');
      return '${e.key}|$allergenNames';
    }).toList();
    await prefs.setStringList(_storageKey, entries);
  }

  void dismissForRecipe(String recipeId, Set<Allergen> allergens) {
    state = {
      ...state,
      recipeId: {...(state[recipeId] ?? {}), ...allergens},
    };
    _saveToStorage();
  }

  void restoreForRecipe(String recipeId) {
    final newState = Map<String, Set<Allergen>>.from(state);
    newState.remove(recipeId);
    state = newState;
    _saveToStorage();
  }

  void restoreAll() {
    state = {};
    _saveToStorage();
  }

  bool isDismissed(String recipeId, Allergen allergen) {
    return state[recipeId]?.contains(allergen) ?? false;
  }

  Set<Allergen> getDismissedForRecipe(String recipeId) {
    return state[recipeId] ?? {};
  }
}

/// Screen for managing user's allergen/allergy settings with tabs
class AllergySettingsScreen extends ConsumerStatefulWidget {
  const AllergySettingsScreen({super.key});

  @override
  ConsumerState<AllergySettingsScreen> createState() => _AllergySettingsScreenState();
}

class _AllergySettingsScreenState extends ConsumerState<AllergySettingsScreen> {
  /// 0 = my allergies, 1 = recipes whose warning is turned off.
  int _tab = 0;

  static const _major = [
    Allergen.milk,
    Allergen.eggs,
    Allergen.fish,
    Allergen.shellfish,
    Allergen.treeNuts,
    Allergen.peanuts,
    Allergen.wheat,
    Allergen.soy,
    Allergen.sesame,
  ];

  /// Every tap is saved at once, like the other settings.
  void _save(Set<Allergen> picked) =>
      ref.read(settingsProvider.notifier).setAllergens(picked.toList());

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final c = context.appColors;
    final picked = ref.watch(settingsProvider.select((s) => s.allergens)).toSet();
    final turnedOff = ref.watch(dismissedAllergyWarningsProvider).length;

    return Scaffold(
      backgroundColor: c.surface,
      appBar: touchAppBar(
        context,
        l10n.settingsAllergies,
        actions: [
          if (_tab == 0 && picked.isNotEmpty)
            TextButton(
              onPressed: () => _save({}),
              style: TextButton.styleFrom(foregroundColor: c.textSecondary),
              child: Text(l10n.allergyClearAll),
            ),
        ],
      ),
      body: Responsive.constrainWidth(
        context,
        maxWidth: Responsive.settingsGridMaxWidth,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: Space.xl),
              child: TouchTabs<int>(
                segments: [
                  TouchSegment(value: 0, label: l10n.allergyMyAllergies),
                  TouchSegment(
                    value: 1,
                    label: turnedOff == 0 ? l10n.allergyDisabledTab : '${l10n.allergyDisabledTab} ($turnedOff)',
                  ),
                ],
                selected: _tab,
                onChanged: (t) => setState(() => _tab = t),
              ),
            ),
            Expanded(child: _tab == 0 ? _buildAllergies(l10n, picked) : _DisabledWarningsTab()),
          ],
        ),
      ),
    );
  }

  Widget _buildAllergies(AppLocalizations l10n, Set<Allergen> picked) {
    final c = context.appColors;
    final others = Allergen.values.where((a) => !_major.contains(a)).toList();
    return ListView(
      padding: const EdgeInsets.fromLTRB(Space.xl, Space.lg, Space.xl, Space.huge),
      children: [
        Text(l10n.allergyIntro, style: TextStyle(fontSize: 16, height: 1.4, color: c.textPrimary)),
        const SizedBox(height: Space.lg),
        _grid(_major, l10n, picked),
        const SizedBox(height: Space.lg),
        Text(l10n.allergyCheckLabel, style: TextStyle(fontSize: 14, height: 1.4, color: c.textSecondary)),
        GroupLabel(
          l10n.allergyAdditionalTitle,
          large: true,
          padding: const EdgeInsets.only(top: Space.xxl, bottom: Space.md),
        ),
        _grid(others, l10n, picked),
      ],
    );
  }

  Widget _grid(List<Allergen> list, AppLocalizations l10n, Set<Allergen> picked) {
    return LayoutBuilder(builder: (context, box) {
      final columns = box.maxWidth >= 600 ? 3 : 2;
      const gap = 10.0;
      return Column(
        children: [
          for (var i = 0; i < list.length; i += columns) ...[
            if (i > 0) const SizedBox(height: gap),
            IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (var k = 0; k < columns; k++) ...[
                    if (k > 0) const SizedBox(width: gap),
                    Expanded(
                      child: i + k < list.length
                          ? _AllergenCard(
                              label: _getLocalizedAllergenName(list[i + k], l10n),
                              picked: picked.contains(list[i + k]),
                              onTap: () {
                                final a = list[i + k];
                                _save(picked.contains(a) ? ({...picked}..remove(a)) : {...picked, a});
                              },
                            )
                          : const SizedBox.shrink(),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ],
      );
    });
  }

  String _getLocalizedAllergenName(Allergen allergen, AppLocalizations l10n) {
    switch (allergen) {
      case Allergen.milk:
        return l10n.allergenMilk;
      case Allergen.eggs:
        return l10n.allergenEggs;
      case Allergen.fish:
        return l10n.allergenFish;
      case Allergen.shellfish:
        return l10n.allergenShellfish;
      case Allergen.treeNuts:
        return l10n.allergenTreeNuts;
      case Allergen.peanuts:
        return l10n.allergenPeanuts;
      case Allergen.wheat:
        return l10n.allergenWheat;
      case Allergen.soy:
        return l10n.allergenSoy;
      case Allergen.sesame:
        return l10n.allergenSesame;
      case Allergen.mustard:
        return l10n.allergenMustard;
      case Allergen.celery:
        return l10n.allergenCelery;
      case Allergen.lupin:
        return l10n.allergenLupin;
      case Allergen.mollusks:
        return l10n.allergenMollusks;
      case Allergen.sulfites:
        return l10n.allergenSulfites;
      case Allergen.corn:
        return l10n.allergenCorn;
      case Allergen.nightshades:
        return l10n.allergenNightshades;
      case Allergen.gluten:
        return l10n.allergenGluten;
      case Allergen.chocolate:
        return l10n.allergenChocolate;
      case Allergen.caffeine:
        return l10n.allergenCaffeine;
      case Allergen.alcohol:
        return l10n.allergenAlcohol;
      case Allergen.citrus:
        return l10n.allergenCitrus;
      case Allergen.stoneFruits:
        return l10n.allergenStoneFruits;
      case Allergen.coconut:
        return l10n.allergenCoconut;
      case Allergen.garlic:
        return l10n.allergenGarlic;
      case Allergen.onion:
        return l10n.allergenOnion;
      case Allergen.mushrooms:
        return l10n.allergenMushrooms;
      case Allergen.avocado:
        return l10n.allergenAvocado;
      case Allergen.banana:
        return l10n.allergenBanana;
      case Allergen.kiwi:
        return l10n.allergenKiwi;
      case Allergen.latexFoods:
        return l10n.allergenLatexFoods;
      case Allergen.fodmap:
        return l10n.allergenFodmap;
      case Allergen.histamine:
        return l10n.allergenHistamine;
      case Allergen.salicylates:
        return l10n.allergenSalicylates;
      case Allergen.msg:
        return l10n.allergenMsg;
      case Allergen.redMeat:
        return l10n.allergenRedMeat;
      case Allergen.gelatin:
        return l10n.allergenGelatin;
    }
  }
}

/// One allergen to tick: the whole card is the target.
class _AllergenCard extends StatelessWidget {
  final String label;
  final bool picked;
  final VoidCallback onTap;
  const _AllergenCard({required this.label, required this.picked, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final c = context.appColors;
    return Semantics(
      container: true,
      checked: picked,
      child: Material(
        color: c.card,
        shape: RoundedRectangleBorder(
          borderRadius: Radii.cardAll,
          side: picked ? BorderSide(color: c.positive, width: 2) : BorderSide.none,
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 56),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: Space.lg - 2, vertical: Space.sm),
              child: Row(
                children: [
                  Icon(
                    picked ? Icons.check_circle_rounded : Icons.circle_outlined,
                    size: 24,
                    color: picked ? c.positive : c.outline,
                  ),
                  const SizedBox(width: Space.md),
                  Expanded(
                    child: Text(
                      label,
                      style: TextStyle(
                        fontSize: 16,
                        height: 1.2,
                        fontWeight: FontWeight.w500,
                        color: c.textPrimary,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// ============ DISABLED WARNINGS TAB ============

class _DisabledWarningsTab extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context)!;
    final dismissedWarnings = ref.watch(dismissedAllergyWarningsProvider);

    if (dismissedWarnings.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.check_circle_outline,
                size: 64,
                color: theme.colorScheme.outline.withValues(alpha: 0.5),
              ),
              const SizedBox(height: 16),
              Text(
                l10n.allergyNoDisabledTitle,
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                l10n.allergyNoDisabledSubtitle,
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.outline,
                ),
              ),
            ],
          ),
        ),
      );
    }

    final c = context.appColors;
    final entries = dismissedWarnings.entries.toList();
    return ListView(
      padding: const EdgeInsets.fromLTRB(Space.xl, Space.lg, Space.xl, Space.huge),
      children: [
        Text(l10n.allergyDisabledInfo, style: TextStyle(fontSize: 15, height: 1.4, color: c.textSecondary)),
        const SizedBox(height: Space.lg),
        TouchGroup(
          margin: EdgeInsets.zero,
          children: [
            for (final entry in entries)
              _DisabledRecipeTile(
                recipeId: entry.key,
                dismissedAllergens: entry.value,
                onRestore: () {
                  ref.read(dismissedAllergyWarningsProvider.notifier).restoreForRecipe(entry.key);
                  AppSnackbar.info(context, l10n.warningsRestoredForRecipe);
                },
              ),
          ],
        ),
        const SizedBox(height: Space.lg),
        Center(
          child: QuietPill(
            icon: Icons.restore_rounded,
            label: l10n.restoreAllWarnings,
            onPressed: () => _restoreAll(context, ref),
          ),
        ),
      ],
    );
  }

  void _restoreAll(BuildContext context, WidgetRef ref) async {
    final l10n = AppLocalizations.of(context)!;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.restoreAllWarningsQuestion),
        content: Text(
          l10n.restoreAllWarningsDesc,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(l10n.actionCancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(l10n.restoreAll),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      ref.read(dismissedAllergyWarningsProvider.notifier).restoreAll();
      if (context.mounted) {
        AppSnackbar.info(context, l10n.allWarningsRestored);
      }
    }
  }
}

class _DisabledRecipeTile extends ConsumerWidget {
  final String recipeId;
  final Set<Allergen> dismissedAllergens;
  final VoidCallback onRestore;

  const _DisabledRecipeTile({
    required this.recipeId,
    required this.dismissedAllergens,
    required this.onRestore,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.appColors;
    final l10n = AppLocalizations.of(context)!;
    final dao = ref.watch(recipeDaoProvider);

    return FutureBuilder(
      future: dao.getRecipeById(recipeId),
      builder: (context, snapshot) {
        final recipe = snapshot.data;
        final recipeName = recipe?.title ?? recipeId;
        return Padding(
          padding: const EdgeInsets.all(Space.md),
          child: Row(
            children: [
              ClipRRect(
                borderRadius: Radii.lgAll,
                child: RecipeImage.thumbnail(
                  imagePath: recipe?.imagePath,
                  recipeId: recipeId,
                  recipeName: recipeName,
                  course: recipe?.courseId,
                  category: recipe?.categoryId,
                  width: 56,
                  height: 56,
                ),
              ),
              const SizedBox(width: Space.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      recipeName,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(fontSize: 16, height: 1.25, fontWeight: FontWeight.w600, color: c.textPrimary),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      dismissedAllergens.map((a) => a.getLocalizedName(l10n)).join(', '),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(fontSize: 14, height: 1.3, color: c.textTertiary),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: Space.sm),
              IconButton(
                onPressed: onRestore,
                icon: const Icon(Icons.restore_rounded),
                color: c.textSecondary,
                tooltip: l10n.allergyRestoreWarnings,
              ),
            ],
          ),
        );
      },
    );
  }
}
