import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';

import '../models/quest_model.dart';
import '../providers/quest_provider.dart';
import '../providers/log_provider.dart';
import '../theme/app_colors.dart';
import 'add_quest_sheet.dart';
import 'bounce_button.dart';

class QuestCard extends StatefulWidget {
  final Quest quest;
  final bool isCompleted;

  const QuestCard({
    super.key,
    required this.quest,
    this.isCompleted = false,
  });

  @override
  State<QuestCard> createState() => _QuestCardState();
}

class _QuestCardState extends State<QuestCard>
    with SingleTickerProviderStateMixin {
  bool _isChecking = false;

  @override
  void initState() {
    super.initState();
  }

  Color _getDifficultyColor() {
    switch (widget.quest.difficulty) {
      case QuestDifficulty.easy:
        return context.colors.accentEmerald;
      case QuestDifficulty.normal:
        return context.colors.accentCyan;
      case QuestDifficulty.hard:
        return context.colors.accentGold;
      case QuestDifficulty.legendary:
        return context.colors.accentRose;
    }
  }

  IconData _getDifficultyIcon() {
    switch (widget.quest.difficulty) {
      case QuestDifficulty.easy:
        return Icons.bolt_rounded;
      case QuestDifficulty.normal:
        return Icons.change_history_rounded;
      case QuestDifficulty.hard:
        return Icons.local_fire_department_rounded;
      case QuestDifficulty.legendary:
        return Icons.workspace_premium_rounded;
    }
  }

  @override
  Widget build(BuildContext context) {
    final questP = context.read<QuestProvider>();
    final logP = context.read<LogProvider>();
    final color = _getDifficultyColor();

    return BounceButton(
      onLongPress: widget.isCompleted ? null : () => _showQuestOptions(context, questP),
      child: Container(
        margin: const EdgeInsets.only(bottom: 2),
        decoration: BoxDecoration(
          color: widget.isCompleted
              ? context.colors.bgCard.withValues(alpha: 0.5)
              : context.colors.bgCard,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: widget.isCompleted
                ? context.colors.borderColor
                : color.withValues(alpha: 0.25),
            width: 1,
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              // Difficulty indicator bar
              Container(
                width: 3,
                height: 44,
                decoration: BoxDecoration(
                  color: widget.isCompleted
                      ? context.colors.textDim
                      : color,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(width: 12),

              // Quest info
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(
                          _getDifficultyIcon(),
                          size: 12,
                          color: widget.isCompleted
                              ? context.colors.textDim
                              : color,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          widget.quest.difficulty.label.toUpperCase(),
                          style: GoogleFonts.inter(
                            color: widget.isCompleted
                                ? context.colors.textDim
                                : color,
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 1,
                          ),
                        ),
                        if (widget.isCompleted) ...[
                          const Spacer(),
                          Text(
                            '+${widget.quest.xpEarned} XP',
                            style: GoogleFonts.orbitron(
                              color: context.colors.accentGold.withValues(alpha: 0.6),
                              fontSize: 10,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      widget.quest.title,
                      style: GoogleFonts.inter(
                        color: widget.isCompleted
                            ? context.colors.textMuted
                            : context.colors.textPrimary,
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        decoration: widget.isCompleted
                            ? TextDecoration.lineThrough
                            : null,
                        decorationColor: context.colors.textMuted,
                      ),
                    ),
                    if (widget.quest.description.isNotEmpty) ...[
                      const SizedBox(height: 2),
                      Text(
                        widget.quest.description,
                        style: GoogleFonts.inter(
                          color: context.colors.textMuted,
                          fontSize: 12,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ],
                ),
              ),

              const SizedBox(width: 12),

              // Action button
              if (!widget.isCompleted)
                BounceButton(
                  onTap: _isChecking
                      ? null
                      : () async {
                          setState(() => _isChecking = true);
                          await questP.completeQuest(widget.quest.id, logP);
                          if (mounted) {
                            setState(() => _isChecking = false);
                            _showCompletionSnack(context,
                                widget.quest.difficulty.xpReward);
                          }
                        },
                  child: Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: color.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                          color: color.withValues(alpha: 0.4), width: 1.5),
                    ),
                    child: _isChecking
                        ? SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: color,
                            ),
                          )
                        : Icon(Icons.check_rounded, color: color, size: 20),
                  ),
                )
              else
                BounceButton(
                  onTap: () {
                    _showDeleteDialog(context, questP);
                  },
                  child: Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      color: context.colors.bgCardElevated,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(Icons.delete_outline_rounded,
                        color: context.colors.textDim, size: 18),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  void _showQuestOptions(BuildContext context, QuestProvider questP) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Container(
        padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 20),
        decoration: BoxDecoration(
          color: context.colors.bgSecondary,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
          border: Border.all(color: context.colors.borderColor),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'QUEST OPTIONS',
              style: GoogleFonts.orbitron(
                color: context.colors.textPrimary,
                fontSize: 14,
                fontWeight: FontWeight.w700,
                letterSpacing: 2,
              ),
            ),
            const SizedBox(height: 24),
            ListTile(
              leading: Icon(Icons.edit_rounded, color: context.colors.auraNeon),
              title: Text('Edit Quest', style: GoogleFonts.inter(color: context.colors.textPrimary)),
              onTap: () {
                Navigator.pop(ctx);
                showModalBottomSheet(
                  context: context,
                  isScrollControlled: true,
                  backgroundColor: Colors.transparent,
                  builder: (_) => AddQuestSheet(quest: widget.quest),
                );
              },
            ),
            ListTile(
              leading: Icon(Icons.delete_outline_rounded, color: context.colors.accentRose),
              title: Text('Delete Quest', style: GoogleFonts.inter(color: context.colors.textPrimary)),
              onTap: () {
                Navigator.pop(ctx);
                _showDeleteDialog(context, questP);
              },
            ),
            const SizedBox(height: 12),
          ],
        ),
      ),
    );
  }

  void _showCompletionSnack(BuildContext context, int xp) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Icon(
              Icons.task_alt_rounded,
              size: 18,
              color: context.colors.accentEmerald,
            ),
            const SizedBox(width: 8),
            Text(
              'Quest Complete! ',
              style: GoogleFonts.inter(
                color: Colors.white,
                fontWeight: FontWeight.w600,
              ),
            ),
            Text(
              '+$xp XP',
              style: GoogleFonts.orbitron(
                color: context.colors.accentGold,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  void _showDeleteDialog(BuildContext context, QuestProvider questP) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: context.colors.bgSecondary,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(
          'Delete Quest',
          style: GoogleFonts.orbitron(
              color: context.colors.textPrimary, fontSize: 16),
        ),
        content: Text(
          widget.isCompleted 
            ? 'Remove this completed quest from history? (XP will be preserved)'
            : 'Are you sure you want to delete this quest?',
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
              questP.deleteQuest(widget.quest.id);
            },
            child: Text('Delete',
                style: GoogleFonts.inter(color: context.colors.accentRose)),
          ),
        ],
      ),
    );
  }
}
