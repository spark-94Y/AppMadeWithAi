import 'package:flutter/material.dart';
import 'app_theme.dart';

class AppColors {
  final BuildContext context;
  AppColors(this.context);

  bool get isDark => Theme.of(context).brightness == Brightness.dark;

  Color get bgPrimary => isDark ? AppTheme.bgPrimary : Color(0xFFF9FAFB);
  Color get bgSecondary => isDark ? AppTheme.bgSecondary : Color(0xFFF3F4F6);
  Color get bgCard => isDark ? AppTheme.bgCard : Colors.white;
  Color get bgCardElevated => isDark ? AppTheme.bgCardElevated : Colors.white;

  Color get auraViolet => isDark ? AppTheme.auraViolet : Color(0xFF8B5CF6);
  Color get auraPurple => isDark ? AppTheme.auraPurple : Color(0xFF7C3AED);
  Color get auraDeep => isDark ? AppTheme.auraDeep : Color(0xFF5B21B6);
  Color get auraNeon => isDark ? AppTheme.auraNeon : Color(0xFF6D28D9);
  Color get auraGlow => isDark ? AppTheme.auraGlow : Color(0xFFDDD6FE);

  Color get accentCyan => isDark ? AppTheme.accentCyan : Color(0xFF0891B2);
  Color get accentGold => isDark ? AppTheme.accentGold : Color(0xFFD97706);
  Color get accentEmerald => isDark ? AppTheme.accentEmerald : Color(0xFF059669);
  Color get accentRose => isDark ? AppTheme.accentRose : Color(0xFFBE123C);
  Color get accentOrange => isDark ? AppTheme.accentOrange : Color(0xFFC2410C);

  Color get textPrimary => isDark ? AppTheme.textPrimary : Colors.black87;
  Color get textSecondary => isDark ? AppTheme.textSecondary : Colors.black54;
  Color get textMuted => isDark ? AppTheme.textMuted : Colors.black45;
  Color get textDim => isDark ? AppTheme.textDim : Colors.black38;

  Color get borderColor => isDark ? AppTheme.borderColor : Color(0xFFE5E7EB);
  Color get borderGlow => isDark ? AppTheme.borderGlow : Color(0xFFD1D5DB);

  LinearGradient get auraGradient => LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [auraViolet, auraDeep],
  );

  LinearGradient get cardGradient => isDark 
    ? AppTheme.cardGradient 
    : const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [Colors.white, Color(0xFFF9FAFB)],
      );

  LinearGradient get bgGradient => isDark 
    ? AppTheme.bgGradient 
    : const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [Color(0xFFF3F4F6), Color(0xFFE5E7EB)],
      );

  LinearGradient get goldGradient => LinearGradient(colors: [accentGold, Color(0xFFB45309)]);
  LinearGradient get emeraldGradient => LinearGradient(colors: [accentEmerald, Color(0xFF047857)]);
  LinearGradient get roseGradient => LinearGradient(colors: [accentRose, Color(0xFF9F1239)]);
  LinearGradient get cyanGradient => LinearGradient(colors: [accentCyan, Color(0xFF0369A1)]);
}

extension AppThemeExtension on BuildContext {
  AppColors get colors => AppColors(this);
}
