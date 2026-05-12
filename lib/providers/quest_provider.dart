import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:uuid/uuid.dart';

import '../models/quest_model.dart';
import '../models/log_model.dart';
import 'log_provider.dart';
import '../services/notification_service.dart';

class QuestProvider extends ChangeNotifier {
  late Box<Quest> _box;
  final _uuid = const Uuid();
  String? _currentUserId;

  void updateUserId(String? userId) {
    if (_currentUserId != userId) {
      _currentUserId = userId;
      notifyListeners();
    }
  }

  List<Quest> get allQuests =>
      _box.values.where((q) => q.userId == _currentUserId).toList().reversed.toList();
  List<Quest> get activeQuests =>
      _box.values
          .where((q) => q.userId == _currentUserId && !q.isCompleted)
          .toList()
          .reversed
          .toList();
  List<Quest> get completedQuests =>
      _box.values
          .where((q) => q.userId == _currentUserId && q.isCompleted)
          .toList()
        ..sort((a, b) => (b.completedAt ?? DateTime.now())
            .compareTo(a.completedAt ?? DateTime.now()));

  int _persistentXP = 0;
  void syncWithLog(int logXP) {
    if (_persistentXP != logXP) {
      _persistentXP = logXP;
      notifyListeners();
    }
  }

  int get totalXP => _persistentXP;

  int get currentLevel => (totalXP / 500).floor() + 1;

  int get xpInCurrentLevel => totalXP % 500;

  int get xpForNextLevel => 500;

  double get levelProgress => xpInCurrentLevel / xpForNextLevel;

  // Completion stats
  int get completedThisWeek {
    final weekAgo = DateTime.now().subtract(const Duration(days: 7));
    return _box.values
        .where((q) =>
            q.isCompleted &&
            q.completedAt != null &&
            q.completedAt!.isAfter(weekAgo))
        .length;
  }

  double get completionRate {
    final total = _box.length;
    if (total == 0) return 0;
    return completedQuests.length / total;
  }

  // Track daily quest completions for streak
  int get currentQuestStreak {
    int streak = 0;
    final now = DateTime.now();
    for (int i = 0; i < 365; i++) {
      final day = now.subtract(Duration(days: i));
      final start = DateTime(day.year, day.month, day.day);
      final end = start.add(const Duration(days: 1));
      final completedThatDay = _box.values.any((q) =>
          q.userId == _currentUserId &&
          q.isCompleted &&
          q.completedAt != null &&
          q.completedAt!.isAfter(start) &&
          q.completedAt!.isBefore(end));
      if (completedThatDay) {
        streak++;
      } else {
        break;
      }
    }
    return streak;
  }

  /// Count of quests that were created yesterday but never completed.
  int get yesterdayIncompleteQuestCount {
    final now = DateTime.now();
    final yesterdayStart = DateTime(now.year, now.month, now.day).subtract(const Duration(days: 1));
    final yesterdayEnd = yesterdayStart.add(const Duration(days: 1));
    return _box.values
        .where((q) =>
            q.userId == _currentUserId &&
            !q.isCompleted &&
            q.createdAt.isAfter(yesterdayStart) &&
            q.createdAt.isBefore(yesterdayEnd))
        .length;
  }

  // 7-day historical completions for chart
  List<int> get last7DaysCompletions {
    final now = DateTime.now();
    return List.generate(7, (i) {
      final day = now.subtract(Duration(days: 6 - i));
      final start = DateTime(day.year, day.month, day.day);
      final end = start.add(const Duration(days: 1));
      return _box.values
          .where((q) =>
              q.userId == _currentUserId &&
              q.isCompleted &&
              q.completedAt != null &&
              q.completedAt!.isAfter(start) &&
              q.completedAt!.isBefore(end))
          .length;
    });
  }

  QuestProvider() {
    _box = Hive.box<Quest>('quests');
  }

  void addQuest({
    required String title,
    required QuestDifficulty difficulty,
    String description = '',
  }) {
    final quest = Quest(
      id: _uuid.v4(),
      title: title,
      description: description,
      difficulty: difficulty,
      createdAt: DateTime.now(),
      userId: _currentUserId,
    );
    _box.add(quest);

    // Schedule a 6h deadline reminder for this quest
    NotificationService().scheduleQuestDeadlineReminder(
      questId: quest.id,
      questTitle: quest.title,
      createdAt: quest.createdAt,
    );

    notifyListeners();
  }

  void updateQuest({
    required String id,
    required String title,
    required QuestDifficulty difficulty,
    String description = '',
  }) {
    final index = _box.values.toList().indexWhere((q) => q.id == id);
    if (index != -1) {
      final quest = _box.getAt(index);
      if (quest != null) {
        quest.title = title;
        quest.difficulty = difficulty;
        quest.description = description;
        quest.save();
        // If still active, reschedule the deadline reminder with updated title
        if (!quest.isCompleted) {
          NotificationService().scheduleQuestDeadlineReminder(
            questId: quest.id,
            questTitle: quest.title,
            createdAt: quest.createdAt,
          );
        }
        notifyListeners();
      }
    }
  }

  Future<void> completeQuest(String id, LogProvider? logProvider) async {
    final quest = _box.values.whereType<Quest>().firstWhere((q) => q.id == id);
    if (quest.isCompleted) return;
    
    quest.isCompleted = true;
    quest.completedAt = DateTime.now();
    quest.xpEarned = quest.difficulty.xpReward;
    await quest.save();

    // Cancel the 6h deadline reminder since quest is done
    await NotificationService().cancelQuestDeadlineReminder(quest.id);

    // Add log entry
    logProvider?.addEntry(LogEntry(
      id: _uuid.v4(),
      type: LogEntryType.questCompleted,
      title: 'Quest Complete: ${quest.title}',
      subtitle: '${quest.difficulty.label} • +${quest.xpEarned} XP',
      timestamp: DateTime.now(),
      xpGained: quest.xpEarned,
      metadata: id, // Store quest ID in metadata
    ));

    notifyListeners();
  }

  Future<void> deleteQuest(String id) async {
    final quest = _box.values.whereType<Quest>().firstWhere((q) => q.id == id);
    await NotificationService().cancelQuestDeadlineReminder(quest.id);
    await quest.delete();
    notifyListeners();
  }

  Future<void> uncompleteQuest(String id, LogProvider? logProvider) async {
    final quest = _box.values.whereType<Quest>().firstWhere((q) => q.id == id);
    if (!quest.isCompleted) return;

    quest.isCompleted = false;
    quest.completedAt = null;
    quest.xpEarned = 0;
    await quest.save();

    // Re-schedule 6h deadline reminder from now
    await NotificationService().scheduleQuestDeadlineReminder(
      questId: quest.id,
      questTitle: quest.title,
      createdAt: DateTime.now(),
    );

    // Remove log entry
    if (logProvider != null) {
      final entries = logProvider.entries.where((e) => 
        e.type == LogEntryType.questCompleted && e.metadata == id).toList();
      for (final entry in entries) {
        await logProvider.deleteEntry(entry.id);
      }
    }

    notifyListeners();
  }
}
