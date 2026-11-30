package com.deviceguard.device_guard

import android.app.admin.DevicePolicyManager
import android.content.ComponentName
import android.content.Context
import android.content.pm.PackageManager
import android.os.UserManager
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    private val HIDE_CHANNEL = "com.deviceguard/hide"
    private val POLICY_CHANNEL = "com.deviceguard/policy"

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, HIDE_CHANNEL)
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

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, POLICY_CHANNEL)
            .setMethodCallHandler { call, result ->
                val dpm = getSystemService(Context.DEVICE_POLICY_SERVICE) as DevicePolicyManager
                val admin = ComponentName(this, DeviceAdminReceiver::class.java)

                when (call.method) {
                    "isDeviceOwner" -> {
                        result.success(dpm.isDeviceOwnerApp(packageName))
                    }
                    "enableProtection" -> {
                        if (dpm.isDeviceOwnerApp(packageName)) {
                            // Factory reset aur Safe Mode block karo
                            dpm.addUserRestriction(admin, UserManager.DISALLOW_FACTORY_RESET)
                            dpm.addUserRestriction(admin, UserManager.DISALLOW_SAFE_BOOT)
                            // App uninstall block karo
                            dpm.setUninstallBlocked(admin, packageName, true)
                            result.success(true)
                        } else {
                            result.success(false)
                        }
                    }
                    "disableProtection" -> {
                        if (dpm.isDeviceOwnerApp(packageName)) {
                            // Jab sari installments pay ho jayein tab restrictions hatao
                            dpm.clearUserRestriction(admin, UserManager.DISALLOW_FACTORY_RESET)
                            dpm.clearUserRestriction(admin, UserManager.DISALLOW_SAFE_BOOT)
                            dpm.setUninstallBlocked(admin, packageName, false)
                            result.success(true)
                        } else {
                            result.success(false)
                        }
                    }
                    "lockDevice" -> {
                        if (dpm.isAdminActive(admin) || dpm.isDeviceOwnerApp(packageName)) {
                            dpm.lockNow()
                            result.success(true)
                        } else {
                            result.success(false)
                        }
                    }
                    else -> result.notImplemented()
                }
            }
    }

    /**
     * App ko launcher (app drawer) se HIDE karne ka main tarika.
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
