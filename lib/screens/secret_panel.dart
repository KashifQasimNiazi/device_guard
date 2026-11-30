import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../services/device_policy_service.dart';

/// Secret admin panel - sirf secret code se khulta hai
/// User ko nazar nahi aata
class SecretPanel extends StatefulWidget {
  const SecretPanel({super.key});

  @override
  State<SecretPanel> createState() => _SecretPanelState();
}

class _SecretPanelState extends State<SecretPanel> {
  String _deviceId = '';
  String _status = 'active'; // active / locked
  String _daysRemaining = '30';
  bool _isDeviceOwner = false;

  @override
  void initState() {
    super.initState();
    _loadInfo();
  }

  Future<void> _loadInfo() async {
    final prefs = await SharedPreferences.getInstance();
    final isOwner = await DevicePolicyService.isDeviceOwner();
    setState(() {
      _deviceId = prefs.getString('device_id') ?? 'N/A';
      _status = prefs.getString('status') ?? 'active';
      _daysRemaining = prefs.getString('days_remaining') ?? '30';
      _isDeviceOwner = isOwner;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[900],
      appBar: AppBar(
        backgroundColor: Colors.grey[850],
        title: const Text('Admin Panel', style: TextStyle(color: Colors.white)),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _infoCard('Device ID', _deviceId),
            _infoCard('Status', _status.toUpperCase(),
                color: _status == 'active' ? Colors.green : Colors.red),
            _infoCard('Days Remaining', _daysRemaining),
            _infoCard(
              'Factory Reset Protection (Device Owner)',
              _isDeviceOwner ? 'ACTIVE' : 'NOT SET (ADB/QR required)',
              color: _isDeviceOwner ? Colors.green : Colors.orange,
            ),
            const SizedBox(height: 16),
            // Lock / Unlock buttons (backend se connect hoga)
            Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.red,
                        padding: const EdgeInsets.all(14)),
                    onPressed: () => _setStatus('locked'),
                    icon: const Icon(Icons.lock, color: Colors.white),
                    label: const Text('Lock Device',
                        style: TextStyle(color: Colors.white)),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.green,
                        padding: const EdgeInsets.all(14)),
                    onPressed: () => _setStatus('active'),
                    icon: const Icon(Icons.lock_open, color: Colors.white),
                    label: const Text('Unlock Device',
                        style: TextStyle(color: Colors.white)),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.blueGrey,
                        padding: const EdgeInsets.all(14)),
                    onPressed: () => _toggleResetProtection(true),
                    icon: const Icon(Icons.shield, color: Colors.white),
                    label: const Text('Block Reset',
                        style: TextStyle(color: Colors.white)),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.grey[700],
                        padding: const EdgeInsets.all(14)),
                    onPressed: () => _toggleResetProtection(false),
                    icon: const Icon(Icons.remove_moderator, color: Colors.white),
                    label: const Text('Allow Reset',
                        style: TextStyle(color: Colors.white)),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _infoCard(String label, String value, {Color? color}) {
    return Card(
      color: Colors.grey[800],
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        title: Text(label, style: const TextStyle(color: Colors.grey, fontSize: 12)),
        subtitle: Text(value,
            style: TextStyle(
                color: color ?? Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.bold)),
      ),
    );
  }

  Future<void> _setStatus(String status) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('status', status);
    if (status == 'locked') {
      await DevicePolicyService.lockDevice();
    }
    setState(() => _status = status);
    // TODO: Backend ko bhi update karo
  }

  Future<void> _toggleResetProtection(bool enable) async {
    final ok = enable
        ? await DevicePolicyService.enableFactoryResetProtection()
        : await DevicePolicyService.disableProtection();
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(ok
            ? (enable ? 'Factory Reset & Uninstall Blocked' : 'Restrictions Removed')
            : 'Device Owner active nahi hai (ADB/QR setup zaroori hai)'),
      ),
    );
  }
}
