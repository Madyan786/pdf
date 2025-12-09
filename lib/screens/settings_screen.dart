import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:device_info_plus/device_info_plus.dart';
import 'package:package_info_plus/package_info_plus.dart';
import '../providers/counter_provider.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  String _androidVersion = '';
  String _sdkVersion = '';
  String _deviceModel = '';
  String _appVersion = '';

  @override
  void initState() {
    super.initState();
    _loadDeviceInfo();
  }

  Future<void> _loadDeviceInfo() async {
    final deviceInfo = DeviceInfoPlugin();
    final androidInfo = await deviceInfo.androidInfo;
    final packageInfo = await PackageInfo.fromPlatform();

    setState(() {
      _androidVersion = androidInfo.version.release;
      _sdkVersion = androidInfo.version.sdkInt.toString();
      _deviceModel = '${androidInfo.manufacturer} ${androidInfo.model}';
      _appVersion = '${packageInfo.version}+${packageInfo.buildNumber}';
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text('Settings'),
        centerTitle: true,
      ),
      body: Consumer<CounterProvider>(
        builder: (context, provider, _) {
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              // Battery Optimization Section
              _buildSectionTitle('Battery Optimization'),
              _buildBatteryCard(context, provider),
              
              const SizedBox(height: 24),
              
              // Device Info Section
              _buildSectionTitle('Device Information'),
              _buildInfoCard([
                _buildInfoTile('Device Model', _deviceModel),
                _buildInfoTile('Android Version', _androidVersion),
                _buildInfoTile('SDK Version', _sdkVersion),
                _buildInfoTile('App Version', _appVersion),
              ]),
              
              const SizedBox(height: 24),
              
              // Counter Info Section
              _buildSectionTitle('Counter Information'),
              _buildInfoCard([
                _buildInfoTile('Device ID', provider.deviceId, isSmall: true),
                _buildInfoTile('Current Count', '${provider.counter}'),
                _buildInfoTile('Status', provider.isRunning ? 'Running' : 'Stopped'),
                _buildInfoTile('Interval', '15 minutes'),
              ]),
              
              const SizedBox(height: 24),
              
              // Firebase Info Section
              _buildSectionTitle('Firebase Sync'),
              _buildInfoCard([
                _buildInfoTile('Database', 'Firebase Realtime Database'),
                _buildInfoTile('Path', '/counter/{device_id}'),
                _buildInfoTile('History', 'Enabled'),
                _buildInfoTile('Auto Sync', provider.isRunning ? 'Active' : 'Inactive'),
              ]),
              
              const SizedBox(height: 24),
              
              // About Section
              _buildSectionTitle('About'),
              _buildInfoCard([
                _buildInfoTile('App Name', 'PDF Counter'),
                _buildInfoTile('Version', '2.0'),
                _buildInfoTile('Purpose', 'Background counter with Firebase sync'),
              ]),
              
              const SizedBox(height: 40),
            ],
          );
        },
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(left: 4, bottom: 8),
      child: Text(
        title,
        style: TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w600,
          color: Colors.grey.shade600,
          letterSpacing: 0.5,
        ),
      ),
    );
  }

  Widget _buildBatteryCard(BuildContext context, CounterProvider provider) {
    final isOptimized = provider.isBatteryOptimized;
    
    return Container(
      decoration: BoxDecoration(
        color: Colors.grey.shade50,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          ListTile(
            leading: Icon(
              isOptimized ? Icons.battery_alert : Icons.battery_full,
              color: isOptimized ? Colors.orange : Colors.green,
            ),
            title: const Text('Battery Optimization'),
            subtitle: Text(
              isOptimized 
                ? 'Enabled - May affect background execution'
                : 'Disabled - Optimal for background tasks',
              style: TextStyle(
                fontSize: 12,
                color: isOptimized ? Colors.orange.shade700 : Colors.green.shade700,
              ),
            ),
            trailing: isOptimized
                ? TextButton(
                    onPressed: () => provider.requestBatteryOptimization(),
                    child: const Text('Disable'),
                  )
                : const Icon(Icons.check_circle, color: Colors.green),
          ),
          if (isOptimized)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              child: Text(
                'For reliable 15-minute counter updates, disable battery optimization for this app.',
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.grey.shade600,
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildInfoCard(List<Widget> children) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.grey.shade50,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: children,
      ),
    );
  }

  Widget _buildInfoTile(String label, String value, {bool isSmall = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 14,
              color: Colors.grey.shade600,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Text(
              value.isEmpty ? 'Loading...' : value,
              style: TextStyle(
                fontSize: isSmall ? 11 : 14,
                color: Colors.black87,
                fontWeight: FontWeight.w500,
                fontFamily: isSmall ? 'monospace' : null,
              ),
              textAlign: TextAlign.right,
            ),
          ),
        ],
      ),
    );
  }
}
