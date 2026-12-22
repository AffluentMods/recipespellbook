import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import 'free_space_stub.dart' if (dart.library.io) 'free_space_io.dart';
import 'platform_utils.dart';

/// The room on the device. Its native side is in MainActivity.kt and
/// AppDelegate.swift.
abstract final class DeviceStorage {
  static const _channel = MethodChannel('recipespellbook/storage');
  static final _keptOut = <String>{};

  /// Free bytes where [folder] is, null when the system does not say.
  static Future<int?> freeSpace(String folder) async {
    try {
      return isMobile ? await _channel.invokeMethod<int>('freeSpace', folder) : await desktopFreeSpace(folder);
    } catch (e) {
      debugPrint('[Storage] Free space is not known: $e');
      return null;
    }
  }

  /// Leaves [folder] out of the backup an iPhone makes of itself in iCloud:
  /// copies of the library would fill it up. Android is told in its manifest.
  static Future<void> keepOutOfDeviceBackup(String folder) async {
    if (!isIOS || !_keptOut.add(folder)) return;
    try {
      await _channel.invokeMethod<void>('keepOutOfBackup', folder);
    } catch (e) {
      _keptOut.remove(folder);
      debugPrint('[Storage] The folder stays in the device backup: $e');
    }
  }
}
