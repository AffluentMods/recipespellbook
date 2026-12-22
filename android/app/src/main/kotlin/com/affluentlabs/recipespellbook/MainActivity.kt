package com.affluentlabs.recipespellbook

import android.os.StatFs
import io.flutter.embedding.android.FlutterFragmentActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity: FlutterFragmentActivity() {
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        // See lib/utils/device_storage.dart.
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "recipespellbook/storage")
            .setMethodCallHandler { call, result ->
                if (call.method != "freeSpace") {
                    result.notImplemented()
                } else {
                    try {
                        result.success(StatFs(call.arguments as String).availableBytes)
                    } catch (e: Exception) {
                        result.error("unknown", e.message, null)
                    }
                }
            }
    }
}
