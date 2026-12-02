import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../services/auth_service.dart';
import 'login_page.dart';
import 'verify_account_page.dart';

class GantiPasswordPage extends StatefulWidget {
  const GantiPasswordPage({super.key});

  @override
  State<GantiPasswordPage> createState() => _GantiPasswordPageState();
}

class _GantiPasswordPageState extends State<GantiPasswordPage> {
  final _formKey = GlobalKey<FormState>();
  final _noRmController = TextEditingController();
  final _phoneController = TextEditingController();
  bool _isLoading = false;

  @override
  void dispose() {
    _noRmController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  Future<void> _handleVerify() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);
    final isMatched = await AuthService.verifyUser(
      noRm: _noRmController.text,
      phone: _phoneController.text,
    );
    if (!mounted) return;
    setState(() => _isLoading = false);

    if (isMatched) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => VerifyAccountPage(
            noRm: _noRmController.text.trim(),
          ),
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Data akun tidak ditemukan. Periksa kembali No. RM dan nomor telepon Anda.',
          ),
          backgroundColor: Color(0xFFD92D20),
          behavior: SnackBarBehavior.floating,
        ),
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
                  'Ganti Kata Sandi',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF0D1B34),
                  ),
                ),
                const SizedBox(height: 10),
                const Text(
                  'Masukkan Nomor Rekam Medis dan nomor telepon terdaftar untuk verifikasi akun Anda',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 14,
                    height: 1.5,
                    color: Color(0xFF6B7280),
                  ),
                ),
                const SizedBox(height: 36),
                AuthTextField(
                  label: 'Nomor Rekam Medis',
                  hintText: 'Masukkan Nomor Rekam Medis',
                  controller: _noRmController,
                  validator: AuthService.validateNoRm,
                ),
                const SizedBox(height: 20),
                AuthTextField(
                  label: 'Nomor Telepon',
                  hintText: 'Masukkan Nomor Telepon',
                  controller: _phoneController,
                  keyboardType: TextInputType.phone,
                  maxLength: 15,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  validator: AuthService.validatePhone,
                ),
                const SizedBox(height: 36),
                AuthButton(
                  text: 'Lanjutkan',
                  isLoading: _isLoading,
                  onPressed: _handleVerify,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
