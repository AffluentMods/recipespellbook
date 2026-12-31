// © 2026 Affluent Labs LLC. All rights reserved.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../l10n/app_localizations.dart';
import '../../providers/update_providers.dart';
import '../../services/update_check_service.dart';
import '../../services/update_manifest.dart'
    show isAllowedReleasePage, kUpdateDownloadHost;
import 'app_snackbar.dart';
import 'update_dialog.dart';

/// Opens a release notes URL in the browser. Tests can override this.
final releaseNotesOpenerProvider = Provider<Future<bool> Function(Uri page)>(
  (ref) => (page) => launchUrl(page, mode: LaunchMode.externalApplication),
);

/// Opens a release download page in the browser. Tests can override this.
final updateDownloadOpenerProvider = Provider<Future<bool> Function(Uri page)>(
  (ref) => (page) => launchUrl(page, mode: LaunchMode.externalApplication),
);

/// Changelog anchor URL for [version] on the website, or empty if no update
/// host is configured.
String releaseNotesUrl(String version) {
  final host = kUpdateDownloadHost;
  if (host.isEmpty) return '';
  final base = 'https://$host/changelog';
  final plain = version.split('+').first.trim();
  if (!RegExp(r'^\d+(\.\d+)*$').hasMatch(plain)) return base;
  return '$base#v${plain.replaceAll('.', '-')}';
}

/// Checks for updates immediately on user request:
/// - Opens [UpdateDialog] when a newer signed release is found.
/// - Shows a success snackbar when already up to date.
/// - Shows an error snackbar when the check failed or refused an untrusted
///   manifest.
Future<UpdateCheckOutcome> checkForUpdatesNow(
  BuildContext context,
  WidgetRef ref,
) async {
  final outcome = await ref.read(updateBannerProvider.notifier).checkNow();
  if (!context.mounted) return outcome;
  final l10n = AppLocalizations.of(context)!;
  switch (outcome) {
    case UpdateAvailable(:final info):
      await openUpdate(context, ref, info);
    case UpdateCheckUpToDate(:final current):
      AppSnackbar.success(context, l10n.updateCheckUpToDate(current));
    case UpdateCheckFailed(refused: true):
      AppSnackbar.error(context, l10n.updateErrNotSigned);
    case UpdateCheckFailed():
      AppSnackbar.error(context, l10n.updateCheckFailed);
  }
  return outcome;
}

/// Opens [UpdateDialog] when in-app updates are supported, or falls back to
/// opening the HTTPS download page.
Future<void> openUpdate(
  BuildContext context,
  WidgetRef ref,
  UpdateInfo info,
) async {
  if (ref.read(inAppUpdateSupportedProvider)) {
    return showUpdateDialog(context, info);
  }
  return openUpdateDownload(context, ref, info.downloadUrl);
}

/// Opens the website changelog entry for [version].
Future<void> openReleaseNotes(
  BuildContext context,
  WidgetRef ref,
  String version,
) async {
  final url = releaseNotesUrl(version);
  if (url.isEmpty) return;
  final uri = Uri.tryParse(url);
  if (uri == null || !isAllowedReleasePage(uri)) {
    if (context.mounted) {
      final l10n = AppLocalizations.of(context)!;
      AppSnackbar.error(context, l10n.couldNotOpenUrl(url));
    }
    return;
  }
  var opened = false;
  try {
    opened = await ref.read(releaseNotesOpenerProvider)(uri);
  } catch (_) {
    opened = false;
  }
  if (!opened && context.mounted) {
    final l10n = AppLocalizations.of(context)!;
    AppSnackbar.error(context, l10n.couldNotOpenUrl(url));
  }
}

/// Opens an allowed HTTPS download page URL in the external browser.
///
/// Only URLs passing [isAllowedReleasePage] are ever launched. An empty [url]
/// falls back to [kUpdateDownloadFallback] when allowed; a non-empty
/// disallowed URL is refused with an error notice.
Future<void> openUpdateDownload(
  BuildContext context,
  WidgetRef ref,
  String url,
) async {
  final trimmed = url.trim();
  Uri? uri;
  if (trimmed.isEmpty) {
    final fallback = Uri.tryParse(kUpdateDownloadFallback);
    if (fallback != null && isAllowedReleasePage(fallback)) {
      uri = fallback;
    }
  } else {
    final parsed = Uri.tryParse(trimmed);
    if (parsed != null && isAllowedReleasePage(parsed)) {
      uri = parsed;
    }
  }
  if (uri == null) {
    if (context.mounted) {
      final l10n = AppLocalizations.of(context)!;
      AppSnackbar.error(context, l10n.updateDownloadPageError);
    }
    return;
  }
  var opened = false;
  try {
    opened = await ref.read(updateDownloadOpenerProvider)(uri);
  } catch (_) {
    opened = false;
  }
  if (!opened && context.mounted) {
    final l10n = AppLocalizations.of(context)!;
    AppSnackbar.error(context, l10n.updateDownloadPageError);
  }
}
