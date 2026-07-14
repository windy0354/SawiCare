import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../core/app_colors.dart';
import '../core/app_theme.dart';
import '../state/auth_state.dart';
import 'main_shell_screen.dart';

class WelcomeScreen extends StatefulWidget {
  const WelcomeScreen({super.key});

  @override
  State<WelcomeScreen> createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends State<WelcomeScreen> {
  bool _isSubmitting = false;

  Future<void> _signInWithGoogle() async {
    setState(() => _isSubmitting = true);
    try {
      await context.read<AuthState>().signInWithGoogle();
      if (!mounted) return;
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const MainShellScreen()),
      );
    } catch (error) {
      if (!mounted) return;
      final message = error is PlatformException
          ? 'Google gagal: ${error.code}. ${error.message ?? 'Cek konfigurasi OAuth.'}'
          : 'Autentikasi Google belum berhasil. Coba lagi.';
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(message)));
    } finally {
      if (mounted) {
        setState(() => _isSubmitting = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundWarm,
      body: SafeArea(
        child: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [AppColors.white, AppColors.backgroundWarm],
            ),
          ),
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Spacer(),
                Text(
                  'SawiCare',
                  textAlign: TextAlign.center,
                  style: AppTextStyles.heading1.copyWith(
                    color: AppColors.primary,
                    fontSize: 44,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  'Deteksi Hama dan Penyakit\npada Sayuran Sawi',
                  textAlign: TextAlign.center,
                  style: AppTextStyles.body.copyWith(fontSize: 17),
                ),
                const SizedBox(height: 42),
                SizedBox(
                  height: 56,
                  child: OutlinedButton.icon(
                    onPressed: _isSubmitting ? null : _signInWithGoogle,
                    icon: const Icon(Icons.g_mobiledata_rounded, size: 34),
                    label: Text(
                      _isSubmitting
                          ? 'Memproses...'
                          : 'Masuk / Daftar dengan Google',
                    ),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.textDark,
                      backgroundColor: AppColors.white,
                      side: const BorderSide(color: AppColors.cardBorder),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                      textStyle: AppTextStyles.heading2.copyWith(fontSize: 16),
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                Text(
                  'Login dan registrasi hanya menggunakan akun Google.',
                  textAlign: TextAlign.center,
                  style: AppTextStyles.body.copyWith(
                    color: AppColors.textSoft,
                    fontSize: 12,
                  ),
                ),
                const Spacer(),
                Text(
                  'v1.0.0',
                  textAlign: TextAlign.center,
                  style: AppTextStyles.body.copyWith(
                    color: AppColors.textSoft,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
