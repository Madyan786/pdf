import 'dart:async';
import 'package:flutter/foundation.dart';
import '../services/platform_service.dart';

class CounterProvider with ChangeNotifier {
  int _counter = 0;
  String _deviceId = '';
  DateTime? _lastUpdate;
  bool _isRunning = false;
  bool _isBatteryOptimized = true;
  bool _isLoading = true;
  Timer? _refreshTimer;

  int get counter => _counter;
  String get deviceId => _deviceId;
  DateTime? get lastUpdate => _lastUpdate;
  bool get isRunning => _isRunning;
  bool get isBatteryOptimized => _isBatteryOptimized;
  bool get isLoading => _isLoading;

  String get lastUpdateFormatted {
    if (_lastUpdate == null) return 'Never';
    return '${_lastUpdate!.hour.toString().padLeft(2, '0')}:${_lastUpdate!.minute.toString().padLeft(2, '0')}:${_lastUpdate!.second.toString().padLeft(2, '0')}';
  }

  String get lastUpdateDateFormatted {
    if (_lastUpdate == null) return '';
    return '${_lastUpdate!.year}-${_lastUpdate!.month.toString().padLeft(2, '0')}-${_lastUpdate!.day.toString().padLeft(2, '0')}';
  }

  String get timeSinceUpdate {
    if (_lastUpdate == null) return 'Never synced';
    final diff = DateTime.now().difference(_lastUpdate!);
    if (diff.inSeconds < 60) return '${diff.inSeconds}s ago';
    if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
    if (diff.inHours < 24) return '${diff.inHours}h ago';
    return '${diff.inDays}d ago';
  }

  CounterProvider() {
    _initialize();
  }

  Future<void> _initialize() async {
    _isLoading = true;
    notifyListeners();

    try {
      await refreshData();
      _startAutoRefresh();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void _startAutoRefresh() {
    _refreshTimer?.cancel();
    _refreshTimer = Timer.periodic(const Duration(seconds: 30), (_) {
      refreshData();
    });
  }

  Future<void> refreshData() async {
    try {
      _counter = await PlatformService.getCounter();
      _deviceId = await PlatformService.getDeviceId();
      _isRunning = await PlatformService.isAlarmScheduled();
      _isBatteryOptimized = !(await PlatformService.isBatteryOptimizationDisabled());
      
      final lastUpdateMs = await PlatformService.getLastUpdateTime();
      if (lastUpdateMs > 0) {
        _lastUpdate = DateTime.fromMillisecondsSinceEpoch(lastUpdateMs);
      }
      
      notifyListeners();
    } catch (e) {
      if (kDebugMode) {
        print('Error refreshing data: $e');
      }
    }
  }

  Future<void> toggleCounter() async {
    if (_isRunning) {
      await PlatformService.stopAlarm();
    } else {
      await PlatformService.startAlarm();
    }
    await refreshData();
  }

  Future<void> startCounter() async {
    await PlatformService.startAlarm();
    await refreshData();
  }

  Future<void> stopCounter() async {
    await PlatformService.stopAlarm();
    await refreshData();
  }

  Future<void> manualIncrement() async {
    await PlatformService.incrementAndSync();
    await refreshData();
  }

  Future<void> resetCounter() async {
    await PlatformService.resetCounter();
    await refreshData();
  }

  Future<void> requestBatteryOptimization() async {
    await PlatformService.requestBatteryOptimization();
    // Give time for user to change setting
    await Future.delayed(const Duration(seconds: 2));
    await refreshData();
  }

  @override
  void dispose() {
    _refreshTimer?.cancel();
    super.dispose();
  }
}
