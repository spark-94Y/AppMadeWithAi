import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';

import '../models/vitality_model.dart';
import '../services/health_service.dart';
import '../services/screen_time_service.dart';
import '../services/notification_service.dart';

class DailyVitalityMetric {
  final String dateKey;
  final int steps;
  final double screenTimeHours;
  final bool hasStepsData;
  final bool hasScreenTimeData;

  const DailyVitalityMetric({
    required this.dateKey,
    required this.steps,
    required this.screenTimeHours,
    required this.hasStepsData,
    required this.hasScreenTimeData,
  });
}

class VitalityProvider extends ChangeNotifier {
  late Box<VitalityData> _vitBox;
  late Box _settingsBox;
  VitalityData _data = VitalityData();

  VitalityData get data => _data;

  // Aura Force computation requires external context (quests/rituals)
  // These are updated by the HomeScreen from sibling providers
  double _questCompletionRate = 0;
  double _ritualWeeklyConsistency = 0;
  int _questStreak = 0;
  int _ritualBestStreak = 0;
  double _ritualMonthlyConsistency = 0;
  int _totalDaysTracked = 0;

  final HealthService _healthService = HealthService();
  final ScreenTimeService _screenTimeService = ScreenTimeService();
  bool _isSyncing = false;
  String? _syncError;
  String? _currentUserId;

  bool get isSyncing => _isSyncing;
  String? get syncError => _syncError;

  VitalityProvider() {
    _vitBox = Hive.box<VitalityData>('vitality');
    _settingsBox = Hive.box('settings');
  }

  String _dateKey(DateTime date) =>
      '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';

  String get _historyKey => 'vitality_daily_history_${_currentUserId ?? 'guest'}';

  String _triggerKey(String triggerName) =>
      'notify_${triggerName}_${_currentUserId ?? 'guest'}_${_dateKey(DateTime.now())}';

  Future<void> _runTriggerNotifications() async {
    if (_currentUserId == null) return;
    final now = DateTime.now();

    // Trigger 1: Screen time above daily limit (once per day)
    final screen = _data.screenTimeHours;
    final screenFlagKey = _triggerKey('screen_limit');
    if (screen != null && screen > 4.0 && _settingsBox.get(screenFlagKey) != true) {
      await NotificationService().showScreenTimeLimitAlert(
        currentHours: screen,
      );
      await _settingsBox.put(screenFlagKey, true);
    }

    // Trigger 2: After 5 PM and today steps below weekly average (once per day)
    final steps = _data.walkingSteps;
    final avgSteps = weeklyAverageSteps;
    final lowStepsFlagKey = _triggerKey('low_steps_after_5pm');
    if (now.hour >= 17 &&
        steps != null &&
        avgSteps != null &&
        steps < avgSteps &&
        _settingsBox.get(lowStepsFlagKey) != true) {
      await NotificationService().showLowStepsAlert(
        currentSteps: steps,
        weeklyAverage: avgSteps.round(),
      );
      await _settingsBox.put(lowStepsFlagKey, true);
    }
  }

  void _recordDailyMetricsSnapshot(VitalityData source) {
    if (_currentUserId == null) return;
    if (source.walkingSteps == null && source.screenTimeHours == null) return;

    final raw = _settingsBox.get(_historyKey, defaultValue: <String, dynamic>{});
    final history = Map<String, dynamic>.from(raw as Map);
    final todayKey = _dateKey(DateTime.now());
    final dayRaw = history[todayKey] ?? <String, dynamic>{};
    final dayData = Map<String, dynamic>.from(dayRaw as Map);

    if (source.walkingSteps != null) {
      dayData['steps'] = source.walkingSteps;
    }
    if (source.screenTimeHours != null) {
      dayData['screenTimeHours'] = source.screenTimeHours;
    }
    dayData['updatedAt'] = DateTime.now().millisecondsSinceEpoch;

    history[todayKey] = dayData;

    // Keep history compact for performance.
    final sortedKeys = history.keys.toList()..sort();
    if (sortedKeys.length > 90) {
      final keysToRemove = sortedKeys.take(sortedKeys.length - 90);
      for (final key in keysToRemove) {
        history.remove(key);
      }
    }

    _settingsBox.put(_historyKey, history);
  }

  List<DailyVitalityMetric> get last7DayMetrics {
    final raw = _settingsBox.get(_historyKey, defaultValue: <String, dynamic>{});
    final history = Map<String, dynamic>.from(raw as Map);
    final now = DateTime.now();

    return List.generate(7, (index) {
      final date = now.subtract(Duration(days: 6 - index));
      final key = _dateKey(date);
      final dayData = Map<String, dynamic>.from((history[key] ?? <String, dynamic>{}) as Map);

      int steps = 0;
      bool hasStepsData = false;
      final stepsRaw = dayData['steps'];
      if (stepsRaw is int) {
        steps = stepsRaw;
        hasStepsData = true;
      } else if (stepsRaw is double) {
        steps = stepsRaw.toInt();
        hasStepsData = true;
      } else if (stepsRaw is String) {
        steps = int.tryParse(stepsRaw) ?? 0;
        hasStepsData = stepsRaw.isNotEmpty;
      }

      double screen = 0;
      bool hasScreenData = false;
      final screenRaw = dayData['screenTimeHours'];
      if (screenRaw is double) {
        screen = screenRaw;
        hasScreenData = true;
      } else if (screenRaw is int) {
        screen = screenRaw.toDouble();
        hasScreenData = true;
      } else if (screenRaw is String) {
        screen = double.tryParse(screenRaw) ?? 0;
        hasScreenData = screenRaw.isNotEmpty;
      }

      // Always reflect latest values for today, even before writing history.
      final todayKey = _dateKey(now);
      if (key == todayKey) {
        if (_data.walkingSteps != null) {
          steps = _data.walkingSteps!;
          hasStepsData = true;
        }
        if (_data.screenTimeHours != null) {
          screen = _data.screenTimeHours!;
          hasScreenData = true;
        }
      }

      return DailyVitalityMetric(
        dateKey: key,
        steps: steps,
        screenTimeHours: screen,
        hasStepsData: hasStepsData,
        hasScreenTimeData: hasScreenData,
      );
    });
  }

  double? get weeklyAverageSteps {
    final points = last7DayMetrics.where((m) => m.hasStepsData).toList();
    if (points.isEmpty) return null;
    final total = points.fold<int>(0, (sum, m) => sum + m.steps);
    return total / points.length;
  }

  double? get weeklyAverageScreenTimeHours {
    final points = last7DayMetrics.where((m) => m.hasScreenTimeData).toList();
    if (points.isEmpty) return null;
    final total = points.fold<double>(0, (sum, m) => sum + m.screenTimeHours);
    return total / points.length;
  }

  void updateUserId(String? userId) {
    if (_currentUserId != userId) {
      _currentUserId = userId;
      if (userId == null) {
        _data = VitalityData();
      } else {
        // Find existing data for this user
        try {
          _data = _vitBox.values.firstWhere(
            (v) => v.userId == userId,
          );
        } catch (_) {
          _data = VitalityData(userId: userId);
        }
      }
      notifyListeners();
    }
  }

  void syncWithProviders({
    required double questCompletionRate,
    required double ritualWeeklyConsistency,
    required double ritualMonthlyConsistency,
    required int questStreak,
    required int ritualBestStreak,
    required int totalDaysTracked,
  }) {
    bool changed = false;
    if (_questCompletionRate != questCompletionRate) { _questCompletionRate = questCompletionRate; changed = true; }
    if (_ritualWeeklyConsistency != ritualWeeklyConsistency) { _ritualWeeklyConsistency = ritualWeeklyConsistency; changed = true; }
    if (_ritualMonthlyConsistency != ritualMonthlyConsistency) { _ritualMonthlyConsistency = ritualMonthlyConsistency; changed = true; }
    if (_questStreak != questStreak) { _questStreak = questStreak; changed = true; }
    if (_ritualBestStreak != ritualBestStreak) { _ritualBestStreak = ritualBestStreak; changed = true; }
    if (_totalDaysTracked != totalDaysTracked) { _totalDaysTracked = totalDaysTracked; changed = true; }
    
    if (changed) {
      notifyListeners();
    }
  }



  Future<void> saveVitalityData(VitalityData newData) async {
    newData.lastUpdated = DateTime.now();
    newData.userId = _currentUserId;
    
    // We use a unique key per user to avoid collisions
    if (_currentUserId != null) {
      await _vitBox.put('vitality_${_currentUserId}', newData);
    }

    _recordDailyMetricsSnapshot(newData);
    
    _data = newData;
    notifyListeners();
  }

  Future<void> syncHealthData({bool silent = false}) async {
    if (_isSyncing) return;
    _isSyncing = true;
    if (!silent) _syncError = null;
    notifyListeners();

    try {
      // 1. Mandatory Screen Time Permission Check
      final hasUsagePermission = await _screenTimeService.hasPermission();
      if (!hasUsagePermission) {
        if (!silent) {
          await _screenTimeService.requestPermission();
          throw Exception('Usage access required. Settings opened.');
        }
        // If silent and no permission, just stop here without error
        _isSyncing = false;
        notifyListeners();
        return;
      }

      // 2. Build a snapshot copy of current data so we don't mutate _data in-place
      // This prevents race conditions with concurrent manual saves from the input sheet.
      final updated = VitalityData(
        heightCm: _data.heightCm,
        weightKg: _data.weightKg,
        age: _data.age,
        walkingSteps: _data.walkingSteps,
        screenTimeHours: _data.screenTimeHours,
        gender: _data.gender,
        userId: _data.userId,
      );

      // Fetch Steps
      final steps = await _healthService.fetchTodaysSteps();
      if (steps != null) {
        updated.walkingSteps = steps;
      }

      // Fetch Screen Time
      try {
        final screenTime = await _screenTimeService.getDailyScreenTime();
        if (screenTime != null) {
          updated.screenTimeHours = double.parse(screenTime.toStringAsFixed(1));
        }
      } catch (e) {
        print('VitalityProvider: Screen time sync failed - $e');
        if (!silent && _syncError == null && e.toString().contains('Usage access')) {
          _syncError = 'Screen time needs Usage Access.';
        }
      }

      await saveVitalityData(updated);
      await _runTriggerNotifications();
    } catch (e) {
      if (!silent) {
        _syncError = e.toString().replaceFirst('Exception: ', '');
      }
    } finally {
      _isSyncing = false;
      notifyListeners();
    }
  }

  Future<void> openHealthSettings() async {
    await _healthService.checkAndShowSettings();
    await _screenTimeService.requestPermission();
  }

  // Calibration phase based on days tracked
  AFCalibrationState get calibrationState {
    if (_totalDaysTracked < 3) return AFCalibrationState.initializing;
    if (_totalDaysTracked < 7) return AFCalibrationState.calibrating;
    if (_totalDaysTracked < 14) return AFCalibrationState.baselineForming;
    if (_totalDaysTracked < 30) return AFCalibrationState.stabilizing;
    return AFCalibrationState.stable;
  }

  double get calibrationConfidence {
    if (_totalDaysTracked == 0) return 0;
    return (_totalDaysTracked / 30).clamp(0.0, 1.0);
  }

  // Aura Force Score (0–100)
  int get auraForce {
    double score = 50; // base

    // === HEALTH COMPONENT (max 26 points) ===
    double healthScore = 0;

    // BMI contribution (max 12 pts)
    final bmi = _data.bmi;
    if (bmi != null) {
      if (bmi >= 18.5 && bmi < 25.0) {
        healthScore += 12; // optimal
      } else if (bmi >= 17.0 && bmi < 27.5) {
        healthScore += 8; // acceptable
      } else if (bmi >= 15.0 && bmi < 30.0) {
        healthScore += 4; // suboptimal
      } else {
        healthScore += 1; // poor
      }
    } else {
      healthScore += 0; // no data contribution
    }



    // Weekly average steps contribution (max 8 pts)
    final avgSteps = weeklyAverageSteps;
    if (avgSteps != null) {
      if (avgSteps >= 9000) {
        healthScore += 8;
      } else if (avgSteps >= 7000) {
        healthScore += 6;
      } else if (avgSteps >= 5000) {
        healthScore += 3;
      } else {
        healthScore += 1;
      }
    } else {
      healthScore += 0; // no data contribution
    }

    // Weekly average screen-time contribution (max +6 / min -2)
    final avgScreen = weeklyAverageScreenTimeHours;
    if (avgScreen != null) {
      if (avgScreen <= 4.0) {
        healthScore += 6;
      } else if (avgScreen <= 6.0) {
        healthScore += 3;
      } else if (avgScreen <= 8.0) {
        healthScore += 0;
      } else {
        healthScore -= 2;
      }
    } else {
      healthScore += 0; // no data contribution
    }

    // === BEHAVIOR COMPONENT (max 60 points) ===
    double behaviorScore = 0;

    // Quest completion (max 15 pts)
    behaviorScore += (_questCompletionRate * 15).clamp(0, 15);

    // Ritual weekly consistency (max 20 pts)
    behaviorScore += (_ritualWeeklyConsistency * 20).clamp(0, 20);

    // Monthly consistency (max 15 pts)
    behaviorScore += (_ritualMonthlyConsistency * 15).clamp(0, 15);

    // Quest streak (max 10 pts)
    final streakBonus = (_questStreak * 0.5).clamp(0, 10);
    behaviorScore += streakBonus;

    // Calibration adjustment — if not enough data, scale down confidence
    final confidence = calibrationConfidence;
    behaviorScore = behaviorScore * (0.4 + (0.6 * confidence));

    // === COMBINE ===
    // Health (26 pts) + Behavior (60 pts) + Base (14 pts) = 100
    score = healthScore + behaviorScore + 14;

    // Normalize offset from base
    final finalScore = (score).clamp(1, 100).toInt();
    return finalScore;
  }

  String get auraForceStatus {
    final af = auraForce;
    if (calibrationState == AFCalibrationState.initializing) return 'Initializing';
    if (calibrationState == AFCalibrationState.calibrating) return 'Calibrating';
    if (calibrationState == AFCalibrationState.baselineForming) return 'Baseline Forming';
    if (calibrationState == AFCalibrationState.stabilizing) return 'Pattern Stabilizing';
    // Stable — give descriptive label
    if (af >= 85) return 'Peak Condition';
    if (af >= 70) return 'High Performance';
    if (af >= 55) return 'Active Mode';
    if (af >= 40) return 'Building Phase';
    return 'Recovery Phase';
  }

  String get auraForceGrade {
    final af = auraForce;
    if (af >= 90) return 'S';
    if (af >= 80) return 'A+';
    if (af >= 70) return 'A';
    if (af >= 60) return 'B+';
    if (af >= 50) return 'B';
    if (af >= 40) return 'C+';
    if (af >= 30) return 'C';
    return 'D';
  }

  /// Called on app launch to check for a simultaneous low-step + high
  /// screen-time situation, warning the user about a "power dip".
  /// Fire-and-forget; errors are silently swallowed so they never crash
  /// the app at launch.
  void checkPowerDip() {
    final steps = _data.walkingSteps;
    final screen = _data.screenTimeHours;

    final stepsLow = steps != null && steps < 3000;
    final screenHigh = screen != null && screen > 6.0;

    if (stepsLow && screenHigh) {
      NotificationService().showPowerDipAlert(
        currentSteps: steps,
        currentScreenHours: screen,
      ).catchError((_) {});
    }
  }
}

enum AFCalibrationState {
  initializing,
  calibrating,
  baselineForming,
  stabilizing,
  stable,
}

extension AFCalibrationStateExtension on AFCalibrationState {
  String get displayLabel {
    switch (this) {
      case AFCalibrationState.initializing:
        return '· Initializing Signal';
      case AFCalibrationState.calibrating:
        return '◉ Calibrating';
      case AFCalibrationState.baselineForming:
        return '◈ Baseline Forming';
      case AFCalibrationState.stabilizing:
        return '◆ Pattern Stabilizing';
      case AFCalibrationState.stable:
        return '● Stable Reading';
    }
  }

  String get description {
    switch (this) {
      case AFCalibrationState.initializing:
        return 'Keep tracking. AF activates after 3 days of data.';
      case AFCalibrationState.calibrating:
        return 'AF is forming. Continue for a stronger baseline (7 days).';
      case AFCalibrationState.baselineForming:
        return 'Strong baseline forming. 14 days stabilizes your score.';
      case AFCalibrationState.stabilizing:
        return 'AF is stabilizing. 30 days unlocks full pattern analysis.';
      case AFCalibrationState.stable:
        return 'Your Aura Force reflects real behavioral patterns.';
    }
  }
}
