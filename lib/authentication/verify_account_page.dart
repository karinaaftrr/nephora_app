import 'package:flutter/material.dart';
import '../services/auth_service.dart';
import 'login_page.dart';
import 'new_password_page.dart';

class VerifyAccountPage extends StatelessWidget {
  final String noRm;

  const VerifyAccountPage({
    super.key,
    required this.noRm,
  });

  @override
  Widget build(BuildContext context) {
    final maskedNoRm = AuthService.maskNoRm(noRm);

    return Scaffold(
      backgroundColor: const Color(0xFFFFFFFF),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Align(
                alignment: Alignment.centerLeft,
                child: AuthBackButton(),
              ),
              const SizedBox(height: 44),
              Center(
                child: Container(
                  width: 92,
                  height: 92,
                  decoration: const BoxDecoration(
                    color: Color(0xFFEAF3FF),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.verified_user_rounded,
                    size: 46,
                    color: Color(0xFF0077FF),
                  ),
                ),
              ),
              const SizedBox(height: 28),
              const Text(
                'Akun Terverifikasi',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF0D1B34),
                ),
              ),
              const SizedBox(height: 10),
              const Text(
                'Data pasien berhasil ditemukan untuk Nomor Rekam Medis',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 14,
                  height: 1.5,
                  color: Color(0xFF6B7280),
                ),
              ),
              const SizedBox(height: 6),
              Text(
                maskedNoRm,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF0077FF),
                  letterSpacing: 1.2,
                ),
              ),
              const SizedBox(height: 40),
              AuthButton(
                text: 'Buat Kata Sandi Baru',
                onPressed: () {
                  Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const NewPasswordPage(),
                    ),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
