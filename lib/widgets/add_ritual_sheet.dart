import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';

import '../providers/ritual_provider.dart';
import 'bounce_button.dart';

const List<Map<String, String>> _presetRituals = [
  {'icon': 'alarm', 'title': 'Wake up on time', 'cat': 'health'},
  {'icon': 'walk', 'title': '20-min walk', 'cat': 'body'},
  {'icon': 'water', 'title': 'Drink enough water', 'cat': 'health'},
  {'icon': 'book', 'title': 'Read 20 pages', 'cat': 'mind'},
  {'icon': 'fitness', 'title': 'Workout session', 'cat': 'body'},
  {'icon': 'meditate', 'title': 'Morning meditation', 'cat': 'mind'},
  {'icon': 'study', 'title': 'Focused study session', 'cat': 'focus'},
  {'icon': 'focus_off', 'title': 'No mindless scrolling', 'cat': 'focus'},
  {'icon': 'sleep', 'title': 'Sleep on time', 'cat': 'health'},
  {'icon': 'journal', 'title': 'Daily journaling', 'cat': 'mind'},
  {'icon': 'nutrition', 'title': 'Eat clean meal', 'cat': 'body'},
  {'icon': 'sunlight', 'title': 'Morning sunlight', 'cat': 'health'},
];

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
    case 'bolt':
    case '⚡':
      return Icons.bolt_rounded;
    case 'fire':
    case '🔥':
      return Icons.local_fire_department_rounded;
    case 'diamond':
    case '💎':
      return Icons.diamond_rounded;
    case 'aura':
    case '🌀':
      return Icons.auto_awesome_rounded;
    case 'sword':
    case '⚔️':
      return Icons.gavel_rounded;
    case 'trophy':
    case '🏆':
      return Icons.emoji_events_rounded;
    case 'star':
    case '🌟':
      return Icons.star_rounded;
    case 'muscle':
    case '💪':
      return Icons.fitness_center_rounded;
    case 'brain':
    case '🧠':
      return Icons.psychology_rounded;
    case 'library':
    case '📚':
      return Icons.library_books_rounded;
    case 'music':
    case '🎵':
      return Icons.music_note_rounded;
    case 'apple':
    case '🍎':
      return Icons.apple_rounded;
    case 'wave':
    case '🌊':
      return Icons.waves_rounded;
    case 'sun':
    case '☀️':
      return Icons.wb_sunny_rounded;
    case 'moon':
      return Icons.nights_stay_rounded;
    case 'run':
    case '🏃':
      return Icons.directions_run_rounded;
    case 'bike':
    case '🚴':
      return Icons.directions_bike_rounded;
    case 'art':
    case '🎨':
      return Icons.palette_rounded;
    case 'write':
    case '✍️':
      return Icons.draw_rounded;
    case 'science':
    case '🔬':
      return Icons.science_rounded;
    case 'shield':
    case '🛡️':
      return Icons.shield_rounded;
    default:
      return Icons.track_changes_rounded;
  }
}

class AddRitualSheet extends StatefulWidget {
  const AddRitualSheet({super.key});

  @override
  State<AddRitualSheet> createState() => _AddRitualSheetState();
}

class _AddRitualSheetState extends State<AddRitualSheet> {
  final _titleController = TextEditingController();
  String _selectedIcon = 'target';
  String _selectedCategory = 'general';
  bool _showCustom = false;

  final List<String> _icons = [
    'target', 'bolt', 'fire', 'diamond', 'aura', 'sword', 'trophy', 'star',
    'muscle', 'brain', 'library', 'music', 'apple', 'wave', 'sun', 'moon',
    'meditate', 'run', 'bike', 'art', 'write', 'science', 'shield',
  ];

  @override
  void dispose() {
    _titleController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // ---------------------------------------------------------
    // Theme-aware colors to ensure visibility in Light/Dark Mode
    // ---------------------------------------------------------
    final bool isDark = Theme.of(context).brightness == Brightness.dark;

    final Color bgColor = isDark ? const Color(0xFF1B1832) : Colors.white;
    final Color cardColor = isDark ? const Color(0xFF242145) : const Color(0xFFF3F4F6);
    final Color textColor = isDark ? Colors.white : Colors.black;
    final Color mutedColor = isDark ? Colors.white70 : Colors.black54;
    const Color accentColor = Color(0xFF22D3EE);
    final Color borderColor = isDark ? const Color(0xFF2D2550) : const Color(0xFFE5E7EB);

    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
      child: Material(
        color: bgColor,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Handle
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: borderColor,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 20),

              // Title Header
              Row(
                children: [
                  Icon(Icons.repeat_rounded, color: textColor, size: 20),
                  const SizedBox(width: 10),
                  Text(
                    'NEW RITUAL',
                    style: GoogleFonts.orbitron(
                      color: textColor,
                      fontSize: 16,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 2,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),

              // Quick Add Toggle
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    _showCustom ? 'CUSTOM RITUAL' : 'QUICK ADD',
                    style: GoogleFonts.orbitron(
                      color: mutedColor,
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 2,
                    ),
                  ),
                  GestureDetector(
                    onTap: () => setState(() => _showCustom = !_showCustom),
                    child: Text(
                      _showCustom ? '← Presets' : '+ Custom',
                      style: GoogleFonts.inter(
                        color: accentColor,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              if (!_showCustom) ...[
                // Preset grid
                SizedBox(
                  height: 260,
                  child: GridView.builder(
                    physics: const BouncingScrollPhysics(),
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      childAspectRatio: 2.8,
                      crossAxisSpacing: 10,
                      mainAxisSpacing: 10,
                    ),
                    itemCount: _presetRituals.length,
                    itemBuilder: (context, index) {
                      final preset = _presetRituals[index];
                      return _PresetRitualTile(
                        icon: preset['icon']!,
                        title: preset['title']!,
                        bgColor: cardColor,
                        textColor: textColor,
                        onTap: () {
                          HapticFeedback.mediumImpact();
                          context.read<RitualProvider>().addRitual(
                            title: preset['title']!,
                            icon: preset['icon']!,
                            category: preset['cat']!,
                          );
                          Navigator.pop(context);
                        },
                      );
                    },
                  ),
                ),
              ] else ...[
                // Custom input field
                TextFormField(
                  controller: _titleController,
                  style: GoogleFonts.inter(color: textColor, fontSize: 15),
                  decoration: InputDecoration(
                    labelText: 'Ritual Name',
                    labelStyle: TextStyle(color: mutedColor),
                    filled: true,
                    fillColor: cardColor,
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(color: borderColor),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(color: accentColor, width: 2),
                    ),
                  ),
                  textCapitalization: TextCapitalization.sentences,
                ),
                const SizedBox(height: 20),

                Text(
                  'SELECT ICON',
                  style: GoogleFonts.orbitron(
                    color: mutedColor,
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 2,
                  ),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  height: 52,
                  child: ListView.builder(
                    scrollDirection: Axis.horizontal,
                    itemCount: _icons.length,
                    itemBuilder: (context, index) {
                      final icon = _icons[index];
                      final isSelected = icon == _selectedIcon;
                      return BounceButton(
                        onTap: () => setState(() => _selectedIcon = icon),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 150),
                          margin: const EdgeInsets.only(right: 10),
                          width: 50,
                          decoration: BoxDecoration(
                            color: isSelected ? accentColor.withValues(alpha: 0.2) : cardColor,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: isSelected ? accentColor : borderColor,
                            ),
                          ),
                          child: Center(
                            child: Icon(
                              _ritualIconData(icon),
                              size: 22,
                              color: isSelected ? accentColor : mutedColor,
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
                const SizedBox(height: 32),

                // Submit Button
                SizedBox(
                  width: double.infinity,
                  child: BounceButton(
                    onTap: () {
                      if (_titleController.text.trim().isEmpty) return;
                      context.read<RitualProvider>().addRitual(
                        title: _titleController.text.trim(),
                        icon: _selectedIcon,
                        category: _selectedCategory,
                      );
                      Navigator.pop(context);
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [accentColor, Color(0xFF0891B2)],
                        ),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Center(
                        child: Text(
                          'ACTIVATE RITUAL',
                          style: GoogleFonts.orbitron(
                            color: Colors.white,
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
            ],
          ),
        ),
      ),
    );
  }
}

class _PresetRitualTile extends StatelessWidget {
  final String icon;
  final String title;
  final Color bgColor;
  final Color textColor;
  final VoidCallback onTap;

  const _PresetRitualTile({
    required this.icon,
    required this.title,
    required this.bgColor,
    required this.textColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return BounceButton(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(12),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 12),
        child: Row(
          children: [
            Icon(_ritualIconData(icon), color: textColor, size: 18),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                title,
                style: GoogleFonts.inter(
                  color: textColor,
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }
}