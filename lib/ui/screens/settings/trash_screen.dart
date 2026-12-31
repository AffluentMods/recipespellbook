import 'package:flutter/material.dart';
import '../../../utils/native_file_image.dart';
import '../../../utils/responsive_utils.dart';
import '../../../utils/friendly_error.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:recipespellbook/l10n/app_localizations.dart';
import '../../../database/database.dart';
import '../../../providers/auth_provider.dart';
import '../../../providers/database_provider.dart';
import '../../../providers/subscription_provider.dart';
import '../../../providers/sync_provider.dart';
import '../../../services/feature_gate.dart';
import '../../widgets/app_refresh_indicator.dart';
import '../../widgets/app_snackbar.dart';
import '../../widgets/recipe_image.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/tokens.dart';
import '../../../utils/text_scale.dart';
import '../../widgets/app_controls.dart';

// Provider for deleted recipes
final deletedRecipesProvider = StreamProvider<List<Recipe>>((ref) {
  final dao = ref.watch(recipeDaoProvider);
  return dao.watchDeletedRecipes();
});

/// Cookbooks in the trash, each with the number of recipes a restore brings back.
final deletedCookbooksProvider = StreamProvider<List<(Cookbook, int)>>((ref) {
  final dao = ref.watch(cookbookDaoProvider);
  return dao.watchDeletedCookbooks().asyncMap(
      (cookbooks) async => [for (final c in cookbooks) (c, await dao.countTrashedWith(c))]);
});

class TrashScreen extends ConsumerStatefulWidget {
  const TrashScreen({super.key});

  @override
  ConsumerState<TrashScreen> createState() => _TrashScreenState();
}

class _TrashScreenState extends ConsumerState<TrashScreen> {
  final Set<String> _selected = {};
  bool _selectMode = false;

  /// While the sync before emptying the trash runs.
  bool _syncing = false;

  /// How long that sync may take before the user is asked.
  static const _syncPatience = Duration(seconds: 15);

  void _toggleSelect(String id) {
    setState(() {
      if (_selected.contains(id)) {
        _selected.remove(id);
        if (_selected.isEmpty) _selectMode = false;
      } else {
        _selected.add(id);
      }
    });
  }

  void _selectAll(List<Recipe> recipes) {
    setState(() {
      _selected.addAll(recipes.map((r) => r.id));
    });
  }

  void _deselectAll() {
    setState(() {
      _selected.clear();
      _selectMode = false;
    });
  }

  void _enterSelectMode(String id) {
    setState(() {
      _selectMode = true;
      _selected.add(id);
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final deletedRecipesAsync = ref.watch(deletedRecipesProvider);
    final cookbooks = ref.watch(deletedCookbooksProvider).value ?? const [];
    final c = context.appColors;

    return Scaffold(
      backgroundColor: c.surface,
      appBar: AppBar(
        leading: _selectMode
            ? IconButton(
                icon: const Icon(Icons.close),
                tooltip: AppLocalizations.of(context)!.selectionClear,
          onPressed: _deselectAll,
              )
            : null,
        backgroundColor: c.surface,
        centerTitle: false,
        titleSpacing: _selectMode || Navigator.of(context).canPop() ? 0 : Space.xl,
        title: TouchPageTitle(_selectMode ? l10n.trashSelectedCount(_selected.length) : l10n.trashTitle),
        actions: [
          if (_selectMode) ...[
            deletedRecipesAsync.whenOrNull(
              data: (recipes) => IconButton(
                icon: Icon(_selected.length == recipes.length
                    ? Icons.deselect
                    : Icons.select_all),
                tooltip: _selected.length == recipes.length
                    ? l10n.deselectAll
                    : l10n.selectAll,
                onPressed: () {
                  if (_selected.length == recipes.length) {
                    _deselectAll();
                  } else {
                    _selectAll(recipes);
                  }
                },
              ),
            ) ?? const SizedBox.shrink(),
            IconButton(
              icon: const Icon(Icons.restore),
              tooltip: l10n.trashRestore,
              onPressed: _selected.isEmpty
                  ? null
                  : () => _bulkRestore(context, ref),
            ),
            IconButton(
              icon: Icon(Icons.delete_forever, color: theme.colorScheme.error),
              tooltip: l10n.trashDeletePermanently,
              onPressed: _selected.isEmpty
                  ? null
                  : () => _showBulkDeleteConfirmation(context, ref),
            ),
          ],
        ],
      ),
      body: Responsive.constrainWidth(context, maxWidth: Responsive.settingsListMaxWidth, child: deletedRecipesAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text(friendlyError(l10n, e, what: l10n.errorLoadFailed))),
        data: (recipes) {
          if (recipes.isEmpty && cookbooks.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.delete_outline,
                    size: 80,
                    color: theme.colorScheme.outline.withValues(alpha: 0.5),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    l10n.trashEmpty,
                    style: theme.textTheme.titleMedium?.copyWith(
                      color: theme.colorScheme.outline,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    l10n.trashEmptySubtitle,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.outline,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            );
          }

          // Clean up stale selections
          _selected.removeWhere((id) => !recipes.any((r) => r.id == id));

          return AppRefreshIndicator(
            child: ListView.builder(
              padding: const EdgeInsets.fromLTRB(Space.lg, Space.sm, Space.lg, Space.huge),
              // The line above the list and "Empty trash" below it.
              itemCount: recipes.length + 2,
              itemBuilder: (context, i) {
                if (i == 0) {
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Padding(
                        padding: const EdgeInsets.fromLTRB(Space.xs, 0, Space.xs, Space.lg),
                        child: Text(
                          l10n.trashIntro,
                          style: TextStyle(fontSize: 15, height: 1.4, color: c.textSecondary),
                        ),
                      ),
                      if (cookbooks.isNotEmpty && !_selectMode) ...[
                        TouchGroupLabel(l10n.cookbooksTitle),
                        TouchGroup(
                          margin: EdgeInsets.zero,
                          children: [for (final (cookbook, count) in cookbooks) _cookbookRow(cookbook, count)],
                        ),
                        if (recipes.isNotEmpty) TouchGroupLabel(l10n.trashRecipesHeading),
                      ],
                    ],
                  );
                }
                if (i == recipes.length + 1) {
                  if (_selectMode) return const SizedBox.shrink();
                  return Padding(
                    padding: const EdgeInsets.only(top: Space.lg),
                    child: Center(
                      child: TextButton(
                        onPressed: _syncing ? null : _emptyTrash,
                        style: TextButton.styleFrom(
                          foregroundColor: c.destructive,
                          disabledForegroundColor: c.textSecondary,
                          minimumSize: const Size(0, 48),
                          textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                        ),
                        child: _syncing
                            ? Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const SizedBox.square(dimension: 18, child: CircularProgressIndicator(strokeWidth: 2)),
                                  const SizedBox(width: Space.md),
                                  Flexible(child: Semantics(liveRegion: true, child: Text(l10n.syncing))),
                                ],
                              )
                            : Text(l10n.trashEmptyTrash),
                      ),
                    ),
                  );
                }
                final recipe = recipes[i - 1];
                return TouchGroupItem(
                  index: i - 1,
                  count: recipes.length,
                  child: _DeletedRecipeRow(
                    recipe: recipe,
                    daysLeft: _daysUntilPermanentDelete(recipe.deletedAt),
                    isSelected: _selected.contains(recipe.id),
                    selectMode: _selectMode,
                    onTap: () {
                      if (_selectMode) {
                        _toggleSelect(recipe.id);
                      } else {
                        _showRecipeActions(context, ref, recipe);
                      }
                    },
                    onLongPress: () {
                      if (!_selectMode) _enterSelectMode(recipe.id);
                    },
                    onRestore: () => _restoreRecipe(context, ref, recipe),
                  ),
                );
              },
            ),
          );
        },
      )),
    );
  }

  Widget _cookbookRow(Cookbook cookbook, int count) {
    final daysLeft = _daysUntilPermanentDelete(cookbook.deletedAt);
    return _DeletedCookbookRow(
      cookbook: cookbook,
      recipeCount: count,
      daysLeft: daysLeft,
      onRestore: () => _restoreCookbook(cookbook),
      onTap: () => _showTrashActions(
        context,
        onRestore: () => _restoreCookbook(cookbook),
        onDelete: () => _confirmCookbookDelete(cookbook),
      ),
    );
  }

  Future<void> _restoreCookbook(Cookbook cookbook) async {
    final l10n = AppLocalizations.of(context)!;
    await ref.read(cookbookDaoProvider).restoreCookbook(cookbook.id);
    if (mounted) AppSnackbar.success(context, l10n.trashRestoredMessage(cookbook.name));
  }

  Future<void> _confirmCookbookDelete(Cookbook cookbook) async {
    final l10n = AppLocalizations.of(context)!;
    final sure = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        icon: Icon(Icons.delete_forever, color: Theme.of(ctx).colorScheme.error),
        title: Text(l10n.trashDeletePermanently),
        content: Text(l10n.trashCookbookDelete(cookbook.name)),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: Text(l10n.actionCancel)),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: Theme.of(ctx).colorScheme.error),
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(l10n.actionDelete),
          ),
        ],
      ),
    );
    if (sure != true) return;
    await ref.read(cookbookDaoProvider).permanentlyDeleteCookbook(cookbook.id);
    if (mounted) AppSnackbar.info(context, l10n.successDeleted);
  }

  int _daysUntilPermanentDelete(DateTime? deletedAt) {
    if (deletedAt == null) return 30;
    final expiryDate = deletedAt.add(const Duration(days: 30));
    final now = DateTime.now();
    return expiryDate.difference(now).inDays;
  }

  void _showRecipeActions(BuildContext context, WidgetRef ref, Recipe recipe) => _showTrashActions(
        context,
        onRestore: () => _restoreRecipe(context, ref, recipe),
        onDelete: () => _showPermanentDeleteConfirmation(context, ref, recipe),
      );

  void _showTrashActions(BuildContext context, {required VoidCallback onRestore, required VoidCallback onDelete}) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    Responsive.showAdaptiveSheet(
      context,
      isScrollControlled: false,
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.restore),
              title: Text(l10n.trashRestore),
              onTap: () {
                Navigator.pop(ctx);
                onRestore();
              },
            ),
            ListTile(
              leading: Icon(Icons.delete_forever, color: theme.colorScheme.error),
              title: Text(l10n.trashDeletePermanently, style: TextStyle(color: theme.colorScheme.error)),
              onTap: () {
                Navigator.pop(ctx);
                onDelete();
              },
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _restoreRecipe(BuildContext context, WidgetRef ref, Recipe recipe) async {
    final l10n = AppLocalizations.of(context)!;
    final dao = ref.read(recipeDaoProvider);
    await dao.restoreRecipe(recipe.id);

    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(l10n.trashRestoredMessage(recipe.title)),
          action: SnackBarAction(
            label: l10n.actionView,
            onPressed: () {
              context.pushNamed('recipe', pathParameters: {'id': recipe.id});
            },
          ),
        ),
      );
    }
  }

  Future<void> _bulkRestore(BuildContext context, WidgetRef ref) async {
    final l10n = AppLocalizations.of(context)!;
    final dao = ref.read(recipeDaoProvider);
    final count = _selected.length;
    final ids = Set<String>.from(_selected);

    _deselectAll();

    for (final id in ids) {
      await dao.restoreRecipe(id);
    }

    if (context.mounted) {
      AppSnackbar.success(context, l10n.trashBulkRestored(count));
    }
  }

  void _showBulkDeleteConfirmation(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final count = _selected.length;
    showDialog(
      context: context,
      builder: (dialogCtx) => AlertDialog(
        icon: Icon(Icons.delete_forever, color: Theme.of(dialogCtx).colorScheme.error),
        title: Text(l10n.trashDeletePermanently),
        content: Text(l10n.trashBulkDeleteConfirm(count)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogCtx),
            child: Text(l10n.actionCancel),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(dialogCtx).colorScheme.error,
            ),
            onPressed: () async {
              Navigator.pop(dialogCtx);
              final dao = ref.read(recipeDaoProvider);
              final ids = Set<String>.from(_selected);
              _deselectAll();

              if (context.mounted) AppSnackbar.loading(context, l10n.trashDeletingCount(count));
              for (final id in ids) {
                await dao.permanentlyDeleteRecipe(id);
              }

              if (context.mounted) {
                AppSnackbar.dismiss(context);
                AppSnackbar.info(context, l10n.trashBulkDeleted(count));
              }
            },
            child: Text(l10n.actionDelete),
          ),
        ],
      ),
    );
  }

  void _showPermanentDeleteConfirmation(BuildContext screenContext, WidgetRef ref, Recipe recipe) {
    final l10n = AppLocalizations.of(screenContext)!;
    showDialog(
      context: screenContext,
      builder: (dialogContext) => AlertDialog(
        icon: Icon(Icons.delete_forever, color: Theme.of(dialogContext).colorScheme.error),
        title: Text(l10n.trashDeletePermanently),
        content: Text(
          '${l10n.confirmDeleteMessage}\n\n"${recipe.title}"',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: Text(l10n.actionCancel),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(dialogContext).colorScheme.error,
            ),
            onPressed: () async {
              Navigator.pop(dialogContext);
              await ref.read(recipeDaoProvider).permanentlyDeleteRecipe(recipe.id);
              if (screenContext.mounted) {
                AppSnackbar.info(screenContext, l10n.successDeleted);
              }
            },
            child: Text(l10n.actionDelete),
          ),
        ],
      ),
    );
  }

  /// Empties the trash once the user has confirmed it. With Cloud Sync only
  /// after a sync, like the cleanup after 30 days: what another device changed
  /// meanwhile is out of the trash by then, and is not deleted everywhere.
  /// Only what the page showed goes: what came in since, nobody saw.
  Future<void> _emptyTrash() async {
    final l10n = AppLocalizations.of(context)!;
    final seen = (
      cookbooks: {for (final (c, _) in ref.read(deletedCookbooksProvider).value ?? const <(Cookbook, int)>[]) c.id},
      recipes: {for (final r in ref.read(deletedRecipesProvider).value ?? const <Recipe>[]) r.id},
    );
    final user = ref.read(authProvider).user?.id;
    bool accountChanged() {
      if (ref.read(authProvider).user?.id == user) return false;
      AppSnackbar.info(context, l10n.trashAccountChanged);
      return true;
    }

    if (!await _sureToEmpty(l10n.trashEmptyConfirm, l10n.trashEmptyTrash) || !mounted) return;
    if (user != null && GatedFeature.cloudSync.isUnlockedFor(ref.read(currentTierProvider))) {
      final messenger = ScaffoldMessenger.of(context);
      setState(() => _syncing = true);
      var synced = false;
      try {
        // One that takes longer goes on by itself.
        synced = (await ref.read(syncProvider.notifier).sync().timeout(_syncPatience)).success;
      } catch (e) {
        debugPrint('[Trash] No sync before emptying: $e');
      }
      if (!mounted) {
        // By now something else can be in the trash, which nobody saw there.
        if (messenger.mounted) messenger.showSnackBar(SnackBar(content: Text(l10n.trashNotEmptied)));
        return;
      }
      setState(() => _syncing = false);
      if (accountChanged()) return;
      if (!synced && (!await _sureToEmpty(l10n.trashSyncFailed, l10n.trashEmptyAnyway) || !mounted)) return;
    }
    if (accountChanged()) return;

    AppSnackbar.loading(context, l10n.trashDeletingAllRecipes);
    final empty = await ref.read(recipeDaoProvider).emptyTrash(only: seen);
    if (mounted) {
      AppSnackbar.dismiss(context);
      AppSnackbar.info(context, empty ? l10n.trashEmptied : l10n.successDeleted);
    }
  }

  Future<bool> _sureToEmpty(String question, String yes) async {
    final sure = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        icon: Icon(Icons.delete_forever, color: Theme.of(ctx).colorScheme.error),
        title: Text(AppLocalizations.of(ctx)!.trashEmptyTrash),
        content: Text(question),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: Text(AppLocalizations.of(ctx)!.actionCancel)),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: Theme.of(ctx).colorScheme.error),
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(yes),
          ),
        ],
      ),
    );
    return sure ?? false;
  }
}

class _RestoreButton extends StatelessWidget {
  final VoidCallback onPressed;
  const _RestoreButton({required this.onPressed});

  @override
  Widget build(BuildContext context) {
    final c = context.appColors;
    return FilledButton(
      onPressed: onPressed,
      style: FilledButton.styleFrom(
        minimumSize: const Size(0, 44),
        padding: const EdgeInsets.symmetric(horizontal: Space.lg, vertical: Space.xs),
        shape: const StadiumBorder(),
        elevation: 0,
        backgroundColor: c.fill,
        foregroundColor: c.textPrimary,
      ),
      child: Text(
        AppLocalizations.of(context)!.trashRestore,
        textAlign: TextAlign.center,
      ),
    );
  }
}

class _DeletedCookbookRow extends StatelessWidget {
  final Cookbook cookbook;
  final int recipeCount;
  final int daysLeft;
  final VoidCallback onTap;
  final VoidCallback onRestore;

  const _DeletedCookbookRow({
    required this.cookbook,
    required this.recipeCount,
    required this.daysLeft,
    required this.onTap,
    required this.onRestore,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final c = context.appColors;
    final subtitle = '${l10n.recipeCount(recipeCount)}\n'
        '${daysLeft <= 0 ? l10n.trashExpiresToday : l10n.trashDaysLeft(daysLeft)}';

    return InkWell(
      onTap: onTap,
      highlightColor: c.pressedFill,
      splashColor: c.pressedFill,
      hoverColor: c.hoverFill,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 56),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(Space.lg, Space.sm + 2, Space.md, Space.sm + 2),
          child: LayoutBuilder(
            builder: (context, constraints) {
              // On narrow screens or large text scales, move the Restore button
              // onto its own row so long translations (e.g. German, Russian)
              // never overflow or crush the title.
              final stackAction = constraints.maxWidth < 280 * textGrowth(context);
              final mainRow = Row(
                crossAxisAlignment: stackAction ? CrossAxisAlignment.start : CrossAxisAlignment.center,
                children: [
                  Padding(
                    padding: EdgeInsets.only(top: stackAction ? 4 : 0),
                    child: SizedBox(
                      width: 24,
                      child: Icon(
                        Icons.menu_book_outlined,
                        size: 22,
                        color: c.textSecondary,
                      ),
                    ),
                  ),
                  const SizedBox(width: Space.lg),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          cookbook.name,
                          style: TextStyle(
                            fontSize: 16,
                            height: 1.25,
                            fontWeight: FontWeight.w500,
                            color: c.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          subtitle,
                          style: TextStyle(
                            fontSize: 14,
                            height: 1.3,
                            color: c.textTertiary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (!stackAction) ...[
                    const SizedBox(width: Space.sm),
                    _RestoreButton(onPressed: onRestore),
                    const SizedBox(width: Space.xs),
                  ],
                ],
              );
              if (!stackAction) return mainRow;
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                mainAxisSize: MainAxisSize.min,
                children: [
                  mainRow,
                  const SizedBox(height: Space.sm),
                  Align(
                    alignment: AlignmentDirectional.centerEnd,
                    child: _RestoreButton(onPressed: onRestore),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

class _DeletedRecipeRow extends StatelessWidget {
  final Recipe recipe;
  final int daysLeft;
  final bool isSelected;
  final bool selectMode;
  final VoidCallback onTap;
  final VoidCallback onLongPress;
  final VoidCallback onRestore;

  const _DeletedRecipeRow({
    required this.recipe,
    required this.daysLeft,
    required this.isSelected,
    required this.selectMode,
    required this.onTap,
    required this.onLongPress,
    required this.onRestore,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final c = context.appColors;
    final hasImage = recipe.imagePath != null &&
        recipe.imagePath!.isNotEmpty &&
        FileExistsCache.exists(recipe.imagePath!);
    final noPhoto = Icon(Icons.restaurant, color: c.textTertiary);

    return Ink(
      color: isSelected ? c.selectedFill : null,
      child: InkWell(
        onTap: onTap,
        onLongPress: onLongPress,
        child: Padding(
          padding: const EdgeInsets.all(Space.md),
          child: LayoutBuilder(
            builder: (context, constraints) {
              final stackAction = !selectMode && constraints.maxWidth < 280 * textGrowth(context);
              final mainRow = Row(
                crossAxisAlignment: stackAction ? CrossAxisAlignment.start : CrossAxisAlignment.center,
                children: [
                  if (selectMode)
                    Padding(
                      padding: const EdgeInsetsDirectional.only(end: Space.md),
                      child: Icon(
                        isSelected ? Icons.check_circle_rounded : Icons.circle_outlined,
                        color: isSelected ? c.positive : c.textTertiary,
                      ),
                    ),
                  Container(
                    width: 64,
                    height: 64,
                    decoration: BoxDecoration(color: c.fill, borderRadius: Radii.lgAll),
                    clipBehavior: Clip.antiAlias,
                    child: hasImage
                        ? buildFileImage(
                            recipe.imagePath!,
                            fit: BoxFit.cover,
                            cacheHeight: 128,
                            errorWidget: noPhoto,
                          )
                        : noPhoto,
                  ),
                  const SizedBox(width: Space.lg - 2),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          recipe.title,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 16,
                            height: 1.25,
                            fontWeight: FontWeight.w600,
                            color: c.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          daysLeft <= 0 ? l10n.trashExpiresToday : l10n.trashDaysLeft(daysLeft),
                          style: TextStyle(fontSize: 14, color: daysLeft <= 7 ? c.destructive : c.textTertiary),
                        ),
                      ],
                    ),
                  ),
                  if (!selectMode && !stackAction) ...[
                    const SizedBox(width: Space.sm),
                    _RestoreButton(onPressed: onRestore),
                  ],
                ],
              );
              if (!stackAction) return mainRow;
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                mainAxisSize: MainAxisSize.min,
                children: [
                  mainRow,
                  const SizedBox(height: Space.sm),
                  Align(
                    alignment: AlignmentDirectional.centerEnd,
                    child: _RestoreButton(onPressed: onRestore),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}
