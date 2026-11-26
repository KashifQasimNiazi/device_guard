import 'dart:async';
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_background_service/flutter_background_service.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:permission_handler/permission_handler.dart';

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

    // Har 30 second mein check karo
    Timer.periodic(const Duration(seconds: 30), (timer) async {
      // Yahan backend se payment status check hoga
      // Client backend dega - abhi sirf placeholder
      _checkPaymentStatus(service);
    });

    service.on('stop').listen((event) {
      service.stopSelf();
    });
  }

  static void _checkPaymentStatus(ServiceInstance service) {
    // TODO: Client ka backend aane par yahan API call lagao
    // Example:
    // final response = await http.get(Uri.parse('$baseUrl/status/$deviceId'));
    // if (response body shows locked) { lockDevice(); }
    print('[DeviceGuard] Payment status check - ${DateTime.now()}');
  }
}
