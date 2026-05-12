import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';

import '../models/vitality_model.dart';
import '../providers/vitality_provider.dart';
import 'bounce_button.dart';

class VitalityInputSheet extends StatefulWidget {
  const VitalityInputSheet({super.key});

  @override
  State<VitalityInputSheet> createState() => _VitalityInputSheetState();
}

class _VitalityInputSheetState extends State<VitalityInputSheet> {
  final _formKey = GlobalKey<FormState>();

  late TextEditingController _heightCtrl;
  late TextEditingController _weightCtrl;
  late TextEditingController _ageCtrl;

  late TextEditingController _stepsCtrl;
  late TextEditingController _screenCtrl;
  String _gender = 'male';
  double? _rawScreenTime;

  String _formatDuration(double? hours) {
    if (hours == null) return '';
    final h = hours.toInt();
    final m = ((hours - h) * 60).round();
    if (h == 0) return '${m}m';
    if (m == 0) return '${h}h';
    return '${h}h ${m}m';
  }

  @override
  void initState() {
    super.initState();
    final data = context.read<VitalityProvider>().data;
    _heightCtrl = TextEditingController(text: data.heightCm?.toString() ?? '');
    _weightCtrl = TextEditingController(text: data.weightKg?.toString() ?? '');
    _ageCtrl = TextEditingController(text: data.age?.toString() ?? '');

    _stepsCtrl = TextEditingController(text: data.walkingSteps?.toString() ?? '');
    _screenCtrl = TextEditingController(text: _formatDuration(data.screenTimeHours));
    _rawScreenTime = data.screenTimeHours;
    _gender = data.gender ?? 'male';

    // Start background sync
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<VitalityProvider>().syncHealthData();
    });
    
    context.read<VitalityProvider>().addListener(_onVitalityChanged);
  }

  void _onVitalityChanged() {
    if (!mounted) return;
    final provider = context.read<VitalityProvider>();
    
    // Update steps controller
    if (provider.data.walkingSteps != null && 
        _stepsCtrl.text != provider.data.walkingSteps.toString()) {
      setState(() {
        _stepsCtrl.text = provider.data.walkingSteps!.toString();
      });
    }



    // Update screen time controller
    if (provider.data.screenTimeHours != null && 
        provider.data.screenTimeHours != _rawScreenTime) {
      setState(() {
        _rawScreenTime = provider.data.screenTimeHours;
        _screenCtrl.text = _formatDuration(_rawScreenTime);
      });
    }
  }

  @override
  void dispose() {
    _heightCtrl.dispose();
    _weightCtrl.dispose();
    _ageCtrl.dispose();

    _stepsCtrl.dispose();
    _screenCtrl.dispose();
    try {
      context.read<VitalityProvider>().removeListener(_onVitalityChanged);
    } catch (_) {}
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
    final Color borderColor = isDark ? const Color(0xFF2D2550) : const Color(0xFFE5E7EB);
    const Color accentColor = Color(0xFF8B5CF6);

    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
      child: Material(
        color: bgColor,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 40), // Extra bottom padding for safety
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Handle
                Center(
                  child: Container(
                    width: 40, height: 4,
                    decoration: BoxDecoration(
                      color: borderColor,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                const SizedBox(height: 20),

                // Title
                Row(
                  children: [
                    const Icon(Icons.auto_awesome_rounded, size: 20, color: Color(0xFF8B5CF6)),
                    const SizedBox(width: 10),
                    Text(
                      'HEALTH PROFILE',
                      style: GoogleFonts.orbitron(
                        color: textColor,
                        fontSize: 16,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 2,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  'Your data helps calibrate Aura Force more accurately.',
                  style: GoogleFonts.inter(color: mutedColor, fontSize: 12),
                ),
                const SizedBox(height: 24),

                // Body measurements
                _SectionHeader(text: 'BODY MEASUREMENTS', color: mutedColor),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: _InputField(
                        controller: _heightCtrl,
                        label: 'Height (cm)',
                        hint: '170',
                        keyboardType: TextInputType.number,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _InputField(
                        controller: _weightCtrl,
                        label: 'Weight (kg)',
                        hint: '65',
                        keyboardType: TextInputType.number,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: _InputField(
                        controller: _ageCtrl,
                        label: 'Age',
                        hint: '20',
                        keyboardType: TextInputType.number,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Gender',
                            style: GoogleFonts.inter(color: mutedColor, fontSize: 12),
                          ),
                          const SizedBox(height: 6),
                          Row(
                            children: ['male', 'female', 'other'].map((g) {
                              final isSelected = g == _gender;
                              return Expanded(
                                child: GestureDetector(
                                  onTap: () => setState(() => _gender = g),
                                  child: AnimatedContainer(
                                    duration: const Duration(milliseconds: 150),
                                    margin: const EdgeInsets.only(right: 4),
                                    padding: const EdgeInsets.symmetric(vertical: 10),
                                    decoration: BoxDecoration(
                                      color: isSelected ? accentColor.withValues(alpha: 0.2) : cardColor,
                                      borderRadius: BorderRadius.circular(10),
                                      border: Border.all(
                                        color: isSelected ? accentColor : borderColor,
                                      ),
                                    ),
                                    child: Center(
                                      child: Text(
                                        g[0].toUpperCase() + g.substring(1),
                                        style: GoogleFonts.inter(
                                          color: isSelected ? Colors.white : mutedColor,
                                          fontSize: 10,
                                          fontWeight: isSelected ? FontWeight.w700 : FontWeight.normal,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              );
                            }).toList(),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),

                // Lifestyle inputs
                _SectionHeader(text: 'LIFESTYLE AVERAGES', color: mutedColor),
                const SizedBox(height: 12),
                Consumer<VitalityProvider>(
                  builder: (context, provider, _) {
                    return _InputField(
                      controller: _stepsCtrl,
                      label: 'Steps (Today)',
                      hint: provider.isSyncing ? 'Syncing...' : '0',
                      keyboardType: TextInputType.number,
                      readOnly: true,
                      suffixIcon: provider.isSyncing 
                        ? const SizedBox(
                            width: 14, height: 14,
                            child: CircularProgressIndicator(strokeWidth: 2, color: accentColor),
                          )
                        : (provider.syncError != null 
                            ? const Icon(Icons.error_outline, color: Colors.red, size: 18)
                            : const Icon(Icons.check_circle_outline, color: Colors.green, size: 18)),
                    );
                  }
                ),
                
                // Connection Status / Action Button
                Consumer<VitalityProvider>(
                  builder: (context, provider, _) {
                    if (provider.syncError != null) {
                      return Padding(
                        padding: const EdgeInsets.only(top: 8),
                        child: Row(
                          children: [
                            const Icon(Icons.error_outline, color: Colors.redAccent, size: 14),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                provider.syncError ?? 'Connection error.',
                                style: GoogleFonts.inter(color: Colors.redAccent, fontSize: 10),
                              ),
                            ),
                            TextButton(
                              onPressed: () => provider.syncHealthData(),
                              child: Text('Retry', style: GoogleFonts.inter(fontSize: 10, color: accentColor, fontWeight: FontWeight.bold)),
                            ),
                            TextButton(
                              onPressed: () => provider.openHealthSettings(),
                              child: Text('Setup', style: GoogleFonts.inter(fontSize: 10, color: accentColor)),
                            ),
                          ],
                        ),
                      );
                    }
                    
                    if (provider.data.walkingSteps == null && !provider.isSyncing) {
                      return Padding(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        child: GestureDetector(
                          onTap: () => provider.syncHealthData(),
                          child: Container(
                            padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
                            decoration: BoxDecoration(
                              color: accentColor.withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(color: accentColor.withValues(alpha: 0.3)),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(Icons.settings_bluetooth, size: 16, color: accentColor),
                                const SizedBox(width: 8),
                                Text(
                                  'CONNECT HEALTH DATA',
                                  style: GoogleFonts.orbitron(
                                    fontSize: 10,
                                    fontWeight: FontWeight.w700,
                                    color: accentColor,
                                    letterSpacing: 1,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    }
                    return const SizedBox.shrink();
                  }
                ),
                const SizedBox(height: 12),

                Consumer<VitalityProvider>(
                  builder: (context, provider, _) {
                    return _InputField(
                      controller: _screenCtrl,
                      label: 'Screen time (hours/day avg)',
                      hint: provider.isSyncing ? 'Syncing...' : '0',
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                      readOnly: true,
                      suffixIcon: provider.isSyncing 
                        ? const SizedBox(
                            width: 14, height: 14,
                            child: CircularProgressIndicator(strokeWidth: 2, color: accentColor),
                          )
                        : (provider.syncError != null && provider.syncError!.contains('Screen time')
                            ? const Icon(Icons.error_outline, color: Colors.red, size: 18)
                            : const Icon(Icons.check_circle_outline, color: Colors.green, size: 18)),
                    );
                  }
                ),
                const SizedBox(height: 32),

                // Save
                SizedBox(
                  width: double.infinity,
                  child: BounceButton(
                    onTap: _save,
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [Color(0xFF8B5CF6), Color(0xFF5B21B6)], // Always Purple
                        ),
                        borderRadius: BorderRadius.circular(16),
                        boxShadow: [
                          BoxShadow(
                            color: const Color(0xFF8B5CF6).withValues(alpha: 0.4),
                            blurRadius: 16,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Center(
                        child: Text(
                          'SAVE PROFILE',
                          style: GoogleFonts.orbitron(
                            color: Colors.white, // Always White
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
    );
  }

  void _save() {
    HapticFeedback.heavyImpact();
    final vitalityP = context.read<VitalityProvider>();
    final newData = VitalityData(
      heightCm: double.tryParse(_heightCtrl.text),
      weightKg: double.tryParse(_weightCtrl.text),
      age: int.tryParse(_ageCtrl.text),

      walkingSteps: int.tryParse(_stepsCtrl.text),
      screenTimeHours: _rawScreenTime,
      gender: _gender,
    );
    vitalityP.saveVitalityData(newData);
    Navigator.pop(context);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.check_circle_rounded, size: 18, color: Colors.white),
            const SizedBox(width: 8),
            Text(
              'Aura Force profile updated!',
              style: GoogleFonts.inter(
                color: Colors.white,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String text;
  final Color color;
  const _SectionHeader({required this.text, required this.color});

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: GoogleFonts.orbitron(
        color: color,
        fontSize: 10,
        fontWeight: FontWeight.w700,
        letterSpacing: 2,
      ),
    );
  }
}

// Fixed InputField that ignores global theme
class _InputField extends StatelessWidget {
  final TextEditingController controller;
  final String label;
  final String hint;
  final TextInputType keyboardType;
  final bool readOnly;
  final Widget? suffixIcon;

  const _InputField({
    required this.controller,
    required this.label,
    required this.hint,
    required this.keyboardType,
    this.readOnly = false,
    this.suffixIcon,
  });

  @override
  Widget build(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    
    final Color cardColor = isDark ? const Color(0xFF242145) : const Color(0xFFF3F4F6);
    final Color textColor = isDark ? Colors.white : Colors.black;
    final Color mutedColor = isDark ? Colors.white70 : Colors.black54;
    final Color borderColor = isDark ? const Color(0xFF2D2550) : const Color(0xFFE5E7EB);
    const Color accentColor = Color(0xFF8B5CF6);

    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      readOnly: readOnly,
      style: GoogleFonts.inter(color: textColor, fontSize: 14),
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        labelStyle: TextStyle(color: mutedColor),
        hintStyle: TextStyle(color: mutedColor),
        suffixIcon: suffixIcon != null 
          ? Padding(padding: const EdgeInsets.all(12), child: suffixIcon) 
          : null,
        filled: true,
        fillColor: cardColor,
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: borderColor),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: readOnly ? borderColor : accentColor, width: 2),
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: borderColor),
        ),
      ),
    );
  }
}