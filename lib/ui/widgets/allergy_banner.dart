import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../data/allergen_data.dart';
import '../../l10n/app_localizations.dart';
import '../../providers/allergy_provider.dart';
import '../../providers/settings_provider.dart';
import '../../services/allergy_check_service.dart';
import '../../theme/app_colors.dart';
import '../../theme/tokens.dart';
import 'app_snackbar.dart';

/// What a recipe means for the allergies the user set: a warning with the
/// ingredients it is about, or a line saying nothing was found or that the
/// recipe could not be checked. Nothing at all without allergies set.
class AllergyBanner extends ConsumerStatefulWidget {
  const AllergyBanner({super.key, required this.recipeId, required this.lines});

  final String recipeId;

  /// The recipe's own ingredients. Linked recipes are looked up here.
  final List<AllergyLine> lines;

  @override
  ConsumerState<AllergyBanner> createState() => _AllergyBannerState();
}

class _AllergyBannerState extends ConsumerState<AllergyBanner> {
  /// Closed for now. Another allergen that turns up later still warns.
  final _closed = <Allergen>{};

  /// What the warning showed when it was closed, while asking about it.
  Set<Allergen> _asking = const {};

  AllergyCheck? _check;
  Object? _checkedFor;

  AllergyCheck _checkFor(List<Allergen> allergies, List<List<AllergyLine>> linked, String language) {
    // The page rebuilds while scrolling; the ingredients rarely change.
    final inputs = (Object.hashAll(widget.lines), Object.hashAll(linked.expand((l) => l)), linked.length,
        Object.hashAll(allergies), language);
    if (_check == null || inputs != _checkedFor) {
      _checkedFor = inputs;
      _check = checkAllergies(widget.lines, among: allergies, appLanguage: language, linked: linked);
    }
    return _check!;
  }

  @override
  Widget build(BuildContext context) {
    final allergies = ref.watch(settingsProvider.select((s) => s.allergens));
    if (allergies.isEmpty) return const SizedBox.shrink();
    final l10n = AppLocalizations.of(context)!;

    final linked = ref.watch(linkedAllergyLinesProvider(widget.recipeId));
    final check = _checkFor(
      allergies,
      // An empty recipe counts as one that could not be read.
      linked.valueOrNull ?? (linked.hasError ? const [[]] : const []),
      Localizations.localeOf(context).languageCode,
    );
    if (_asking.isNotEmpty) return _prompt(l10n);

    if (check.found.isEmpty) {
      // Say nothing until the linked recipes are read too.
      if (linked.isLoading && !linked.hasValue) return const SizedBox.shrink();
      return _StatusLine(
        icon: check.complete ? Icons.check_circle_outline : Icons.help_outline,
        text: check.complete ? l10n.allergyNothingFound : l10n.allergyNotChecked,
      );
    }

    final dismissed = ref.watch(dismissedAllergyWarningsProvider)[widget.recipeId] ?? const <Allergen>{};
    final shown = {
      for (final MapEntry(key: allergen, value: names) in check.found.entries)
        if (!dismissed.contains(allergen) && !_closed.contains(allergen)) allergen: names,
    };
    if (shown.isEmpty) return const SizedBox.shrink();
    return _warning(l10n, shown, complete: check.complete);
  }

  Widget _warning(AppLocalizations l10n, Map<Allergen, List<String>> shown, {required bool complete}) {
    final theme = Theme.of(context);
    final onColor = theme.colorScheme.onErrorContainer;
    final body = theme.textTheme.bodySmall?.copyWith(color: onColor);
    return Semantics(
      container: true,
      liveRegion: true,
      child: Material(
        color: theme.colorScheme.errorContainer,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(color: theme.colorScheme.error),
        ),
        clipBehavior: Clip.antiAlias,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 8, 12),
              child: Row(
                children: [
                  Icon(Icons.warning_amber_rounded, color: onColor, size: 24),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l10n.allergyWarningTitle,
                          style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.bold, color: onColor),
                        ),
                        const SizedBox(height: 4),
                        Text(l10n.allergyWarningContains, style: body),
                        for (final MapEntry(key: allergen, value: names) in shown.entries)
                          Text.rich(
                            TextSpan(children: [
                              TextSpan(
                                text: allergen.getLocalizedName(l10n),
                                style: const TextStyle(fontWeight: FontWeight.w700),
                              ),
                              TextSpan(text: ': ${names.join(', ')}'),
                            ]),
                            style: body,
                          ),
                        if (!complete) ...[
                          const SizedBox(height: 4),
                          Text(l10n.allergyPartlyChecked, style: body),
                        ],
                      ],
                    ),
                  ),
                  IconButton(
                    icon: Icon(Icons.close, color: onColor, size: 20),
                    tooltip: l10n.allergyDismissTooltip,
                    onPressed: () => setState(() {
                      _closed.addAll(shown.keys);
                      _asking = shown.keys.toSet();
                    }),
                  ),
                ],
              ),
            ),
            InkWell(
              onTap: () => context.push('/settings/allergies'),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                color: theme.colorScheme.error.withValues(alpha: 0.15),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.settings, size: 16, color: theme.colorScheme.error),
                    const SizedBox(width: 8),
                    Flexible(
                      child: Text(
                        l10n.allergyManageSettings,
                        style: theme.textTheme.labelMedium?.copyWith(
                          color: theme.colorScheme.error,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _prompt(AppLocalizations l10n) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: theme.colorScheme.outline.withValues(alpha: 0.2)),
      ),
      child: Row(
        children: [
          Icon(Icons.notifications_off_outlined, color: theme.colorScheme.outline),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              l10n.allergyDisablePrompt,
              style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
            ),
          ),
          const SizedBox(width: 8),
          TextButton(onPressed: () => setState(() => _asking = const {}), child: Text(l10n.no)),
          FilledButton(
            onPressed: () {
              // Only what the warning named: an ingredient added later that
              // brings another allergen has to warn again.
              ref.read(dismissedAllergyWarningsProvider.notifier).dismissForRecipe(widget.recipeId, _asking);
              setState(() => _asking = const {});
              AppSnackbar.info(context, l10n.allergyDisabledForRecipe);
            },
            child: Text(l10n.yes),
          ),
        ],
      ),
    );
  }
}

class _StatusLine extends StatelessWidget {
  const _StatusLine({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    final color = context.appColors.textSecondary;
    return Row(
      children: [
        Icon(icon, size: 16, color: color),
        const SizedBox(width: Space.sm),
        Expanded(child: Text(text, style: TextStyle(fontSize: 13, color: color))),
      ],
    );
  }
}

/// The names of the user's allergens in a recipe, for cards. Null when there
/// are none, or when the user turned the warning off for all of them.
String? watchAllergyLabel(BuildContext context, WidgetRef ref, String recipeId) {
  final found = ref.watch(libraryAllergiesProvider.select((all) => all.valueOrNull?.found[recipeId]));
  if (found == null) return null;
  final dismissed = ref.watch(dismissedAllergyWarningsProvider.select((d) => d[recipeId]));
  final l10n = AppLocalizations.of(context)!;
  final names = [
    for (final allergen in found)
      if (!(dismissed?.contains(allergen) ?? false)) allergen.getLocalizedName(l10n),
  ];
  return names.isEmpty ? null : '${l10n.allergenContains}: ${names.join(', ')}';
}

/// The warning sign on recipe cards, rows and planned meals. Takes no room
/// when the recipe has none of the user's allergens.
class AllergyMark extends ConsumerWidget {
  const AllergyMark({
    super.key,
    required this.recipeId,
    this.size = 16,
    this.color,
    this.padding = EdgeInsets.zero,
    this.onPhoto = false,
    this.tooltip = true,
  });

  final String? recipeId;
  final double size;
  final Color? color;
  final EdgeInsets padding;

  /// On a disc that stays legible over a picture.
  final bool onPhoto;

  /// Off where a long press already means something else.
  final bool tooltip;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final id = recipeId;
    final label = id == null ? null : watchAllergyLabel(context, ref, id);
    if (label == null) return const SizedBox.shrink();
    Widget mark = Icon(
      Icons.warning_amber_rounded,
      size: size,
      color: color ?? Theme.of(context).colorScheme.error,
      semanticLabel: tooltip ? null : label,
    );
    if (onPhoto) {
      mark = Container(
        width: 26,
        height: 26,
        decoration: BoxDecoration(
          color: context.appColors.surface.withValues(alpha: 0.9),
          shape: BoxShape.circle,
        ),
        child: mark,
      );
    }
    if (tooltip) mark = Tooltip(message: label, child: mark);
    return Padding(padding: padding, child: mark);
  }
}
