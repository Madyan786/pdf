package com.pdfcounter.pdf_counter

import android.app.AlarmManager
import android.app.PendingIntent
import android.content.Context
import android.content.Intent
import android.os.Build
import android.os.SystemClock
import android.util.Log

object AlarmHelper {
    private const val TAG = "PDFAlarmHelper"
    private const val ALARM_REQUEST_CODE = 12345
    private const val INTERVAL_MS = 15 * 60 * 1000L // 15 minutes in milliseconds

    fun scheduleAlarm(context: Context) {
        val alarmManager = context.getSystemService(Context.ALARM_SERVICE) as AlarmManager
        val intent = Intent(context, AlarmReceiver::class.java).apply {
            action = "com.pdfcounter.INCREMENT_COUNTER"
        }
        
        val pendingIntent = PendingIntent.getBroadcast(
            context,
            ALARM_REQUEST_CODE,
            intent,
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
        )

        // Calculate trigger time (15 minutes from now)
        val triggerTime = SystemClock.elapsedRealtime() + INTERVAL_MS

        try {
            when {
                // Android 12+ (API 31+) - Use canScheduleExactAlarms check
                Build.VERSION.SDK_INT >= Build.VERSION_CODES.S -> {
                    if (alarmManager.canScheduleExactAlarms()) {
                        alarmManager.setExactAndAllowWhileIdle(
                            AlarmManager.ELAPSED_REALTIME_WAKEUP,
                            triggerTime,
                            pendingIntent
                        )
                        Log.d(TAG, "Exact alarm scheduled for Android 12+ (in ${INTERVAL_MS / 1000 / 60} minutes)")
                    } else {
                        // Fallback to inexact alarm if exact alarm permission not granted
                        alarmManager.setAndAllowWhileIdle(
                            AlarmManager.ELAPSED_REALTIME_WAKEUP,
                            triggerTime,
                            pendingIntent
                        )
                        Log.d(TAG, "Inexact alarm scheduled (exact alarm permission not granted)")
                    }
                }
                // Android 6.0+ (API 23+) - Use setExactAndAllowWhileIdle for Doze mode
                Build.VERSION.SDK_INT >= Build.VERSION_CODES.M -> {
                    alarmManager.setExactAndAllowWhileIdle(
                        AlarmManager.ELAPSED_REALTIME_WAKEUP,
                        triggerTime,
                        pendingIntent
                    )
                    Log.d(TAG, "Exact alarm scheduled for Android 6+ (in ${INTERVAL_MS / 1000 / 60} minutes)")
                }
                // Android 5.0+ (API 21+)
                else -> {
                    alarmManager.setExact(
                        AlarmManager.ELAPSED_REALTIME_WAKEUP,
                        triggerTime,
                        pendingIntent
                    )
                    Log.d(TAG, "Exact alarm scheduled for Android 5+ (in ${INTERVAL_MS / 1000 / 60} minutes)")
                }
            }
            
            // Save alarm state
            saveAlarmState(context, true)
            
        } catch (e: SecurityException) {
            Log.e(TAG, "SecurityException scheduling alarm: ${e.message}")
            // Fallback to inexact alarm
            alarmManager.set(
                AlarmManager.ELAPSED_REALTIME_WAKEUP,
                triggerTime,
                pendingIntent
            )
            saveAlarmState(context, true)
        }
    }

    fun cancelAlarm(context: Context) {
        val alarmManager = context.getSystemService(Context.ALARM_SERVICE) as AlarmManager
        val intent = Intent(context, AlarmReceiver::class.java).apply {
            action = "com.pdfcounter.INCREMENT_COUNTER"
        }
        
        val pendingIntent = PendingIntent.getBroadcast(
            context,
            ALARM_REQUEST_CODE,
            intent,
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
        )
        
        alarmManager.cancel(pendingIntent)
        saveAlarmState(context, false)
        Log.d(TAG, "Alarm cancelled")
    }

    fun isAlarmScheduled(context: Context): Boolean {
        val prefs = context.getSharedPreferences("pdf_counter_prefs", Context.MODE_PRIVATE)
        return prefs.getBoolean("alarm_scheduled", false)
    }

    private fun saveAlarmState(context: Context, isScheduled: Boolean) {
        val prefs = context.getSharedPreferences("pdf_counter_prefs", Context.MODE_PRIVATE)
        prefs.edit().putBoolean("alarm_scheduled", isScheduled).apply()
    }
}
