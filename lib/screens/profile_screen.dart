import 'package:flutter/material.dart';

import '../core/app_colors.dart';
import '../core/app_theme.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('Tentang Aplikasi')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            // ── App Logo & Name ──
            Container(
              width: 90,
              height: 90,
              decoration: BoxDecoration(
                color: AppColors.softGreen,
                borderRadius: BorderRadius.circular(22),
                border: Border.all(color: AppColors.primary, width: 2),
              ),
              child: const Icon(
                Icons.eco_rounded,
                color: AppColors.primary,
                size: 48,
              ),
            ),
            const SizedBox(height: 14),
            Text(
              'SawiCare',
              style: AppTextStyles.heading1.copyWith(
                color: AppColors.primary,
                fontSize: 26,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'Smart Farming Assistant',
              style: AppTextStyles.body.copyWith(
                color: AppColors.textSoft,
                fontSize: 13,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 6),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              decoration: BoxDecoration(
                color: AppColors.primary.withValues(alpha: .1),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                'Versi 1.0.0',
                style: AppTextStyles.body.copyWith(
                  color: AppColors.primary,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            const SizedBox(height: 24),

            // ── Deskripsi ──
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.info_outline_rounded,
                            color: AppColors.primary, size: 20),
                        const SizedBox(width: 8),
                        Text(
                          'Tentang SawiCare',
                          style: AppTextStyles.heading2.copyWith(fontSize: 16),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'SawiCare adalah aplikasi mobile berbasis kecerdasan buatan yang dirancang khusus untuk mendeteksi hama dan penyakit pada tanaman sawi (Brassica rapa) secara otomatis melalui deteksi gambar menggunakan metode YOLOv8 (You Only Look Once versi 8).\n\n'
                      'Nama aplikasi ini merupakan gabungan dari kata "Sawi" yang merujuk pada tanaman target dan "Care" yang berarti merawat, sehingga secara keseluruhan mencerminkan misi utama aplikasi yaitu membantu petani dalam merawat dan menjaga kesehatan tanaman sawi mereka dengan cara yang mudah, cepat, dan akurat.\n\n'
                      'Cara kerjanya dimulai dari pengguna yang mengambil foto daun sawi menggunakan kamera smartphone, kemudian gambar tersebut diproses dan dianalisis oleh model YOLOv8 yang telah dilatih menggunakan dataset gambar hama dan penyakit sawi yang dianotasi dengan bounding box, sehingga sistem mampu mengidentifikasi berbagai jenis gangguan seperti ulat daun dan bercak daun dengan tingkat akurasi mAP di atas 90%.',
                      style: AppTextStyles.body.copyWith(
                        height: 1.6,
                        color: AppColors.textSoft,
                      ),
                      textAlign: TextAlign.justify,
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            // ── Fitur Utama ──
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.star_rounded,
                            color: AppColors.primary, size: 20),
                        const SizedBox(width: 8),
                        Text(
                          'Fitur Utama',
                          style: AppTextStyles.heading2.copyWith(fontSize: 16),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    _FeatureItem(
                      icon: Icons.camera_alt_rounded,
                      title: 'Deteksi Otomatis',
                      description:
                          'Deteksi hama dan penyakit sawi secara real-time menggunakan kamera smartphone.',
                    ),
                    _FeatureItem(
                      icon: Icons.healing_rounded,
                      title: 'Rekomendasi Penanganan',
                      description:
                          'Saran penggunaan pestisida atau fungisida yang sesuai untuk setiap jenis gangguan.',
                    ),
                    _FeatureItem(
                      icon: Icons.history_rounded,
                      title: 'Riwayat Deteksi',
                      description:
                          'Pantau perkembangan kondisi tanaman dari waktu ke waktu.',
                    ),
                    _FeatureItem(
                      icon: Icons.psychology_rounded,
                      title: 'AI YOLOv8',
                      description:
                          'Model deep learning YOLOv8 dengan akurasi mAP di atas 90%.',
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            // ── Misi ──
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.flag_rounded,
                            color: AppColors.primary, size: 20),
                        const SizedBox(width: 8),
                        Text(
                          'Misi Kami',
                          style: AppTextStyles.heading2.copyWith(fontSize: 16),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'SawiCare hadir sebagai solusi teknologi pertanian cerdas (smart farming) yang komprehensif guna meminimalkan kerugian akibat serangan hama dan penyakit sekaligus meningkatkan produktivitas budidaya sawi di Indonesia.',
                      style: AppTextStyles.body.copyWith(
                        height: 1.6,
                        color: AppColors.textSoft,
                      ),
                      textAlign: TextAlign.justify,
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),

            // ── Footer ──
            Text(
              '© 2026 SawiCare. All rights reserved.',
              style: AppTextStyles.body.copyWith(
                color: AppColors.muted,
                fontSize: 11,
              ),
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }
}

class _FeatureItem extends StatelessWidget {
  const _FeatureItem({
    required this.icon,
    required this.title,
    required this.description,
  });

  final IconData icon;
  final String title;
  final String description;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: AppColors.softGreen,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: AppColors.primary, size: 18),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: AppTextStyles.body.copyWith(
                    fontWeight: FontWeight.w600,
                    fontSize: 13,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  description,
                  style: AppTextStyles.body.copyWith(
                    color: AppColors.textSoft,
                    fontSize: 12,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
