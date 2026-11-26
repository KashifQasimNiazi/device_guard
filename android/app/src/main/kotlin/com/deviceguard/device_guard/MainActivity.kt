package com.deviceguard.device_guard

import android.app.Activity
import android.content.ComponentName
import android.content.Context
import android.content.pm.PackageManager
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    private val CHANNEL = "com.deviceguard/hide"

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL)
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "hideFromLauncher" -> {
                        hideFromLauncher()
                        result.success(null)
                    }
                    "moveToBackground" -> {
                        moveTaskToBack(true)
                        result.success(null)
                    }
                    "showAdminPanel" -> {
                        result.success(null)
                    }
                    else -> result.notImplemented()
                }
            }
    }

    /**
     * App ko launcher (app drawer) se HIDE karne ka main tarika.
     * Ye LAUNCHER activity component ko disable kar deta hai.
     * App install rehti hai, chalti hai background mein,
     * lekin app drawer mein NAZAR NAHI AATI.
     */
    private fun hideFromLauncher() {
        val pm = packageManager
        pm.setComponentEnabledSetting(
            ComponentName(this, "com.deviceguard.device_guard.LauncherAlias"),
            PackageManager.COMPONENT_ENABLED_STATE_DISABLED,
            PackageManager.DONT_KILL_APP
        )
    }

    fun showInLauncher() {
        val pm = packageManager
        pm.setComponentEnabledSetting(
            ComponentName(this, "com.deviceguard.device_guard.LauncherAlias"),
            PackageManager.COMPONENT_ENABLED_STATE_ENABLED,
            PackageManager.DONT_KILL_APP
        )
    }
}
