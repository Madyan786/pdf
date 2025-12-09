package com.pdfcounter.pdf_counter

import android.content.Context
import android.os.Build
import android.provider.Settings
import java.text.SimpleDateFormat
import java.util.Date
import java.util.Locale
import java.util.UUID

object CounterManager {
    private const val PREFS_NAME = "pdf_counter_prefs"
    private const val KEY_COUNTER = "counter_value"
    private const val KEY_DEVICE_ID = "device_id"
    private const val KEY_LAST_UPDATE = "last_update_time"
    private const val KEY_ENABLED = "counter_enabled"

    fun incrementCounter(context: Context): Int {
        val prefs = context.getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
        val currentValue = prefs.getInt(KEY_COUNTER, 0)
        val newValue = currentValue + 1
        
        prefs.edit()
            .putInt(KEY_COUNTER, newValue)
            .putLong(KEY_LAST_UPDATE, System.currentTimeMillis())
            .apply()
        
        return newValue
    }

    fun getCounter(context: Context): Int {
        val prefs = context.getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
        return prefs.getInt(KEY_COUNTER, 0)
    }

    fun resetCounter(context: Context) {
        val prefs = context.getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
        prefs.edit()
            .putInt(KEY_COUNTER, 0)
            .putLong(KEY_LAST_UPDATE, System.currentTimeMillis())
            .apply()
    }

    fun getDeviceId(context: Context): String {
        val prefs = context.getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
        var deviceId = prefs.getString(KEY_DEVICE_ID, null)
        
        if (deviceId == null) {
            // Generate unique device ID: PDF_timestamp_model
            val timestamp = System.currentTimeMillis()
            val model = Build.MODEL.replace(" ", "_").take(20)
            deviceId = "PDF_${timestamp}_$model"
            
            prefs.edit().putString(KEY_DEVICE_ID, deviceId).apply()
        }
        
        return deviceId
    }

    fun getLastUpdateTime(context: Context): Long {
        val prefs = context.getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
        return prefs.getLong(KEY_LAST_UPDATE, 0)
    }

    fun getLastUpdateTimeFormatted(context: Context): String {
        val lastUpdate = getLastUpdateTime(context)
        if (lastUpdate == 0L) return "Never"
        
        val sdf = SimpleDateFormat("yyyy-MM-dd HH:mm:ss", Locale.getDefault())
        return sdf.format(Date(lastUpdate))
    }

    fun setEnabled(context: Context, enabled: Boolean) {
        val prefs = context.getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
        prefs.edit().putBoolean(KEY_ENABLED, enabled).apply()
    }

    fun isEnabled(context: Context): Boolean {
        val prefs = context.getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
        return prefs.getBoolean(KEY_ENABLED, true)
    }

    fun getDeviceInfo(context: Context): Map<String, Any> {
        return mapOf(
            "device_id" to getDeviceId(context),
            "counter" to getCounter(context),
            "timestamp" to System.currentTimeMillis(),
            "datetime" to SimpleDateFormat("yyyy-MM-dd HH:mm:ss", Locale.getDefault()).format(Date()),
            "android_version" to Build.VERSION.RELEASE,
            "sdk_version" to Build.VERSION.SDK_INT,
            "device_model" to Build.MODEL,
            "manufacturer" to Build.MANUFACTURER,
            "app_version" to "2.0",
            "status" to if (isEnabled(context)) "running" else "stopped"
        )
    }
}
