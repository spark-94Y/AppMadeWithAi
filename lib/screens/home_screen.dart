import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';

import '../providers/ritual_provider.dart';
import '../providers/vitality_provider.dart';
import '../theme/app_colors.dart';
import 'quests_screen.dart';
import 'rituals_screen.dart';
import 'vitality_screen.dart';
import 'log_screen.dart';
import 'profile_screen.dart';
import '../widgets/aura_header.dart';
import '../widgets/bounce_button.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _currentIndex = 0;

  @override
  void initState() {
    super.initState();
    // Auto-sync lifestyle vitality data (Steps, Screen Time) on app launch
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        // 1. Sync Data
        context.read<VitalityProvider>().syncHealthData(silent: true).then((_) {
          if (mounted) {
            // 2. Check for system warnings/reminders
            context.read<RitualProvider>().checkStreakShield();
            context.read<VitalityProvider>().checkPowerDip();
          }
        });
      }
    });
  }

  final List<Widget> _screens = const [
    QuestsScreen(),
    RitualsScreen(),
    VitalityScreen(),
    LogScreen(),
    ProfileScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    try {
      return Scaffold(
        backgroundColor: context.colors.bgPrimary,
        body: Container(
          decoration: BoxDecoration(
            gradient: context.colors.bgGradient,
          ),
          child: Column(
            children: [
              const AuraHeader(),
              Expanded(
                child: IndexedStack(
                  index: _currentIndex,
                  children: _screens,
                ),
              ),
            ],
          ),
        ),
        bottomNavigationBar: _buildBottomNav(),
      );
    } catch (e) {
      return Material(
        color: const Color(0xFF0F0E18),
        child: Center(
          child: Text(
            "UI Error: $e",
            style: const TextStyle(color: Colors.redAccent),
          ),
        ),
      );
    }
  }

  Widget _buildBottomNav() {
    return Container(
      decoration: BoxDecoration(
        color: context.colors.bgSecondary,
        border: Border(
          top: BorderSide(color: context.colors.borderColor, width: 1),
        ),
        boxShadow: [
          BoxShadow(
            color: context.colors.auraViolet.withValues(alpha: 0.08),
            blurRadius: 20,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: SafeArea(
        child: SizedBox(
          height: 64,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _NavItem(
                icon: Icons.bolt_rounded,
                label: 'Quests',
                index: 0,
                currentIndex: _currentIndex,
                onTap: (i) => setState(() => _currentIndex = i),
              ),
              _NavItem(
                icon: Icons.loop_rounded,
                label: 'Rituals',
                index: 1,
                currentIndex: _currentIndex,
                onTap: (i) => setState(() => _currentIndex = i),
              ),
              _NavItem(
                icon: Icons.radar_rounded,
                label: 'Vitality',
                index: 2,
                currentIndex: _currentIndex,
                onTap: (i) => setState(() => _currentIndex = i),
              ),
              _NavItem(
                icon: Icons.history_rounded,
                label: 'Log',
                index: 3,
                currentIndex: _currentIndex,
                onTap: (i) => setState(() => _currentIndex = i),
              ),
              _NavItem(
                icon: Icons.person_rounded,
                label: 'Profile',
                index: 4,
                currentIndex: _currentIndex,
                onTap: (i) => setState(() => _currentIndex = i),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final int index;
  final int currentIndex;
  final Function(int) onTap;

  const _NavItem({
    required this.icon,
    required this.label,
    required this.index,
    required this.currentIndex,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isSelected = index == currentIndex;
    return BounceButton(
      onTap: () => onTap(index),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          color: isSelected
              ? context.colors.auraViolet.withValues(alpha: 0.12)
              : Colors.transparent,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              child: Icon(
                icon,
                size: 22,
                color: isSelected
                    ? context.colors.auraViolet
                    : context.colors.textMuted,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              label,
              style: GoogleFonts.inter(
                fontSize: 10,
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
                color: isSelected ? context.colors.auraNeon : context.colors.textMuted,
                letterSpacing: 0.3,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
