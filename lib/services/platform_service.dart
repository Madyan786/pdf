import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

class PlatformService {
  static const MethodChannel _channel = MethodChannel('com.pdfcounter/alarm');

  /// Start the background alarm for counter increment
  static Future<bool> startAlarm() async {
    try {
      final result = await _channel.invokeMethod<bool>('startAlarm');
      return result ?? false;
    } on PlatformException catch (e) {
      if (kDebugMode) debugPrint('Failed to start alarm: ${e.message}');
      return false;
    }
  }

  /// Stop the background alarm
  static Future<bool> stopAlarm() async {
    try {
      final result = await _channel.invokeMethod<bool>('stopAlarm');
      return result ?? false;
    } on PlatformException catch (e) {
      if (kDebugMode) debugPrint('Failed to stop alarm: ${e.message}');
      return false;
    }
  }

  /// Check if alarm is scheduled
  static Future<bool> isAlarmScheduled() async {
    try {
      final result = await _channel.invokeMethod<bool>('isAlarmScheduled');
      return result ?? false;
    } on PlatformException catch (e) {
      if (kDebugMode) debugPrint('Failed to check alarm status: ${e.message}');
      return false;
    }
  }

  /// Increment counter and sync to Firebase
  static Future<int> incrementAndSync() async {
    try {
      final result = await _channel.invokeMethod<int>('incrementAndSync');
      return result ?? 0;
    } on PlatformException catch (e) {
      if (kDebugMode) debugPrint('Failed to increment: ${e.message}');
      return 0;
    }
  }

  /// Get current counter value
  static Future<int> getCounter() async {
    try {
      final result = await _channel.invokeMethod<int>('getCounter');
      return result ?? 0;
    } on PlatformException catch (e) {
      if (kDebugMode) debugPrint('Failed to get counter: ${e.message}');
      return 0;
    }
  }

  /// Reset counter to zero
  static Future<bool> resetCounter() async {
    try {
      final result = await _channel.invokeMethod<bool>('resetCounter');
      return result ?? false;
    } on PlatformException catch (e) {
      if (kDebugMode) debugPrint('Failed to reset counter: ${e.message}');
      return false;
    }
  }

  /// Get device ID
  static Future<String> getDeviceId() async {
    try {
      final result = await _channel.invokeMethod<String>('getDeviceId');
      return result ?? 'Unknown';
    } on PlatformException catch (e) {
      if (kDebugMode) debugPrint('Failed to get device ID: ${e.message}');
      return 'Unknown';
    }
  }

  /// Get last update timestamp
  static Future<int> getLastUpdateTime() async {
    try {
      final result = await _channel.invokeMethod<int>('getLastUpdateTime');
      return result ?? 0;
    } on PlatformException catch (e) {
      if (kDebugMode) debugPrint('Failed to get last update time: ${e.message}');
      return 0;
    }
  }

  /// Request battery optimization exemption
  static Future<bool> requestBatteryOptimization() async {
    try {
      final result = await _channel.invokeMethod<bool>('requestBatteryOptimization');
      return result ?? false;
    } on PlatformException catch (e) {
      if (kDebugMode) debugPrint('Failed to request battery optimization: ${e.message}');
      return false;
    }
  }

  /// Check if battery optimization is disabled
  static Future<bool> isBatteryOptimizationDisabled() async {
    try {
      final result = await _channel.invokeMethod<bool>('isBatteryOptimizationDisabled');
      return result ?? false;
    } on PlatformException catch (e) {
      if (kDebugMode) debugPrint('Failed to check battery optimization: ${e.message}');
      return false;
    }
  }
}
