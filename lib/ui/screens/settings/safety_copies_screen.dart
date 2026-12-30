import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../database/going_back.dart' show Added;
import '../../../database/safety_copies.dart';
import '../../../l10n/app_localizations.dart';
import '../../../providers/auth_provider.dart';
import '../../../providers/library_provider.dart';
import '../../../providers/subscription_provider.dart';
import '../../../services/feature_gate.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/tokens.dart';
import '../../../utils/responsive_utils.dart';
import '../../widgets/app_controls.dart';
import '../../widgets/app_snackbar.dart';
import 'sync_status_screen.dart' show formatMoment;

const safetyCopiesPath = '/settings/safety-copies';

final safetyCopiesProvider = FutureProvider.autoDispose<List<SafetyCopy>>((ref) => SafetyCopies.list());

/// Settings > Safety copies: go back to the library as it was before an
/// update, a restore or a reset. For everyone, on every plan.
class SafetyCopiesScreen extends ConsumerStatefulWidget {
  const SafetyCopiesScreen({super.key});

  @override
  ConsumerState<SafetyCopiesScreen> createState() => _SafetyCopiesScreenState();
}

class _SafetyCopiesScreenState extends ConsumerState<SafetyCopiesScreen> {
  bool _busy = false;

  Future<void> _use(SafetyCopy copy) async {
    // A second tap can come before the button is off.
    if (_busy) return;
    final l10n = AppLocalizations.of(context)!;
    final syncs = ref.read(authProvider).isSignedIn &&
        GatedFeature.cloudSync.isUnlockedFor(ref.read(currentTierProvider));
    // The app goes to its first page when the library is opened again.
    final messenger = ScaffoldMessenger.of(context);
    var removeAdded = false;
    WentBack? went;
    // Asked again when more was added while the question was open.
    while (went == null || (went == WentBack.addedChanged && mounted)) {
      setState(() => _busy = true);
      Added? added;
      try {
        added = await ref.read(libraryProvider).addedSince(copy);
      } catch (e) {
        debugPrint('[SafetyCopies] Counting what was added failed: $e');
      }
      if (!mounted) return;
      setState(() => _busy = false);
      final answer = await showDialog<bool>(
        context: context,
        builder: (_) => _GoBackDialog(
          at: formatMoment(context, copy.at),
          cookbooks: added?.cookbooks.length ?? 0,
          recipes: added?.recipes.length ?? 0,
          syncs: syncs,
          again: went != null,
          remove: removeAdded,
        ),
      );
      if (answer == null || !mounted) return;
      removeAdded = answer;
      setState(() => _busy = true);
      try {
        went = await ref.read(libraryProvider).goBackTo(copy, shown: added, removeAdded: removeAdded);
      } catch (e) {
        went = WentBack.no;
        debugPrint('[SafetyCopies] Going back failed: $e');
      }
    }
    final (message, show) = switch (went) {
      WentBack.no => (l10n.safetyCopyFailed, AppSnackbar.error),
      WentBack.yes => (removeAdded ? l10n.safetyCopyUsedTrash : l10n.safetyCopyUsed, AppSnackbar.success),
      WentBack.addedNotTrashed => (l10n.safetyCopyAddedNotTrashed, AppSnackbar.warning),
      // Nobody is there to be asked.
      WentBack.addedChanged => (l10n.safetyCopyAddedChanged, AppSnackbar.warning),
    };
    if (mounted) {
      setState(() => _busy = false);
      show(context, message);
    } else {
      messenger.showSnackBar(SnackBar(content: Text(message)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final c = context.appColors;
    final copies = ref.watch(safetyCopiesProvider);
    return Scaffold(
      backgroundColor: c.surface,
      appBar: touchAppBar(context, l10n.safetyCopiesTitle),
      body: Responsive.constrainWidth(
        context,
        maxWidth: Responsive.settingsListMaxWidth,
        child: copies.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (_, __) => Center(child: Text(l10n.errorGeneric)),
          data: (copies) => ListView(
            padding: const EdgeInsets.only(bottom: Space.huge),
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(Space.xl, Space.sm, Space.xl, Space.lg),
                child: Text(
                  copies.isEmpty ? l10n.safetyCopiesEmpty : l10n.safetyCopiesDetail,
                  style: TextStyle(fontSize: 15, height: 1.4, color: c.textSecondary),
                ),
              ),
              if (_busy) const LinearProgressIndicator(),
              if (copies.isNotEmpty)
                TouchGroup(children: [
                  for (final copy in copies)
                    TouchRow(
                      title: formatMoment(context, copy.at),
                      subtitle: switch (copy.reason) {
                        SafetyReason.upgrade => l10n.safetyCopyUpgrade,
                        SafetyReason.restore => l10n.safetyCopyRestore,
                        SafetyReason.reset => l10n.safetyCopyReset,
                        SafetyReason.goBack => l10n.safetyCopyGoBack,
                      },
                      trailing: TextButton(onPressed: _busy ? null : () => _use(copy), child: Text(l10n.safetyCopyUse)),
                      chevron: false,
                    ),
                ]),
            ],
          ),
        ),
      ),
    );
  }
}

/// Asks before going back. Closes with whether what was added since goes to
/// the trash, or with null when nothing is to happen.
class _GoBackDialog extends StatefulWidget {
  final String at;

  /// Added since the copy; both 0 when that is not known.
  final int cookbooks, recipes;
  final bool syncs;

  /// Whether it was asked before, about other things, with this for an answer.
  final bool again, remove;
  const _GoBackDialog({
    required this.at,
    required this.cookbooks,
    required this.recipes,
    required this.syncs,
    required this.again,
    required this.remove,
  });

  @override
  State<_GoBackDialog> createState() => _GoBackDialogState();
}

class _GoBackDialogState extends State<_GoBackDialog> {
  late bool _remove = widget.remove && widget.cookbooks + widget.recipes > 0;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final _GoBackDialog(:cookbooks, :recipes, :syncs) = widget;
    final added = switch ((cookbooks, recipes)) {
      (0, 0) => null,
      (_, 0) => l10n.safetyCopyAddedCookbooks(cookbooks),
      (0, _) => l10n.safetyCopyAddedRecipes(recipes),
      _ => l10n.safetyCopyAddedBoth(cookbooks, recipes),
    };
    // What becomes of the added things: below the box, as it changes with it.
    final after = syncs
        ? (_remove ? l10n.safetyCopyUseSyncTrash : l10n.safetyCopyUseSync)
        : (added != null && !_remove ? l10n.safetyCopyAddedLeft : null);
    return AlertDialog(
      title: Text(l10n.safetyCopyUseTitle),
      content: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 480),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (widget.again) ...[
              Text(l10n.safetyCopyAddedChanged, style: const TextStyle(fontWeight: FontWeight.w600)),
              const SizedBox(height: Space.lg),
            ],
            Text(l10n.safetyCopyUseBody(widget.at)),
            if (added != null) ...[
              const SizedBox(height: Space.lg),
              Text(added),
              CheckboxListTile(
                value: _remove,
                onChanged: (v) => setState(() => _remove = v ?? false),
                controlAffinity: ListTileControlAffinity.leading,
                contentPadding: EdgeInsets.zero,
                horizontalTitleGap: Space.sm,
                title: Text(l10n.safetyCopyMoveAdded(cookbooks + recipes)),
                subtitle: Text(l10n.safetyCopyMoveAddedDetail),
              ),
            ],
            if (after != null) ...[
              SizedBox(height: added == null ? Space.lg : Space.sm),
              Text(after),
            ],
          ],
        ),
      ),
      scrollable: true,
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: Text(l10n.actionCancel)),
        FilledButton(onPressed: () => Navigator.pop(context, _remove), child: Text(l10n.safetyCopyUse)),
      ],
    );
  }
}
