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

  /// Installment complete hone par restrictions hatao
  static Future<bool> disableProtection() async {
    try {
      return await _channel.invokeMethod<bool>('disableProtection') ?? false;
    } catch (_) {
      return false;
    }
  }

  /// Device ko turant lock karo
  static Future<bool> lockDevice() async {
    try {
      return await _channel.invokeMethod<bool>('lockDevice') ?? false;
    } catch (_) {
      return false;
    }
  }
}
