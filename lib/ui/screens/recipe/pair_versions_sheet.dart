// © 2026 Affluent Labs LLC. All rights reserved.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:recipespellbook/l10n/app_localizations.dart';
import 'package:uuid/uuid.dart';

import '../../../database/database.dart';
import '../../../models/recipe_extras.dart';
import '../../../models/recipe_pair.dart';
import '../../../providers/database_provider.dart';
import '../../../providers/recipe_pairs_provider.dart';
import '../../../services/collab_service.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/tokens.dart';
import '../../../utils/recipe_title.dart';
import '../../../utils/responsive_utils.dart';
import '../../widgets/app_snackbar.dart';
import '../../widgets/sheet_chrome.dart';
import '../../widgets/version_switch.dart';

/// Opens the "Add another version" sheet for [recipe].
///
/// The user chooses whether [recipe] is the At home or Chef version, then
/// either copies [recipe] into the editor as the other version or picks an
/// existing recipe from the library to pair with.
Future<void> showPairVersionsSheet(
  BuildContext context,
  WidgetRef ref, {
  required Recipe recipe,
  VoidCallback? onPaired,
}) {
  return Responsive.showAdaptiveSheet<void>(
    context,
    builder: (ctx) => _PairVersionsSheet(
      recipe: recipe,
      parentContext: context,
      onPaired: onPaired,
    ),
  );
}

class _PairVersionsSheet extends ConsumerStatefulWidget {
  final Recipe recipe;
  final BuildContext parentContext;
  final VoidCallback? onPaired;

  const _PairVersionsSheet({
    required this.recipe,
    required this.parentContext,
    this.onPaired,
  });

  @override
  ConsumerState<_PairVersionsSheet> createState() => _PairVersionsSheetState();
}

class _PairVersionsSheetState extends ConsumerState<_PairVersionsSheet> {
  PairRole _thisRole = PairRole.home;
  bool _pickingExisting = false;
  bool _busy = false;
  final TextEditingController _searchController = TextEditingController();
  String _query = '';
  List<Recipe>? _candidates;
  Map<String, String> _cookbookNames = const {};

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  bool _canEditCookbook(String cookbookId) =>
      !CollabService.instance.isCollabCookbook(cookbookId) ||
      CollabService.instance.canEditCookbook(cookbookId);

  /// Rechecks live DB rows and edit permissions for every recipe [pairRecipes]
  /// would mutate: every recipe in [targetIds] AND any displaced old partner
  /// whose back-link would be cleared. Returns false without writing if any
  /// affected recipe is missing or lives in a read-only shared cookbook.
  Future<bool> _hasEditPermissionForPair(
    RecipeDao dao,
    List<String> targetIds,
  ) async {
    final targetSet = targetIds.toSet();
    for (final id in targetSet) {
      final fresh = await dao.getRecipeById(id);
      if (fresh == null || !_canEditCookbook(fresh.cookbookId)) {
        return false;
      }
      final oldPartnerId = RecipeExtras.parse(fresh.extrasJson).pair?.withId;
      if (oldPartnerId != null && !targetSet.contains(oldPartnerId)) {
        final displaced = await dao.getRecipeByIdIncludingDeleted(oldPartnerId);
        if (displaced != null &&
            RecipeExtras.parse(displaced.extrasJson).pair?.withId == fresh.id &&
            !_canEditCookbook(displaced.cookbookId)) {
          return false;
        }
      }
    }
    return true;
  }

  Future<void> _loadCandidates() async {
    final recipeDao = ref.read(recipeDaoProvider);
    final cookbookDao = ref.read(cookbookDaoProvider);
    final all = await recipeDao.getAllRecipes();
    final cookbooks = await cookbookDao.getAllCookbooks();
    if (!mounted) return;
    final names = <String, String>{
      for (final cb in cookbooks) cb.id: cb.name,
    };
    final byId = {for (final r in all) r.id: r};
    final eligible = all.where((r) {
      if (r.id == widget.recipe.id) return false;
      if (r.deletedAt != null) return false;
      if (!_canEditCookbook(r.cookbookId)) return false;
      final oldPartnerId = RecipeExtras.parse(r.extrasJson).pair?.withId;
      if (oldPartnerId != null && oldPartnerId != widget.recipe.id) {
        final displaced = byId[oldPartnerId];
        if (displaced != null &&
            RecipeExtras.parse(displaced.extrasJson).pair?.withId == r.id &&
            !_canEditCookbook(displaced.cookbookId)) {
          return false;
        }
      }
      return true;
    }).toList();
    setState(() {
      _cookbookNames = names;
      _candidates = eligible;
    });
  }

  Future<void> _startFromCopy() async {
    if (_busy) return;
    setState(() => _busy = true);
    final l10n = AppLocalizations.of(context)!;
    final dao = ref.read(recipeDaoProvider);
    final newId = 'recipe_${const Uuid().v4()}';
    try {
      final paired = await dao.transaction(() async {
        final allowed =
            await _hasEditPermissionForPair(dao, [widget.recipe.id]);
        if (!allowed) return false;
        await dao.duplicateRecipe(widget.recipe.id, newId: newId);
        final homeId = _thisRole == PairRole.home ? widget.recipe.id : newId;
        final chefId = _thisRole == PairRole.chef ? widget.recipe.id : newId;
        await dao.pairRecipes(homeId, chefId);
        return true;
      });
      if (!paired) {
        if (mounted) {
          setState(() => _busy = false);
          AppSnackbar.error(context, l10n.bookScanReadOnly);
        }
        return;
      }
      ref.invalidate(recipePairsProvider);
      if (!mounted) return;
      Navigator.of(context).pop();
      widget.onPaired?.call();
      if (widget.parentContext.mounted) {
        AppSnackbar.success(widget.parentContext, l10n.versionPaired);
        final router = GoRouter.maybeOf(widget.parentContext);
        if (router != null) {
          router.push('/recipe/$newId/edit');
        }
      }
    } catch (e) {
      if (mounted) {
        setState(() => _busy = false);
        AppSnackbar.error(context, e.toString());
      }
    }
  }

  Future<void> _pairWithExisting(Recipe other) async {
    if (_busy) return;
    setState(() => _busy = true);
    final l10n = AppLocalizations.of(context)!;
    final dao = ref.read(recipeDaoProvider);
    try {
      final paired = await dao.transaction(() async {
        final allowed =
            await _hasEditPermissionForPair(dao, [widget.recipe.id, other.id]);
        if (!allowed) return false;
        final homeId = _thisRole == PairRole.home ? widget.recipe.id : other.id;
        final chefId = _thisRole == PairRole.chef ? widget.recipe.id : other.id;
        await dao.pairRecipes(homeId, chefId);
        return true;
      });
      if (!paired) {
        if (mounted) {
          setState(() => _busy = false);
          AppSnackbar.error(context, l10n.bookScanReadOnly);
        }
        return;
      }
      ref.invalidate(recipePairsProvider);
      if (!mounted) return;
      Navigator.of(context).pop();
      widget.onPaired?.call();
      if (widget.parentContext.mounted) {
        AppSnackbar.success(widget.parentContext, l10n.versionPaired);
      }
    } catch (e) {
      if (mounted) {
        setState(() => _busy = false);
        AppSnackbar.error(context, e.toString());
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final c = context.appColors;
    final theme = Theme.of(context);
    final otherRoleLabel = versionRoleLabel(l10n, _thisRole.opposite);

    return SafeArea(
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.sizeOf(context).height * 0.82,
        ),
        child: _pickingExisting
            ? _buildPickerView(context, l10n, c, theme, otherRoleLabel)
            : _buildChoiceView(context, l10n, c, theme, otherRoleLabel),
      ),
    );
  }

  Widget _buildChoiceView(
    BuildContext context,
    AppLocalizations l10n,
    AppColors c,
    ThemeData theme,
    String otherRoleLabel,
  ) {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(Space.lg, 0, Space.lg, Space.lg),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SheetTitle(l10n.versionAddAnother),
          const SizedBox(height: Space.sm),
          Text(
            l10n.versionThisRecipeIs,
            style: theme.textTheme.labelLarge?.copyWith(
              color: c.textSecondary,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: Space.sm),
          VersionSwitch(
            role: _thisRole,
            enabled: !_busy,
            onChanged: (next) => setState(() => _thisRole = next),
          ),
          const SizedBox(height: Space.lg),
          Text(
            l10n.versionForTheOther(otherRoleLabel),
            style: theme.textTheme.labelLarge?.copyWith(
              color: c.textSecondary,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: Space.sm),
          _PairOptionCard(
            icon: Icons.copy_all_rounded,
            title: l10n.versionStartFromCopy,
            subtitle: l10n.versionStartFromCopySubtitle,
            enabled: !_busy,
            onTap: _startFromCopy,
          ),
          const SizedBox(height: Space.sm),
          _PairOptionCard(
            icon: Icons.link_rounded,
            title: l10n.versionPickExisting,
            subtitle: l10n.versionPickExistingSubtitle,
            enabled: !_busy,
            onTap: () {
              setState(() => _pickingExisting = true);
              if (_candidates == null) _loadCandidates();
            },
          ),
        ],
      ),
    );
  }

  Widget _buildPickerView(
    BuildContext context,
    AppLocalizations l10n,
    AppColors c,
    ThemeData theme,
    String otherRoleLabel,
  ) {
    final pairs = ref.watch(recipePairsProvider).valueOrNull ?? const {};
    final q = _query.trim().toLowerCase();
    final filtered = (_candidates ?? const <Recipe>[]).where((r) {
      if (q.isEmpty) return true;
      return r.title.toLowerCase().contains(q) ||
          (_cookbookNames[r.cookbookId]?.toLowerCase().contains(q) ?? false);
    }).toList();

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(Space.sm, Space.xs, Space.md, Space.xs),
          child: Row(
            children: [
              IconButton(
                icon: const Icon(Icons.arrow_back_rounded),
                tooltip: MaterialLocalizations.of(context).backButtonTooltip,
                onPressed: _busy
                    ? null
                    : () => setState(() => _pickingExisting = false),
              ),
              const SizedBox(width: Space.xs),
              Expanded(
                child: Text(
                  l10n.versionPickTitle(otherRoleLabel),
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: c.textPrimary,
                  ),
                ),
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(Space.lg, 0, Space.lg, Space.sm),
          child: TextField(
            controller: _searchController,
            onChanged: (v) => setState(() => _query = v),
            decoration: InputDecoration(
              prefixIcon: const Icon(Icons.search_rounded, size: 20),
              hintText: MaterialLocalizations.of(context).searchFieldLabel,
              isDense: true,
              filled: true,
              fillColor: c.card,
              border: OutlineInputBorder(
                borderRadius: Radii.mdAll,
                borderSide: BorderSide(color: c.hairline),
              ),
            ),
          ),
        ),
        const Divider(height: 1),
        Flexible(
          child: _candidates == null
              ? const Padding(
                  padding: EdgeInsets.all(Space.xl),
                  child: Center(child: CircularProgressIndicator()),
                )
              : filtered.isEmpty
                  ? Padding(
                      padding: const EdgeInsets.all(Space.xl),
                      child: Center(
                        child: Text(
                          l10n.versionPickEmpty,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: c.textTertiary,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ),
                    )
                  : ListView.separated(
                      shrinkWrap: true,
                      itemCount: filtered.length,
                      separatorBuilder: (_, _) =>
                          Divider(height: 1, color: c.hairline),
                      itemBuilder: (ctx, i) {
                        final item = filtered[i];
                        final existingPair = pairs[item.id];
                        final cbName = _cookbookNames[item.cookbookId] ?? '';
                        return ListTile(
                          enabled: !_busy,
                          title: Text(
                            normalizeTitle(item.title).title,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                          subtitle: (existingPair != null || cbName.isNotEmpty)
                              ? VersionMetaLine(
                                  role: existingPair?.role,
                                  meta: cbName,
                                )
                              : null,
                          trailing: Icon(
                            Icons.chevron_right_rounded,
                            color: c.textTertiary,
                          ),
                          onTap: () => _pairWithExisting(item),
                        );
                      },
                    ),
        ),
      ],
    );
  }
}

class _PairOptionCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final bool enabled;
  final VoidCallback onTap;

  const _PairOptionCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.enabled,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.appColors;
    final theme = Theme.of(context);
    return Material(
      color: c.card,
      shape: RoundedRectangleBorder(
        borderRadius: Radii.cardAll,
        side: BorderSide(color: c.hairline),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: enabled ? onTap : null,
        child: Padding(
          padding: const EdgeInsets.all(Space.md),
          child: Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: c.accent.withValues(alpha: 0.12),
                  borderRadius: Radii.mdAll,
                ),
                child: Icon(icon, color: c.accentText, size: 22),
              ),
              const SizedBox(width: Space.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: c.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: c.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: Space.sm),
              Icon(Icons.chevron_right_rounded, color: c.textTertiary),
            ],
          ),
        ),
      ),
    );
  }
}
