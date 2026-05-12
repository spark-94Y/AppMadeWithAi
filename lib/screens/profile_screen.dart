import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:fl_chart/fl_chart.dart';
import '../providers/auth_provider.dart';
import '../providers/vitality_provider.dart';
import '../providers/log_provider.dart';
import '../providers/quest_provider.dart';
import '../providers/ritual_provider.dart';
import '../models/log_model.dart';
import '../theme/app_colors.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final authP = context.watch<AuthProvider>();
    final user = authP.currentUser;
    final vitalityP = context.watch<VitalityProvider>();
    final logP = context.watch<LogProvider>();
    final questP = context.watch<QuestProvider>();
    final ritualP = context.watch<RitualProvider>();

    if (user == null) return const SizedBox.shrink();

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: CustomScrollView(
        physics: const BouncingScrollPhysics(),
        slivers: [
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                children: [
                  const SizedBox(height: 20),
                  // Avatar / Icon
                  Container(
                    width: 100,
                    height: 100,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: context.colors.auraGradient,
                      boxShadow: [
                        BoxShadow(
                          color: context.colors.auraViolet.withValues(alpha: 0.5),
                          blurRadius: 20,
                          offset: const Offset(0, 8),
                        ),
                      ],
                    ),
                    child: const Center(
                      child: Icon(
                        Icons.account_circle_rounded,
                        size: 64,
                        color: Colors.white,
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    user.username.toUpperCase(),
                    style: GoogleFonts.orbitron(
                      color: context.colors.textPrimary,
                      fontSize: 24,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 2,
                    ),
                  ),
                  Text(
                    'Recruit since ${DateFormat('MMM yyyy').format(user.createdAt)}',
                    style: GoogleFonts.inter(
                      color: context.colors.textMuted,
                      fontSize: 12,
                    ),
                  ),
                  const SizedBox(height: 4),
                  // Identity Section (Human Title)
                  Text(
                    _getHabitIdentity(logP),
                    style: GoogleFonts.orbitron(
                      color: context.colors.auraNeon,
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 1.5,
                    ),
                  ),
                  const SizedBox(height: 32),

                  // Real-Life Insight Dashboard
                  _SectionHeader(title: 'HABIT INTEGRITY'),
                  const SizedBox(height: 16),
                  _HabitIntegrityChart(logP: logP, questP: questP, ritualP: ritualP),
                  const SizedBox(height: 32),

                  _SectionHeader(title: 'WELL-BEING & FOCUS'),
                  const SizedBox(height: 16),
                  _VitalityInsightMetrics(vitalityP: vitalityP, logP: logP),
                  const SizedBox(height: 32),

                  const SizedBox(height: 40),

                  // Actions Section
                  _SectionHeader(title: 'ACCOUNT SETTINGS'),
                  const SizedBox(height: 12),
                  _ActionTile(
                    icon: Icons.edit_outlined,
                    label: 'Edit Username',
                    onTap: () => _showEditUsername(context),
                  ),
                  _ActionTile(
                    icon: Icons.password_outlined,
                    label: 'Change Password',
                    onTap: () => _showChangePassword(context),
                  ),
                  const SizedBox(height: 24),
                  
                  _SectionHeader(title: 'SESSION'),
                  const SizedBox(height: 12),
                  _ActionTile(
                    icon: Icons.logout_rounded,
                    label: 'Logout',
                    isDestructive: true,
                    onTap: () {
                      HapticFeedback.mediumImpact();
                      authP.logout();
                    },
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _getHabitIdentity(LogProvider logP) {
    final ritualCount = logP.entries.where((e) => e.type == LogEntryType.ritualCompleted).length;
    final questCount = logP.entries.where((e) => e.type == LogEntryType.questCompleted).length;
    
    if (ritualCount > questCount * 2) return 'ZEN PRACTITIONER';
    if (questCount > ritualCount * 2) return 'GOAL ARCHITECT';
    if (ritualCount > 50 && questCount > 50) return 'MASTER OF BALANCE';
    return 'DEDICATED EXPLORER';
  }

  void _showEditUsername(BuildContext context) {
     final authP = context.read<AuthProvider>();
     final ctrl = TextEditingController(text: authP.currentUser?.username);
     
     showDialog(
       context: context,
       builder: (ctx) => AlertDialog(
         backgroundColor: context.colors.bgCard,
         title: Text('Edit Username', style: GoogleFonts.orbitron(color: context.colors.textPrimary, fontSize: 16)),
         content: TextField(
           controller: ctrl,
           style: TextStyle(color: context.colors.textPrimary),
           decoration: InputDecoration(
             hintText: 'New Username',
             hintStyle: TextStyle(color: context.colors.textDim),
           ),
         ),
         actions: [
           TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
           TextButton(
             onPressed: () async {
               final error = await authP.updateUsername(ctrl.text);
               if (error == null) {
                  Navigator.pop(ctx);
               } else {
                  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(error)));
               }
             },
             child: const Text('Save'),
           ),
         ],
       ),
     );
  }

  void _showChangePassword(BuildContext context) {
     final authP = context.read<AuthProvider>();
     final oldCtrl = TextEditingController();
     final newCtrl = TextEditingController();
     bool obscureOld = true;
     bool obscureNew = true;
     
     showDialog(
       context: context,
       builder: (ctx) => StatefulBuilder(
         builder: (context, setDialogState) => AlertDialog(
           backgroundColor: context.colors.bgCard,
           title: Text('Change Password', style: GoogleFonts.orbitron(color: context.colors.textPrimary, fontSize: 16)),
           content: Column(
             mainAxisSize: MainAxisSize.min,
             children: [
               TextField(
                controller: oldCtrl, 
                obscureText: obscureOld, 
                style: TextStyle(color: context.colors.textPrimary), 
                decoration: InputDecoration(
                  hintText: 'Old Password',
                  hintStyle: TextStyle(color: context.colors.textDim),
                  suffixIcon: IconButton(
                    icon: Icon(obscureOld ? Icons.visibility_off_rounded : Icons.visibility_rounded, color: context.colors.textDim, size: 18),
                    onPressed: () => setDialogState(() => obscureOld = !obscureOld),
                  ),
                ),
               ),
               const SizedBox(height: 12),
               TextField(
                controller: newCtrl, 
                obscureText: obscureNew, 
                style: TextStyle(color: context.colors.textPrimary), 
                decoration: InputDecoration(
                  hintText: 'New Password',
                  hintStyle: TextStyle(color: context.colors.textDim),
                  suffixIcon: IconButton(
                    icon: Icon(obscureNew ? Icons.visibility_off_rounded : Icons.visibility_rounded, color: context.colors.textDim, size: 18),
                    onPressed: () => setDialogState(() => obscureNew = !obscureNew),
                  ),
                ),
               ),
             ],
           ),
           actions: [
             TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
             TextButton(
               onPressed: () async {
                 final error = await authP.updatePassword(oldCtrl.text, newCtrl.text);
                 if (error == null) {
                    Navigator.pop(ctx);
                    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Password updated")));
                 } else {
                    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(error)));
                 }
               },
               child: const Text('Update'),
             ),
           ],
         ),
       ),
     );
  }
}

class _DailyCompletionData {
  final DateTime date;
  final int questCompleted;
  final int questTotal;
  final int ritualCompleted;
  final int ritualTotal;

  const _DailyCompletionData({
    required this.date,
    required this.questCompleted,
    required this.questTotal,
    required this.ritualCompleted,
    required this.ritualTotal,
  });

  double get questRate => questTotal == 0 ? 0 : (questCompleted / questTotal).clamp(0, 1);
  double get ritualRate => ritualTotal == 0 ? 0 : (ritualCompleted / ritualTotal).clamp(0, 1);
}

class _HabitIntegrityChart extends StatefulWidget {
  final LogProvider logP;
  final QuestProvider questP;
  final RitualProvider ritualP;

  const _HabitIntegrityChart({
    required this.logP,
    required this.questP,
    required this.ritualP,
  });

  @override
  State<_HabitIntegrityChart> createState() => _HabitIntegrityChartState();
}

class _HabitIntegrityChartState extends State<_HabitIntegrityChart> {
  int _selectedIndex = 6;

  String _dateKey(DateTime date) =>
      '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';

  List<_DailyCompletionData> _buildWeekData() {
    final grouped = widget.logP.groupedByDate;
    final now = DateTime.now();

    return List.generate(7, (index) {
      final date = DateTime(now.year, now.month, now.day).subtract(Duration(days: 6 - index));
      final endOfDay = date.add(const Duration(days: 1));
      final key = _dateKey(date);
      final logs = grouped[key] ?? const <LogEntry>[];

      final questCompleted = logs.where((e) => e.type == LogEntryType.questCompleted).length;
      final ritualCompleted = logs.where((e) => e.type == LogEntryType.ritualCompleted).length;

      final questTotal = widget.questP.allQuests.where((q) => q.createdAt.isBefore(endOfDay)).length;
      final ritualTotal = widget.ritualP.allRituals.where((r) => r.createdAt.isBefore(endOfDay)).length;

      return _DailyCompletionData(
        date: date,
        questCompleted: questCompleted,
        questTotal: questTotal,
        ritualCompleted: ritualCompleted,
        ritualTotal: ritualTotal,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final isDark = context.colors.isDark;
    final weekData = _buildWeekData();
    if (_selectedIndex >= weekData.length) {
      _selectedIndex = weekData.length - 1;
    }
    final selected = weekData[_selectedIndex];

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: context.colors.bgCard,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: context.colors.borderColor.withValues(alpha: isDark ? 1.0 : 0.65),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Daily Completion Analytics',
            style: GoogleFonts.inter(
              color: context.colors.textPrimary,
              fontSize: 14,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'Tap bars to inspect Quests/Rituals completed out of total.',
            style: GoogleFonts.inter(
              color: context.colors.textMuted,
              fontSize: 11,
            ),
          ),
          const SizedBox(height: 16),
          SizedBox(
            height: 190,
            child: BarChart(
              BarChartData(
                minY: 0,
                maxY: 1.0,
                alignment: BarChartAlignment.spaceAround,
                gridData: FlGridData(
                  show: true,
                  horizontalInterval: 0.25,
                  drawVerticalLine: false,
                  getDrawingHorizontalLine: (_) => FlLine(
                    color: context.colors.borderColor.withValues(alpha: isDark ? 0.45 : 0.22),
                    strokeWidth: 1,
                  ),
                ),
                borderData: FlBorderData(show: false),
                titlesData: FlTitlesData(
                  topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  leftTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 34,
                      interval: 0.25,
                      getTitlesWidget: (value, _) => Text(
                        '${(value * 100).toInt()}%',
                        style: GoogleFonts.inter(
                          color: context.colors.textDim,
                          fontSize: 9,
                        ),
                      ),
                    ),
                  ),
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      getTitlesWidget: (value, _) {
                        final index = value.toInt();
                        if (index < 0 || index >= weekData.length) {
                          return const SizedBox.shrink();
                        }
                        final isSelected = index == _selectedIndex;
                        return Padding(
                          padding: const EdgeInsets.only(top: 6),
                          child: Text(
                            DateFormat('E').format(weekData[index].date).substring(0, 1),
                            style: GoogleFonts.inter(
                              color: isSelected ? context.colors.textPrimary : context.colors.textMuted,
                              fontSize: 10,
                              fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ),
                barGroups: List.generate(weekData.length, (index) {
                  final day = weekData[index];
                  final isSelected = index == _selectedIndex;
                  return BarChartGroupData(
                    x: index,
                    barsSpace: 5,
                    barRods: [
                      BarChartRodData(
                        toY: day.questRate,
                        width: 10,
                        borderRadius: BorderRadius.circular(4),
                        color: isSelected
                            ? context.colors.auraViolet
                            : context.colors.auraViolet.withValues(alpha: 0.7),
                      ),
                      BarChartRodData(
                        toY: day.ritualRate,
                        width: 10,
                        borderRadius: BorderRadius.circular(4),
                        color: isSelected
                            ? context.colors.accentCyan
                            : context.colors.accentCyan.withValues(alpha: 0.7),
                      ),
                    ],
                  );
                }),
                barTouchData: BarTouchData(
                  enabled: true,
                  handleBuiltInTouches: true,
                  touchCallback: (event, response) {
                    final spot = response?.spot;
                    if (!event.isInterestedForInteractions || spot == null) return;
                    setState(() {
                      _selectedIndex = spot.touchedBarGroupIndex;
                    });
                  },
                  touchTooltipData: BarTouchTooltipData(
                    tooltipBgColor: isDark
                        ? context.colors.bgSecondary
                        : context.colors.bgCard,
                    fitInsideHorizontally: true,
                    fitInsideVertically: true,
                    getTooltipItem: (group, groupIndex, rod, rodIndex) {
                      final day = weekData[groupIndex];
                      final isQuestRod = rodIndex == 0;
                      final completed = isQuestRod ? day.questCompleted : day.ritualCompleted;
                      final total = isQuestRod ? day.questTotal : day.ritualTotal;
                      final title = isQuestRod ? 'Quests' : 'Rituals';
                      return BarTooltipItem(
                        '${DateFormat('EEE').format(day.date)}\n$title: $completed/$total',
                        GoogleFonts.inter(
                          color: context.colors.textPrimary,
                          fontWeight: FontWeight.w600,
                          fontSize: 11,
                        ),
                      );
                    },
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 14),
          Wrap(
            spacing: 14,
            runSpacing: 8,
            children: [
              _LegendDot(color: context.colors.auraViolet, label: 'Quests'),
              _LegendDot(color: context.colors.accentCyan, label: 'Rituals'),
            ],
          ),
          const SizedBox(height: 14),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: context.colors.bgSecondary.withValues(alpha: isDark ? 1.0 : 0.72),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: context.colors.borderColor.withValues(alpha: isDark ? 1.0 : 0.65),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  DateFormat('EEEE, d MMM').format(selected.date),
                  style: GoogleFonts.inter(
                    color: context.colors.textSecondary,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'Quests: ${selected.questCompleted}/${selected.questTotal} completed',
                  style: GoogleFonts.inter(color: context.colors.textPrimary, fontSize: 12),
                ),
                Text(
                  'Rituals: ${selected.ritualCompleted}/${selected.ritualTotal} completed',
                  style: GoogleFonts.inter(color: context.colors.textPrimary, fontSize: 12),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _LegendDot extends StatelessWidget {
  final Color color;
  final String label;

  const _LegendDot({required this.color, required this.label});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 6),
        Text(
          label,
          style: GoogleFonts.inter(
            color: context.colors.textMuted,
            fontSize: 11,
          ),
        ),
      ],
    );
  }
}

class _VitalityInsightMetrics extends StatefulWidget {
  final VitalityProvider vitalityP;
  final LogProvider logP;
  const _VitalityInsightMetrics({required this.vitalityP, required this.logP});

  @override
  State<_VitalityInsightMetrics> createState() => _VitalityInsightMetricsState();
}

class _VitalityInsightMetricsState extends State<_VitalityInsightMetrics> {
  int _selectedStepsIndex = 6;
  int _selectedScreenIndex = 6;

  DateTime _parseDateKey(String key) {
    final parts = key.split('-');
    if (parts.length != 3) return DateTime.now();
    return DateTime(
      int.tryParse(parts[0]) ?? DateTime.now().year,
      int.tryParse(parts[1]) ?? DateTime.now().month,
      int.tryParse(parts[2]) ?? DateTime.now().day,
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = context.colors.isDark;
    final v = widget.vitalityP.data;
    final screenTime = v.screenTimeHours ?? 0;
    final steps = v.walkingSteps ?? 0;
    final weekly = widget.vitalityP.last7DayMetrics;
    final daysWithSteps = weekly.where((m) => m.hasStepsData).toList();
    final daysWithScreen = weekly.where((m) => m.hasScreenTimeData).toList();
    final avgSteps = daysWithSteps.isEmpty
        ? 0
        : (daysWithSteps.fold<int>(0, (sum, m) => sum + m.steps) / daysWithSteps.length).round();
    final avgScreen = daysWithScreen.isEmpty
        ? 0.0
        : daysWithScreen.fold<double>(0, (sum, m) => sum + m.screenTimeHours) / daysWithScreen.length;
    final maxSteps = weekly.fold<int>(1, (max, m) => m.steps > max ? m.steps : max);
    final maxScreen = weekly.fold<double>(1.0, (max, m) => m.screenTimeHours > max ? m.screenTimeHours : max);
    final lowScreenDays = daysWithScreen.where((m) => m.screenTimeHours <= 4.0).length;
    final screenDaysTotal = daysWithScreen.length;

    if (weekly.isEmpty) {
      return const SizedBox.shrink();
    }

    if (_selectedStepsIndex >= weekly.length) _selectedStepsIndex = weekly.length - 1;
    if (_selectedScreenIndex >= weekly.length) _selectedScreenIndex = weekly.length - 1;

    final selectedSteps = weekly[_selectedStepsIndex];
    final selectedScreen = weekly[_selectedScreenIndex];
    final selectedStepsDate = _parseDateKey(selectedSteps.dateKey);
    final selectedScreenDate = _parseDateKey(selectedScreen.dateKey);

    return Column(
      children: [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: context.colors.bgCard,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: context.colors.borderColor.withValues(alpha: isDark ? 1.0 : 0.65),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '7-Day Steps & Screen Time Analytics',
                style: GoogleFonts.orbitron(
                  color: context.colors.textPrimary,
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1,
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: _MiniMetric(
                      label: 'Avg Steps',
                      value: avgSteps.toString(),
                      color: context.colors.accentCyan,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _MiniMetric(
                      label: 'Avg Screen',
                      value: '${avgScreen.toStringAsFixed(1)}h',
                      color: context.colors.accentRose,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _MiniMetric(
                      label: 'Focus Days',
                      value: '$lowScreenDays/$screenDaysTotal',
                      color: context.colors.accentEmerald,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Text(
                'Steps',
                style: GoogleFonts.inter(color: context.colors.textMuted, fontSize: 11),
              ),
              const SizedBox(height: 8),
              SizedBox(
                height: 72,
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: List.generate(weekly.length, (index) {
                    final point = weekly[index];
                    final ratio = (point.steps / maxSteps).clamp(0.0, 1.0);
                    final isSelected = index == _selectedStepsIndex;
                    return Expanded(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 2),
                        child: GestureDetector(
                          behavior: HitTestBehavior.opaque,
                          onTap: () => setState(() => _selectedStepsIndex = index),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.end,
                            children: [
                              AnimatedContainer(
                                duration: const Duration(milliseconds: 250),
                                curve: Curves.easeOut,
                                height: 8 + (42 * ratio),
                                decoration: BoxDecoration(
                                  color: isSelected
                                      ? context.colors.accentCyan
                                      : context.colors.accentCyan.withValues(alpha: 0.65),
                                  borderRadius: BorderRadius.circular(4),
                                  boxShadow: isSelected
                                      ? [
                                          BoxShadow(
                                            color: context.colors.accentCyan.withValues(alpha: 0.35),
                                            blurRadius: 8,
                                          ),
                                        ]
                                      : null,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                DateFormat('E').format(DateTime.now().subtract(Duration(days: 6 - index))).substring(0, 1),
                                style: GoogleFonts.inter(
                                  color: isSelected ? context.colors.textPrimary : context.colors.textDim,
                                  fontSize: 9,
                                  fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  }),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Selected: ${DateFormat('EEE, d MMM').format(selectedStepsDate)} • ${selectedSteps.steps} steps',
                style: GoogleFonts.inter(
                  color: context.colors.textSecondary,
                  fontSize: 11,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                'Screen Time',
                style: GoogleFonts.inter(color: context.colors.textMuted, fontSize: 11),
              ),
              const SizedBox(height: 8),
              SizedBox(
                height: 72,
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: List.generate(weekly.length, (index) {
                    final point = weekly[index];
                    final ratio = maxScreen <= 0 ? 0.0 : (point.screenTimeHours / maxScreen).clamp(0.0, 1.0);
                    final isSelected = index == _selectedScreenIndex;
                    return Expanded(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 2),
                        child: GestureDetector(
                          behavior: HitTestBehavior.opaque,
                          onTap: () => setState(() => _selectedScreenIndex = index),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.end,
                            children: [
                              AnimatedContainer(
                                duration: const Duration(milliseconds: 250),
                                curve: Curves.easeOut,
                                height: 8 + (42 * ratio),
                                decoration: BoxDecoration(
                                  color: isSelected
                                      ? context.colors.accentRose
                                      : context.colors.accentRose.withValues(alpha: 0.65),
                                  borderRadius: BorderRadius.circular(4),
                                  boxShadow: isSelected
                                      ? [
                                          BoxShadow(
                                            color: context.colors.accentRose.withValues(alpha: 0.3),
                                            blurRadius: 8,
                                          ),
                                        ]
                                      : null,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                DateFormat('E').format(DateTime.now().subtract(Duration(days: 6 - index))).substring(0, 1),
                                style: GoogleFonts.inter(
                                  color: isSelected ? context.colors.textPrimary : context.colors.textDim,
                                  fontSize: 9,
                                  fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  }),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Selected: ${DateFormat('EEE, d MMM').format(selectedScreenDate)} • ${selectedScreen.screenTimeHours.toStringAsFixed(1)}h',
                style: GoogleFonts.inter(
                  color: context.colors.textSecondary,
                  fontSize: 11,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        _MetricInsightCard(
          title: 'Digital Balance',
          value: '${screenTime}h',
          subtitle: screenTime <= 4 ? 'Within focus range' : 'High digital usage',
          icon: Icons.phonelink_erase_rounded,
          color: screenTime <= 4 ? context.colors.accentEmerald : context.colors.accentRose,
          progress: (1 - (screenTime / 8)).clamp(0.0, 1.0),
          insight: 'Your limit is 4.0h. ${screenTime <= 4 ? "Excellent control." : "Try taking a 15m screen break."}',
        ),
        const SizedBox(height: 12),
        _MetricInsightCard(
          title: 'Physical Mobility',
          value: '$steps',
          subtitle: 'Steps today',
          icon: Icons.directions_walk_rounded,
          color: steps >= 7000 ? context.colors.accentCyan : context.colors.accentGold,
          progress: (steps / 10000).clamp(0.0, 1.0),
          insight: steps >= 7000 ? 'Great mobility baseline.' : 'Reach 7,000 to improve circulation.',
        ),
      ],
    );
  }
}

class _MiniMetric extends StatelessWidget {
  final String label;
  final String value;
  final Color color;

  const _MiniMetric({
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: color.withValues(alpha: 0.25)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            value,
            style: GoogleFonts.orbitron(
              color: color,
              fontSize: 13,
              fontWeight: FontWeight.w700,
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

class _MetricInsightCard extends StatelessWidget {
  final String title;
  final String value;
  final String subtitle;
  final IconData icon;
  final Color color;
  final double progress;
  final String insight;

  const _MetricInsightCard({
    required this.title,
    required this.value,
    required this.subtitle,
    required this.icon,
    required this.color,
    required this.progress,
    required this.insight,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: context.colors.bgCard,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: context.colors.borderColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.1),
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, color: color, size: 20),
              ),
              const SizedBox(width: 16),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: GoogleFonts.orbitron(
                      color: context.colors.textPrimary,
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 1,
                    ),
                  ),
                  Text(
                    subtitle,
                    style: GoogleFonts.inter(
                      color: context.colors.textMuted,
                      fontSize: 11,
                    ),
                  ),
                ],
              ),
              const Spacer(),
              Text(
                value,
                style: GoogleFonts.orbitron(
                  color: color,
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: progress,
              backgroundColor: context.colors.bgPrimary,
              color: color,
              minHeight: 4,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            insight,
            style: GoogleFonts.inter(
              color: context.colors.textSecondary,
              fontSize: 12,
              fontStyle: FontStyle.italic,
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String title;
  const _SectionHeader({required this.title});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(width: 3, height: 14, color: context.colors.auraViolet),
        const SizedBox(width: 8),
        Text(
          title,
          style: GoogleFonts.orbitron(
            color: context.colors.textMuted,
            fontSize: 11,
            fontWeight: FontWeight.w700,
            letterSpacing: 1.5,
          ),
        ),
      ],
    );
  }
}

class _ActionTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool isDestructive;

  const _ActionTile({
    required this.icon,
    required this.label,
    required this.onTap,
    this.isDestructive = false,
  });

  @override
  Widget build(BuildContext context) {
    final color = isDestructive ? Colors.redAccent : context.colors.textPrimary;
    
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        decoration: BoxDecoration(
          color: context.colors.bgCard,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: context.colors.borderColor),
        ),
        child: Row(
          children: [
            Icon(icon, color: color.withValues(alpha: 0.7), size: 20),
            const SizedBox(width: 16),
            Text(
              label,
              style: GoogleFonts.inter(
                color: color,
                fontSize: 14,
                fontWeight: FontWeight.w500,
              ),
            ),
            const Spacer(),
            Icon(Icons.chevron_right_rounded, color: context.colors.textMuted, size: 20),
          ],
        ),
      ),
    );
  }
}
