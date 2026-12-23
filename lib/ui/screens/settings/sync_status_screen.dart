import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../l10n/app_localizations.dart';
import '../../../providers/auth_provider.dart';
import '../../../providers/database_provider.dart';
import '../../../providers/subscription_provider.dart';
import '../../../providers/sync_provider.dart';
import '../../../services/sync_refusals.dart';
import '../../../services/sync_service.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/tokens.dart';
import '../../../utils/responsive_utils.dart';
import '../../widgets/app_controls.dart';
import '../../widgets/app_snackbar.dart';
import '../../widgets/sync_health_tile.dart';

const syncStatusPath = '/settings/sync-status';

/// A date with its time, in the language of the app.
String formatMoment(BuildContext context, DateTime at) {
  final locale = Localizations.localeOf(context).toLanguageTag();
  return DateFormat.yMMMd(locale).add_jm().format(at);
}

/// Settings > Sync status: when it last worked, what the server would not
/// take and why, and which photos are still on their way.
class SyncStatusScreen extends ConsumerStatefulWidget {
  const SyncStatusScreen({super.key});

  @override
  ConsumerState<SyncStatusScreen> createState() => _SyncStatusScreenState();
}

typedef _Status = ({DateTime? last, int photos, List<(SyncRefusal, String title)> recipes, int others});

class _SyncStatusScreenState extends ConsumerState<SyncStatusScreen> {
  _Status? _status;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final service = SyncService.instance;
    final dao = ref.read(recipeDaoProvider);
    final refused = (await service.refusals()).where((r) => r.visible).toList();
    final recipes = <(SyncRefusal, String)>[];
    var others = 0;
    for (final r in refused) {
      final recipe = r.entity == 'recipes' ? await dao.getRecipeById(r.id) : null;
      recipe == null ? others++ : recipes.add((r, recipe.title));
    }
    final status = (
      last: await service.getLastSyncAt(),
      photos: await service.photosWaiting(),
      recipes: recipes,
      others: others,
    );
    if (mounted) setState(() => _status = status);
  }

  Future<void> _syncNow() async {
    setState(() => _busy = true);
    final result = await ref.read(syncProvider.notifier).sync(retryRefused: true);
    await _load();
    if (!mounted) return;
    setState(() => _busy = false);
    final l10n = AppLocalizations.of(context)!;
    if (result.success) {
      AppSnackbar.success(context, l10n.syncStatusJustNow);
    } else {
      AppSnackbar.error(
          context,
          result.notEntitled
              ? l10n.syncNotInPlan
              : result.offline
                  ? l10n.errorNetworkMessage
                  : l10n.syncFailed);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final c = context.appColors;
    // A sync in the background changes what is listed here.
    ref.listen(syncProvider, (before, now) {
      if ((before?.isSyncing ?? false) && !now.isSyncing) _load();
    });
    final on = ref.watch(authProvider).isSignedIn && ref.watch(subscriptionProvider).tier.hasCloudSync;
    final syncing = _busy || ref.watch(syncProvider).isSyncing;
    final status = _status;

    Widget line(String text) => Padding(
          padding: const EdgeInsets.fromLTRB(Space.xl, Space.sm, Space.xl, Space.sm),
          child: Text(text, style: TextStyle(fontSize: 15, height: 1.4, color: c.textSecondary)),
        );

    return Scaffold(
      backgroundColor: c.surface,
      appBar: touchAppBar(context, l10n.syncStatusTitle),
      body: Responsive.constrainWidth(
        context,
        maxWidth: Responsive.settingsListMaxWidth,
        child: ListView(
          padding: const EdgeInsets.only(bottom: Space.huge),
          children: [
            if (!on) ...[
              const SizedBox(height: Space.md),
              TouchGroup(children: [
                TouchRow(icon: Icons.cloud_off_outlined, title: l10n.syncStatusOff, chevron: false),
                TouchRow(
                  icon: Icons.person_outline_rounded,
                  title: l10n.accountTitle,
                  onTap: () => context.push('/settings/account'),
                ),
              ]),
            ]
            else if (status == null)
              const Padding(
                padding: EdgeInsets.all(Space.xxl),
                child: Center(child: CircularProgressIndicator()),
              )
            else ...[
              const SizedBox(height: Space.md),
              TouchGroup(children: [
                TouchRow(
                  icon: Icons.schedule_rounded,
                  title: l10n.syncStatusLast,
                  subtitle: status.last == null ? l10n.syncStatusNever : formatMoment(context, status.last!),
                  chevron: false,
                ),
                if (status.photos > 0)
                  TouchRow(
                    icon: Icons.photo_outlined,
                    title: l10n.syncStatusPhotosWaiting(status.photos),
                    subtitle: SyncService.instance.photosStuck ? l10n.syncPhotosStuckDetail : null,
                    chevron: false,
                  ),
                if (status.others > 0)
                  TouchRow(
                    icon: Icons.sync_problem_rounded,
                    title: l10n.syncRefusedRows(status.others),
                    chevron: false,
                  ),
                if (status.last != null &&
                    status.photos == 0 &&
                    status.others == 0 &&
                    status.recipes.isEmpty &&
                    SyncService.instance.health.value.ok &&
                    !ref.watch(syncProvider).hasError)
                  TouchRow(
                    icon: Icons.cloud_done_outlined,
                    iconColor: c.positive,
                    title: l10n.syncStatusAllGood,
                    chevron: false,
                  ),
                const SyncHealthTiles(),
              ]),
              if (status.recipes.isNotEmpty) ...[
                TouchGroupLabel(l10n.syncRefusedTitle),
                line(l10n.syncRefusedIntro),
                TouchGroup(children: [
                  for (final (refusal, title) in status.recipes)
                    TouchRow(
                      title: title,
                      subtitle: refusalText(l10n, refusal.reason),
                      onTap: () => context.pushNamed('recipe', pathParameters: {'id': refusal.id}),
                    ),
                ]),
              ],
              Padding(
                padding: const EdgeInsets.fromLTRB(Space.lg, Space.xl, Space.lg, 0),
                child: FilledButton(
                  onPressed: syncing ? null : _syncNow,
                  style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(48), maximumSize: Size.infinite),
                  child: Text(syncing ? l10n.syncing : l10n.accountSyncNow),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// The server's [reason] for refusing a recipe, in words.
String refusalText(AppLocalizations l10n, String reason) {
  final [code, ...rest] = reason.split(':');
  if (code == 'too_large') return l10n.syncRefusedTooLarge;
  final field = switch (rest.firstOrNull) {
    'title' => l10n.recipeFieldTitle,
    'description' => l10n.recipeFieldDescription,
    'notes' => l10n.recipeFieldNotes,
    'ingredients' => l10n.recipeFieldIngredients,
    'steps' => l10n.recipeFieldInstructions,
    'servings' => l10n.recipeFieldServings,
    'sourceUrl' => l10n.recipeFieldSource,
    'categoryId' => l10n.recipeFieldCategory,
    'recipeTags' || 'tagIds' => l10n.recipeFieldTags,
    'nutritionJson' => l10n.nutritionTitle,
    'extrasJson' => l10n.cookLogTitle,
    _ => null,
  };
  if (field == null) return l10n.syncRefusedOther;
  return code == 'too_long' || code == 'too_many' ? l10n.syncRefusedTooLong(field) : l10n.syncRefusedField(field);
}
