import 'package:flutter/material.dart';

import '../core/app_colors.dart';
import '../core/app_theme.dart';
import '../widgets/menu_card_widget.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({
    super.key,
    required this.onNavigate,
    required this.onOpenCamera,
    required this.onOpenGallery,
  });

  final ValueChanged<int> onNavigate;
  final VoidCallback onOpenCamera;
  final VoidCallback onOpenGallery;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SingleChildScrollView(
        child: Column(
          children: [
            const _HomeTopBar(),
            _GreetingHeader(onOpenProfile: () => onNavigate(3)),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 18, 16, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Menu Utama', style: AppTextStyles.heading2),
                  const SizedBox(height: 12),
                  GridView.count(
                    crossAxisCount: 2,
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                    childAspectRatio: 1.08,
                    physics: const NeverScrollableScrollPhysics(),
                    shrinkWrap: true,
                    children: [
                      MenuCardWidget(
                        icon: Icons.camera_alt_rounded,
                        title: 'Deteksi Kamera',
                        subtitle: 'Ambil foto daun langsung',
                        onTap: onOpenCamera,
                      ),
                      MenuCardWidget(
                        icon: Icons.photo_library_rounded,
                        title: 'Upload Gambar',
                        subtitle: 'Pilih gambar dari galeri',
                        onTap: onOpenGallery,
                      ),
                      MenuCardWidget(
                        icon: Icons.history_rounded,
                        title: 'Riwayat Deteksi',
                        subtitle: 'Lihat hasil deteksi sebelumnya',
                        onTap: () => onNavigate(1),
                      ),
                      MenuCardWidget(
                        icon: Icons.menu_book_rounded,
                        title: 'Informasi Penyakit',
                        subtitle: 'Pelajari hama dan penyakit sawi',
                        onTap: () => onNavigate(2),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _HomeTopBar extends StatelessWidget {
  const _HomeTopBar();

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 56,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFF2E7D32), Color(0xFF1B6E25)],
        ),
      ),
      child: const Center(
        child: Text(
          'Beranda',
          style: TextStyle(
            color: AppColors.white,
            fontSize: 18,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }
}

class _GreetingHeader extends StatelessWidget {
  const _GreetingHeader({required this.onOpenProfile});

  final VoidCallback onOpenProfile;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 178,
      width: double.infinity,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [AppColors.white, AppColors.backgroundWarm],
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(18, 18, 18, 16),
        child: Row(
          children: [
            Expanded(
              child: Padding(
                padding: const EdgeInsets.only(right: 12),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Halo, Petani!',
                      style: AppTextStyles.heading2.copyWith(
                        fontSize: 23,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Deteksi hama dan penyakit pada tanaman sawi dengan mudah dan cepat.',
                      style: AppTextStyles.body.copyWith(
                        color: AppColors.textDark,
                        height: 1.35,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Container(
              width: 132,
              height: 132,
              decoration: BoxDecoration(
                color: AppColors.softGreen,
                borderRadius: BorderRadius.circular(30),
                border: Border.all(
                  color: AppColors.primary.withValues(alpha: .14),
                ),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.primary.withValues(alpha: .12),
                    blurRadius: 18,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              clipBehavior: Clip.antiAlias,
              child: Image.asset(
                'assets/icons/farmer_logo.png',
                fit: BoxFit.cover,
                alignment: const Alignment(0, -0.18),
                errorBuilder: (context, error, stackTrace) => Container(
                  alignment: Alignment.center,
                  child: const Icon(
                    Icons.agriculture_rounded,
                    color: AppColors.primary,
                    size: 72,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

