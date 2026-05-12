import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';

import '../models/ritual_model.dart';
import '../providers/ritual_provider.dart';
import '../providers/log_provider.dart';
import '../theme/app_colors.dart';
import 'bounce_button.dart';

class RitualCard extends StatefulWidget {
  final Ritual ritual;
  const RitualCard({super.key, required this.ritual});

  @override
  State<RitualCard> createState() => _RitualCardState();
}

class _RitualCardState extends State<RitualCard>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _pulseAnim;
  bool _isChecking = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 600),
      vsync: this,
    );
    _pulseAnim = Tween<double>(begin: 1.0, end: 1.04).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  IconData _ritualIconData(String key) {
    switch (key) {
      case 'alarm':
      case '⏰':
        return Icons.alarm_rounded;
      case 'walk':
      case '🚶':
        return Icons.directions_walk_rounded;
      case 'water':
      case '💧':
        return Icons.water_drop_rounded;
      case 'book':
      case '📖':
        return Icons.menu_book_rounded;
      case 'fitness':
      case '🏋️':
        return Icons.fitness_center_rounded;
      case 'meditate':
      case '🧘':
        return Icons.self_improvement_rounded;
      case 'study':
      case '💻':
        return Icons.laptop_mac_rounded;
      case 'focus_off':
      case '📵':
        return Icons.do_not_disturb_on_total_silence_rounded;
      case 'sleep':
      case '🌙':
        return Icons.bedtime_rounded;
      case 'journal':
      case '📝':
        return Icons.edit_note_rounded;
      case 'nutrition':
      case '🥗':
        return Icons.restaurant_menu_rounded;
      case 'sunlight':
      case '🌅':
        return Icons.wb_sunny_rounded;
      case 'target':
      case '🎯':
        return Icons.track_changes_rounded;
      default:
        return Icons.track_changes_rounded;
    }
  }

  @override
  Widget build(BuildContext context) {
    final ritualP = context.read<RitualProvider>();
    final logP = context.read<LogProvider>();
    final isCompleted = widget.ritual.isCompletedToday;
    final streak = widget.ritual.currentStreak;
    final rate = widget.ritual.getCompletionRate(7);

    return AnimatedBuilder(
      animation: _pulseAnim,
      builder: (context, child) => Transform.scale(
        scale: _pulseAnim.value,
        child: Container(
          decoration: BoxDecoration(
            color: isCompleted
                ? context.colors.accentEmerald.withValues(alpha: 0.06)
                : context.colors.bgCard,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: isCompleted
                  ? context.colors.accentEmerald.withValues(alpha: 0.4)
                  : context.colors.borderColor,
              width: isCompleted ? 1.5 : 1,
            ),
            boxShadow: isCompleted
                ? [
                    BoxShadow(
                      color: context.colors.accentEmerald.withValues(alpha: 0.1),
                      blurRadius: 12,
                      offset: const Offset(0, 2),
                    ),
                  ]
                : null,
          ),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                // Icon
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: isCompleted
                        ? context.colors.accentEmerald.withValues(alpha: 0.15)
                        : context.colors.bgCardElevated,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: isCompleted
                          ? context.colors.accentEmerald.withValues(alpha: 0.3)
                          : context.colors.borderColor,
                    ),
                  ),
                  child: Center(
                    child: Icon(
                      _ritualIconData(widget.ritual.icon),
                      size: 22,
                      color: isCompleted
                          ? context.colors.accentEmerald
                          : context.colors.textSecondary,
                    ),
                  ),
                ),
                const SizedBox(width: 14),

                // Info
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.ritual.title,
                        style: GoogleFonts.inter(
                          color: isCompleted
                              ? context.colors.textSecondary
                              : context.colors.textPrimary,
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                          decoration: isCompleted
                              ? TextDecoration.lineThrough
                              : null,
                          decorationColor: context.colors.textMuted,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          if (streak > 0) ...[
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.local_fire_department_rounded,
                                  size: 12,
                                  color: context.colors.accentOrange,
                                ),
                                const SizedBox(width: 3),
                                Text(
                                  '$streak day streak',
                                  style: GoogleFonts.inter(
                                    color: context.colors.accentOrange,
                                    fontSize: 11,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(width: 10),
                          ],
                          Text(
                            '${(rate * 100).toInt()}% (7d)',
                            style: GoogleFonts.inter(
                              color: context.colors.textDim,
                              fontSize: 11,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                const SizedBox(width: 12),

                // Complete / delete actions
                Column(
                  children: [
                    BounceButton(
                      onTap: _isChecking
                          ? null
                          : () async {
                              if (isCompleted) {
                                await ritualP.uncompleteRitual(
                                    widget.ritual.id, logP);
                              } else {
                                setState(() => _isChecking = true);
                                _controller.forward().then(
                                    (_) => _controller.reverse());
                                await ritualP.completeRitual(
                                    widget.ritual.id, logP);
                                if (mounted) {
                                  setState(() => _isChecking = false);
                                }
                              }
                            },
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: isCompleted
                              ? context.colors.accentEmerald.withValues(alpha: 0.2)
                              : context.colors.bgCardElevated,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: isCompleted
                                ? context.colors.accentEmerald.withValues(alpha: 0.6)
                                : context.colors.borderColor,
                            width: isCompleted ? 1.5 : 1,
                          ),
                        ),
                        child: Center(
                          child: Icon(
                            isCompleted
                                ? Icons.check_circle_rounded
                                : Icons.circle_outlined,
                            color: isCompleted
                                ? context.colors.accentEmerald
                                : context.colors.textMuted,
                            size: 22,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 6),
                    GestureDetector(
                      onTap: () => _showDeleteDialog(context, ritualP),
                      child: Icon(
                        Icons.delete_outline_rounded,
                        color: context.colors.textDim,
                        size: 16,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _showDeleteDialog(BuildContext context, RitualProvider ritualP) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(
          'Remove Ritual',
          style: GoogleFonts.orbitron(color: context.colors.textPrimary, fontSize: 16),
        ),
        content: Text(
          'Delete "${widget.ritual.title}" and all its streak data?',
          style: GoogleFonts.inter(color: context.colors.textSecondary),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text('Cancel',
                style: GoogleFonts.inter(color: context.colors.textMuted)),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(ctx);
              ritualP.deleteRitual(widget.ritual.id);
            },
            child: Text('Delete',
                style: GoogleFonts.inter(color: context.colors.accentRose)),
          ),
        ],
      ),
    );
  }
}
