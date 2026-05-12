import 'package:hive/hive.dart';

part 'user_model.g.dart';

@HiveType(typeId: 7)
class User extends HiveObject {
  @HiveField(0)
  String username;

  @HiveField(1)
  String passwordHash;

  @HiveField(2)
  DateTime createdAt;

  @HiveField(3)
  String? email;

  User({
    required this.username,
    required this.passwordHash,
    required this.createdAt,
    this.email,
  });
}
