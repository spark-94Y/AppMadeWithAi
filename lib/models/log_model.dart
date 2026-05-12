import 'package:hive/hive.dart';

part 'log_model.g.dart';

@HiveType(typeId: 5)
enum LogEntryType {
  @HiveField(0)
  questCompleted,
  @HiveField(1)
  ritualCompleted,
  @HiveField(2)
  streakAchieved,
  @HiveField(3)
  levelUp,
  @HiveField(4)
  afUpdate,
}

@HiveType(typeId: 6)
class LogEntry extends HiveObject {
  @HiveField(0)
  String id;

  @HiveField(1)
  LogEntryType type;

  @HiveField(2)
  String title;

  @HiveField(3)
  String? subtitle;

  @HiveField(4)
  DateTime timestamp;

  @HiveField(5)
  int? xpGained;

  @HiveField(6)
  String? metadata; // JSON string for extra data

  @HiveField(7)
  String? userId;

  LogEntry({
    required this.id,
    required this.type,
    required this.title,
    this.subtitle,
    required this.timestamp,
    this.xpGained,
    this.metadata,
    this.userId,
  });

  String get typeLabel {
    switch (type) {
      case LogEntryType.questCompleted:
        return 'Quest Complete';
      case LogEntryType.ritualCompleted:
        return 'Ritual Done';
      case LogEntryType.streakAchieved:
        return 'Streak!';
      case LogEntryType.levelUp:
        return 'Level Up!';
      case LogEntryType.afUpdate:
        return 'AF Updated';
    }
  }
}
