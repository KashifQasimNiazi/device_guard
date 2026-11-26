import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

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

  @override
  void initState() {
    super.initState();
    _loadInfo();
  }

  Future<void> _loadInfo() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _deviceId = prefs.getString('device_id') ?? 'N/A';
      _status = prefs.getString('status') ?? 'active';
      _daysRemaining = prefs.getString('days_remaining') ?? '30';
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
            const SizedBox(height: 24),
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
    setState(() => _status = status);
    // TODO: Backend ko bhi update karo
  }
}
