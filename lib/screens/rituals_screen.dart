import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';

import '../providers/ritual_provider.dart';
import '../theme/app_colors.dart';
import '../widgets/add_ritual_sheet.dart';
import '../widgets/ritual_card.dart';
import '../widgets/bounce_button.dart';

class RitualsScreen extends StatelessWidget {
  const RitualsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final ritualP = context.watch<RitualProvider>();
    final rituals = ritualP.allRituals;

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: CustomScrollView(
        physics: const BouncingScrollPhysics(),
        slivers: [
          // Header stats
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
              child: _RitualHeader(ritualP: ritualP),
            ),
          ),

          // Daily progress ring
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
              child: _DailyProgressBanner(ritualP: ritualP),
            ),
          ),

          // Section label
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 28, 20, 12),
              child: Row(
                children: [
                  Container(
                    width: 3,
                    height: 18,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [context.colors.accentCyan, context.colors.auraViolet],
                      ),
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Text(
                    'DAILY RITUALS',
                    style: GoogleFonts.orbitron(
                      color: context.colors.textPrimary,
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 2,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 8, vertical: 2),
                    decoration: BoxDecoration(
                      color: context.colors.accentCyan.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      '${ritualP.completedTodayCount}/${ritualP.totalRituals}',
                      style: GoogleFonts.orbitron(
                        color: context.colors.accentCyan,
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Rituals list
          if (rituals.isEmpty)
            SliverToBoxAdapter(child: _EmptyRitualsState())
          else
            SliverList(
              delegate: SliverChildBuilderDelegate(
                (context, index) => Padding(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 20, vertical: 5),
                  child: RitualCard(ritual: rituals[index]),
                ),
                childCount: rituals.length,
              ),
            ),

          const SliverToBoxAdapter(child: SizedBox(height: 120)),
        ],
      ),
      floatingActionButton: _AddRitualFAB(),
    );
  }
}

class _RitualHeader extends StatelessWidget {
  final RitualProvider ritualP;
  const _RitualHeader({required this.ritualP});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: isDark 
    ? const [Color(0xFF1E293B), Color(0xFF141D2E)] // Dark Mode
    : const [Colors.white, Color(0xFFF3F4F6)],     // Light Mode
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: context.colors.borderColor.withValues(alpha: 0.5)),
        boxShadow: context.colors.isDark ? [] : [
          BoxShadow(
            color: context.colors.accentCyan.withValues(alpha: 0.08),
            blurRadius: 20,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Discipline Engine',
                  style: GoogleFonts.orbitron(
                    color: context.colors.accentCyan,
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 1.5,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Build Your Identity',
                  style: GoogleFonts.inter(
                    color: context.colors.textPrimary,
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Repeated actions compound into power.',
                  style: GoogleFonts.inter(
                    color: context.colors.textMuted,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 16),
          Column(
            children: [
              _SmallStat(
                value: '${ritualP.bestStreak}d',
                label: 'Best Streak',
                color: context.colors.accentOrange,
              ),
              const SizedBox(height: 8),
              _SmallStat(
                value: '${(ritualP.weeklyConsistency * 100).toInt()}%',
                label: '7-Day Rate',
                color: context.colors.accentEmerald,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _SmallStat extends StatelessWidget {
  final String value;
  final String label;
  final Color color;

  const _SmallStat({
    required this.value,
    required this.label,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: color.withValues(alpha: 0.25)),
      ),
      child: Column(
        children: [
          Text(
            value,
            style: GoogleFonts.orbitron(
              color: color,
              fontSize: 14,
              fontWeight: FontWeight.w800,
            ),
          ),
          Text(
            label,
            style: GoogleFonts.inter(
              color: context.colors.textMuted,
              fontSize: 9,
            ),
          ),
        ],
      ),
    );
  }
}

class _DailyProgressBanner extends StatelessWidget {
  final RitualProvider ritualP;
  const _DailyProgressBanner({required this.ritualP});

  @override
  Widget build(BuildContext context) {
    final rate = ritualP.todayCompletionRate;
    final completed = ritualP.completedTodayCount;
    final total = ritualP.totalRituals;

    String statusText;
    IconData statusIcon;
    Color statusColor;
    if (total == 0) {
      statusText = 'No rituals added yet';
      statusIcon = Icons.info_outline_rounded;
      statusColor = context.colors.textMuted;
    } else if (rate == 1.0) {
      statusText = 'All rituals complete!';
      statusIcon = Icons.workspace_premium_rounded;
      statusColor = context.colors.accentGold;
    } else if (rate >= 0.7) {
      statusText = 'Strong day - keep going';
      statusIcon = Icons.verified_rounded;
      statusColor = context.colors.accentEmerald;
    } else if (rate >= 0.4) {
      statusText = 'Progress building...';
      statusIcon = Icons.bolt_rounded;
      statusColor = context.colors.accentCyan;
    } else {
      statusText = 'Begin your ritual chain';
      statusIcon = Icons.track_changes_rounded;
      statusColor = context.colors.auraViolet;
    }

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: context.colors.bgCard,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: context.colors.borderColor),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Today\'s Completion',
                style: GoogleFonts.inter(
                  color: context.colors.textMuted,
                  fontSize: 12,
                ),
              ),
              Text(
                '$completed / $total',
                style: GoogleFonts.orbitron(
                  color: context.colors.accentCyan,
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: Stack(
              children: [
                Container(height: 8, color: context.colors.bgCardElevated),
                FractionallySizedBox(
                  widthFactor: total > 0 ? rate : 0,
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 400),
                    height: 8,
                    decoration: BoxDecoration(
                      gradient: context.colors.cyanGradient,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(statusIcon, size: 14, color: statusColor),
              const SizedBox(width: 6),
              Text(
                statusText,
                style: GoogleFonts.inter(
                  color: statusColor,
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _EmptyRitualsState extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
      padding: const EdgeInsets.all(32),
      decoration: BoxDecoration(
        color: context.colors.bgCard,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: context.colors.borderColor),
      ),
      child: Column(
        children: [
          Icon(
            Icons.repeat_rounded,
            size: 48,
            color: context.colors.textMuted,
          ),
          const SizedBox(height: 16),
          Text(
            'No rituals yet',
            style: GoogleFonts.orbitron(
              color: context.colors.textSecondary,
              fontSize: 16,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Build your daily discipline system by adding rituals.',
            style: GoogleFonts.inter(
              color: context.colors.textMuted,
              fontSize: 13,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}

class _AddRitualFAB extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return BounceButton(
      onTap: () {
        showModalBottomSheet(
          context: context,
          isScrollControlled: true,
          useSafeArea: true,
          useRootNavigator: true,
          backgroundColor: Colors.transparent,
          barrierColor: Colors.black54,
          builder: (_) => const AddRitualSheet(),
        );
      },
      child: Container(
        width: 58,
        height: 58,
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF22D3EE), Color(0xFF0891B2)],
          ),
          borderRadius: BorderRadius.circular(18),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF22D3EE).withValues(alpha: 0.4),
              blurRadius: 20,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: const Icon(Icons.add_rounded, color: Colors.white, size: 28),
      ),
    );
  }
}