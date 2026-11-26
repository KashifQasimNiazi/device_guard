import 'package:flutter/services.dart';

class HideService {
  static const _channel = MethodChannel('com.deviceguard/hide');

  /// App ko launcher/app drawer se hide karo
  static Future<void> hideFromLauncher() async {
    try {
      await _channel.invokeMethod('hideFromLauncher');
    } catch (e) {
      // ignore on iOS
    }
  }

  /// App ko background mein bhejo (minimize)
  static Future<void> moveToBackground() async {
    try {
      await _channel.invokeMethod('moveToBackground');
    } catch (e) {
      // ignore on iOS
    }
  }

  /// Secret code se app open karo (admin ke liye)
  static Future<void> showAdminPanel() async {
    try {
      await _channel.invokeMethod('showAdminPanel');
    } catch (e) {
      // ignore
    }
  }
}
