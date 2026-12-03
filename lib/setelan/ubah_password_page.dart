import 'package:flutter/material.dart';
import '../services/auth_service.dart';
import '../shared/nephora_ui.dart';

class UbahPasswordPage extends StatefulWidget {
  const UbahPasswordPage({super.key});

  @override
  State<UbahPasswordPage> createState() => _UbahPasswordPageState();
}

class _UbahPasswordPageState extends State<UbahPasswordPage> {
  final _formKey = GlobalKey<FormState>();
  final _currentController = TextEditingController();
  final _newController = TextEditingController();
  final _confirmController = TextEditingController();

  bool _obscureCurrent = true;
  bool _obscureNew = true;
  bool _obscureConfirm = true;
  bool _isSaving = false;
  String? _currentError;

  @override
  void dispose() {
    _currentController.dispose();
    _newController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  Future<void> _savePassword() async {
    if (_isSaving) return;
    setState(() => _currentError = null);
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSaving = true);
    final validCurrent = await AuthService.verifyCurrentPassword(
      _currentController.text,
    );
    if (!mounted) return;

    if (!validCurrent) {
      setState(() {
        _isSaving = false;
        _currentError = 'Kata sandi saat ini salah';
      });
      return;
    }

    await AuthService.resetPassword(newPassword: _newController.text);
    if (!mounted) return;
    Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: NephoraColors.background,
      body: NephoraPageBackground(
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const NephoraHeaderBar(
                    title: 'Ubah Kata Sandi',
                    showBackButton: true,
                  ),
                  const SizedBox(height: 18),
                  NephoraCard(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _PasswordField(
                          label: 'Kata Sandi Saat Ini',
                          hintText: 'Masukkan kata sandi saat ini',
                          controller: _currentController,
                          obscureText: _obscureCurrent,
                          errorText: _currentError,
                          onToggleObscure: () => setState(
                            () => _obscureCurrent = !_obscureCurrent,
                          ),
                          validator: AuthService.validateLoginPassword,
                        ),
                        const SizedBox(height: 14),
                        _PasswordField(
                          label: 'Kata Sandi Baru',
                          hintText: 'Minimal 6 karakter, huruf besar, kecil & angka',
                          controller: _newController,
                          obscureText: _obscureNew,
                          onToggleObscure: () =>
                              setState(() => _obscureNew = !_obscureNew),
                          validator: AuthService.validateStrongPassword,
                        ),
                        const SizedBox(height: 14),
                        _PasswordField(
                          label: 'Konfirmasi Kata Sandi Baru',
                          hintText: 'Ulangi kata sandi baru',
                          controller: _confirmController,
                          obscureText: _obscureConfirm,
                          onToggleObscure: () => setState(
                            () => _obscureConfirm = !_obscureConfirm,
                          ),
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return 'Konfirmasi kata sandi wajib diisi';
                            }
                            if (value != _newController.text) {
                              return 'Kata sandi baru tidak cocok';
                            }
                            return null;
                          },
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 22),
                  SizedBox(
                    height: 50,
                    child: ElevatedButton(
                      onPressed: _isSaving ? null : _savePassword,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: NephoraColors.primary,
                        foregroundColor: Colors.white,
                        elevation: 0,
                        shape: const StadiumBorder(),
                      ),
                      child: _isSaving
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2.2,
                                color: Colors.white,
                              ),
                            )
                          : const Text(
                              'Perbarui Kata Sandi',
                              style: TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w600,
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

class _PasswordField extends StatelessWidget {
  final String label;
  final String hintText;
  final TextEditingController controller;
  final bool obscureText;
  final VoidCallback onToggleObscure;
  final String? errorText;
  final String? Function(String?)? validator;

  const _PasswordField({
    required this.label,
    required this.hintText,
    required this.controller,
    required this.obscureText,
    required this.onToggleObscure,
    this.errorText,
    this.validator,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w500,
            color: NephoraColors.navy,
          ),
        ),
        const SizedBox(height: 6),
        TextFormField(
          controller: controller,
          obscureText: obscureText,
          validator: validator,
          style: const TextStyle(
            fontSize: 14,
            color: NephoraColors.textPrimary,
          ),
          decoration: InputDecoration(
            hintText: hintText,
            errorText: errorText,
            hintStyle: const TextStyle(
              fontSize: 13,
              color: Color(0xFF94A3B8),
            ),
            filled: true,
            fillColor: const Color(0xFFF3F6FA),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 14,
              vertical: 13,
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide.none,
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(
                color: NephoraColors.primary,
                width: 1.4,
              ),
            ),
            suffixIcon: IconButton(
              onPressed: onToggleObscure,
              icon: Icon(
                obscureText
                    ? Icons.visibility_off_outlined
                    : Icons.visibility_outlined,
                size: 19,
                color: NephoraColors.textMuted,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
