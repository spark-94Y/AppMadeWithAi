import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';

import '../models/quest_model.dart';
import '../providers/quest_provider.dart';
import 'bounce_button.dart';

class AddQuestSheet extends StatefulWidget {
  final Quest? quest;
  const AddQuestSheet({super.key, this.quest});

  @override
  State<AddQuestSheet> createState() => _AddQuestSheetState();
}

class _AddQuestSheetState extends State<AddQuestSheet> {
  final _titleController = TextEditingController();
  final _descController = TextEditingController();
  QuestDifficulty _selectedDifficulty = QuestDifficulty.normal;
  final _formKey = GlobalKey<FormState>();

  @override
  void initState() {
    super.initState();
    if (widget.quest != null) {
      _titleController.text = widget.quest!.title;
      _descController.text = widget.quest!.description;
      _selectedDifficulty = widget.quest!.difficulty;
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descController.dispose();
    super.dispose();
  }

  Color _getDifficultyColor(QuestDifficulty d) {
    switch (d) {
      case QuestDifficulty.easy: return const Color(0xFF10B981); // Emerald
      case QuestDifficulty.normal: return const Color(0xFF22D3EE); // Cyan
      case QuestDifficulty.hard: return const Color(0xFFF59E0B); // Gold
      case QuestDifficulty.legendary: return const Color(0xFFF43F5E); // Rose
    }
  }

  IconData _getDifficultyIcon(QuestDifficulty d) {
    switch (d) {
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

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    HapticFeedback.heavyImpact();
    final questP = context.read<QuestProvider>();
    
    if (widget.quest != null) {
      questP.updateQuest(
        id: widget.quest!.id,
        title: _titleController.text.trim(),
        difficulty: _selectedDifficulty,
        description: _descController.text.trim(),
      );
    } else {
      questP.addQuest(
        title: _titleController.text.trim(),
        difficulty: _selectedDifficulty,
        description: _descController.text.trim(),
      );
    }
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Padding(
      // Handles keyboard gracefully without crushing internal layout
      padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
      child: Material( // CRITICAL: Forms and TextFields require a Material ancestor to paint properly
        color: theme.colorScheme.surface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
        child: SafeArea(
          top: false, // Only pad the bottom
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Form(
              key: _formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min, // Prevents expanding to infinite height
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Handle
                  Center(
                    child: Container(
                      width: 40,
                      height: 4,
                      decoration: BoxDecoration(
                        color: theme.dividerColor,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),

                  // Title
                  Row(
                    children: [
                      Icon(
                        Icons.task_alt_rounded,
                        size: 20,
                        color: theme.textTheme.displayLarge?.color,
                      ),
                      const SizedBox(width: 10),
                      Text(
                        widget.quest != null ? 'EDIT QUEST' : 'NEW QUEST',
                        style: GoogleFonts.orbitron(
                          color: theme.textTheme.displayLarge?.color,
                          fontSize: 16,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 2,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),

                  // Quest title input
                  TextFormField(
                    // AUTOFOCUS REMOVED: Let the sheet animate first, then the user taps to open keyboard.
                    controller: _titleController,
                    style: GoogleFonts.inter(color: theme.textTheme.bodyLarge?.color, fontSize: 15),
                    decoration: InputDecoration(
                      labelText: 'Quest Title',
                      hintText: 'What do you need to accomplish?',
                      filled: true,
                      fillColor: isDark ? const Color(0xFF242145) : const Color(0xFFF9FAFB),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide(color: theme.dividerColor),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide(color: theme.dividerColor),
                      ),
                    ),
                    validator: (v) => v == null || v.trim().isEmpty ? 'Enter a quest title' : null,
                    textCapitalization: TextCapitalization.sentences,
                  ),
                  const SizedBox(height: 16),

                  // Description input
                  TextFormField(
                    controller: _descController,
                    style: GoogleFonts.inter(color: theme.textTheme.bodyLarge?.color, fontSize: 14),
                    decoration: InputDecoration(
                      labelText: 'Details (optional)',
                      hintText: 'Brief description...',
                      filled: true,
                      fillColor: isDark ? const Color(0xFF242145) : const Color(0xFFF9FAFB),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide(color: theme.dividerColor),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide(color: theme.dividerColor),
                      ),
                    ),
                    maxLines: 2,
                    textCapitalization: TextCapitalization.sentences,
                  ),
                  const SizedBox(height: 28),

                  // Difficulty selection
                  Text(
                    'DIFFICULTY',
                    style: GoogleFonts.orbitron(
                      color: theme.textTheme.bodySmall?.color,
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 2,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: QuestDifficulty.values.map((d) {
                      final isSelected = d == _selectedDifficulty;
                      final color = _getDifficultyColor(d);
                      return Expanded(
                        child: BounceButton(
                          onTap: () {
                            setState(() => _selectedDifficulty = d);
                          },
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 200),
                            margin: const EdgeInsets.only(right: 8),
                            padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 4),
                            decoration: BoxDecoration(
                              color: isSelected ? color.withValues(alpha: 0.15) : theme.cardColor,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: isSelected ? color.withValues(alpha: 0.7) : theme.dividerColor,
                                width: isSelected ? 1.5 : 1,
                              ),
                            ),
                            child: Column(
                              children: [
                                Icon(
                                  _getDifficultyIcon(d),
                                  size: 16,
                                  color: isSelected ? color : theme.textTheme.bodySmall?.color,
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  d.label,
                                  style: GoogleFonts.inter(
                                    color: isSelected ? color : theme.textTheme.bodySmall?.color,
                                    fontSize: 10,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  '+${d.xpReward} XP',
                                  style: GoogleFonts.orbitron(
                                    color: isSelected ? color : theme.textTheme.bodySmall?.color,
                                    fontSize: 9,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 32),

                  // Add button
                  SizedBox(
                    width: double.infinity,
                    child: BounceButton(
                      onTap: _submit,
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [Color(0xFF8B5CF6), Color(0xFF5B21B6)], // Always purple
                          ),
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Center(
                          child: Text(
                            widget.quest != null ? 'UPDATE QUEST' : 'ACCEPT QUEST',
                            style: GoogleFonts.orbitron(
                              color: Colors.white, // Always white on the purple button
                              fontSize: 14,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 2,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}