import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';

import '../providers/log_provider.dart';
import '../models/log_model.dart';
import '../theme/app_colors.dart';

class LogScreen extends StatefulWidget {
  const LogScreen({super.key});

  @override
  State<LogScreen> createState() => _LogScreenState();
}

class _LogScreenState extends State<LogScreen> {
  final Map<String, bool> _ritualExpandedByDate = {};
  final Map<String, bool> _questExpandedByDate = {};
  final Set<String> _toggleLocks = <String>{};

  void _toggleSectionWithLock({
    required String lockKey,
    required VoidCallback onToggle,
  }) {
    if (_toggleLocks.contains(lockKey)) return;
    _toggleLocks.add(lockKey);
    onToggle();
    Future.delayed(const Duration(milliseconds: 260), () {
      if (!mounted) return;
      _toggleLocks.remove(lockKey);
    });
  }

  @override
  Widget build(BuildContext context) {
    final totalEntries = context.select<LogProvider, int>((p) => p.entries.length);
    final totalXP = context.select<LogProvider, int>((p) => p.totalXPGained);
    final weekEntries = context.select<LogProvider, int>((p) => p.thisWeekEntries.length);
    final grouped = context.select<LogProvider, Map<String, DailyLogSections>>(
      (p) => p.groupedTimelineByDate,
    );
    final sortedKeys = grouped.keys.toList()..sort((a, b) => b.compareTo(a));

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: ListView.builder(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.only(bottom: 100),
        itemCount: totalEntries == 0 ? 2 : sortedKeys.length + 1,
        itemBuilder: (context, index) {
          if (index == 0) {
            return Padding(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
              child: _LogHeader(
                totalEntries: totalEntries,
                totalXP: totalXP,
                weekEntries: weekEntries,
              ),
            );
          }

          if (totalEntries == 0) {
            return _EmptyLogState();
          }

          final dateKey = sortedKeys[index - 1];
          final sections = grouped[dateKey]!;
          final ritualExpanded = _ritualExpandedByDate[dateKey] ?? false;
          final questExpanded = _questExpandedByDate[dateKey] ?? false;

          return Padding(
            padding: const EdgeInsets.fromLTRB(20, 18, 20, 0),
            child: _DateTimelineCard(
              dateKey: dateKey,
              sections: sections,
              ritualExpanded: ritualExpanded,
              questExpanded: questExpanded,
              onRitualToggle: () {
                _toggleSectionWithLock(
                  lockKey: '${dateKey}_rituals',
                  onToggle: () {
                    setState(() {
                      _ritualExpandedByDate[dateKey] = !ritualExpanded;
                    });
                  },
                );
              },
              onQuestToggle: () {
                _toggleSectionWithLock(
                  lockKey: '${dateKey}_quests',
                  onToggle: () {
                    setState(() {
                      _questExpandedByDate[dateKey] = !questExpanded;
                    });
                  },
                );
              },
            ),
          );
        },
      ),
    );
  }
}

class _LogHeader extends StatelessWidget {
  final int totalEntries;
  final int totalXP;
  final int weekEntries;
  const _LogHeader({
    required this.totalEntries,
    required this.totalXP,
    required this.weekEntries,
  });

  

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
    ? [const Color(0xFF1E293B), const Color(0xFF0F172A)]
    : [Colors.white, const Color(0xFFF3F4F6)],
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: context.colors.borderColor),
        boxShadow: context.colors.isDark ? [] : [
          BoxShadow(
            color: context.colors.auraViolet.withValues(alpha: 0.06),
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
                  'Activity Log',
                  style: GoogleFonts.orbitron(
                    color: context.colors.accentGold,
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 1.5,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Your Progress History',
                  style: GoogleFonts.inter(
                    color: context.colors.textPrimary,
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '$totalEntries total entries',
                  style: GoogleFonts.inter(
                    color: context.colors.textMuted,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
          Column(
            children: [
              _LogMiniStat(
                value: '$totalXP',
                label: 'Total XP',
                color: context.colors.accentGold,
              ),
              const SizedBox(height: 8),
              _LogMiniStat(
                value: '$weekEntries',
                label: 'This Week',
                color: context.colors.accentCyan,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _LogMiniStat extends StatelessWidget {
  final String value;
  final String label;
  final Color color;

  const _LogMiniStat(
      {required this.value, required this.label, required this.color});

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

class _DateHeader extends StatelessWidget {
  final String dateKey;
  const _DateHeader({required this.dateKey});

  @override
  Widget build(BuildContext context) {
    final parts = dateKey.split('-');
    final date = DateTime(
        int.parse(parts[0]), int.parse(parts[1]), int.parse(parts[2]));
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final yesterday = today.subtract(const Duration(days: 1));

    String label;
    if (date == today) {
      label = 'Today';
    } else if (date == yesterday) {
      label = 'Yesterday';
    } else {
      label = DateFormat('EEEE, d MMM').format(date);
    }

    return Row(
      children: [
        Container(
          width: 3, height: 14,
          decoration: BoxDecoration(
            color: context.colors.accentGold,
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        const SizedBox(width: 8),
        Text(
          label,
          style: GoogleFonts.orbitron(
            color: context.colors.textSecondary,
            fontSize: 11,
            fontWeight: FontWeight.w600,
            letterSpacing: 1.5,
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Container(
            height: 1,
            color: context.colors.borderColor,
          ),
        ),
      ],
    );
  }
}

class _DateTimelineCard extends StatelessWidget {
  final String dateKey;
  final DailyLogSections sections;
  final bool ritualExpanded;
  final bool questExpanded;
  final VoidCallback onRitualToggle;
  final VoidCallback onQuestToggle;

  const _DateTimelineCard({
    required this.dateKey,
    required this.sections,
    required this.ritualExpanded,
    required this.questExpanded,
    required this.onRitualToggle,
    required this.onQuestToggle,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: _DateHeader(dateKey: dateKey),
        ),
        Padding(
          padding: const EdgeInsets.only(left: 8),
          child: Column(
            children: [
              if (sections.hasRituals)
                _LogSectionTile(
                  title: 'Rituals',
                  entries: sections.rituals,
                  isExpanded: ritualExpanded,
                  onToggle: onRitualToggle,
                  accent: context.colors.accentCyan,
                ),
              if (sections.hasRituals && sections.hasQuests)
                const SizedBox(height: 8),
              if (sections.hasQuests)
                _LogSectionTile(
                  title: 'Quests',
                  entries: sections.quests,
                  isExpanded: questExpanded,
                  onToggle: onQuestToggle,
                  accent: context.colors.auraViolet,
                ),
            ],
          ),
        ),
      ],
    );
  }
}

class _LogSectionTile extends StatelessWidget {
  final String title;
  final List<LogEntry> entries;
  final bool isExpanded;
  final VoidCallback onToggle;
  final Color accent;

  const _LogSectionTile({
    required this.title,
    required this.entries,
    required this.isExpanded,
    required this.onToggle,
    required this.accent,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: context.colors.bgCard.withValues(alpha: 0.45),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: context.colors.borderColor),
      ),
      child: Column(
        children: [
          InkWell(
            borderRadius: BorderRadius.circular(14),
            onTap: onToggle,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              child: Row(
                children: [
                  Container(
                    width: 8,
                    height: 8,
                    decoration: BoxDecoration(
                      color: accent,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    title,
                    style: GoogleFonts.orbitron(
                      color: context.colors.textSecondary,
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 1.1,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    '${entries.length}',
                    style: GoogleFonts.inter(
                      color: context.colors.textMuted,
                      fontSize: 11,
                    ),
                  ),
                  const Spacer(),
                  AnimatedRotation(
                    duration: const Duration(milliseconds: 220),
                    turns: isExpanded ? 0.5 : 0,
                    curve: Curves.easeOutCubic,
                    child: Icon(Icons.keyboard_arrow_down_rounded, color: accent),
                  ),
                ],
              ),
            ),
          ),
          AnimatedSize(
            duration: const Duration(milliseconds: 250),
            curve: Curves.easeInOutCubic,
            alignment: Alignment.topCenter,
            child: isExpanded
                ? Padding(
                    padding: const EdgeInsets.fromLTRB(10, 0, 10, 10),
                    child: ListView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: entries.length,
                      itemBuilder: (context, index) {
                        return Padding(
                          padding: const EdgeInsets.only(top: 6),
                          child: _LogEntryCard(entry: entries[index]),
                        );
                      },
                    ),
                  )
                : const SizedBox.shrink(),
          ),
        ],
      ),
    );
  }
}

class _LogEntryCard extends StatelessWidget {
  final LogEntry entry;
  const _LogEntryCard({required this.entry});

  String _extractStreakText() {
    final sub = entry.subtitle;
    if (sub == null || sub.isEmpty) return 'No streak';
    final match = RegExp(r'(\d+\s*day streak)', caseSensitive: false).firstMatch(sub);
    if (match != null) return match.group(1)!;
    return 'No streak';
  }

  Color _getColor(BuildContext context) {
    switch (entry.type) {
      case LogEntryType.questCompleted:
        return context.colors.auraViolet;
      case LogEntryType.ritualCompleted:
        return context.colors.accentCyan;
      case LogEntryType.streakAchieved:
        return context.colors.accentOrange;
      case LogEntryType.levelUp:
        return context.colors.accentGold;
      case LogEntryType.afUpdate:
        return context.colors.auraNeon;
    }
  }

  IconData _getIconData() {
    switch (entry.type) {
      case LogEntryType.questCompleted:
        return Icons.task_alt_rounded;
      case LogEntryType.ritualCompleted:
        return Icons.repeat_rounded;
      case LogEntryType.streakAchieved:
        return Icons.local_fire_department_rounded;
      case LogEntryType.levelUp:
        return Icons.trending_up_rounded;
      case LogEntryType.afUpdate:
        return Icons.auto_awesome_rounded;
    }
  }

  @override
  Widget build(BuildContext context) {
    final color = _getColor(context);
    final time = DateFormat('HH:mm').format(entry.timestamp);
    final streakText = _extractStreakText();

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: context.colors.bgCard,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: context.colors.borderColor),
      ),
      child: Row(
        children: [
          // Type icon
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: color.withValues(alpha: 0.3)),
            ),
            child: Center(
              child: Icon(
                _getIconData(),
                size: 20,
                color: color,
              ),
            ),
          ),
          const SizedBox(width: 12),

          // Info
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  entry.title,
                  style: GoogleFonts.inter(
                    color: context.colors.textPrimary,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  streakText,
                  style: GoogleFonts.inter(
                    color: context.colors.textMuted,
                    fontSize: 11,
                  ),
                ),
              ],
            ),
          ),

          // Time + XP
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              if (entry.xpGained != null && entry.xpGained! > 0)
                Text(
                  '+${entry.xpGained} XP',
                  style: GoogleFonts.orbitron(
                    color: context.colors.accentGold,
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              const SizedBox(height: 2),
              Text(
                time,
                style: GoogleFonts.inter(
                  color: context.colors.textDim,
                  fontSize: 10,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _EmptyLogState extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 40),
      padding: const EdgeInsets.all(32),
      decoration: BoxDecoration(
        color: context.colors.bgCard,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: context.colors.borderColor),
      ),
      child: Column(
        children: [
          Icon(
            Icons.history_rounded,
            size: 48,
            color: context.colors.textMuted,
          ),
          const SizedBox(height: 16),
          Text(
            'No history yet',
            style: GoogleFonts.orbitron(
              color: context.colors.textSecondary,
              fontSize: 16,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Complete quests and rituals to start building your activity history.',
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
