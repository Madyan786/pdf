package com.pdfcounter.pdf_counter

import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.util.Log

class BootReceiver : BroadcastReceiver() {
    companion object {
        private const val TAG = "PDFBootReceiver"
    }

    override fun onReceive(context: Context, intent: Intent) {
        if (intent.action == Intent.ACTION_BOOT_COMPLETED ||
            intent.action == "android.intent.action.QUICKBOOT_POWERON" ||
            intent.action == "com.htc.intent.action.QUICKBOOT_POWERON") {
            
            Log.d(TAG, "Device boot completed, restarting alarm service")
            
            // Check if the counter was previously enabled
            val prefs = context.getSharedPreferences("pdf_counter_prefs", Context.MODE_PRIVATE)
            val wasEnabled = prefs.getBoolean("counter_enabled", true)
            
            if (wasEnabled) {
                // Restart the alarm
                AlarmHelper.scheduleAlarm(context)
                Log.d(TAG, "Alarm rescheduled after boot")
            } else {
                Log.d(TAG, "Counter was disabled, not starting alarm")
            }
        }
    }
}
