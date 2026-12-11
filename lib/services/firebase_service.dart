import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:device_info_plus/device_info_plus.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../main.dart';
import '../screens/lock_screen.dart';
import 'device_policy_service.dart';
import 'hide_service.dart';

@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  try {
    await Firebase.initializeApp();
    await FirebaseService.handleRemoteMessage(message);
  } catch (_) {}
}

class FirebaseService {
  static final FlutterLocalNotificationsPlugin _notifications =
      FlutterLocalNotificationsPlugin();

  static Future<void> initialize() async {
    try {
      await Firebase.initializeApp();
    } catch (_) {
      // google-services.json add hone tak crash se bachao
      return;
    }

    final messaging = FirebaseMessaging.instance;
    await messaging.requestPermission(
      alert: true,
      badge: true,
      sound: true,
    );

    // Android 8+ ke liye notification channel create karo
    const channel = AndroidNotificationChannel(
      'device_guard_fcm_channel',
      'Installment Alerts',
      description: 'Firebase installment notifications',
      importance: Importance.high,
    );
    await _notifications
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>()
        ?.createNotificationChannel(channel);

    // FCM Token & Device ID automatically Firestore mein save karo
    final token = await messaging.getToken();
    // ignore: avoid_print
    print('[DeviceGuard] FCM Token: $token');
    if (token != null) {
      await _saveTokenToFirestore(token);
    }

    // Token refresh hone par bhi Firestore update karo
    messaging.onTokenRefresh.listen(_saveTokenToFirestore);

    // Real-time Firestore listener: status change hote hi auto lock/unlock
    final prefs = await SharedPreferences.getInstance();
    final deviceId = prefs.getString('device_id') ?? '';
    if (deviceId.isNotEmpty) {
      await messaging.subscribeToTopic(deviceId);
      await messaging.subscribeToTopic('all_devices');
      _listenToDeviceStatus(deviceId);
    }

    // Background & Foreground listeners
    FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);
    FirebaseMessaging.onMessage.listen(handleRemoteMessage);
  }

  static Future<void> _saveTokenToFirestore(String token) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('fcm_token', token);

      String deviceId = prefs.getString('device_id') ?? '';
      String deviceModel = 'Android';
      if (deviceId.isEmpty) {
        final info = await DeviceInfoPlugin().androidInfo;
        deviceModel = '${info.brand} ${info.model}';
        deviceId = '${info.brand}_${info.model}_${info.id}'
            .replaceAll(RegExp(r'[^a-zA-Z0-9_-]'), '_');
        await prefs.setString('device_id', deviceId);
      }

      await FirebaseFirestore.instance.collection('devices').doc(deviceId).set({
        'device_id': deviceId,
        'model': deviceModel,
        'fcm_token': token,
        'status': prefs.getString('status') ?? 'active',
        'updated_at': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));
    } catch (_) {}
  }

  /// Firestore mein device ka `status` real-time suno:
  /// Admin/Backend jab bhi `locked` ya `active` kare, phone khud lock/unlock ho
  static void _listenToDeviceStatus(String deviceId) {
    FirebaseFirestore.instance
        .collection('devices')
        .doc(deviceId)
        .snapshots()
        .listen((doc) async {
      if (!doc.exists) return;
      final status = (doc.data()?['status'] ?? 'active').toString().toLowerCase();
      final prefs = await SharedPreferences.getInstance();
      final current = prefs.getString('status') ?? 'active';
      if (status == current) return;

      await prefs.setString('status', status);
      if (status == 'locked') {
        await _showNotification(
          'Pay Your Installment',
          'Aapki installment pending hai. Phone lock ho gaya hai.',
        );
        await DevicePolicyService.bringToFront();
        await DevicePolicyService.enableLockMode();
        navigatorKey.currentState?.pushAndRemoveUntil(
          MaterialPageRoute(builder: (_) => const LockScreen()),
          (_) => false,
        );
      } else if (status == 'active') {
        await DevicePolicyService.disableLockMode();
        await HideService.moveToBackground();
      }
    });
  }

  static Future<void> handleRemoteMessage(RemoteMessage message) async {
    final action = message.data['action']?.toString().toLowerCase();
    final prefs = await SharedPreferences.getInstance();

    if (action == 'lock') {
      await prefs.setString('status', 'locked');
      await DevicePolicyService.enableLockMode();
      await DevicePolicyService.bringToFront();
      navigatorKey.currentState?.pushAndRemoveUntil(
        MaterialPageRoute(builder: (_) => const LockScreen()),
        (_) => false,
      );
    } else if (action == 'unlock') {
      await prefs.setString('status', 'active');
      await DevicePolicyService.disableLockMode();
      await HideService.moveToBackground();
    }

    // Notification show karo
    final title = message.notification?.title ?? 'System Service';
    final body = message.notification?.body ?? 'Installment update';
    await _showNotification(title, body);
  }

  static Future<void> _showNotification(String title, String body) async {
    try {
      const androidDetails = AndroidNotificationDetails(
        'device_guard_fcm_channel',
        'Installment Alerts',
        channelDescription: 'Firebase installment notifications',
        importance: Importance.high,
        priority: Priority.high,
      );
      await _notifications.show(
        DateTime.now().millisecondsSinceEpoch ~/ 1000,
        title,
        body,
        const NotificationDetails(android: androidDetails),
      );
    } catch (_) {}
  }
}
