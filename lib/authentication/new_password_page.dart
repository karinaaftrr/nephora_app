import 'package:flutter/material.dart';
import '../services/auth_service.dart';
import 'login_page.dart';

class NewPasswordPage extends StatefulWidget {
  const NewPasswordPage({super.key});

  @override
  State<NewPasswordPage> createState() => _NewPasswordPageState();
}

class _NewPasswordPageState extends State<NewPasswordPage> {
  final _formKey = GlobalKey<FormState>();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  bool _obscurePassword = true;
  bool _obscureConfirmPassword = true;
  bool _isLoading = false;

  @override
  void dispose() {
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  Future<void> _handleSavePassword() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);
    final updated = await AuthService.resetPassword(
      newPassword: _passwordController.text,
    );
    if (!mounted) return;
    setState(() => _isLoading = false);

    if (updated) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Kata sandi berhasil diperbarui. Silakan masuk kembali.',
          ),
          backgroundColor: Color(0xFF0077FF),
          behavior: SnackBarBehavior.floating,
        ),
      );
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (context) => const LoginPage()),
        (route) => false,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFFFFFF),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Align(
                  alignment: Alignment.centerLeft,
                  child: AuthBackButton(),
                ),
                const SizedBox(height: 28),
                const Text(
                  'Kata Sandi Baru',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF0D1B34),
                  ),
                ),
                const SizedBox(height: 10),
                const Text(
                  'Buat kata sandi baru yang kuat untuk menjaga keamanan akun Anda',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 14,
                    height: 1.5,
                    color: Color(0xFF6B7280),
                  ),
                ),
                const SizedBox(height: 36),
                AuthTextField(
                  label: 'Kata Sandi Baru',
                  hintText: 'Masukkan kata sandi baru',
                  controller: _passwordController,
                  obscureText: _obscurePassword,
                  onToggleObscure: () {
                    setState(() {
                      _obscurePassword = !_obscurePassword;
                    });
                  },
                  validator: AuthService.validateStrongPassword,
                ),
                const SizedBox(height: 20),
                AuthTextField(
                  label: 'Konfirmasi Kata Sandi',
                  hintText: 'Masukkan kembali kata sandi',
                  controller: _confirmPasswordController,
                  obscureText: _obscureConfirmPassword,
                  onToggleObscure: () {
                    setState(() {
                      _obscureConfirmPassword = !_obscureConfirmPassword;
                    });
                  },
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Konfirmasi kata sandi wajib diisi';
                    }
                    if (value != _passwordController.text) {
                      return 'Konfirmasi kata sandi tidak sama';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 18),
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF3F6FA),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Ketentuan kata sandi:',
                        style: TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF0D1B34),
                        ),
                      ),
                      SizedBox(height: 6),
                      Text(
                        '• Minimal 6 karakter',
                        style: TextStyle(
                          fontSize: 12.5,
                          height: 1.5,
                          color: Color(0xFF333333),
                        ),
                      ),
                      Text(
                        '• Mengandung huruf besar dan huruf kecil',
                        style: TextStyle(
                          fontSize: 12.5,
                          height: 1.5,
                          color: Color(0xFF333333),
                        ),
                      ),
                      Text(
                        '• Mengandung minimal satu angka',
                        style: TextStyle(
                          fontSize: 12.5,
                          height: 1.5,
                          color: Color(0xFF333333),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 32),
                AuthButton(
                  text: 'Simpan Perubahan',
                  isLoading: _isLoading,
                  onPressed: _handleSavePassword,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
