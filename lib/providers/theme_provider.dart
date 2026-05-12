import 'package:flutter/material.dart';
import 'package:hive/hive.dart';

class ThemeProvider extends ChangeNotifier {
  late Box _settingsBox;
  bool _isDarkMode = false; // ← changed from true to false

  bool get isDarkMode => _isDarkMode;

  ThemeProvider() {
    try {
      _settingsBox = Hive.box('settings');
      _isDarkMode = _settingsBox.get('isDarkMode', defaultValue: false); // ← changed default to false
    } catch (e) {
      debugPrint("ThemeProvider Hive Error: $e");
      _isDarkMode = false; // ← changed fallback to false
    }
  }

  void toggleTheme() {
    _isDarkMode = !_isDarkMode;
    try {
      _settingsBox.put('isDarkMode', _isDarkMode);
    } catch (e) {
      debugPrint("Theme toggle save error: $e");
    }
    notifyListeners();
  }
}