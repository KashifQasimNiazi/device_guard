import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../config/app_config.dart';
import '../services/device_policy_service.dart';
import 'lock_screen.dart';

/// Secret admin panel - password protected!
/// Default password: 123456 (andar se change ho sakta hai)
class SecretPanel extends StatefulWidget {
  const SecretPanel({super.key});

  @override
  State<SecretPanel> createState() => _SecretPanelState();
}

class _SecretPanelState extends State<SecretPanel> {
  String _deviceId = '';
  String _status = 'active';
  String _daysRemaining = '30';
  String _backendUrl = '';
  bool _isDeviceOwner = false;
  bool _authenticated = false;

  @override
  void initState() {
    super.initState();
    _askPassword();
  }

  Future<void> _askPassword() async {
    final prefs = await SharedPreferences.getInstance();
    final savedPin = prefs.getString('admin_password') ?? AppConfig.adminPassword;
    final controller = TextEditingController();

    if (!mounted) return;
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final ok = await showDialog<bool>(
        context: context,
        barrierDismissible: false,
        builder: (ctx) => AlertDialog(
          title: const Text('Admin Password Required'),
          content: TextField(
            controller: controller,
            obscureText: true,
            keyboardType: TextInputType.visiblePassword,
            decoration: const InputDecoration(
              hintText: 'Strong password enter karein',
              border: OutlineInputBorder(),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(false),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () {
                if (controller.text.trim() == savedPin) {
                  Navigator.of(ctx).pop(true);
                } else {
                  ScaffoldMessenger.of(ctx).showSnackBar(
                    const SnackBar(content: Text('Ghalat password!')),
                  );
                }
              },
              child: const Text('Open'),
            ),
          ],
        ),
      );

      if (ok == true) {
        setState(() => _authenticated = true);
        _loadInfo();
      } else if (mounted) {
        Navigator.of(context).pop();
      }
    });
  }

  Future<void> _loadInfo() async {
    final prefs = await SharedPreferences.getInstance();
    final isOwner = await DevicePolicyService.isDeviceOwner();
    setState(() {
      _deviceId = prefs.getString('device_id') ?? 'N/A';
      _status = prefs.getString('status') ?? 'active';
      _daysRemaining = prefs.getString('days_remaining') ?? '30';
      _backendUrl = prefs.getString('backend_url') ?? 'Not Set';
      _isDeviceOwner = isOwner;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (!_authenticated) {
      return const Scaffold(backgroundColor: Colors.black);
    }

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
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _infoCard('Device ID', _deviceId),
            _infoCard('Status', _status.toUpperCase(),
                color: _status == 'active' ? Colors.green : Colors.red),
            _infoCard('Days Remaining', _daysRemaining),
            _infoCard('Backend URL', _backendUrl),
            _infoCard(
              'Device Owner (Reset & Uninstall Block)',
              _isDeviceOwner ? 'ACTIVE' : 'NOT SET (ADB/QR required)',
              color: _isDeviceOwner ? Colors.green : Colors.orange,
            ),
            const SizedBox(height: 16),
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
                    label: const Text('Allow Uninstall',
                        style: TextStyle(color: Colors.white)),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: _changePasswordDialog,
                    icon: const Icon(Icons.password, color: Colors.white),
                    label: const Text('Change Password',
                        style: TextStyle(color: Colors.white)),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: _setBackendUrlDialog,
                    icon: const Icon(Icons.link, color: Colors.white),
                    label: const Text('Set Backend URL',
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
    if (status == 'locked') {
      await DevicePolicyService.enableLockMode();
      if (!mounted) return;
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => const LockScreen()),
      );
    } else {
      await DevicePolicyService.disableLockMode();
    }
  }

  Future<void> _toggleResetProtection(bool enable) async {
    final ok = enable
        ? await DevicePolicyService.enableFactoryResetProtection()
        : await DevicePolicyService.disableProtection();
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(ok
            ? (enable
                ? 'Factory Reset & Uninstall Blocked'
                : 'Restrictions Removed (Ab uninstall ho sakti hai)')
            : 'Device Owner active nahi hai (ADB/QR setup zaroori hai)'),
      ),
    );
  }

  Future<void> _changePasswordDialog() async {
    final controller = TextEditingController();
    final newPin = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Naya Strong Password'),
        content: TextField(
          controller: controller,
          obscureText: true,
          keyboardType: TextInputType.visiblePassword,
          decoration: const InputDecoration(
            hintText: 'Min 8 chars (A-Z, a-z, 0-9, !@#)',
          ),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () {
              final val = controller.text.trim();
              if (!AppConfig.isStrongPassword(val)) {
                ScaffoldMessenger.of(ctx).showSnackBar(
                  const SnackBar(
                    content: Text(
                      'Password weak hai! Kam az kam 8 chars, capital, small, number aur symbol zaroori hai.',
                    ),
                  ),
                );
                return;
              }
              Navigator.of(ctx).pop(val);
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
    if (newPin != null && newPin.isNotEmpty) {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('admin_password', newPin);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Password update ho gaya!')),
      );
    }
  }

  Future<void> _setBackendUrlDialog() async {
    final controller = TextEditingController(
      text: _backendUrl == 'Not Set' ? '' : _backendUrl,
    );
    final url = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Backend Base URL'),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(hintText: 'https://api.example.com'),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () => Navigator.of(ctx).pop(controller.text.trim()),
            child: const Text('Save'),
          ),
        ],
      ),
    );
    if (url != null && url.isNotEmpty) {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('backend_url', url);
      setState(() => _backendUrl = url);
    }
  }
}
