package com.pdfcounter.pdf_counter

import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.os.PowerManager
import android.util.Log
import kotlinx.coroutines.CoroutineScope
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.launch

class AlarmReceiver : BroadcastReceiver() {
    companion object {
        private const val TAG = "PDFAlarmReceiver"
        private const val WAKELOCK_TIMEOUT = 30000L // 30 seconds
    }

    override fun onReceive(context: Context, intent: Intent) {
        Log.d(TAG, "Alarm received! Action: ${intent.action}")
        
        // Acquire a wake lock to ensure the device stays awake during processing
        val powerManager = context.getSystemService(Context.POWER_SERVICE) as PowerManager
        val wakeLock = powerManager.newWakeLock(
            PowerManager.PARTIAL_WAKE_LOCK,
            "PDFCounter::AlarmWakeLock"
        )
        wakeLock.acquire(WAKELOCK_TIMEOUT)
        
        try {
            // Increment the counter
            CounterManager.incrementCounter(context)
            val currentCounter = CounterManager.getCounter(context)
            Log.d(TAG, "Counter incremented to: $currentCounter")
            
            // Upload to Firebase in background
            CoroutineScope(Dispatchers.IO).launch {
                try {
                    FirebaseHelper.uploadCounterData(context)
                    Log.d(TAG, "Data uploaded to Firebase successfully")
                } catch (e: Exception) {
                    Log.e(TAG, "Failed to upload to Firebase: ${e.message}")
                } finally {
                    // Release wake lock after Firebase upload
                    if (wakeLock.isHeld) {
                        wakeLock.release()
                    }
                }
            }
            
            // Schedule the next alarm (alarm chaining)
            AlarmHelper.scheduleAlarm(context)
            Log.d(TAG, "Next alarm scheduled")
            
        } catch (e: Exception) {
            Log.e(TAG, "Error in alarm receiver: ${e.message}")
            if (wakeLock.isHeld) {
                wakeLock.release()
            }
            // Still try to schedule next alarm even if there's an error
            AlarmHelper.scheduleAlarm(context)
        }
    }
}
