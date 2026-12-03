import 'package:flutter/services.dart';

class DevicePolicyService {
  static const _channel = MethodChannel('com.deviceguard/policy');

  /// Check karo ke app Device Owner (MDM) mode mein hai ya nahi
  static Future<bool> isDeviceOwner() async {
    try {
      return await _channel.invokeMethod<bool>('isDeviceOwner') ?? false;
    } catch (_) {
      return false;
    }
  }

  /// Factory reset, Safe Boot, aur App Uninstall ko block karo
  static Future<bool> enableFactoryResetProtection() async {
    try {
      return await _channel.invokeMethod<bool>('enableProtection') ?? false;
    } catch (_) {
      return false;
    }
  }

  /// Installment complete hone par restrictions hatao (uninstall allow karo)
  static Future<bool> disableProtection() async {
    try {
      return await _channel.invokeMethod<bool>('disableProtection') ?? false;
    } catch (_) {
      return false;
    }
  }

  /// Device ko turant screen lock karo
  static Future<bool> lockDevice() async {
    try {
      return await _channel.invokeMethod<bool>('lockDevice') ?? false;
    } catch (_) {
      return false;
    }
  }

  /// Overdue mode: Outgoing calls/SMS block + Kiosk Lock Task mode start karo
  static Future<bool> enableLockMode() async {
    try {
      return await _channel.invokeMethod<bool>('enableLockMode') ?? false;
    } catch (_) {
      return false;
    }
  }

  /// Payment hone par calls/SMS unlock aur Kiosk mode band karo
  static Future<bool> disableLockMode() async {
    try {
      return await _channel.invokeMethod<bool>('disableLockMode') ?? false;
    } catch (_) {
      return false;
    }
  }

  /// App ko foreground par lao
  static Future<void> bringToFront() async {
    try {
      await _channel.invokeMethod('bringToFront');
    } catch (_) {}
  }
}
