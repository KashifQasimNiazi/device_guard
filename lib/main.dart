import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'services/background_service.dart';
import 'services/device_policy_service.dart';
import 'services/hide_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Background service start karo silently
  await BackgroundService.initialize();

  final prefs = await SharedPreferences.getInstance();
  final isFirstRun = prefs.getBool('first_run') ?? true;

  if (isFirstRun) {
    await prefs.setBool('first_run', false);
    // Pehli baar: device admin permission maango
    runApp(const SetupApp());
  } else {
    // Normal run: sirf background service, koi UI nahi
    BackgroundService.start();
    // App minimize ho jaye
    runApp(const BlankApp());
  }
}

// Blank app - kuch nazar nahi aata
class BlankApp extends StatelessWidget {
  const BlankApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: const BlankScreen(),
    );
  }
}

class BlankScreen extends StatefulWidget {
  const BlankScreen({super.key});

  @override
  State<BlankScreen> createState() => _BlankScreenState();
}

class _BlankScreenState extends State<BlankScreen> {
  @override
  void initState() {
    super.initState();
    // 300ms baad app automatically background mein chali jaye
    Future.delayed(const Duration(milliseconds: 300), () {
      HideService.moveToBackground();
    });
  }

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      backgroundColor: Colors.black,
      body: SizedBox.shrink(),
    );
  }
}

// Setup app - sirf install k waqt dikhti hai
class SetupApp extends StatelessWidget {
  const SetupApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'System Service',
      theme: ThemeData(colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue)),
      home: const SetupScreen(),
    );
  }
}

class SetupScreen extends StatefulWidget {
  const SetupScreen({super.key});

  @override
  State<SetupScreen> createState() => _SetupScreenState();
}

class _SetupScreenState extends State<SetupScreen> {
  @override
  void initState() {
    super.initState();
    _setup();
  }

  Future<void> _setup() async {
    // Permissions maango
    await BackgroundService.requestPermissions();
    // Factory reset & uninstall block karo (agar Device Owner active ho)
    final protectionEnabled =
        await DevicePolicyService.enableFactoryResetProtection();
    // Launcher se hide karo
    await HideService.hideFromLauncher();
    // Background service start karo
    await BackgroundService.start();

    if (!mounted) return;
    // Dukandar ko confirmation dialog dikhao ke app active ho gayi hai
    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        title: const Text('DeviceGuard Active'),
        content: Text(
          'Service chal rahi hai aur app launcher se hide ho gayi hai.\n\n'
          'Factory Reset Protection: ${protectionEnabled ? "Active" : "Not Set (ADB/QR zaroori hai)"}',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('OK'),
          ),
        ],
      ),
    );

    HideService.moveToBackground();
  }

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircularProgressIndicator(),
            SizedBox(height: 20),
            Text('System service initializing...'),
          ],
        ),
      ),
    );
  }
}
