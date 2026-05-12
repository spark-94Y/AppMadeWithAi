import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';

import '../providers/vitality_provider.dart';
import '../theme/app_colors.dart';
import '../widgets/vitality_input_sheet.dart';
import '../widgets/bounce_button.dart';

class VitalityScreen extends StatelessWidget {
  const VitalityScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final vitalityP = context.watch<VitalityProvider>();

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: CustomScrollView(
        physics: const BouncingScrollPhysics(),
        slivers: [
          // Aura Force main card
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
              child: _AuraForceCard(vitalityP: vitalityP),
            ),
          ),

          // Calibration state
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
              child: _CalibrationBanner(vitalityP: vitalityP),
            ),
          ),

          // Body condition
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
              child: _SectionLabel(text: 'BODY CONDITION'),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
              child: _BodyConditionPanel(vitalityP: vitalityP),
            ),
          ),

          // Update profile button
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
              child: _UpdateProfileButton(),
            ),
          ),

          // Lifestyle metrics
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
              child: _SectionLabel(text: 'LIFESTYLE INDICATORS'),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
              child: _LifestyleMetrics(vitalityP: vitalityP),
            ),
          ),

          const SliverToBoxAdapter(child: SizedBox(height: 120)),
        ],
      ),
    );
  }
}

class _AuraForceCard extends StatelessWidget {
  final VitalityProvider vitalityP;
  const _AuraForceCard({required this.vitalityP});

  @override
  Widget build(BuildContext context) {
   
    final af = vitalityP.auraForce;
    final grade = vitalityP.auraForceGrade;
    final status = vitalityP.auraForceStatus; 

    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: isDark
              ? const [Color(0xFF1E293B), Color(0xFF0F172A)]
              : const [Colors.white, Color(0xFFF3F4F6)],
        ),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: context.colors.borderColor),
        boxShadow: context.colors.isDark ? [] : [
          BoxShadow(
            color: context.colors.auraViolet.withValues(alpha: 0.1),
            blurRadius: 32,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'AURA FORCE',
                      style: GoogleFonts.orbitron(
                        color: isDark ? context.colors.auraGlow : context.colors.auraViolet.withValues(alpha: 0.8),
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 3,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          'AF',
                          style: GoogleFonts.orbitron(
                            color: context.colors.auraViolet,
                            fontSize: 20,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          af.toString(),
                          style: GoogleFonts.orbitron(
                            color: context.colors.textPrimary,
                            fontSize: 72,
                            fontWeight: FontWeight.w900,
                            height: 0.9,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      status,
                      style: GoogleFonts.inter(
                        color: context.colors.auraNeon,
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                        letterSpacing: 0.5,
                      ),
                    ),
                  ],
                ),
              ),

              // Grade circle
              Container(
                width: 72,
                height: 72,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: isDark
                        ? const [Color(0xFF1E293B), Color(0xFF0F172A)]
                        : const [Colors.white, Color(0xFFF3F4F6)],
                  ),
                  border: Border.all(color: context.colors.borderColor.withValues(alpha: 0.5)),
                  boxShadow: context.colors.isDark ? [] : [
                    BoxShadow(
                      color: context.colors.auraViolet.withValues(alpha: 0.1),
                      blurRadius: 16,
                      spreadRadius: 1,
                    ),
                  ],
                ),
                child: Center(
                  child: Text(
                    grade,
                    style: GoogleFonts.orbitron(
                      color: context.colors.auraViolet,
                      fontSize: grade.length > 1 ? 20 : 26,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 20),

          // AF progress bar
          Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Power Level',
                    style: GoogleFonts.inter(
                        color: context.colors.textMuted, fontSize: 11),
                  ),
                  Text(
                    '$af / 100',
                    style: GoogleFonts.orbitron(
                      color: context.colors.textMuted,
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: Stack(
                  children: [
                    Container(height: 10, color: context.colors.bgCardElevated),
                    FractionallySizedBox(
                      widthFactor: (af / 100).clamp(0.0, 1.0),
                      child: Container(
                        height: 10,
                        decoration: BoxDecoration(
                          gradient: context.colors.auraGradient,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _CalibrationBanner extends StatelessWidget {
  final VitalityProvider vitalityP;
  const _CalibrationBanner({required this.vitalityP});

  @override
  Widget build(BuildContext context) {
    final state = vitalityP.calibrationState;
    final confidence = vitalityP.calibrationConfidence;
    final isStable = state == AFCalibrationState.stable;

    Color stateColor;
    switch (state) {
      case AFCalibrationState.initializing:
        stateColor = context.colors.textMuted;
        break;
      case AFCalibrationState.calibrating:
        stateColor = context.colors.accentRose;
        break;
      case AFCalibrationState.baselineForming:
        stateColor = context.colors.accentGold;
        break;
      case AFCalibrationState.stabilizing:
        stateColor = context.colors.accentCyan;
        break;
      case AFCalibrationState.stable:
        stateColor = context.colors.accentEmerald;
        break;
    }

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: stateColor.withValues(alpha: 0.06),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: stateColor.withValues(alpha: 0.25)),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                width: 8,
                height: 8,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: stateColor,
                  boxShadow: [
                    BoxShadow(
                      color: stateColor.withValues(alpha: 0.8),
                      blurRadius: 6,
                      spreadRadius: 1,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              Text(
                state.displayLabel,
                style: GoogleFonts.orbitron(
                  color: stateColor,
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1,
                ),
              ),
              const Spacer(),
              Text(
                '${(confidence * 100).toInt()}% confidence',
                style: GoogleFonts.inter(
                  color: context.colors.textMuted,
                  fontSize: 11,
                ),
              ),
            ],
          ),
          if (!isStable) ...[
            const SizedBox(height: 10),
            Text(
              state.description,
              style: GoogleFonts.inter(
                color: context.colors.textSecondary,
                fontSize: 12,
              ),
            ),
            const SizedBox(height: 10),
            ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: Stack(
                children: [
                  Container(height: 4, color: context.colors.bgCardElevated),
                  FractionallySizedBox(
                    widthFactor: confidence,
                    child: Container(
                      height: 4,
                      color: stateColor,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _BodyConditionPanel extends StatelessWidget {
  final VitalityProvider vitalityP;
  const _BodyConditionPanel({required this.vitalityP});

  @override
  Widget build(BuildContext context) {
    final data = vitalityP.data;
    final bmi = data.bmi;

    if (!data.hasEnoughData) {
      return Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: context.colors.bgCard,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: context.colors.borderColor),
        ),
        child: Row(
          children: [
            Icon(
              Icons.lock_rounded,
              size: 24,
              color: context.colors.textMuted,
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Body data not set',
                    style: GoogleFonts.inter(
                      color: context.colors.textPrimary,
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Enter your stats below to complete your AF profile.',
                    style: GoogleFonts.inter(
                      color: context.colors.textMuted,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: context.colors.bgCard,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: context.colors.borderColor),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: _BodyStat(
                  label: 'Height',
                  value: '${data.heightCm?.toInt() ?? '--'} cm',
                  icon: Icons.straighten_rounded,
                ),
              ),
              Expanded(
                child: _BodyStat(
                  label: 'Weight',
                  value: '${data.weightKg?.toInt() ?? '--'} kg',
                  icon: Icons.monitor_weight_rounded,
                ),
              ),
              Expanded(
                child: _BodyStat(
                  label: 'Age',
                  value: '${data.age ?? '--'}',
                  icon: Icons.calendar_today_rounded,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: _bmiColor(context, bmi).withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(12),
              border:
                  Border.all(color: _bmiColor(context, bmi).withValues(alpha: 0.25)),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'BMI INDEX',
                      style: GoogleFonts.orbitron(
                        color: context.colors.textMuted,
                        fontSize: 9,
                        letterSpacing: 2,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      bmi != null ? bmi.toStringAsFixed(1) : '--',
                      style: GoogleFonts.orbitron(
                        color: _bmiColor(context, bmi),
                        fontSize: 28,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ],
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      data.bmiCategory,
                      style: GoogleFonts.inter(
                        color: _bmiColor(context, bmi),
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      bmi != null ? _bmiMessage(bmi) : '',
                      style: GoogleFonts.inter(
                        color: context.colors.textMuted,
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Color _bmiColor(BuildContext context, double? bmi) {
    if (bmi == null) return context.colors.textMuted;
    if (bmi < 18.5) return context.colors.accentCyan;
    if (bmi < 25.0) return context.colors.accentEmerald;
    if (bmi < 30.0) return context.colors.accentGold;
    return context.colors.accentRose;
  }

  String _bmiMessage(double bmi) {
    if (bmi < 18.5) return 'Lean physique';
    if (bmi < 25.0) return 'Optimal balance';
    if (bmi < 30.0) return 'Room to improve';
    return 'High — adjust lifestyle';
  }
}

class _BodyStat extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;

  const _BodyStat(
      {required this.label, required this.value, required this.icon});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Icon(icon, size: 18, color: context.colors.textMuted),
        const SizedBox(height: 4),
        Text(
          value,
          style: GoogleFonts.orbitron(
            color: context.colors.textPrimary,
            fontSize: 14,
            fontWeight: FontWeight.w700,
          ),
        ),
        Text(
          label,
          style: GoogleFonts.inter(
            color: context.colors.textMuted,
            fontSize: 10,
          ),
        ),
      ],
    );
  }
}

class _LifestyleMetrics extends StatelessWidget {
  final VitalityProvider vitalityP;
  const _LifestyleMetrics({required this.vitalityP});

  @override
  Widget build(BuildContext context) {
    final data = vitalityP.data;

    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: _LifestyleStat(
                icon: Icons.directions_walk_rounded,
                label: 'Daily Steps',
                value: data.walkingSteps != null
                    ? _formatSteps(data.walkingSteps!)
                    : '--',
                color: context.colors.accentEmerald,
                ideal: '10k+ ideal',
                isGood:
                    data.walkingSteps != null && data.walkingSteps! >= 7000,
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: _LifestyleStat(
                icon: Icons.phone_android_rounded,
                label: 'Screen Time',
                value: _formatDuration(data.screenTimeHours),
                color: context.colors.accentRose,
                ideal: 'Under 4h',
                isGood: data.screenTimeHours != null &&
                    data.screenTimeHours! <= 4.0,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _LifestyleStat(
                icon: Icons.analytics_rounded,
                label: 'Profile Fill',
                value:
                    '${(data.profileCompleteness * 100).toInt()}%',
                color: context.colors.accentGold,
                ideal: '100% for best AF',
                isGood: data.profileCompleteness >= 0.8,
              ),
            ),
          ],
        ),
      ],
    );
  }

  String _formatDuration(double? hours) {
    if (hours == null) return '--';
    final h = hours.toInt();
    final m = ((hours - h) * 60).round();
    if (h == 0) return '${m}m';
    if (m == 0) return '${h}h';
    return '${h}h ${m}m';
  }

  String _formatSteps(int steps) {
    if (steps >= 1000) return '${(steps / 1000).toStringAsFixed(1)}k';
    return steps.toString();
  }
}

class _LifestyleStat extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color color;
  final String ideal;
  final bool isGood;

  const _LifestyleStat({
    required this.icon,
    required this.label,
    required this.value,
    required this.color,
    required this.ideal,
    required this.isGood,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: isGood ? color.withValues(alpha: 0.06) : context.colors.bgCard,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: isGood ? color.withValues(alpha: 0.3) : context.colors.borderColor,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 16, color: context.colors.textMuted),
              const SizedBox(width: 6),
              Text(
                label,
                style: GoogleFonts.inter(
                  color: context.colors.textMuted,
                  fontSize: 11,
                ),
              ),
              if (isGood) ...[
                const Spacer(),
                Icon(Icons.check_circle_rounded,
                    color: context.colors.accentEmerald, size: 12),
              ],
            ],
          ),
          const SizedBox(height: 8),
          Text(
            value,
            style: GoogleFonts.orbitron(
              color: value == '--' ? context.colors.textDim : color,
              fontSize: 20,
              fontWeight: FontWeight.w800,
            ),
          ),
          Text(
            ideal,
            style: GoogleFonts.inter(
              color: context.colors.textDim,
              fontSize: 10,
            ),
          ),
        ],
      ),
    );
  }
}

class _UpdateProfileButton extends StatelessWidget {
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
          builder: (_) => const VitalityInputSheet(),
        );
      },
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 15),
        decoration: BoxDecoration(
          color: context.colors.bgCard,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: context.colors.auraViolet.withValues(alpha: 0.4)),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.edit_rounded, color: context.colors.auraNeon, size: 16),
            const SizedBox(width: 8),
            Text(
              'UPDATE HEALTH PROFILE',
              style: GoogleFonts.orbitron(
                color: context.colors.auraNeon,
                fontSize: 12,
                fontWeight: FontWeight.w700,
                letterSpacing: 1.5,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  final String text;
  const _SectionLabel({required this.text});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 3, height: 16,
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
          text,
          style: GoogleFonts.orbitron(
            color: context.colors.textSecondary,
            fontSize: 11,
            fontWeight: FontWeight.w600,
            letterSpacing: 2,
          ),
        ),
      ],
    );
  }
}
