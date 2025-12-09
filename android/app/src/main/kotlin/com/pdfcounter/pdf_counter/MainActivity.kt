package com.pdfcounter.pdf_counter

import android.content.Intent
import android.net.Uri
import android.os.Build
import android.os.Bundle
import android.os.PowerManager
import android.provider.Settings
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    private val CHANNEL = "com.pdfcounter/alarm"

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL).setMethodCallHandler { call, result ->
            when (call.method) {
                "startAlarm" -> {
                    AlarmHelper.scheduleAlarm(applicationContext)
                    result.success(true)
                }
                "stopAlarm" -> {
                    AlarmHelper.cancelAlarm(applicationContext)
                    result.success(true)
                }
                "isAlarmScheduled" -> {
                    val isScheduled = AlarmHelper.isAlarmScheduled(applicationContext)
                    result.success(isScheduled)
                }
                "incrementAndSync" -> {
                    CounterManager.incrementCounter(applicationContext)
                    result.success(CounterManager.getCounter(applicationContext))
                }
                "getCounter" -> {
                    result.success(CounterManager.getCounter(applicationContext))
                }
                "resetCounter" -> {
                    CounterManager.resetCounter(applicationContext)
                    result.success(true)
                }
                "getDeviceId" -> {
                    result.success(CounterManager.getDeviceId(applicationContext))
                }
                "getLastUpdateTime" -> {
                    result.success(CounterManager.getLastUpdateTime(applicationContext))
                }
                "requestBatteryOptimization" -> {
                    requestBatteryOptimizationExemption()
                    result.success(true)
                }
                "isBatteryOptimizationDisabled" -> {
                    result.success(isBatteryOptimizationDisabled())
                }
                else -> {
                    result.notImplemented()
                }
            }
        }
    }

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        // Start the alarm when app opens
        AlarmHelper.scheduleAlarm(applicationContext)
    }

    private fun requestBatteryOptimizationExemption() {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M) {
            val packageName = packageName
            val pm = getSystemService(POWER_SERVICE) as PowerManager
            if (!pm.isIgnoringBatteryOptimizations(packageName)) {
                val intent = Intent().apply {
                    action = Settings.ACTION_REQUEST_IGNORE_BATTERY_OPTIMIZATIONS
                    data = Uri.parse("package:$packageName")
                }
                startActivity(intent)
            }
        }
    }

    private fun isBatteryOptimizationDisabled(): Boolean {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M) {
            val pm = getSystemService(POWER_SERVICE) as PowerManager
            return pm.isIgnoringBatteryOptimizations(packageName)
        }
        return true
    }
}
