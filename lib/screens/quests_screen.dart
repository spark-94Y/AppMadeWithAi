import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';

import '../providers/quest_provider.dart';
import '../theme/app_colors.dart';
import '../widgets/quest_card.dart';
import '../widgets/add_quest_sheet.dart';
import '../widgets/xp_progress_bar.dart';
import '../widgets/bounce_button.dart';

class QuestsScreen extends StatelessWidget {
  const QuestsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final questP = context.watch<QuestProvider>();
    final activeQuests = questP.activeQuests;

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: CustomScrollView(
        physics: const BouncingScrollPhysics(),
        slivers: [
          // XP Progress Banner
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
              child: _QuestHeader(questP: questP),
            ),
          ),

          // XP Bar
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
              child: XPProgressBar(
                currentXP: questP.xpInCurrentLevel,
                maxXP: questP.xpForNextLevel,
                level: questP.currentLevel,
              ),
            ),
          ),

          // Stats Row
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
              child: _QuestStatsRow(questP: questP),
            ),
          ),

          // Active Quests Section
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
                        colors: [context.colors.auraViolet, context.colors.auraDeep],
                      ),
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Text(
                    'ACTIVE QUESTS',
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
                      color: context.colors.auraViolet.withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      '${activeQuests.length}',
                      style: GoogleFonts.orbitron(
                        color: context.colors.auraNeon,
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Active quests list
          if (activeQuests.isEmpty)
            SliverToBoxAdapter(
              child: _EmptyQuestsState(),
            )
          else
            SliverList(
              delegate: SliverChildBuilderDelegate(
                (context, index) => Padding(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 20, vertical: 5),
                  child: QuestCard(quest: activeQuests[index]),
                ),
                childCount: activeQuests.length,
              ),
            ),


          const SliverToBoxAdapter(child: SizedBox(height: 120)),
        ],
      ),
      floatingActionButton: _AddQuestFAB(),
    );
  }
}

class _QuestHeader extends StatelessWidget {
  final QuestProvider questP;
  const _QuestHeader({required this.questP});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: context.colors.isDark
              ? const [Color(0xFF1E293B), Color(0xFF0F172A)]
              : const [Colors.white, Color(0xFFF3F4F6)],
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: context.colors.borderColor),
        boxShadow: context.colors.isDark ? [] : [
          BoxShadow(
            color: context.colors.auraViolet.withValues(alpha: 0.1),
            blurRadius: 24,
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
                  'Level ${questP.currentLevel}',
                  style: GoogleFonts.orbitron(
                    color: context.colors.auraViolet,
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 1.5,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  _getLevelTitle(questP.currentLevel),
                  style: GoogleFonts.inter(
                    color: context.colors.textPrimary,
                    fontSize: 22,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '${questP.totalXP} total XP earned',
                  style: GoogleFonts.inter(
                    color: context.colors.textSecondary,
                    fontSize: 11,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
          Container(
            width: 58,
            height: 58,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: context.colors.auraGradient,
              boxShadow: [
                BoxShadow(
                  color: context.colors.auraViolet.withValues(alpha: 0.4),
                  blurRadius: 16,
                  spreadRadius: 1,
                ),
              ],
            ),
            child: Center(
              child: Text(
                '${questP.currentLevel}',
                style: GoogleFonts.orbitron(
                  color: Colors.white,
                  fontSize: 20,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _getLevelTitle(int level) {
    if (level <= 2) return 'Novice';
    if (level <= 5) return 'Initiate';
    if (level <= 10) return 'Aspirant';
    if (level <= 15) return 'Adept';
    if (level <= 20) return 'Specialist';
    if (level <= 30) return 'Elite';
    if (level <= 50) return 'Master';
    return 'Transcendent';
  }
}

class _QuestStatsRow extends StatelessWidget {
  final QuestProvider questP;
  const _QuestStatsRow({required this.questP});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _MiniStat(
            label: 'This Week',
            value: '${questP.completedThisWeek}',
            icon: Icons.calendar_today_rounded,
            color: context.colors.accentCyan,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _MiniStat(
            label: 'Streak',
            value: '${questP.currentQuestStreak}d',
            icon: Icons.local_fire_department_rounded,
            color: context.colors.accentOrange,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _MiniStat(
            label: 'Rate',
            value: '${(questP.completionRate * 100).toInt()}%',
            icon: Icons.track_changes_rounded,
            color: context.colors.accentEmerald,
          ),
        ),
      ],
    );
  }
}

class _MiniStat extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final Color color;

  const _MiniStat({
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 12),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: color.withValues(alpha: 0.2)),
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 18),
          const SizedBox(height: 6),
          Text(
            value,
            style: GoogleFonts.orbitron(
              color: color,
              fontSize: 16,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: GoogleFonts.inter(
              color: context.colors.textMuted,
              fontSize: 10,
            ),
          ),
        ],
      ),
    );
  }
}

class _EmptyQuestsState extends StatelessWidget {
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
            Icons.task_alt_rounded,
            size: 48,
            color: context.colors.auraViolet,
          ),
          const SizedBox(height: 16),
          Text(
            'No active quests',
            style: GoogleFonts.orbitron(
              color: context.colors.textSecondary,
              fontSize: 16,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Add a quest to begin your progression journey.',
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

class _AddQuestFAB extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return BounceButton(
      onTap: () {
        showModalBottomSheet(
          context: context,
          isScrollControlled: true,
          backgroundColor: Colors.transparent,
          barrierColor: Colors.black54,
          useRootNavigator: true,
          builder: (_) => const AddQuestSheet(),
        );
      },
      child: Container(
        width: 58,
        height: 58,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [context.colors.auraViolet, context.colors.auraDeep],
          ),
          borderRadius: BorderRadius.circular(18),
          boxShadow: [
            BoxShadow(
              color: context.colors.auraViolet.withValues(alpha: 0.5),
              blurRadius: 20,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Icon(Icons.add_rounded, color: Colors.white, size: 28),
      ),
    );
  }
}
