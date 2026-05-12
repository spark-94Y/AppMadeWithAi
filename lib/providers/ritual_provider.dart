import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:uuid/uuid.dart';

import '../models/ritual_model.dart';
import '../models/log_model.dart';
import '../services/notification_service.dart';
import 'log_provider.dart';

class RitualProvider extends ChangeNotifier {
  late Box<Ritual> _box;
  final _uuid = const Uuid();
  String? _currentUserId;

  void updateUserId(String? userId) {
    if (_currentUserId != userId) {
      _currentUserId = userId;
      notifyListeners();
    }
  }

  List<Ritual> get allRituals =>
      _box.values.where((r) => r.userId == _currentUserId).toList();

  int get totalRituals => allRituals.length;

  int get completedTodayCount =>
      allRituals.where((r) => r.isCompletedToday).length;

  /// Rituals that are NOT completed today (used for nightly reminder).
  int get pendingTodayCount => totalRituals - completedTodayCount;

  double get todayCompletionRate {
    if (totalRituals == 0) return 0;
    return completedTodayCount / totalRituals;
  }

  // Average completion rate over last 7 days
  double get weeklyConsistency {
    final rituals = allRituals;
    if (rituals.isEmpty) return 0;
    double totalRate = 0;
    for (final ritual in rituals) {
      totalRate += ritual.getCompletionRate(7);
    }
    return totalRate / rituals.length;
  }

  // Average completion rate over last 30 days
  double get monthlyConsistency {
    final rituals = allRituals;
    if (rituals.isEmpty) return 0;
    double totalRate = 0;
    for (final ritual in rituals) {
      totalRate += ritual.getCompletionRate(30);
    }
    return totalRate / rituals.length;
  }

  // Max streak among all rituals
  int get bestStreak =>
      allRituals.isEmpty
          ? 0
          : allRituals.map((r) => r.longestStreak).reduce((a, b) => a > b ? a : b);

  // Current cumulative streak
  int get currentTotalStreak =>
      allRituals.isEmpty
          ? 0
          : allRituals.map((r) => r.currentStreak).reduce((a, b) => a + b);

  RitualProvider() {
    _box = Hive.box<Ritual>('rituals');
    _resetDailyIfNeeded();
  }

  void _resetDailyIfNeeded() {
    final settingsBox = Hive.box('settings');
    final lastResetStr = settingsBox.get('lastRitualReset') as String?;
    final today =
        '${DateTime.now().year}-${DateTime.now().month}-${DateTime.now().day}';

    if (lastResetStr != today) {
      // New day — reset completion status
      for (final ritual in _box.values) {
        if (ritual.isCompletedToday) {
          ritual.isCompletedToday = false;
          ritual.save();
        }
      }
      settingsBox.put('lastRitualReset', today);
    }
  }

  void addRitual({
    required String title,
    required String icon,
    String category = 'general',
  }) {
    final ritual = Ritual(
      id: _uuid.v4(),
      title: title,
      icon: icon,
      createdAt: DateTime.now(),
      category: category,
      userId: _currentUserId,
    );
    _box.add(ritual);
    notifyListeners();
  }

  Future<void> completeRitual(String id, LogProvider? logProvider) async {
    final ritual = _box.values.firstWhere((r) => r.id == id);
    if (ritual.isCompletedToday) return;

    ritual.isCompletedToday = true;

    // Add today to completion dates
    final now = DateTime.now();
    final dateStr =
        '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
    if (!ritual.completionDates.contains(dateStr)) {
      ritual.completionDates.add(dateStr);
    }

    // Update streaks
    _updateStreaks(ritual);
    await ritual.save();

    // Add log entry
    logProvider?.addEntry(LogEntry(
      id: _uuid.v4(),
      type: LogEntryType.ritualCompleted,
      title: '${ritual.icon} ${ritual.title}',
      subtitle: '${ritual.currentStreak} day streak • +25 XP',
      timestamp: DateTime.now(),
      xpGained: 25,
      metadata: id, // Store ritual ID
    ));

    notifyListeners();
  }

  void _updateStreaks(Ritual ritual) {
    final now = DateTime.now();
    final yesterday = now.subtract(const Duration(days: 1));
    final wasYesterday = ritual.wasCompletedOn(yesterday);

    if (wasYesterday) {
      ritual.currentStreak++;
    } else {
      ritual.currentStreak = 1;
    }

    if (ritual.currentStreak > ritual.longestStreak) {
      ritual.longestStreak = ritual.currentStreak;
    }
  }

  Future<void> uncompleteRitual(String id, LogProvider? logProvider) async {
    final ritual = _box.values.firstWhere((r) => r.id == id);
    if (!ritual.isCompletedToday) return;
    
    ritual.isCompletedToday = false;

    // Remove today from completion dates
    final now = DateTime.now();
    final dateStr =
        '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
    ritual.completionDates.remove(dateStr);

    // Recalculate streak
    if (ritual.currentStreak > 0) ritual.currentStreak--;

    await ritual.save();

    // Remove log entry
    if (logProvider != null) {
      final entries = logProvider.entries.where((e) => 
        e.type == LogEntryType.ritualCompleted && e.metadata == id).toList();
      // Only remove if it's from today
      final todayStr = '${now.year}-${now.month}-${now.day}';
      for (final entry in entries) {
        final entryStr = '${entry.timestamp.year}-${entry.timestamp.month}-${entry.timestamp.day}';
        if (entryStr == todayStr) {
          await logProvider.deleteEntry(entry.id);
        }
      }
    }

    notifyListeners();
  }

  Future<void> deleteRitual(String id) async {
    final ritual = _box.values.firstWhere((r) => r.id == id);
    await ritual.delete();
    notifyListeners();
  }

  Future<void> updateRitual(String id,
      {String? title, String? icon, String? category}) async {
    final ritual = _box.values.firstWhere((r) => r.id == id);
    if (title != null) ritual.title = title;
    if (icon != null) ritual.icon = icon;
    if (category != null) ritual.category = category;
    await ritual.save();
    notifyListeners();
  }

  /// Called on app launch to warn the user if any ritual's streak is at risk.
  /// A streak is "at risk" when the ritual was completed yesterday but not yet today.
  void checkStreakShield() {
    final atRisk = allRituals.where((r) {
      if (r.currentStreak == 0) return false;
      if (r.isCompletedToday) return false;
      final yesterday = DateTime.now().subtract(const Duration(days: 1));
      return r.wasCompletedOn(yesterday);
    }).toList();

    if (atRisk.isEmpty) return;

    // Notification is fire-and-forget; errors are silently swallowed so they
    // never crash the app at launch.
    NotificationService().showStreakShieldAlert(
      atRiskCount: atRisk.length,
    ).catchError((_) {});
  }

  // Last 7 days completion data (for charts)
  List<double> get last7DaysRitualCompletion {
    final now = DateTime.now();
    final rituals = allRituals;
    return List.generate(7, (i) {
      final day = now.subtract(Duration(days: 6 - i));
      if (rituals.isEmpty) return 0.0;
      int completed = 0;
      for (final ritual in rituals) {
        if (ritual.wasCompletedOn(day)) completed++;
      }
      return rituals.isEmpty ? 0.0 : completed / rituals.length;
    });
  }
}
