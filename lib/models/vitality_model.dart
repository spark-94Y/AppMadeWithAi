import 'package:hive/hive.dart';

part 'vitality_model.g.dart';

@HiveType(typeId: 3)
class VitalityData extends HiveObject {
  @HiveField(0)
  double? heightCm;

  @HiveField(1)
  double? weightKg;

  @HiveField(2)
  int? age;

  @HiveField(4)
  int? walkingSteps;

  @HiveField(5)
  double? screenTimeHours;

  @HiveField(6)
  DateTime? lastUpdated;

  @HiveField(7)
  String? gender; // 'male', 'female', 'other'

  @HiveField(8)
  String? userId;

  VitalityData({
    this.heightCm,
    this.weightKg,
    this.age,
    this.walkingSteps,
    this.screenTimeHours,
    this.lastUpdated,
    this.gender,
    this.userId,
  });

  // Calculate BMI
  double? get bmi {
    if (heightCm == null || weightKg == null || heightCm! <= 0) return null;
    final heightM = heightCm! / 100;
    return weightKg! / (heightM * heightM);
  }

  // BMI category
  String get bmiCategory {
    final b = bmi;
    if (b == null) return 'Unknown';
    if (b < 18.5) return 'Underweight';
    if (b < 25.0) return 'Optimal';
    if (b < 30.0) return 'Overweight';
    return 'High';
  }

  // How complete is the profile (0-1)
  double get profileCompleteness {
    int filled = 0;
    int total = 6;
    if (heightCm != null) filled++;
    if (weightKg != null) filled++;
    if (age != null) filled++;
    if (walkingSteps != null) filled++;
    if (screenTimeHours != null) filled++;
    if (gender != null) filled++;
    return filled / total;
  }

  bool get hasEnoughData =>
      heightCm != null &&
      weightKg != null &&
      age != null;
}
