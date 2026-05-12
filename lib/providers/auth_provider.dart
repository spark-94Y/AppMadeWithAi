import 'dart:convert';
import 'package:crypto/crypto.dart';
import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../models/user_model.dart';
import '../services/migration_service.dart';

class AuthProvider extends ChangeNotifier {
  late Box<User> _userBox;
  late Box _settingsBox;
  User? _currentUser;

  User? get currentUser => _currentUser;
  bool get isAuthenticated => _currentUser != null;

  AuthProvider() {
    _userBox = Hive.box<User>('users');
    _settingsBox = Hive.box('settings');
    _loadSession();
  }

  void _loadSession() {
    final username = _settingsBox.get('current_user_name');
    if (username != null) {
      _currentUser = _userBox.values.firstWhere(
        (u) => u.username == username,
        orElse: () => throw Exception("Session user not found"),
      );
    }
  }

  String _hashPassword(String password) {
    final bytes = utf8.encode(password);
    return sha256.convert(bytes).toString();
  }

  Future<String?> register(String username, String password, {String? email}) async {
    if (username.length < 3) return "Username too short";
    if (password.length < 6) return "Password must be at least 6 characters";

    if (_userBox.values.any((u) => u.username.toLowerCase() == username.toLowerCase())) {
      return "Username already exists";
    }

    // Validate email format if provided
    if (email != null && email.isNotEmpty) {
      final emailRegex = RegExp(r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$');
      if (!emailRegex.hasMatch(email)) {
        return "Invalid email address";
      }
    }

    final newUser = User(
      username: username,
      passwordHash: _hashPassword(password),
      createdAt: DateTime.now(),
      email: email?.trim().toLowerCase(),
    );

    await _userBox.add(newUser);
    await login(username, password);
    
    // Migrate any existing local data to this new account
    await MigrationService.migrateLocalDataToAccount(username);
    
    return null;
  }

  Future<String?> login(String username, String password) async {
    try {
      final user = _userBox.values.firstWhere(
        (u) => u.username.toLowerCase() == username.toLowerCase(),
      );

      if (user.passwordHash == _hashPassword(password)) {
        _currentUser = user;
        await _settingsBox.put('current_user_name', user.username);
        
        // Ensure old local data is linked to this account session
        await MigrationService.migrateLocalDataToAccount(user.username);
        
        notifyListeners();
        return null;
      } else {
        return "Invalid password";
      }
    } catch (e) {
      return "User not found";
    }
  }

  Future<void> logout() async {
    _currentUser = null;
    await _settingsBox.delete('current_user_name');
    notifyListeners();
  }

  Future<String?> updateUsername(String newUsername) async {
    if (newUsername.length < 3) return "Username too short";
    if (_currentUser == null) return "Not logged in";

    if (_userBox.values.any((u) => u.username.toLowerCase() == newUsername.toLowerCase() && u != _currentUser)) {
      return "Username already taken";
    }

    _currentUser!.username = newUsername;
    await _currentUser!.save();
    await _settingsBox.put('current_user_name', newUsername);
    notifyListeners();
    return null;
  }

  Future<String?> updatePassword(String oldPassword, String newPassword) async {
    if (_currentUser == null) return "Not logged in";
    if (newPassword.length < 6) return "New password too short";

    if (_currentUser!.passwordHash != _hashPassword(oldPassword)) {
      return "Incorrect old password";
    }

    _currentUser!.passwordHash = _hashPassword(newPassword);
    await _currentUser!.save();
    notifyListeners();
    return null;
  }

  // ─── Password Recovery ─────────────────────────────

  /// Step 1: Verify username exists and has a recovery email.
  /// Returns null on success, error message on failure.
  /// On success, provides the masked email for display.
  ({String? error, String? maskedEmail}) verifyRecoveryIdentity(String username) {
    try {
      final user = _userBox.values.firstWhere(
        (u) => u.username.toLowerCase() == username.toLowerCase(),
      );

      if (user.email == null || user.email!.isEmpty) {
        return (error: 'No recovery email was set for this account.', maskedEmail: null);
      }

      return (error: null, maskedEmail: _maskEmail(user.email!));
    } catch (e) {
      return (error: 'User not found.', maskedEmail: null);
    }
  }

  /// Step 2: Verify the email matches, then reset the password.
  Future<String?> resetPassword({
    required String username,
    required String email,
    required String newPassword,
  }) async {
    if (newPassword.length < 6) return "New password must be at least 6 characters";

    try {
      final user = _userBox.values.firstWhere(
        (u) => u.username.toLowerCase() == username.toLowerCase(),
      );

      if (user.email == null || user.email!.isEmpty) {
        return 'No recovery email set for this account.';
      }

      if (user.email!.toLowerCase() != email.trim().toLowerCase()) {
        return 'Email does not match our records.';
      }

      // Verified — reset the password
      user.passwordHash = _hashPassword(newPassword);
      await user.save();
      return null; // success
    } catch (e) {
      return 'User not found.';
    }
  }

  /// Masks email for display: "john@gmail.com" → "jo***@gm***.com"
  String _maskEmail(String email) {
    final parts = email.split('@');
    if (parts.length != 2) return '***';
    
    final name = parts[0];
    final domain = parts[1];
    
    final maskedName = name.length <= 2 
        ? '${name[0]}***' 
        : '${name.substring(0, 2)}***';
    
    final domainParts = domain.split('.');
    final maskedDomain = domainParts[0].length <= 2
        ? '${domainParts[0][0]}***'
        : '${domainParts[0].substring(0, 2)}***';
    
    final tld = domainParts.length > 1 ? '.${domainParts.sublist(1).join('.')}' : '';
    return '$maskedName@$maskedDomain$tld';
  }
}
