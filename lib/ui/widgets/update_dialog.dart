// © 2026 Affluent Labs LLC. All rights reserved.

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../l10n/app_localizations.dart';
import '../../providers/navigation_guard_provider.dart';
import '../../providers/settings_provider.dart' show appVersionProvider;
import '../../providers/update_providers.dart';
import '../../services/app_updater.dart';
import '../../services/background_update.dart' show BackgroundReady;
import '../../services/update_check_service.dart';
import '../../theme/app_colors.dart';
import '../../theme/tokens.dart';
import 'app_snackbar.dart';
import 'update_check_now.dart' show openUpdateDownload;

bool _updateDialogOpen = false;

/// Opens the desktop update dialog for [info]. With [autoStart] true (used when
/// auto-install on launch fires), downloading and preparing starts immediately
/// and can still be cancelled.
Future<void> showUpdateDialog(
  BuildContext context,
  UpdateInfo info, {
  bool autoStart = false,
}) async {
  if (_updateDialogOpen) return;
  _updateDialogOpen = true;
  try {
    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (_) => UpdateDialog(info: info, autoStart: autoStart),
    );
  } finally {
    _updateDialogOpen = false;
  }
}

/// Stages of [UpdateDialog].
enum UpdateStage {
  offer,
  blocked,
  checking,
  downloading,
  verifying,
  preparing,
  restarting,
  waitingForWindows,
  failed,
}

class UpdateDialog extends ConsumerStatefulWidget {
  const UpdateDialog({
    super.key,
    required this.info,
    this.autoStart = false,
  });

  final UpdateInfo info;
  final bool autoStart;

  @override
  ConsumerState<UpdateDialog> createState() => _UpdateDialogState();
}

class _UpdateDialogState extends ConsumerState<UpdateDialog> {
  UpdateStage _stage = UpdateStage.offer;
  int _got = 0;
  int _total = 0;
  UpdateCancelToken? _cancel;
  UpdateFailure? _failure;
  CannotInstall? _blocked;
  bool _reopen = true;
  bool _asking = false;

  late UpdateInfo _info = widget.info;

  @override
  void initState() {
    super.initState();
    final check = ref.read(appUpdaterProvider).check(_info);
    if (check is CannotInstall) {
      _stage = UpdateStage.blocked;
      _blocked = check;
    } else if (widget.autoStart) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && _stage == UpdateStage.offer) {
          _start(reopen: true);
        }
      });
    }
  }

  @override
  void dispose() {
    _cancel?.cancel();
    _updateDialogOpen = false;
    super.dispose();
  }

  Future<void> _start({required bool reopen}) async {
    if (_asking) return;
    if (_stage != UpdateStage.offer && _stage != UpdateStage.failed) return;
    final initialGuard = ref.read(unsavedEditorGuardProvider);
    _asking = true;
    try {
      // Never lose unsaved recipe edits when closing for an update.
      if (!await confirmDiscardBeforeLeaving(ref)) return;
    } finally {
      _asking = false;
    }
    if (!mounted) return;
    _reopen = reopen;

    setState(() {
      _stage = UpdateStage.checking;
      _failure = null;
    });

    final latest = await ref.read(updateBannerProvider.notifier).checkNow();
    if (!mounted) return;
    switch (latest) {
      case UpdateAvailable(:final info):
        _info = info;
      case UpdateCheckUpToDate(:final current):
        AppSnackbar.success(
          context,
          AppLocalizations.of(context)!.updateCheckUpToDate(current),
        );
        _close();
        return;
      case UpdateCheckFailed():
        break;
    }

    final updater = ref.read(appUpdaterProvider);
    final check = updater.check(_info);
    if (check is CannotInstall) {
      setState(() {
        _stage = UpdateStage.blocked;
        _blocked = check;
      });
      return;
    }

    final target = (check as CanInstall).target;
    final token = UpdateCancelToken();
    final background = ref.read(backgroundUpdateProvider.notifier);
    final ready = background.preparedFor(
      _info,
      _reopen ? UpdateThen.reopen : UpdateThen.stay,
    );
    var paused = false;
    var ended = false;

    setState(() {
      _stage = ready == null ? UpdateStage.downloading : UpdateStage.restarting;
      _cancel = token;
      _got = 0;
      _total = _info.package?.size ?? 0;
      _failure = null;
    });

    try {
      final prefs = await ref.read(updatePrefsProvider)();
      if (!mounted) return;
      final current = await ref
          .read(appVersionProvider.future)
          .catchError((_) => '0.0.0');
      final PreparedUpdate prepared;
      if (ready != null) {
        prepared = ready;
      } else {
        paused = true;
        await background.pause();
        final file = await updater.download(
          _info,
          cancel: token,
          onProgress: (got, total) {
            if (!mounted) return;
            setState(() {
              _got = got;
              _total = total;
              if (total > 0 && got >= total) {
                _stage = UpdateStage.verifying;
              }
            });
          },
        );
        if (!mounted) return;
        setState(() => _stage = UpdateStage.preparing);
        final currentBuild = await ref
            .read(appBuildNumberProvider.future)
            .catchError((_) => null);
        prepared = await updater.prepare(
          _info,
          file,
          target,
          currentVersion: current,
          currentBuild: currentBuild,
          reopen: _reopen,
        );
      }
      if (!mounted) return;
      final currentGuard = ref.read(unsavedEditorGuardProvider);
      if (currentGuard != null && !identical(currentGuard, initialGuard)) {
        if (!await confirmDiscardBeforeLeaving(ref)) {
          if (mounted) setState(() => _stage = UpdateStage.offer);
          return;
        }
        if (!mounted) return;
      }

      setState(() => _stage = UpdateStage.restarting);
      final end = UpdateRestart.endApp;
      if (end == null) {
        throw const UpdateFailure(
          UpdateFailureCode.installFailed,
          'No desktop window is attached to restart for this update.',
        );
      }
      await UpdatePending.mark(prefs, prepared, from: current);
      background.handedOver(true);
      try {
        ended = await end(() async {
          await updater.launch(
            prepared,
            cancel: token,
            onWaiting: () {
              if (mounted) {
                setState(() => _stage = UpdateStage.waitingForWindows);
              }
            },
          );
          if (mounted) setState(() => _stage = UpdateStage.restarting);
        });
      } catch (_) {
        await UpdatePending.clear(prefs);
        background.handedOver(false);
        rethrow;
      }
      if (!ended) {
        await UpdatePending.clear(prefs);
        background.handedOver(false);
        if (mounted) setState(() => _stage = UpdateStage.offer);
      }
    } on UpdateCancelled {
      if (mounted) setState(() => _stage = UpdateStage.offer);
    } on UpdateFailure catch (f) {
      if (mounted) {
        setState(() {
          _stage = UpdateStage.failed;
          _failure = f;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _stage = UpdateStage.failed;
          _failure = UpdateFailure(
            UpdateFailureCode.installFailed,
            'Something unexpected stopped the update: $e',
            e,
          );
        });
      }
    } finally {
      _cancel = null;
      if (paused && !ended) background.resume();
    }
  }

  void _close() => Navigator.of(context).pop();

  BackgroundReady? _readyHere() {
    final background = ref.watch(backgroundUpdateProvider);
    return background is BackgroundReady && sameRelease(background.info, _info)
        ? background
        : null;
  }

  Future<void> _ignore() async {
    await ref.read(updatePillHiddenOnProvider.notifier).hideUntilUpdated();
    await ref.read(updateBannerProvider.notifier).dismiss();
    if (!mounted) return;
    AppSnackbar.info(context, AppLocalizations.of(context)!.updateDialogIgnored);
    _close();
  }

  void _dismiss() {
    final busy = _stage == UpdateStage.checking ||
        _stage == UpdateStage.preparing ||
        _stage == UpdateStage.restarting ||
        _stage == UpdateStage.verifying;
    if (_stage == UpdateStage.downloading ||
        _stage == UpdateStage.waitingForWindows) {
      _cancel?.cancel();
    } else if (!busy) {
      _close();
    }
  }

  Future<void> _copyDetails(String text) async {
    await Clipboard.setData(ClipboardData(text: text));
    if (!mounted) return;
    AppSnackbar.info(
      context,
      AppLocalizations.of(context)!.updateDialogDetailsCopied,
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final c = context.appColors;
    final title = _info.critical
        ? l10n.updateBannerImportantUpdate(_info.version)
        : l10n.updateBannerVersionAvailable(_info.version);
    final current = ref.watch(appVersionProvider).valueOrNull;

    final busy = _stage == UpdateStage.checking ||
        _stage == UpdateStage.verifying ||
        _stage == UpdateStage.preparing ||
        _stage == UpdateStage.restarting;

    final Color iconColor = switch (_stage) {
      UpdateStage.failed => c.destructive,
      UpdateStage.blocked => c.textSecondary,
      _ => _info.critical ? c.destructive : c.accentText,
    };

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _dismiss();
      },
      child: Dialog(
        key: const ValueKey('update-dialog'),
        backgroundColor: c.desktopPage,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: Radii.xlAll,
          side: BorderSide(color: c.hairline),
        ),
        insetPadding: const EdgeInsets.all(Space.xl),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 500),
          child: Padding(
            padding: const EdgeInsets.all(Space.xl),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(
                        color: iconColor.withValues(alpha: 0.14),
                        borderRadius: Radii.mdAll,
                      ),
                      alignment: Alignment.center,
                      child: Icon(
                        _stage == UpdateStage.failed
                            ? Icons.error_outline_rounded
                            : (_info.critical
                                ? Icons.shield_outlined
                                : Icons.arrow_circle_up_rounded),
                        size: 20,
                        color: iconColor,
                      ),
                    ),
                    const SizedBox(width: Space.md),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            title,
                            style: Theme.of(context)
                                .textTheme
                                .titleMedium
                                ?.copyWith(
                                  fontFamily: 'Fraunces',
                                  fontSize: 19,
                                  fontWeight: FontWeight.w600,
                                  color: c.textPrimary,
                                ),
                          ),
                          if (current != null) ...[
                            const SizedBox(height: 2),
                            Text(
                              l10n.updateDialogYouHave(current),
                              style: TextStyle(
                                fontSize: 13,
                                color: c.textSecondary,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                    if (!busy)
                      IconButton(
                        key: const ValueKey('update-dialog-close'),
                        onPressed: _dismiss,
                        icon: const Icon(Icons.close_rounded, size: 18),
                        color: c.textTertiary,
                        tooltip: l10n.actionClose,
                        visualDensity: VisualDensity.compact,
                      ),
                  ],
                ),
                const SizedBox(height: Space.lg),
                Flexible(
                  child: SingleChildScrollView(
                    key: const ValueKey('update-dialog-body'),
                    child: _buildBody(context, l10n),
                  ),
                ),
                const SizedBox(height: Space.lg),
                _buildActions(context, l10n),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildBody(BuildContext context, AppLocalizations l10n) {
    final c = context.appColors;
    final bodyStyle = TextStyle(
      fontSize: 14,
      height: 1.45,
      color: c.textPrimary,
    );
    final mutedStyle = TextStyle(
      fontSize: 13,
      height: 1.45,
      color: c.textSecondary,
    );

    final children = <Widget>[];
    final notes = _info.notes;
    if (notes != null &&
        notes.isNotEmpty &&
        (_stage == UpdateStage.offer || _stage == UpdateStage.blocked)) {
      children
        ..add(
          Text(
            l10n.updateDialogWhatsNew,
            style: TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w600,
              color: c.textPrimary,
            ),
          ),
        )
        ..add(const SizedBox(height: Space.xs + 2))
        ..add(
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(Space.md),
            decoration: BoxDecoration(
              color: c.desktopWell,
              borderRadius: Radii.lgAll,
            ),
            child: Text(
              notes,
              key: const ValueKey('update-dialog-notes'),
              style: mutedStyle,
            ),
          ),
        )
        ..add(const SizedBox(height: Space.md));
    }

    switch (_stage) {
      case UpdateStage.offer:
        final ready = _readyHere();
        children
          ..add(
            Text(
              ready == null
                  ? l10n.updateDialogHowItGoes
                  : ready.atQuit
                      ? l10n.updateDialogReadyAtQuit
                      : l10n.updateDialogReadyAdmin,
              key: const ValueKey('update-dialog-how'),
              style: mutedStyle,
            ),
          )
          ..add(_buildChoices(context, l10n, automatic: true));
      case UpdateStage.blocked:
        children
          ..add(_buildBlockedNote(context, l10n, bodyStyle))
          ..add(_buildChoices(context, l10n, automatic: false));
      case UpdateStage.downloading:
        String mb(int bytes) => (bytes / 1000000).toStringAsFixed(1);
        children
          ..add(Text(l10n.updateDialogDownloading, style: bodyStyle))
          ..add(const SizedBox(height: Space.md))
          ..add(
            ClipRRect(
              borderRadius: Radii.xsAll,
              child: LinearProgressIndicator(
                key: const ValueKey('update-dialog-progress'),
                value: _total > 0 ? (_got / _total).clamp(0.0, 1.0) : null,
                minHeight: 7,
                color: c.accent,
                backgroundColor: c.hairline,
              ),
            ),
          )
          ..add(const SizedBox(height: Space.sm))
          ..add(
            Text(
              l10n.updateDialogProgress(mb(_got), mb(_total)),
              key: const ValueKey('update-dialog-progress-text'),
              style: mutedStyle,
            ),
          );
      case UpdateStage.checking:
      case UpdateStage.verifying:
      case UpdateStage.preparing:
      case UpdateStage.restarting:
      case UpdateStage.waitingForWindows:
        final label = switch (_stage) {
          UpdateStage.checking => l10n.updateCheckChecking,
          UpdateStage.verifying => l10n.updateDialogVerifying,
          UpdateStage.preparing => l10n.updateDialogPreparing,
          UpdateStage.waitingForWindows => l10n.updateDialogWaitingForWindows,
          _ => _reopen
              ? l10n.updateDialogRestarting
              : l10n.updateDialogClosing,
        };
        children.add(
          Row(
            children: [
              SizedBox(
                width: 18,
                height: 18,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: c.accent,
                ),
              ),
              const SizedBox(width: Space.md),
              Expanded(
                child: Text(
                  label,
                  key: const ValueKey('update-dialog-step'),
                  style: bodyStyle,
                ),
              ),
            ],
          ),
        );
      case UpdateStage.failed:
        final f = _failure!;
        final what = f.notAllowed
            ? l10n.updateErrNotAllowed
            : updateFailureWords(l10n, f.code);
        final details =
            'Update to ${_info.version}\nCode: ${f.code.name}\n${f.detail}';
        children
          ..add(
            Text(
              what,
              key: const ValueKey('update-dialog-error'),
              style: bodyStyle,
            ),
          )
          ..add(const SizedBox(height: Space.sm))
          ..add(
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: TextButton.icon(
                key: const ValueKey('update-dialog-copy-details'),
                onPressed: () => _copyDetails(details),
                icon: const Icon(Icons.copy_rounded, size: 16),
                label: Text(l10n.updateDialogCopyDetails),
              ),
            ),
          );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: children,
    );
  }

  Widget _buildChoices(
    BuildContext context,
    AppLocalizations l10n, {
    required bool automatic,
  }) {
    final c = context.appColors;
    final canIgnore = !_info.critical && !ref.watch(updateNoticeHiddenProvider);
    if (!automatic && !canIgnore) return const SizedBox.shrink();

    Widget switchRow({
      required Key switchKey,
      required String title,
      required String subtitle,
      required bool value,
      required ValueChanged<bool> onChanged,
    }) {
      return Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w500,
                    color: c.textPrimary,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: TextStyle(
                    fontSize: 12,
                    height: 1.35,
                    color: c.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: Space.md),
          Switch(
            key: switchKey,
            value: value,
            onChanged: onChanged,
          ),
        ],
      );
    }

    return Padding(
      padding: const EdgeInsets.only(top: Space.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Divider(height: 1, thickness: 1, color: c.hairline),
          if (automatic) ...[
            const SizedBox(height: Space.md),
            switchRow(
              switchKey: const ValueKey('update-dialog-background'),
              title: l10n.updateBackgroundDownload,
              subtitle: l10n.updateBackgroundDownloadDesc,
              value: ref.watch(backgroundDownloadEnabledProvider),
              onChanged: (v) async {
                await ref
                    .read(backgroundDownloadEnabledProvider.notifier)
                    .set(v);
                if (v && !ref.read(updateCheckEnabledProvider)) {
                  await ref
                      .read(updateCheckEnabledProvider.notifier)
                      .set(true);
                }
              },
            ),
            const SizedBox(height: Space.sm),
            switchRow(
              switchKey: const ValueKey('update-dialog-automatic'),
              title: l10n.updateAutoInstall,
              subtitle: l10n.updateAutoInstallDesc,
              value: ref.watch(autoUpdateProvider),
              onChanged: (v) async {
                await ref.read(autoUpdateProvider.notifier).set(v);
                if (v && !ref.read(updateCheckEnabledProvider)) {
                  await ref
                      .read(updateCheckEnabledProvider.notifier)
                      .set(true);
                }
              },
            ),
          ],
          if (canIgnore) ...[
            const SizedBox(height: Space.sm),
            TextButton.icon(
              key: const ValueKey('update-dialog-ignore'),
              onPressed: _ignore,
              icon: Icon(
                Icons.visibility_off_outlined,
                size: 16,
                color: c.textSecondary,
              ),
              label: Text(
                l10n.updateDialogIgnore,
                style: TextStyle(color: c.textSecondary),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildBlockedNote(
    BuildContext context,
    AppLocalizations l10n,
    TextStyle bodyStyle,
  ) {
    final b = _blocked!;
    if (b.reason == InstallBlock.packageManager) {
      return Text(
        l10n.updateDialogPackageManager,
        key: const ValueKey('update-dialog-blocked'),
        style: bodyStyle,
      );
    }
    if (b.reason == InstallBlock.noPackage) {
      return Text(
        l10n.updateDialogNoPackage,
        key: const ValueKey('update-dialog-blocked'),
        style: bodyStyle,
      );
    }
    final isMacMove =
        b.reason == InstallBlock.diskImage ||
        b.reason == InstallBlock.translocated;
    final message = isMacMove
        ? '${l10n.updateDialogCannotInstallHere} ${l10n.updateDialogMacMoveHint}'
        : l10n.updateDialogCannotInstallHere;
    final details =
        'Update to ${_info.version}\nReason: ${b.reason.name}'
        '${b.place == null ? '' : '\nLocation: ${b.place}'}';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          message,
          key: const ValueKey('update-dialog-blocked'),
          style: bodyStyle,
        ),
        const SizedBox(height: Space.xs),
        TextButton.icon(
          key: const ValueKey('update-dialog-copy-details'),
          onPressed: () => _copyDetails(details),
          icon: const Icon(Icons.copy_rounded, size: 16),
          label: Text(l10n.updateDialogCopyDetails),
        ),
      ],
    );
  }

  Widget _buildActions(BuildContext context, AppLocalizations l10n) {
    final c = context.appColors;
    final ready = _readyHere();
    final buttons = <Widget>[];

    switch (_stage) {
      case UpdateStage.offer:
        buttons.addAll([
          TextButton(
            key: const ValueKey('update-dialog-tertiary'),
            onPressed: _close,
            child: Text(l10n.updateDialogLater),
          ),
          OutlinedButton(
            key: const ValueKey('update-dialog-secondary'),
            onPressed: () => _start(reopen: false),
            child: Text(l10n.updateDialogAndClose),
          ),
          FilledButton.icon(
            key: const ValueKey('update-dialog-primary'),
            onPressed: () => _start(reopen: true),
            style: FilledButton.styleFrom(
              backgroundColor: c.accent,
              foregroundColor: c.onAccent,
            ),
            icon: const Icon(Icons.refresh_rounded, size: 17),
            label: Text(
              ready != null
                  ? l10n.updateDialogRestartToUpdate
                  : l10n.updateDialogNow,
            ),
          ),
        ]);
      case UpdateStage.blocked when _blocked?.reason == InstallBlock.packageManager:
        buttons.add(
          FilledButton(
            key: const ValueKey('update-dialog-secondary'),
            onPressed: _close,
            child: Text(l10n.actionClose),
          ),
        );
      case UpdateStage.blocked:
        buttons.addAll([
          TextButton(
            key: const ValueKey('update-dialog-secondary'),
            onPressed: _close,
            child: Text(l10n.updateDialogLater),
          ),
          FilledButton.icon(
            key: const ValueKey('update-dialog-primary'),
            onPressed: () => openUpdateDownload(context, ref, _info.downloadUrl),
            style: FilledButton.styleFrom(
              backgroundColor: c.accent,
              foregroundColor: c.onAccent,
            ),
            icon: const Icon(Icons.open_in_new_rounded, size: 17),
            label: Text(l10n.updateDialogDownloadPage),
          ),
        ]);
      case UpdateStage.downloading:
      case UpdateStage.waitingForWindows:
        buttons.add(
          OutlinedButton(
            key: const ValueKey('update-dialog-secondary'),
            onPressed: () => _cancel?.cancel(),
            child: Text(l10n.actionCancel),
          ),
        );
      case UpdateStage.checking:
      case UpdateStage.verifying:
      case UpdateStage.preparing:
      case UpdateStage.restarting:
        break;
      case UpdateStage.failed:
        buttons.addAll([
          TextButton(
            key: const ValueKey('update-dialog-tertiary'),
            onPressed: () => openUpdateDownload(context, ref, _info.downloadUrl),
            child: Text(l10n.updateDialogDownloadPage),
          ),
          OutlinedButton(
            key: const ValueKey('update-dialog-secondary'),
            onPressed: _close,
            child: Text(l10n.actionClose),
          ),
          FilledButton.icon(
            key: const ValueKey('update-dialog-primary'),
            onPressed: () => _start(reopen: _reopen),
            style: FilledButton.styleFrom(
              backgroundColor: c.accent,
              foregroundColor: c.onAccent,
            ),
            icon: const Icon(Icons.refresh_rounded, size: 17),
            label: Text(l10n.actionRetry),
          ),
        ]);
    }

    if (buttons.isEmpty) return const SizedBox.shrink();
    return Wrap(
      alignment: WrapAlignment.end,
      spacing: Space.sm,
      runSpacing: Space.sm,
      children: buttons,
    );
  }
}

/// Localized explanation for an [UpdateFailureCode].
String updateFailureWords(AppLocalizations l10n, UpdateFailureCode code) {
  return switch (code) {
    UpdateFailureCode.notSigned => l10n.updateErrNotSigned,
    UpdateFailureCode.downloadFailed => l10n.updateErrDownload,
    UpdateFailureCode.fileMismatch => l10n.updateErrMismatch,
    UpdateFailureCode.installFailed => l10n.updateErrInstall,
  };
}

/// Reports the outcome of an update launched before the current startup.
void showLastUpdateResult(
  BuildContext context,
  WidgetRef ref,
  LastUpdate last,
) {
  final l10n = AppLocalizations.of(context)!;
  switch (last) {
    case LastUpdateInstalled(:final version):
      AppSnackbar.success(context, l10n.updateInstalled(version));
    case LastUpdatePutOff():
      break;
    case LastUpdateNotInstalled(:final version, :final log, :final atQuit):
      final c = context.appColors;
      final report = StringBuffer()
        ..writeln(
          atQuit
              ? 'Update to $version (at quit) did not complete.'
              : 'Update to $version did not complete.',
        )
        ..writeln(
          log == null || log.isEmpty
              ? 'The installer wrote no log.'
              : 'Installer log tail:\n$log',
        );
      showDialog<void>(
        context: context,
        builder: (ctx) => AlertDialog(
          key: const ValueKey('update-not-installed'),
          backgroundColor: c.desktopPage,
          surfaceTintColor: Colors.transparent,
          shape: RoundedRectangleBorder(
            borderRadius: Radii.xlAll,
            side: BorderSide(color: c.hairline),
          ),
          title: Row(
            children: [
              Icon(Icons.error_outline_rounded, color: c.destructive, size: 22),
              const SizedBox(width: Space.sm),
              Expanded(
                child: Text(
                  l10n.updateNotInstalledTitle,
                  style: TextStyle(color: c.textPrimary),
                ),
              ),
            ],
          ),
          content: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 460),
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    l10n.updateErrInstall,
                    style: TextStyle(fontSize: 14, color: c.textPrimary),
                  ),
                  const SizedBox(height: Space.sm),
                  TextButton.icon(
                    key: const ValueKey('update-not-installed-copy'),
                    onPressed: () async {
                      await Clipboard.setData(
                        ClipboardData(text: report.toString()),
                      );
                      if (ctx.mounted) {
                        AppSnackbar.info(ctx, l10n.updateDialogDetailsCopied);
                      }
                    },
                    icon: const Icon(Icons.copy_rounded, size: 16),
                    label: Text(l10n.updateDialogCopyDetails),
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: Text(l10n.actionClose),
            ),
            FilledButton.icon(
              onPressed: () => openUpdateDownload(
                ctx,
                ref,
                kUpdateDownloadFallback,
              ),
              style: FilledButton.styleFrom(
                backgroundColor: c.accent,
                foregroundColor: c.onAccent,
              ),
              icon: const Icon(Icons.open_in_new_rounded, size: 17),
              label: Text(l10n.updateDialogDownloadPage),
            ),
          ],
        ),
      );
  }
}
