import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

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
    final l10n = AppLocalizations.of(context)!;
    final syncs = ref.read(authProvider).isSignedIn &&
        GatedFeature.cloudSync.isUnlockedFor(ref.read(currentTierProvider));
    final sure = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.safetyCopyUseTitle),
        content: Text('${l10n.safetyCopyUseBody(formatMoment(context, copy.at))}'
            '${syncs ? '\n\n${l10n.safetyCopyUseSync}' : ''}'),
        scrollable: true,
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: Text(l10n.actionCancel)),
          FilledButton(onPressed: () => Navigator.pop(ctx, true), child: Text(l10n.safetyCopyUse)),
        ],
      ),
    );
    if (sure != true || !mounted) return;
    setState(() => _busy = true);
    // The app goes to its first page when the library is opened again.
    final messenger = ScaffoldMessenger.of(context);
    var done = false;
    try {
      done = await ref.read(libraryProvider).goBackTo(copy);
    } catch (e) {
      debugPrint('[SafetyCopies] Going back failed: $e');
    }
    if (mounted) {
      setState(() => _busy = false);
      done ? AppSnackbar.success(context, l10n.safetyCopyUsed) : AppSnackbar.error(context, l10n.safetyCopyFailed);
    } else {
      messenger.showSnackBar(SnackBar(content: Text(done ? l10n.safetyCopyUsed : l10n.safetyCopyFailed)));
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
