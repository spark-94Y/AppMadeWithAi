import 'package:health/health.dart';
import 'dart:io';

class HealthService {
  // Singleton pattern for HealthService
  static final HealthService _instance = HealthService._internal();
  factory HealthService() => _instance;
  HealthService._internal();

  final Health _health = Health();

  // Define data types once
  final List<HealthDataType> _types = [
    HealthDataType.STEPS,
  ];
  final List<HealthDataAccess> _permissions = [
    HealthDataAccess.READ_WRITE,
  ];

  /// Checks if Health Connect is installed on the device (Android only).
  Future<bool> isHealthConnectInstalled() async {
    if (!Platform.isAndroid) return false;
    try {
      final status = await _health.getHealthConnectSdkStatus();
      return status == HealthConnectSdkStatus.sdkAvailable;
    } catch (e) {
      return false;
    }
  }

  /// Requests user authorization for health data.
  Future<bool> requestPermissions() async {
    try {
      // Check if already authorized
      bool? hasPermissions = await _health.hasPermissions(_types, permissions: _permissions);
      
      if (hasPermissions == true) return true;

      // Request authorization
      print('HealthService: Requesting authorization for Health Connect...');
      final granted = await _health.requestAuthorization(_types, permissions: _permissions);
      return granted;
    } catch (e) {
      print('HealthService: Permission request failed - $e');
      throw Exception('Authorization failed: $e');
    }
  }

  /// Fetches the total steps for the current day (00:00:00 to now).
  Future<int?> fetchTodaysSteps() async {
    try {
      // 1. Ensure Health Connect is ready
      final isInstalled = await isHealthConnectInstalled();
      if (!isInstalled) {
        throw Exception('Health Connect not available. Please tap Setup.');
      }

      // 2. Check/Request permissions first
      final authorized = await requestPermissions();
      if (!authorized) throw Exception('Authorization denied.');

      // 2. Define time range (start of day to now)
      final now = DateTime.now();
      final startOfDay = DateTime(now.year, now.month, now.day);

      // 3. Fetch data using aggregate method to avoid double counting
      final totalSteps = await _health.getTotalStepsInInterval(startOfDay, now);
      return totalSteps ?? 0;
    } on Exception catch (e) {
      print('HealthService: Fetch steps failed - ${e.toString()}');
      rethrow;
    } catch (e) {
      print('HealthService: Unexpected error fetching steps - $e');
      return null;
    }
  }



  /// Specifically for Health Connect: handles initial setup check
  Future<void> checkAndShowSettings() async {
    if (Platform.isAndroid) {
      await _health.installHealthConnect();
    }
  }
}
