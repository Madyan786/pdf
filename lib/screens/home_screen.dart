import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/counter_provider.dart';
import 'settings_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text('PDF'),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.settings_outlined),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const SettingsScreen()),
              );
            },
          ),
        ],
      ),
      body: SafeArea(
        child: Consumer<CounterProvider>(
          builder: (context, provider, _) {
            if (provider.isLoading) {
              return const Center(
                child: CircularProgressIndicator(),
              );
            }

            return SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Column(
                children: [
                  const SizedBox(height: 40),
                  
                  // Counter Display
                  _buildCounterDisplay(provider),
                  
                  const SizedBox(height: 24),
                  
                  // Device ID
                  _buildDeviceId(provider),
                  
                  const SizedBox(height: 32),
                  
                  // Status Card
                  _buildStatusCard(context, provider),
                  
                  const SizedBox(height: 24),
                  
                  // Toggle Switch
                  _buildToggleSwitch(context, provider),
                  
                  const SizedBox(height: 32),
                  
                  // Action Buttons
                  _buildActionButtons(context, provider),
                  
                  const SizedBox(height: 32),
                  
                  // Sync History
                  _buildSyncHistory(provider),
                  
                  const SizedBox(height: 40),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildCounterDisplay(CounterProvider provider) {
    return Container(
      width: 200,
      height: 200,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(
          color: Colors.grey.shade300,
          width: 2,
        ),
      ),
      child: Center(
        child: Text(
          '${provider.counter}',
          style: const TextStyle(
            fontSize: 64,
            fontWeight: FontWeight.w300,
            color: Colors.black87,
            letterSpacing: -2,
          ),
        ),
      ),
    );
  }

  Widget _buildDeviceId(CounterProvider provider) {
    return Column(
      children: [
        Text(
          'Device ID',
          style: TextStyle(
            fontSize: 12,
            color: Colors.grey.shade500,
            letterSpacing: 1,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          provider.deviceId,
          style: TextStyle(
            fontSize: 11,
            color: Colors.grey.shade600,
            fontFamily: 'monospace',
          ),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }

  Widget _buildStatusCard(BuildContext context, CounterProvider provider) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.grey.shade50,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          // Status indicator
          Container(
            width: 10,
            height: 10,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: provider.isRunning ? const Color(0xFF4CAF50) : Colors.grey.shade400,
            ),
          ),
          const SizedBox(width: 12),
          
          // Status text
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  provider.isRunning ? 'Running' : 'Stopped',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                    color: Colors.black87,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  'Last sync: ${provider.timeSinceUpdate}',
                  style: TextStyle(
                    fontSize: 13,
                    color: Colors.grey.shade600,
                  ),
                ),
              ],
            ),
          ),
          
          // Refresh button
          IconButton(
            icon: Icon(
              Icons.refresh,
              color: Colors.grey.shade600,
            ),
            onPressed: () => provider.refreshData(),
          ),
        ],
      ),
    );
  }

  Widget _buildToggleSwitch(BuildContext context, CounterProvider provider) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        const Text(
          'Enable Counter',
          style: TextStyle(
            fontSize: 16,
            color: Colors.black87,
          ),
        ),
        Switch(
          value: provider.isRunning,
          onChanged: (_) => provider.toggleCounter(),
          activeTrackColor: const Color(0xFF2196F3).withValues(alpha: 0.5),
          thumbColor: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.selected)) {
              return const Color(0xFF2196F3);
            }
            return Colors.grey.shade400;
          }),
        ),
      ],
    );
  }

  Widget _buildActionButtons(BuildContext context, CounterProvider provider) {
    return Row(
      children: [
        Expanded(
          child: OutlinedButton.icon(
            onPressed: () => provider.manualIncrement(),
            icon: const Icon(Icons.add),
            label: const Text('Manual Sync'),
            style: OutlinedButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 14),
              side: BorderSide(color: Colors.grey.shade300),
              foregroundColor: Colors.black87,
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: OutlinedButton.icon(
            onPressed: () => _showResetDialog(context, provider),
            icon: const Icon(Icons.restart_alt),
            label: const Text('Reset'),
            style: OutlinedButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 14),
              side: BorderSide(color: Colors.grey.shade300),
              foregroundColor: Colors.black87,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSyncHistory(CounterProvider provider) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'Sync Info',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: Colors.black87,
              ),
            ),
            Text(
              'Every 15 min',
              style: TextStyle(
                fontSize: 12,
                color: Colors.grey.shade500,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        
        Divider(color: Colors.grey.shade200),
        
        _buildInfoRow('Last Update', provider.lastUpdateFormatted),
        Divider(color: Colors.grey.shade200),
        
        _buildInfoRow('Date', provider.lastUpdateDateFormatted.isEmpty ? 'N/A' : provider.lastUpdateDateFormatted),
        Divider(color: Colors.grey.shade200),
        
        _buildInfoRow('Counter Value', '${provider.counter}'),
        Divider(color: Colors.grey.shade200),
        
        _buildInfoRow('Status', provider.isRunning ? 'Active' : 'Inactive'),
      ],
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 14,
              color: Colors.grey.shade600,
            ),
          ),
          Text(
            value,
            style: const TextStyle(
              fontSize: 14,
              color: Colors.black87,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  void _showResetDialog(BuildContext context, CounterProvider provider) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Reset Counter'),
        content: const Text('Are you sure you want to reset the counter to 0?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              provider.resetCounter();
              Navigator.pop(ctx);
            },
            child: const Text(
              'Reset',
              style: TextStyle(color: Colors.red),
            ),
          ),
        ],
      ),
    );
  }
}
