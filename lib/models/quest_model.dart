import 'package:hive/hive.dart';

part 'quest_model.g.dart';

@HiveType(typeId: 0)
enum QuestDifficulty {
  @HiveField(0)
  easy,
  @HiveField(1)
  normal,
  @HiveField(2)
  hard,
  @HiveField(3)
  legendary,
}

extension QuestDifficultyExtension on QuestDifficulty {
  String get label {
    switch (this) {
      case QuestDifficulty.easy:
        return 'Easy';
      case QuestDifficulty.normal:
        return 'Normal';
      case QuestDifficulty.hard:
        return 'Hard';
      case QuestDifficulty.legendary:
        return 'Legendary';
    }
  }

  int get xpReward {
    switch (this) {
      case QuestDifficulty.easy:
        return 25;
      case QuestDifficulty.normal:
        return 60;
      case QuestDifficulty.hard:
        return 120;
      case QuestDifficulty.legendary:
        return 250;
    }
  }

  String get colorHex {
    switch (this) {
      case QuestDifficulty.easy:
        return '#10B981';
      case QuestDifficulty.normal:
        return '#22D3EE';
      case QuestDifficulty.hard:
        return '#F59E0B';
      case QuestDifficulty.legendary:
        return '#F43F5E';
    }
  }

  String get icon {
    switch (this) {
      case QuestDifficulty.easy:
        return 'easy';
      case QuestDifficulty.normal:
        return 'normal';
      case QuestDifficulty.hard:
        return 'hard';
      case QuestDifficulty.legendary:
        return 'legendary';
    }
  }
}

@HiveType(typeId: 1)
class Quest extends HiveObject {
  @HiveField(0)
  String id;

  @HiveField(1)
  String title;

  @HiveField(2)
  String description;

  @HiveField(3)
  QuestDifficulty difficulty;

  @HiveField(4)
  bool isCompleted;

  @HiveField(5)
  DateTime createdAt;

  @HiveField(6)
  DateTime? completedAt;

  @HiveField(7)
  int xpEarned;

  @HiveField(8)
  String? userId;

  Quest({
    required this.id,
    required this.title,
    this.description = '',
    required this.difficulty,
    this.isCompleted = false,
    required this.createdAt,
    this.completedAt,
    this.xpEarned = 0,
    this.userId,
  });
}
