import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';

import '../providers/quest_provider.dart';
import '../providers/vitality_provider.dart';
import '../providers/theme_provider.dart';
import '../widgets/bounce_button.dart';
import '../theme/app_colors.dart';

class AuraHeader extends StatelessWidget {
  const AuraHeader({super.key});

  @override
  Widget build(BuildContext context) {
    final questP = context.watch<QuestProvider>();
    final vitalityP = context.watch<VitalityProvider>();

    return Container(
      padding: EdgeInsets.only(
        top: MediaQuery.of(context).padding.top + 12,
        left: 20,
        right: 20,
        bottom: 14,
      ),
      decoration: BoxDecoration(
        color: context.colors.isDark ? context.colors.bgPrimary : Colors.white,
        border: Border(
          bottom: BorderSide(
            color: context.colors.borderColor.withValues(alpha: 0.5),
            width: 1,
          ),
        ),
        boxShadow: context.colors.isDark ? [] : [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          // Theme Toggle
          Consumer<ThemeProvider>(
            builder: (context, themeP, _) => BounceButton(
              onTap: themeP.toggleTheme,
              child: Padding(
                padding: const EdgeInsets.only(right: 12.0),
                child: Icon(
                  themeP.isDarkMode ? Icons.dark_mode_rounded : Icons.light_mode_rounded,
                  color: context.colors.auraViolet,
                  size: 22,
                ),
              ),
            ),
          ),
          
          // Brand
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'AuraScan',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.orbitron(
                    color: context.colors.textPrimary,
                    fontSize: 16,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 2.5,
                  ),
                ),
                Text(
                  'Personal Power System',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.inter(
                    color: context.colors.textMuted,
                    fontSize: 9,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 1,
                  ),
                ),
              ],
            ),
          ),
          
          const SizedBox(width: 4),

          // XP Badge
          _StatBadge(
            label: 'XP',
            value: _formatNumber(questP.totalXP),
            color: context.colors.accentGold,
            icon: Icons.star_rounded,
          ),
          const SizedBox(width: 8),

          // Level Badge
          _StatBadge(
            label: 'LVL',
            value: questP.currentLevel.toString(),
            color: context.colors.auraNeon,
            icon: Icons.trending_up_rounded,
          ),
          const SizedBox(width: 8),

          // AF Badge
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              gradient: context.colors.auraGradient,
              borderRadius: BorderRadius.circular(10),
              boxShadow: [
                BoxShadow(
                  color: context.colors.auraViolet.withValues(alpha: 0.3),
                  blurRadius: 10,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'AF',
                  style: GoogleFonts.orbitron(
                    color: Colors.white.withValues(alpha: 0.9),
                    fontSize: 8,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.5,
                  ),
                ),
                const SizedBox(width: 4),
                Text(
                  vitalityP.auraForce.toString(),
                  style: GoogleFonts.orbitron(
                    color: Colors.white,
                    fontSize: 14,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _formatNumber(int n) {
    if (n >= 1000) return '${(n / 1000).toStringAsFixed(1)}k';
    return n.toString();
  }
}

class _StatBadge extends StatelessWidget {
  final String label;
  final String value;
  final Color color;
  final IconData icon;

  const _StatBadge({
    required this.label,
    required this.value,
    required this.color,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12, color: color),
          const SizedBox(width: 4),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                label,
                style: GoogleFonts.inter(
                  color: color.withValues(alpha: 0.7),
                  fontSize: 8,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 0.5,
                ),
              ),
              Text(
                value,
                style: GoogleFonts.orbitron(
                  color: color,
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}