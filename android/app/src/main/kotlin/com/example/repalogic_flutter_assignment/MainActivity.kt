package com.repalogic.tyrios.sales

import android.os.Build
import android.content.pm.PackageInfo
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.embedding.android.FlutterActivity
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "com.tyrios.sales/device_info")
            .setMethodCallHandler { call, result ->
                if (call.method != "getDeviceInfo") {
                    result.notImplemented()
                    return@setMethodCallHandler
                }
                val version = packageManager.getPackageInfo(packageName, 0).versionName ?: "Unknown"
                result.success(mapOf(
                    "model" to "${Build.MANUFACTURER} ${Build.MODEL}".trim(),
                    "osVersion" to "Android ${Build.VERSION.RELEASE}",
                    "appVersion" to version,
                ))
            }
    }
}
