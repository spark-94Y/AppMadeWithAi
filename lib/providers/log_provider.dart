import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';

import '../models/log_model.dart';

class DailyLogSections {
  final List<LogEntry> rituals;
  final List<LogEntry> quests;

  const DailyLogSections({required this.rituals, required this.quests});

  bool get hasRituals => rituals.isNotEmpty;
  bool get hasQuests => quests.isNotEmpty;
}

class LogProvider extends ChangeNotifier {
  late Box<LogEntry> _box;
  String? _currentUserId;

  void updateUserId(String? userId) {
    if (_currentUserId != userId) {
      _currentUserId = userId;
      notifyListeners();
    }
  }

  List<LogEntry> get entries {
    final list = _box.values.where((e) => e.userId == _currentUserId).toList();
    list.sort((a, b) => b.timestamp.compareTo(a.timestamp));
    return list;
  }

  List<LogEntry> get todayEntries {
    final now = DateTime.now();
    final todayStart = DateTime(now.year, now.month, now.day);
    return entries.where((e) => e.timestamp.isAfter(todayStart)).toList();
  }

  List<LogEntry> get thisWeekEntries {
    final weekAgo = DateTime.now().subtract(const Duration(days: 7));
    return entries.where((e) => e.timestamp.isAfter(weekAgo)).toList();
  }

  LogProvider() {
    _box = Hive.box<LogEntry>('logs');
  }

  void addEntry(LogEntry entry) {
    entry.userId = _currentUserId;
    _box.add(entry);
    notifyListeners();
  }

  Future<void> deleteEntry(String id) async {
    final entry = _box.values.firstWhere((e) => e.id == id);
    await entry.delete();
    notifyListeners();
  }

  Future<void> clearAll() async {
    await _box.clear();
    notifyListeners();
  }

  // Group entries by date
  Map<String, List<LogEntry>> get groupedByDate {
    final map = <String, List<LogEntry>>{};
    for (final entry in entries) {
      final key =
          '${entry.timestamp.year}-${entry.timestamp.month.toString().padLeft(2, '0')}-${entry.timestamp.day.toString().padLeft(2, '0')}';
      map.putIfAbsent(key, () => []).add(entry);
    }
    return map;
  }

  // Group entries by date and section for timeline UI
  Map<String, DailyLogSections> get groupedTimelineByDate {
    final map = <String, DailyLogSections>{};
    for (final entry in entries) {
      final key =
          '${entry.timestamp.year}-${entry.timestamp.month.toString().padLeft(2, '0')}-${entry.timestamp.day.toString().padLeft(2, '0')}';

      final existing = map[key] ?? const DailyLogSections(rituals: [], quests: []);
      final rituals = List<LogEntry>.from(existing.rituals);
      final quests = List<LogEntry>.from(existing.quests);

      if (entry.type == LogEntryType.ritualCompleted) {
        rituals.add(entry);
      } else {
        quests.add(entry);
      }

      map[key] = DailyLogSections(rituals: rituals, quests: quests);
    }
    return map;
  }

  int get totalXPGained =>
      entries.fold(0, (sum, e) => sum + (e.xpGained ?? 0));

  // Analytics for Smart Dashboard
  Map<DateTime, int> get last7DaysXP {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final results = <DateTime, int>{};

    for (int i = 6; i >= 0; i--) {
      final date = today.subtract(Duration(days: i));
      final dayEntries = _box.values.where((e) {
        return e.timestamp.year == date.year &&
            e.timestamp.month == date.month &&
            e.timestamp.day == date.day;
      });
      results[date] = dayEntries.fold(0, (sum, e) => sum + (e.xpGained ?? 0));
    }
    return results;
  }

  double get weeklyGrowth {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    
    // This week (last 7 days)
    final thisWeekXP = last7DaysXP.values.fold(0, (a, b) => a + b);
    
    // Last week (8-14 days ago)
    int lastWeekXP = 0;
    final lastWeekStart = today.subtract(const Duration(days: 14));
    final lastWeekEnd = today.subtract(const Duration(days: 7));
    
    lastWeekXP = _box.values
        .where((e) => e.timestamp.isAfter(lastWeekStart) && e.timestamp.isBefore(lastWeekEnd))
        .fold(0, (sum, e) => sum + (e.xpGained ?? 0));
        
    if (lastWeekXP == 0) return thisWeekXP > 0 ? 100.0 : 0.0;
    return ((thisWeekXP - lastWeekXP) / lastWeekXP) * 100;
  }
}

