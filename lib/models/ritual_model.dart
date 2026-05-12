import 'package:hive/hive.dart';

part 'ritual_model.g.dart';

@HiveType(typeId: 2)
class Ritual extends HiveObject {
  @HiveField(0)
  String id;

  @HiveField(1)
  String title;

  @HiveField(2)
  String icon;

  @HiveField(3)
  bool isCompletedToday;

  @HiveField(4)
  DateTime createdAt;

  @HiveField(5)
  List<String> completionDates; // ISO8601 date strings

  @HiveField(6)
  int currentStreak;

  @HiveField(7)
  int longestStreak;

  @HiveField(8)
  String category; // health, focus, body, mind

  @HiveField(9)
  String? userId;

  Ritual({
    required this.id,
    required this.title,
    required this.icon,
    this.isCompletedToday = false,
    required this.createdAt,
    List<String>? completionDates,
    this.currentStreak = 0,
    this.longestStreak = 0,
    this.category = 'general',
    this.userId,
  }) : completionDates = completionDates ?? [];

  // Check if ritual was completed on specific date
  bool wasCompletedOn(DateTime date) {
    final dateStr = '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
    return completionDates.contains(dateStr);
  }

  // Get completion rate for last N days
  double getCompletionRate(int days) {
    if (days == 0) return 0;
    int completed = 0;
    final now = DateTime.now();
    for (int i = 0; i < days; i++) {
      final date = now.subtract(Duration(days: i));
      if (wasCompletedOn(date)) completed++;
    }
    return completed / days;
  }

  // Total completion count
  int get totalCompletions => completionDates.length;

  // Days since creation
  int get daysSinceCreation {
    return DateTime.now().difference(createdAt).inDays + 1;
  }
}
