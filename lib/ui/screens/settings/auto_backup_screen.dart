import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:path/path.dart' as p;

import '../../../l10n/app_localizations.dart';
import '../../../providers/database_provider.dart';
import '../../../providers/subscription_provider.dart';
import '../../../services/auto_backup_service.dart';
import '../../../services/export_import_service.dart';
import '../../../services/feature_gate.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/tokens.dart';
import '../../../utils/io_stub.dart' if (dart.library.io) 'dart:io';
import '../../../utils/responsive_utils.dart';
import '../../../utils/share_origin.dart';
import '../../widgets/app_controls.dart';
import '../../widgets/app_snackbar.dart';
import '../../widgets/backup_restore.dart';
import 'sync_status_screen.dart' show formatMoment;

const autoBackupPath = '/settings/backups';

typedef _Status = ({
  AutoBackupSettings settings,
  DateTime? last,
  AutoBackupTrouble? trouble,
  List<SavedBackup> backups,
});

final autoBackupStatusProvider = FutureProvider.autoDispose<_Status>((ref) async {
  final service = AutoBackupService.instance;
  // A backup that made itself while the page is open shows up.
  void changed() => ref.invalidateSelf();
  service.running.addListener(changed);
  ref.onDispose(() => service.running.removeListener(changed));
  return (
    settings: await service.settings(),
    last: await service.lastBackup(),
    trouble: await service.lastTrouble(),
    backups: await service.list(),
  );
});

String autoBackupTroubleText(AppLocalizations l10n, AutoBackupTrouble trouble) => switch (trouble) {
      AutoBackupTrouble.failed => l10n.autoBackupFailed,
      AutoBackupTrouble.noSpace => l10n.autoBackupNoSpace,
      AutoBackupTrouble.noFolder => l10n.autoBackupNoFolder,
    };

/// Settings > Automatic backups. Making them needs Premium; the ones that are
/// there can be restored and shared on every plan.
class AutoBackupScreen extends ConsumerStatefulWidget {
  const AutoBackupScreen({super.key});

  @override
  ConsumerState<AutoBackupScreen> createState() => _AutoBackupScreenState();
}

class _AutoBackupScreenState extends ConsumerState<AutoBackupScreen> {
  final _service = AutoBackupService.instance;
  bool _restoring = false;

  bool _unlocked() => checkFeatureAccess(context, ref, GatedFeature.backups);

  Future<void> _change(Future<void> Function() change) async {
    if (!_unlocked()) return;
    await change();
    if (mounted) ref.invalidate(autoBackupStatusProvider);
  }

  Future<void> _backUpNow() async {
    if (!_unlocked()) return;
    final l10n = AppLocalizations.of(context)!;
    final trouble = await _service.backUpNow(ref.read(databaseProvider));
    final missing = trouble == null ? (await _service.list()).firstOrNull?.missingPhotos ?? 0 : 0;
    if (!mounted) return;
    if (trouble != null) {
      AppSnackbar.error(context, autoBackupTroubleText(l10n, trouble));
    } else if (missing > 0) {
      AppSnackbar.warning(context, l10n.autoBackupIncomplete(missing));
    } else {
      AppSnackbar.success(context, l10n.autoBackupDone);
    }
  }

  Future<T?> _choose<T>(String title, T selected, List<(T, String)> choices) => Responsive.showAdaptiveSheet<T>(
        context,
        builder: (sheet) => SafeArea(
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(Space.lg, Space.xl, Space.lg, Space.sm),
              child: Text(title, style: Theme.of(sheet).textTheme.titleMedium),
            ),
            for (final (value, label) in choices)
              ListTile(
                title: Text(label),
                selected: value == selected,
                trailing: value == selected ? Icon(Icons.check, color: Theme.of(sheet).accentText) : null,
                onTap: () => Navigator.pop(sheet, value),
              ),
            const SizedBox(height: Space.lg),
          ]),
        ),
      );

  Future<void> _chooseFolder(AutoBackupSettings settings) async {
    final l10n = AppLocalizations.of(context)!;
    if (settings.folder != null) {
      final choose = await _choose<bool?>(
          l10n.autoBackupFolder, null, [(true, l10n.autoBackupChooseFolder), (false, l10n.autoBackupUseApp)]);
      if (choose == null) return;
      if (!choose) {
        await _service.setFolder(null);
        return;
      }
    }
    String? folder;
    try {
      folder = await FilePicker.platform.getDirectoryPath(dialogTitle: l10n.autoBackupChooseFolder);
    } catch (e) {
      debugPrint('[AutoBackup] No folder picker: $e');
    }
    if (folder == null || await _service.setFolder(folder)) return;
    if (mounted) AppSnackbar.error(context, l10n.autoBackupNoFolder);
  }

  Future<void> _restore(SavedBackup backup) async {
    final l10n = AppLocalizations.of(context)!;
    final sure = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.autoBackupRestoreTitle),
        content: Text('${formatMoment(context, backup.at)}\n\n${l10n.autoBackupRestoreBody}'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: Text(l10n.actionCancel)),
          FilledButton(onPressed: () => Navigator.pop(ctx, true), child: Text(l10n.restore)),
        ],
      ),
    );
    if (sure != true || !mounted) return;
    setState(() => _restoring = true);
    final result = await restoreBackupWithProgress(
      context,
      (onProgress) => ExportImportService(ref.read(databaseProvider))
          .importFromZipPath(backup.path, onProgress: onProgress, updateExisting: true),
    );
    if (!mounted) return;
    setState(() => _restoring = false);
    showBackupRestoreResult(context, result);
  }

  Future<void> _delete(SavedBackup backup) async {
    try {
      await File(backup.path).delete();
    } catch (e) {
      debugPrint('[AutoBackup] Could not delete a backup: $e');
      if (mounted) AppSnackbar.error(context, AppLocalizations.of(context)!.errorGeneric);
    }
    if (mounted) ref.invalidate(autoBackupStatusProvider);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final c = context.appColors;
    final status = ref.watch(autoBackupStatusProvider);
    return Scaffold(
      backgroundColor: c.surface,
      appBar: touchAppBar(context, l10n.autoBackupTitle),
      body: Responsive.constrainWidth(
        context,
        maxWidth: Responsive.settingsListMaxWidth,
        child: status.when(
          skipLoadingOnRefresh: true,
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (_, __) => Center(child: Text(l10n.errorGeneric)),
          data: (status) => ValueListenableBuilder(
            valueListenable: _service.running,
            builder: (context, running, _) => _page(context, status, running),
          ),
        ),
      ),
    );
  }

  Widget _page(BuildContext context, _Status status, bool running) {
    final l10n = AppLocalizations.of(context)!;
    final c = context.appColors;
    final settings = status.settings;
    final unlocked = GatedFeature.backups.isUnlockedFor(ref.watch(currentTierProvider));
    final numbers = NumberFormat.decimalPattern(l10n.localeName)..maximumFractionDigits = 1;
    final last = status.last;
    final missing = status.backups.firstOrNull?.missingPhotos ?? 0;
    return ListView(
      padding: const EdgeInsets.only(bottom: Space.huge),
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(Space.xl, Space.sm, Space.xl, Space.lg),
          child: Text(l10n.autoBackupDetail, style: TextStyle(fontSize: 15, height: 1.4, color: c.textSecondary)),
        ),
        TouchGroup(children: [
          TouchSwitchRow(
            label: l10n.autoBackupTitle,
            value: settings.on && unlocked,
            onChanged: (on) => _change(() => _service.setOn(on)),
          ),
          TouchRow(
            title: l10n.autoBackupHowOften,
            value: settings.every == AutoBackupEvery.day ? l10n.autoBackupDaily : l10n.autoBackupWeekly,
            chevron: false,
            onTap: () => _change(() async {
              final every = await _choose(l10n.autoBackupHowOften, settings.every,
                  [(AutoBackupEvery.day, l10n.autoBackupDaily), (AutoBackupEvery.week, l10n.autoBackupWeekly)]);
              if (every != null) await _service.setEvery(every);
            }),
          ),
          TouchRow(
            title: l10n.autoBackupKeep,
            value: '${settings.keep}',
            chevron: false,
            onTap: () => _change(() async {
              final keep = await _choose(
                  l10n.autoBackupKeep, settings.keep, [for (final n in AutoBackupService.keepChoices) (n, '$n')]);
              if (keep != null) await _service.setKeep(keep);
            }),
          ),
          if (AutoBackupService.canChooseFolder)
            TouchRow(
              title: l10n.autoBackupFolder,
              subtitle: settings.folder ?? l10n.autoBackupInApp,
              chevron: false,
              onTap: () => _change(() => _chooseFolder(settings)),
            ),
        ]),
        const SizedBox(height: Space.lg),
        TouchGroup(children: [
          TouchRow(
            title: l10n.autoBackupLast,
            value: last == null ? l10n.syncStatusNever : formatMoment(context, last),
            subtitle: switch (status.trouble) {
              final trouble? => autoBackupTroubleText(l10n, trouble),
              _ => missing == 0 ? null : l10n.autoBackupIncomplete(missing),
            },
            chevron: false,
          ),
        ]),
        Padding(
          padding: const EdgeInsets.fromLTRB(Space.lg, Space.lg, Space.lg, 0),
          child: FilledButton(
            onPressed: running || _restoring ? null : _backUpNow,
            style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(48), maximumSize: Size.infinite),
            child: Text(running ? l10n.autoBackupRunning : l10n.autoBackupNow),
          ),
        ),
        if (status.backups.isNotEmpty) ...[
          TouchGroupLabel(l10n.autoBackupList),
          TouchGroup(children: [
            for (final backup in status.backups)
              TouchRow(
                title: formatMoment(context, backup.at),
                subtitle: '${numbers.format(backup.bytes / (1024 * 1024))} MB'
                    '${p.dirname(backup.path) == settings.folder || settings.folder == null ? '' : ' · ${l10n.autoBackupInApp}'}'
                    '${backup.missingPhotos == 0 ? '' : ' · ${l10n.autoBackupMissing(backup.missingPhotos)}'}',
                chevron: false,
                onTap: _restoring ? null : () => _restore(backup),
                trailing: Builder(
                  builder: (context) => PopupMenuButton<Future<void> Function()>(
                    enabled: !_restoring,
                    onSelected: (action) => action(),
                    itemBuilder: (_) => [
                      PopupMenuItem(value: () => _restore(backup), child: Text(l10n.restore)),
                      PopupMenuItem(
                        value: () =>
                            ExportImportService.shareBackupFile(backup.path, sharePositionOrigin: shareOrigin(context)),
                        child: Text(l10n.actionShare),
                      ),
                      PopupMenuItem(value: () => _delete(backup), child: Text(l10n.actionDelete)),
                    ],
                  ),
                ),
              ),
          ]),
        ],
        if (settings.folder == null)
          Padding(
            padding: const EdgeInsets.fromLTRB(Space.xl, Space.lg, Space.xl, 0),
            child: Text(l10n.autoBackupInAppHint, style: TextStyle(fontSize: 14, height: 1.4, color: c.textSecondary)),
          ),
      ],
    );
  }
}
