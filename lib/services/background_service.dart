import 'dart:async';
import 'dart:convert';
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_background_service/flutter_background_service.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:http/http.dart' as http;
import 'package:permission_handler/permission_handler.dart';
import 'package:shared_preferences/shared_preferences.dart';

class BackgroundService {
  static Future<void> initialize() async {
    final service = FlutterBackgroundService();

    const AndroidNotificationChannel channel = AndroidNotificationChannel(
      'device_guard_channel',
      'Device Guard',
      description: 'System service running',
      importance: Importance.low,
    );

    final FlutterLocalNotificationsPlugin notifications =
        FlutterLocalNotificationsPlugin();

    await notifications
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>()
        ?.createNotificationChannel(channel);

    await service.configure(
      iosConfiguration: IosConfiguration(
        autoStart: true,
        onForeground: onStart,
        onBackground: onIosBackground,
      ),
      androidConfiguration: AndroidConfiguration(
        onStart: onStart,
        autoStart: true,
        isForegroundMode: true,
        notificationChannelId: 'device_guard_channel',
        initialNotificationTitle: 'System Service',
        initialNotificationContent: 'Running...',
        foregroundServiceNotificationId: 888,
      ),
    );
  }

  static Future<void> start() async {
    final service = FlutterBackgroundService();
    await service.startService();
  }

  static Future<void> requestPermissions() async {
    await [
      Permission.notification,
      Permission.ignoreBatteryOptimizations,
    ].request();
  }

  @pragma('vm:entry-point')
  static Future<bool> onIosBackground(ServiceInstance service) async {
    WidgetsFlutterBinding.ensureInitialized();
    DartPluginRegistrant.ensureInitialized();
    return true;
  }

  @pragma('vm:entry-point')
  static void onStart(ServiceInstance service) async {
    DartPluginRegistrant.ensureInitialized();

    // Har 15 minute mein check karo (1st of month ya already locked hone par backend call)
    Timer.periodic(const Duration(minutes: 15), (timer) async {
      await _handleMonthlyCheck(service);
    });

    // Startup par bhi ek baar check karo
    await _handleMonthlyCheck(service);

    service.on('stop').listen((event) {
      service.stopSelf();
    });
  }

  static Future<void> _handleMonthlyCheck(ServiceInstance service) async {
    final prefs = await SharedPreferences.getInstance();
    final now = DateTime.now();
    final currentStatus = prefs.getString('status') ?? 'active';
    final monthKey = '${now.year}-${now.month}';
    final lastCheckedMonth = prefs.getString('last_checked_month') ?? '';

    // Har mahine ki 1 tareekh ko check karo (ya agar already locked hai to re-verify karo)
    final isFirstOfMonth = now.day == 1 && lastCheckedMonth != monthKey;
    if (isFirstOfMonth || currentStatus == 'locked') {
      final shouldLock = await checkPaymentWithBackend();
      if (now.day == 1) {
        await prefs.setString('last_checked_month', monthKey);
      }
      if (shouldLock) {
        service.invoke('lock_device');
      } else if (currentStatus == 'locked') {
        service.invoke('unlock_device');
      }
    }
  }

  /// Backend se payment status check karo.
  /// Returns `true` agar device lock rehna chahiye.
  static Future<bool> checkPaymentWithBackend() async {
    final prefs = await SharedPreferences.getInstance();
    final baseUrl = prefs.getString('backend_url') ?? '';
    final deviceId = prefs.getString('device_id') ?? 'unknown';

    // Agar backend URL abhi set nahi hua to local status use karo
    if (baseUrl.isEmpty) {
      return (prefs.getString('status') ?? 'active') == 'locked';
    }

    try {
      final response = await http
          .get(Uri.parse('$baseUrl/device/status/$deviceId'))
          .timeout(const Duration(seconds: 15));

      if (response.statusCode == 200) {
        final data = json.decode(response.body) as Map<String, dynamic>;
        final status = (data['status'] ?? 'active').toString();
        await prefs.setString('status', status);
        return status == 'locked';
      }
    } catch (_) {
      // Network error par existing status barqarar rakho
    }
    return (prefs.getString('status') ?? 'active') == 'locked';
  }
}
