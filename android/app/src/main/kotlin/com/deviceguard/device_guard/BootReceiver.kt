package com.deviceguard.device_guard

import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent

/**
 * Phone restart pe bhi background service start ho
 */
class BootReceiver : BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent) {
        if (intent.action == Intent.ACTION_BOOT_COMPLETED ||
            intent.action == "android.intent.action.QUICKBOOT_POWERON") {
            val serviceIntent = Intent(context, MainActivity::class.java)
            serviceIntent.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
            // Background service flutter_background_service automatically start hogi
            // kyunki autoStart = true set hai
        }
    }
}
