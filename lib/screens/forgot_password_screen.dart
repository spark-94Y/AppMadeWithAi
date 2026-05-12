import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import '../providers/auth_provider.dart';
import '../theme/app_colors.dart';

class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  final _usernameCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _newPasswordCtrl = TextEditingController();
  final _confirmPasswordCtrl = TextEditingController();

  bool _obscureNew = true;
  bool _obscureConfirm = true;
  bool _isLoading = false;
  String? _errorMessage;
  String? _successMessage;

  // Two-step flow
  bool _identityVerified = false;
  String? _maskedEmail;

  Future<void> _verifyIdentity() async {
    final username = _usernameCtrl.text.trim();
    if (username.isEmpty) {
      setState(() => _errorMessage = 'Please enter your username.');
      return;
    }

    setState(() {
      _errorMessage = null;
      _isLoading = true;
    });

    final authP = context.read<AuthProvider>();
    final result = authP.verifyRecoveryIdentity(username);

    // Simulates a brief delay for UX
    await Future.delayed(const Duration(milliseconds: 300));

    if (result.error != null) {
      setState(() {
        _errorMessage = result.error;
        _isLoading = false;
      });
    } else {
      setState(() {
        _identityVerified = true;
        _maskedEmail = result.maskedEmail;
        _isLoading = false;
      });
    }
  }

  Future<void> _resetPassword() async {
    final email = _emailCtrl.text.trim();
    final newPass = _newPasswordCtrl.text;
    final confirmPass = _confirmPasswordCtrl.text;

    if (email.isEmpty) {
      setState(() => _errorMessage = 'Please enter your recovery email.');
      return;
    }
    if (newPass.isEmpty) {
      setState(() => _errorMessage = 'Please enter a new password.');
      return;
    }
    if (newPass != confirmPass) {
      setState(() => _errorMessage = 'Passwords do not match.');
      return;
    }

    setState(() {
      _errorMessage = null;
      _isLoading = true;
    });

    final authP = context.read<AuthProvider>();
    final error = await authP.resetPassword(
      username: _usernameCtrl.text.trim(),
      email: email,
      newPassword: newPass,
    );

    if (error != null) {
      setState(() {
        _errorMessage = error;
        _isLoading = false;
      });
    } else {
      setState(() {
        _successMessage = 'Password reset successful! You can now log in.';
        _isLoading = false;
      });

      // Navigate back after a brief pause
      await Future.delayed(const Duration(seconds: 2));
      if (mounted) Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: context.colors.bgPrimary,
      body: Container(
        decoration: BoxDecoration(gradient: context.colors.bgGradient),
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(30),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // Back button
                  Align(
                    alignment: Alignment.centerLeft,
                    child: IconButton(
                      icon: Icon(Icons.arrow_back_ios_new_rounded, color: context.colors.textPrimary),
                      onPressed: () => Navigator.pop(context),
                    ),
                  ),
                  const SizedBox(height: 10),

                  // Header
                  Icon(
                    Icons.lock_reset_rounded,
                    size: 56,
                    color: context.colors.auraViolet,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'RECOVER ACCESS',
                    style: GoogleFonts.orbitron(
                      color: context.colors.auraNeon,
                      fontSize: 22,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 3,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    _identityVerified
                        ? 'Verify your email to reset password'
                        : 'Enter your username to begin recovery',
                    style: GoogleFonts.inter(
                      color: context.colors.textMuted,
                      fontSize: 13,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 40),

                  // ─── Step 1: Username ───────────────
                  _buildTextField(
                    controller: _usernameCtrl,
                    label: 'Username',
                    icon: Icons.person_outline,
                    enabled: !_identityVerified,
                  ),

                  // ─── Step 2: Email + New Password ───
                  if (_identityVerified) ...[
                    const SizedBox(height: 16),

                    // Masked email hint
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                      decoration: BoxDecoration(
                        color: context.colors.auraViolet.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: context.colors.auraViolet.withValues(alpha: 0.25),
                        ),
                      ),
                      child: Row(
                        children: [
                          Icon(Icons.info_outline_rounded, color: context.colors.auraViolet, size: 18),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              'Enter the full email matching: $_maskedEmail',
                              style: GoogleFonts.inter(
                                color: context.colors.auraViolet,
                                fontSize: 12,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),

                    _buildTextField(
                      controller: _emailCtrl,
                      label: 'Recovery Email',
                      icon: Icons.email_outlined,
                      keyboardType: TextInputType.emailAddress,
                    ),
                    const SizedBox(height: 16),
                    _buildTextField(
                      controller: _newPasswordCtrl,
                      label: 'New Password',
                      icon: Icons.lock_outline,
                      isPassword: true,
                      obscure: _obscureNew,
                      onToggleObscure: () => setState(() => _obscureNew = !_obscureNew),
                    ),
                    const SizedBox(height: 16),
                    _buildTextField(
                      controller: _confirmPasswordCtrl,
                      label: 'Confirm New Password',
                      icon: Icons.lock_outline,
                      isPassword: true,
                      obscure: _obscureConfirm,
                      onToggleObscure: () => setState(() => _obscureConfirm = !_obscureConfirm),
                    ),
                  ],

                  // ─── Error / Success Messages ──────
                  if (_errorMessage != null) ...[
                    const SizedBox(height: 20),
                    Text(
                      _errorMessage!,
                      style: const TextStyle(color: Colors.redAccent, fontSize: 13),
                      textAlign: TextAlign.center,
                    ),
                  ],
                  if (_successMessage != null) ...[
                    const SizedBox(height: 20),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                      decoration: BoxDecoration(
                        color: context.colors.accentEmerald.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: context.colors.accentEmerald.withValues(alpha: 0.3),
                        ),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.check_circle_outline_rounded, color: context.colors.accentEmerald, size: 18),
                          const SizedBox(width: 8),
                          Text(
                            _successMessage!,
                            style: GoogleFonts.inter(
                              color: context.colors.accentEmerald,
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],

                  // ─── Action Button ─────────────────
                  const SizedBox(height: 30),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: _isLoading || _successMessage != null
                          ? null
                          : (_identityVerified ? _resetPassword : _verifyIdentity),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: context.colors.auraViolet,
                        disabledBackgroundColor: context.colors.auraViolet.withValues(alpha: 0.4),
                        padding: const EdgeInsets.symmetric(vertical: 18),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(15),
                        ),
                        elevation: 6,
                        shadowColor: context.colors.auraViolet.withValues(alpha: 0.4),
                      ),
                      child: _isLoading
                          ? const SizedBox(
                              width: 20, height: 20,
                              child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                            )
                          : Text(
                              _identityVerified ? 'RESET PASSWORD' : 'VERIFY IDENTITY',
                              style: GoogleFonts.orbitron(
                                fontWeight: FontWeight.w800,
                                letterSpacing: 2,
                                color: Colors.white,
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

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    bool isPassword = false,
    bool? obscure,
    VoidCallback? onToggleObscure,
    bool enabled = true,
    TextInputType? keyboardType,
  }) {
    return Opacity(
      opacity: enabled ? 1.0 : 0.5,
      child: Container(
        decoration: BoxDecoration(
          color: context.colors.bgCard,
          borderRadius: BorderRadius.circular(15),
          border: Border.all(color: context.colors.borderColor),
        ),
        child: TextField(
          controller: controller,
          enabled: enabled,
          obscureText: isPassword ? (obscure ?? true) : false,
          keyboardType: keyboardType,
          style: GoogleFonts.inter(color: context.colors.textPrimary),
          decoration: InputDecoration(
            labelText: label,
            labelStyle: GoogleFonts.inter(color: context.colors.textMuted, fontSize: 13),
            prefixIcon: Icon(icon, color: context.colors.auraViolet, size: 20),
            suffixIcon: isPassword
                ? IconButton(
                    icon: Icon(
                      (obscure ?? true) ? Icons.visibility_off_rounded : Icons.visibility_rounded,
                      color: context.colors.textMuted,
                      size: 18,
                    ),
                    onPressed: onToggleObscure,
                  )
                : null,
            border: InputBorder.none,
            contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
          ),
        ),
      ),
    );
  }
}
