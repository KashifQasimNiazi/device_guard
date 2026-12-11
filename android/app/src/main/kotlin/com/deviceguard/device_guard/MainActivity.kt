package com.deviceguard.device_guard

import android.app.admin.DevicePolicyManager
import android.content.ComponentName
import android.content.Context
import android.content.Intent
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
                            dpm.addUserRestriction(admin, UserManager.DISALLOW_FACTORY_RESET)
                            dpm.addUserRestriction(admin, UserManager.DISALLOW_SAFE_BOOT)
                            dpm.setUninstallBlocked(admin, packageName, true)
                            result.success(true)
                        } else {
                            result.success(false)
                        }
                    }
                    "disableProtection" -> {
                        if (dpm.isDeviceOwnerApp(packageName)) {
                            dpm.clearUserRestriction(admin, UserManager.DISALLOW_FACTORY_RESET)
                            dpm.clearUserRestriction(admin, UserManager.DISALLOW_SAFE_BOOT)
                            dpm.clearUserRestriction(admin, UserManager.DISALLOW_OUTGOING_CALLS)
                            dpm.clearUserRestriction(admin, UserManager.DISALLOW_SMS)
                            dpm.setUninstallBlocked(admin, packageName, false)
                            try {
                                stopLockTask()
                            } catch (_: Exception) {}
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
                    "enableLockMode" -> {
                        // Installment overdue: calls/SMS block + Kiosk Lock Task Mode
                        if (dpm.isDeviceOwnerApp(packageName)) {
                            dpm.addUserRestriction(admin, UserManager.DISALLOW_OUTGOING_CALLS)
                            dpm.addUserRestriction(admin, UserManager.DISALLOW_SMS)
                            dpm.setLockTaskPackages(admin, arrayOf(packageName))
                            try {
                                startLockTask()
                            } catch (_: Exception) {}
                            result.success(true)
                        } else {
                            // Direct APK install (bina ADB): screen front par lao
                            val intent = Intent(this, MainActivity::class.java).apply {
                                addFlags(
                                    Intent.FLAG_ACTIVITY_NEW_TASK or
                                    Intent.FLAG_ACTIVITY_REORDER_TO_FRONT or
                                    Intent.FLAG_ACTIVITY_SINGLE_TOP
                                )
                            }
                            startActivity(intent)
                            if (dpm.isAdminActive(admin)) {
                                dpm.lockNow()
                            }
                            result.success(true)
                        }
                    }
                    "disableLockMode" -> {
                        if (dpm.isDeviceOwnerApp(packageName)) {
                            dpm.clearUserRestriction(admin, UserManager.DISALLOW_OUTGOING_CALLS)
                            dpm.clearUserRestriction(admin, UserManager.DISALLOW_SMS)
                            try {
                                stopLockTask()
                            } catch (_: Exception) {}
                            result.success(true)
                        } else {
                            result.success(false)
                        }
                    }
                    "bringToFront" -> {
                        val intent = Intent(this, MainActivity::class.java).apply {
                            addFlags(Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_REORDER_TO_FRONT)
                        }
                        startActivity(intent)
                        result.success(null)
                    }
                    else -> result.notImplemented()
                }
            }
    }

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
