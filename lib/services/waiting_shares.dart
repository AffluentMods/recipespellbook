import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import '../utils/platform_utils.dart' show isIOS;
import 'shared_import.dart';

/// What the iOS share extension leaves for the app: SharedItemReader.swift
/// writes one file for each share, AppDelegate.swift reads and removes them.
/// Every share comes this way, whether iOS opened the app for it or the user
/// did later. Nothing on any other platform.
class WaitingShares {
  WaitingShares(this._onShare, {bool? supported, DateTime Function() now = DateTime.now})
      : _supported = supported ?? isIOS,
        _now = now;

  static const _channel = MethodChannel('recipespellbook/waiting_shares');

  /// The link the extension opens the app with, `recipespellbook://shared/ID`.
  static const linkHost = 'shared';

  /// Gets each share, and what to call once it has opened it. A share waits
  /// until then: when the app is closed first, the next start gives it again.
  final void Function(SharedImport shared, VoidCallback opened) _onShare;
  final bool _supported;
  final DateTime Function() _now;

  Future<void> _turn = Future.value();
  DateTime? _lastGiven;

  /// The shares this run of the app was given. One of them can still wait,
  /// behind the splash screen, and must not be opened twice.
  final _given = <String>{};

  /// The link of the share [id] opened the app.
  Future<void> opened(String id) => _next(id);

  /// The app came up: gives the newest share that waits. The ones before it
  /// are given the next times, not on top of one that was just opened.
  Future<void> look() => _next(null);

  /// One after the other: the link and the app coming to the front arrive
  /// together, in either order, and only one of them may find the share.
  Future<void> _next(String? id) => _turn = _turn.then((_) async {
        if (!_supported) return;
        final last = _lastGiven;
        if (id == null && last != null && _now().difference(last) < const Duration(seconds: 3)) return;
        try {
          final waiting = await _channel.invokeMapMethod<String, String>('take', id);
          if (waiting == null) return;
          final given = waiting['id']!;
          if (!_given.add(given)) return;
          final shared = _read(waiting['json']);
          // Nothing to open, now or the next time.
          if (shared == null) return await _remove(given);
          _lastGiven = _now();
          _onShare(shared, () => unawaited(_remove(given)));
        } catch (e) {
          debugPrint('[Share] could not look for waiting shares: $e');
        }
      });

  Future<void> _remove(String id) async {
    try {
      await _channel.invokeMethod<void>('ack', id);
    } catch (e) {
      debugPrint('[Share] could not remove a waiting share: $e');
    }
  }

  static SharedImport? _read(String? json) {
    try {
      return parse(json);
    } catch (e) {
      debugPrint('[Share] could not read a waiting share: $e');
      return null;
    }
  }

  /// Reads the JSON of a share the way share_handler does, so the same share
  /// is equal whichever way it comes.
  @visibleForTesting
  static SharedImport? parse(String? json) {
    if (json == null) return null;
    final media = jsonDecode(json) as Map<String, dynamic>;
    final shared = SharedImport(
      text: media['content'] as String?,
      paths: [
        for (final attachment in media['attachments'] as List? ?? const [])
          ((attachment as Map)['path'] as String).replaceAll('file://', ''),
      ],
    );
    return shared.isEmpty ? null : shared;
  }
}
