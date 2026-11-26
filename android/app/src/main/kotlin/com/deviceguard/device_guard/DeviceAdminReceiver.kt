package com.deviceguard.device_guard

import android.app.admin.DeviceAdminReceiver
import android.content.Context
import android.content.Intent

/**
 * Device Admin Receiver
 * Ye class device ko remotely lock karne ki permission deti hai.
 * User ko install ke waqt "Device Admin" allow karna hoga.
 */
class DeviceAdminReceiver : DeviceAdminReceiver() {
    override fun onEnabled(context: Context, intent: Intent) {
        super.onEnabled(context, intent)
        // Admin permission mili
    }

    override fun onDisabled(context: Context, intent: Intent) {
        super.onDisabled(context, intent)
        // Admin permission hatayi gayi
    }
}
