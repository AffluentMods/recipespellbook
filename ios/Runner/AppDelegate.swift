import Flutter
import UIKit
import FirebaseCore
import FirebaseMessaging

@main
@objc class AppDelegate: FlutterAppDelegate, FlutterImplicitEngineDelegate {
  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    FirebaseApp.configure()
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }

  func didInitializeImplicitFlutterEngine(_ engineBridge: FlutterImplicitEngineBridge) {
    GeneratedPluginRegistrant.register(with: engineBridge.pluginRegistry)
    // See lib/services/waiting_shares.dart.
    let shares = FlutterMethodChannel(
      name: "recipespellbook/waiting_shares", binaryMessenger: engineBridge.applicationRegistrar.messenger())
    shares.setMethodCallHandler { call, result in
      switch call.method {
      case "take": result(WaitingShares.take(id: call.arguments as? String))
      case "ack":
        if let id = call.arguments as? String { WaitingShares.remove(id: id) }
        result(nil)
      default: result(FlutterMethodNotImplemented)
      }
    }
    // See lib/utils/device_storage.dart.
    let storage = FlutterMethodChannel(
      name: "recipespellbook/storage", binaryMessenger: engineBridge.applicationRegistrar.messenger())
    storage.setMethodCallHandler { call, result in
      var url = URL(fileURLWithPath: call.arguments as? String ?? NSHomeDirectory())
      do {
        switch call.method {
        case "freeSpace":
          let values = try url.resourceValues(forKeys: [.volumeAvailableCapacityForImportantUsageKey])
          result(values.volumeAvailableCapacityForImportantUsage.map { NSNumber(value: $0) })
        case "keepOutOfBackup":
          var values = URLResourceValues()
          values.isExcludedFromBackup = true
          try url.setResourceValues(values)
          result(nil)
        default:
          result(FlutterMethodNotImplemented)
        }
      } catch {
        result(FlutterError(code: "unknown", message: error.localizedDescription, details: nil))
      }
    }
  }
}

/// What the share extension left for the app, one file for each share
/// (SharedItemReader.store), named so that they sort by age. Nothing is
/// rewritten: the extension only adds files and the app only removes them,
/// so the two never undo each other's work.
private enum WaitingShares {
  private static var folder: URL? {
    let bundled = Bundle.main.object(forInfoDictionaryKey: "AppGroupId") as? String
    return FileManager.default.containerURL(
      forSecurityApplicationGroupIdentifier: bundled ?? "group.\(Bundle.main.bundleIdentifier ?? "")")?
      .appendingPathComponent("WaitingShares", isDirectory: true)
  }

  /// The shares that wait, newest first.
  private static func all() -> [(id: String, file: URL)] {
    guard let folder, let files = try? FileManager.default.contentsOfDirectory(
      at: folder, includingPropertiesForKeys: nil) else { return [] }
    return files.filter { $0.pathExtension == "json" }
      .map { (id: $0.deletingPathExtension().lastPathComponent, file: $0) }
      .sorted { $0.id > $1.id }
  }

  /// The share [id], or the newest one without an id: its id and the JSON the
  /// extension wrote. Nil when it does not wait (any more). It goes on waiting
  /// until [remove], so that it is not lost when the app is closed before it
  /// was opened. Only one that cannot be read is removed here.
  static func take(id: String?) -> [String: String]? {
    for share in all() where id == nil || share.id == id {
      if let json = try? String(contentsOf: share.file, encoding: .utf8) { return ["id": share.id, "json": json] }
      remove(id: share.id)
    }
    return nil
  }

  /// The app has opened the share [id]. Looked up by its name and not made
  /// into a path, so nothing else can be removed.
  static func remove(id: String) {
    for share in all() where share.id == id {
      do { try FileManager.default.removeItem(at: share.file) } catch {
        NSLog("[Share] a waiting share could not be removed: \(error)")
      }
    }
  }
}
