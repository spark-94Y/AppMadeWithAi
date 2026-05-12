import 'package:hive_flutter/hive_flutter.dart';
import '../models/quest_model.dart';
import '../models/ritual_model.dart';
import '../models/vitality_model.dart';
import '../models/log_model.dart';

class MigrationService {
  /// Migrates any data that doesn't have a userId to the specified username.
  /// This is typically called after a user logs in or registers for the first time.
  static Future<void> migrateLocalDataToAccount(String username) async {
    print("MigrationService: Starting migration for user: $username");

    // 1. Migrate Quests
    final questBox = Hive.box<Quest>('quests');
    final questsToMigrate = questBox.values.where((q) => q.userId == null || q.userId!.isEmpty).toList();
    for (var quest in questsToMigrate) {
      quest.userId = username;
      await quest.save();
    }

    // 2. Migrate Rituals
    final ritualBox = Hive.box<Ritual>('rituals');
    final ritualsToMigrate = ritualBox.values.where((r) => r.userId == null || r.userId!.isEmpty).toList();
    for (var ritual in ritualsToMigrate) {
      ritual.userId = username;
      await ritual.save();
    }

    // 3. Migrate Vitality Data
    final vitalityBox = Hive.box<VitalityData>('vitality');
    // For vitality, we might have data saved without a specific user key OR with userId == null
    final allVitalityRecords = vitalityBox.values.toList();
    final vitalityRecordsToMigrate = allVitalityRecords.where((v) => v.userId == null || v.userId!.isEmpty).toList();
    
    for (var record in vitalityRecordsToMigrate) {
      final oldKey = record.key;
      
      // We create a NEW instance to avoid Hive's "same instance, two keys" error.
      // This is the safest way to effectively "move" a HiveObject to a manual key.
      final migratedData = VitalityData(
        heightCm: record.heightCm,
        weightKg: record.weightKg,
        age: record.age,
        walkingSteps: record.walkingSteps,
        screenTimeHours: record.screenTimeHours,
        lastUpdated: record.lastUpdated ?? DateTime.now(),
        gender: record.gender,
        userId: username,
      );
      
      // Save it under the proper user-specific key
      await vitalityBox.put('vitality_$username', migratedData);
      
      // Cleanup the old guest record
      if (oldKey != null && oldKey != 'vitality_$username') {
        await vitalityBox.delete(oldKey);
      }
    }

    // 4. Migrate Logs
    final logBox = Hive.box<LogEntry>('logs');
    final logsToMigrate = logBox.values.where((l) => l.userId == null || l.userId!.isEmpty).toList();
    for (var log in logsToMigrate) {
      log.userId = username;
      await log.save();
    }
    
    print("MigrationService: Migration complete. Migrated ${questsToMigrate.length} quests, ${ritualsToMigrate.length} rituals, ${vitalityRecordsToMigrate.length} vitality records, and ${logsToMigrate.length} logs.");
  }
}
