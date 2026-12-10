import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../config/app_config.dart';
import '../services/background_service.dart';
import '../services/device_policy_service.dart';
import '../services/hide_service.dart';

/// Full-screen lock page jab installment overdue ho.
/// Back button aur dusri apps block rehti hain (Kiosk Lock Task Mode).
class LockScreen extends StatefulWidget {
  const LockScreen({super.key});

  @override
  State<LockScreen> createState() => _LockScreenState();
}

class _LockScreenState extends State<LockScreen> {
  bool _checking = false;

  @override
  void initState() {
    super.initState();
    DevicePolicyService.enableLockMode();
  }

  Future<void> _recheckPayment() async {
    setState(() => _checking = true);
    final isLocked = await BackgroundService.checkPaymentWithBackend();
    if (!mounted) return;
    setState(() => _checking = false);

    if (!isLocked) {
      await DevicePolicyService.disableLockMode();
      await HideService.moveToBackground();
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Payment abhi pending hai. Meharbani karke installment pay karein.'),
        ),
      );
    }
  }

  Future<void> _showAdminPasswordDialog() async {
    final controller = TextEditingController();
    final prefs = await SharedPreferences.getInstance();
    final savedPin = prefs.getString('admin_password') ?? AppConfig.adminPassword;

    if (!mounted) return;
    final unlocked = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Admin Password'),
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
            child: const Text('Unlock'),
          ),
        ],
      ),
    );

    if (unlocked == true) {
      await prefs.setString('status', 'active');
      await DevicePolicyService.disableLockMode();
      await HideService.moveToBackground();
    }
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      child: Scaffold(
        backgroundColor: Colors.red.shade900,
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.lock_outline, size: 84, color: Colors.white),
                const SizedBox(height: 24),
                const Text(
                  'Pay Your Installment',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 14),
                const Text(
                  'Aapki mahana installment pending hai. Device ki tamam functionalities aur calls temporary tor par band kar di gayi hain.\n\nInstallment ada karne ke baad phone khud ba khud unlock ho jayega.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.white70, fontSize: 15, height: 1.5),
                ),
                const SizedBox(height: 36),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.white,
                      foregroundColor: Colors.red.shade900,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                    ),
                    onPressed: _checking ? null : _recheckPayment,
                    icon: _checking
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.refresh),
                    label: Text(
                      _checking ? 'Checking...' : 'Check Payment Status',
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                TextButton(
                  onPressed: _showAdminPasswordDialog,
                  child: const Text(
                    'Admin Unlock (Password)',
                    style: TextStyle(color: Colors.white60),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
