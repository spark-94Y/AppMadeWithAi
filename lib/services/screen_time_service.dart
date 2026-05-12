import 'package:flutter/services.dart';
import 'dart:io';

class ScreenTimeService {
  static const _channel = MethodChannel('com.aurascan.app/usage_stats');

  static final ScreenTimeService _instance = ScreenTimeService._internal();
  factory ScreenTimeService() => _instance;
  ScreenTimeService._internal();

  /// Checks if usage stats permission is granted.
  Future<bool> hasPermission() async {
    if (!Platform.isAndroid) return false;
    try {
      return await _channel.invokeMethod('checkPermission');
    } catch (e) {
      return false;
    }
  }

  /// Requests usage stats permission by opening settings.
  Future<void> requestPermission() async {
    if (!Platform.isAndroid) return;
    try {
      await _channel.invokeMethod('requestPermission');
    } catch (e) {
      print('ScreenTimeService: Failed to request permission - $e');
    }
  }

  /// Fetches today's total screen time in hours.
  Future<double?> getDailyScreenTime() async {
    if (!Platform.isAndroid) return null;
    try {
      final double? screenTime = await _channel.invokeMethod('getScreenTime');
      if (screenTime == -1.0) {
        throw Exception('Usage access required.');
      }
      return screenTime;
    } on PlatformException catch (e) {
      if (e.code == 'PERMISSION_DENIED') {
        throw Exception('Usage access required.');
      }
      rethrow;
    } catch (e) {
      // Rethrow permission errors so VitalityProvider can show the right UI
      if (e.toString().contains('Usage access')) rethrow;
      print('ScreenTimeService: Error fetching screen time - $e');
      return null;
    }
  }
}
