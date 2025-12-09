package com.pdfcounter.pdf_counter

import android.content.Context
import android.util.Log
import com.google.firebase.database.FirebaseDatabase
import com.google.firebase.database.ServerValue
import java.text.SimpleDateFormat
import java.util.Date
import java.util.Locale

object FirebaseHelper {
    private const val TAG = "PDFFirebaseHelper"
    private const val DATABASE_URL = "https://pdfcounter-default-rtdb.firebaseio.com"
    
    private val database: FirebaseDatabase by lazy {
        FirebaseDatabase.getInstance(DATABASE_URL).apply {
            setPersistenceEnabled(true)
        }
    }

    fun uploadCounterData(context: Context) {
        try {
            val deviceId = CounterManager.getDeviceId(context)
            val counter = CounterManager.getCounter(context)
            val timestamp = System.currentTimeMillis()
            val datetime = SimpleDateFormat("yyyy-MM-dd HH:mm:ss", Locale.getDefault()).format(Date())
            
            val deviceInfo = CounterManager.getDeviceInfo(context)
            
            // Reference to the device node
            val deviceRef = database.getReference("counter").child(deviceId)
            
            // Main device data
            val deviceData = hashMapOf<String, Any>(
                "device_id" to deviceId,
                "counter" to counter,
                "timestamp" to timestamp,
                "datetime" to datetime,
                "android_version" to (deviceInfo["android_version"] ?: "Unknown"),
                "sdk_version" to (deviceInfo["sdk_version"] ?: 0),
                "device_model" to (deviceInfo["device_model"] ?: "Unknown"),
                "manufacturer" to (deviceInfo["manufacturer"] ?: "Unknown"),
                "app_version" to "2.0",
                "status" to (deviceInfo["status"] ?: "running"),
                "last_sync" to ServerValue.TIMESTAMP
            )
            
            // Update main device data
            deviceRef.updateChildren(deviceData)
                .addOnSuccessListener {
                    Log.d(TAG, "Main data uploaded successfully")
                }
                .addOnFailureListener { e ->
                    Log.e(TAG, "Failed to upload main data: ${e.message}")
                }
            
            // Add to history
            val historyRef = deviceRef.child("history").child(timestamp.toString())
            val historyData = hashMapOf<String, Any>(
                "counter" to counter,
                "datetime" to datetime
            )
            
            historyRef.setValue(historyData)
                .addOnSuccessListener {
                    Log.d(TAG, "History entry added successfully")
                }
                .addOnFailureListener { e ->
                    Log.e(TAG, "Failed to add history entry: ${e.message}")
                }
            
            Log.d(TAG, "Upload initiated for device: $deviceId, counter: $counter")
            
        } catch (e: Exception) {
            Log.e(TAG, "Error uploading counter data: ${e.message}")
            throw e
        }
    }

    fun syncNow(context: Context, onSuccess: () -> Unit, onError: (Exception) -> Unit) {
        try {
            uploadCounterData(context)
            onSuccess()
        } catch (e: Exception) {
            onError(e)
        }
    }
}
