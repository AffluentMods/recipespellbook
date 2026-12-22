import 'package:flutter/foundation.dart';

import '../l10n/app_localizations.dart';
import 'disk_full.dart';

/// Tells the user in their own language that something failed; [what] names
/// it ("Failed to save") and can be left out. The cause goes to the log only.
///
///     AppSnackbar.error(context, friendlyError(l10n, e, what: l10n.errorSaveFailed));
String friendlyError(AppLocalizations l10n, Object? error, {String? what}) {
  if (what == null) {
    logError('App', error);
    if (error != null && isDiskFull(error)) return l10n.errorDeviceFull;
    return isConnectionError(error) ? l10n.errorNetworkMessage : l10n.errorGenericMessage;
  }
  final name = what.trim().replaceFirst(RegExp(r'[.!\u3002]+$'), '');
  final spaceless = l10n.localeName.startsWith('ja') || l10n.localeName.startsWith('zh');
  return '$name${spaceless ? '\u3002' : '. '}${friendlyReason(l10n, error)}';
}

/// Only what to do about it ("Please try again."), for messages that already
/// name what failed. Logs the cause.
String friendlyReason(AppLocalizations l10n, Object? error) {
  logError('App', error);
  if (error != null && isDiskFull(error)) return l10n.errorDeviceFull;
  return isConnectionError(error) ? l10n.errorNetworkMessage : l10n.errorTryAgainHint;
}

/// Whether [error] says that the server or the site could not be reached.
/// By its text: the types differ per platform.
bool isConnectionError(Object? error) {
  if (error == null) return false;
  return RegExp(
    r'socketexception|failed host lookup|clientexception|handshakeexception|timeoutexception|'
    r'network is unreachable|connection (?:refused|reset|closed|failed|timed out)|xmlhttprequest',
  ).hasMatch(error.toString().toLowerCase());
}

/// Writes [error] to the log without what the user wrote: a database error
/// carries the values of its statement, a format error a piece of the text
/// that was read, and a web error the address it asked.
void logError(String where, Object? error) => debugPrint('[$where] ${errorForLog(error)}');

/// See [logError].
String errorForLog(Object? error) {
  if (error == null) return 'unknown error';
  var text = error is FormatException ? 'FormatException: ${error.message}' : error.toString();
  text = text.split('\n').first;
  for (final mark in const ['parameters:', 'Causing statement', ', uri=', ', uri:', 'https://', 'http://']) {
    final at = text.indexOf(mark);
    if (at >= 0) text = text.substring(0, at);
  }
  text = text.trim();
  if (text.length > 200) text = text.substring(0, 200);
  return text.isEmpty ? error.runtimeType.toString() : text;
}
