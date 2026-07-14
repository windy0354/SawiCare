import 'package:flutter/material.dart';

import '../core/app_colors.dart';
import '../core/app_theme.dart';
import '../models/detection.dart';
import '../models/detection_result.dart';
import '../widgets/primary_button.dart';
import '../widgets/result_widgets.dart';

class ResultScreen extends StatelessWidget {
  const ResultScreen({super.key, required this.result});

  final DetectionResult result;

  void _onSavePressed(BuildContext context) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Hasil sudah tersimpan di riwayat.')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final defects = result.defects;
    final groups = result.groupedDefects;
    
    final allGroups = <String, List<Detection>>{};
    for (final d in result.detections) {
      allGroups.putIfAbsent(d.label, () => []).add(d);
    }
    final totalUniqueAreas = allGroups.length;
    
    final hasDefect = result.hasDefect;

    // Highest confidence detection for main label
    final topDetection = result.detections.isEmpty
        ? null
        : result.detections.first;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('Hasil Deteksi')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.only(bottom: 112),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // ── Image with all bounding boxes ──
            Container(
              color: Colors.black,
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 28),
              child: DetectionImagePreview(result: result),
            ),

            // ── Summary card ──
            Transform.translate(
              offset: const Offset(0, -24),
              child: Container(
                margin: const EdgeInsets.symmetric(horizontal: 16),
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: AppColors.white,
                  borderRadius: BorderRadius.circular(22),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: .08),
                      blurRadius: 20,
                      offset: const Offset(0, 10),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(
                          'Hasil Deteksi',
                          style: AppTextStyles.heading2.copyWith(
                            fontSize: 18,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const Spacer(),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: hasDefect
                                ? AppColors.warning.withValues(alpha: .15)
                                : AppColors.primary.withValues(alpha: .15),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            '$totalUniqueAreas area',
                            style: AppTextStyles.body.copyWith(
                              color: hasDefect
                                  ? AppColors.warning
                                  : AppColors.primary,
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),

                    // Show grouped summary per label
                    ...groups.entries.map((entry) {
                      final label = entry.key;
                      final detections = entry.value;
                      final sample = detections.first;
                      final avgConf = detections
                              .map((d) => d.confidence)
                              .reduce((a, b) => a + b) /
                          detections.length *
                          100;

                      return Container(
                        margin: const EdgeInsets.only(bottom: 10),
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: sample.isDefect
                              ? AppColors.warning.withValues(alpha: .08)
                              : AppColors.softGreen,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: AppColors.cardBorder),
                        ),
                        child: Row(
                          children: [
                            CircleAvatar(
                              radius: 24,
                              backgroundColor: sample.isDefect
                                  ? AppColors.warning
                                  : AppColors.primary,
                              child: Icon(
                                sample.isDefect
                                    ? Icons.bug_report_rounded
                                    : Icons.eco_rounded,
                                color: AppColors.white,
                                size: 22,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    sample.displayName,
                                    style: AppTextStyles.heading2.copyWith(
                                      fontSize: 17,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    '${detections.length} titik terdeteksi',
                                    style: AppTextStyles.body.copyWith(
                                      color: AppColors.textSoft,
                                      fontSize: 12,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                Text(
                                  '${avgConf.toStringAsFixed(0)}%',
                                  style: AppTextStyles.heading1.copyWith(
                                    color: sample.isDefect
                                        ? AppColors.warning
                                        : AppColors.primary,
                                    fontSize: 22,
                                  ),
                                ),
                                Text(
                                  'Rata-rata',
                                  style: AppTextStyles.body.copyWith(
                                    color: AppColors.muted,
                                    fontSize: 11,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      );
                    }),

                    // If no defects detected
                    if (topDetection == null)
                      Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: AppColors.softGreen,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: AppColors.cardBorder),
                        ),
                        child: Row(
                          children: [
                            const CircleAvatar(
                              radius: 24,
                              backgroundColor: AppColors.primary,
                              child: Icon(Icons.eco_rounded,
                                  color: AppColors.white, size: 22),
                            ),
                            const SizedBox(width: 12),
                            Text(
                              'Tidak Terdeteksi',
                              style: AppTextStyles.heading2.copyWith(
                                fontSize: 17,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
            ),

            // ── Detail per detection ──
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Detail Deteksi ($totalUniqueAreas area)',
                    style: AppTextStyles.heading2.copyWith(fontSize: 17),
                  ),
                  const SizedBox(height: 8),
                  if (allGroups.isEmpty)
                    Text(
                      'Tidak ada objek yang terdeteksi.',
                      style: AppTextStyles.body,
                    )
                  else
                    ...allGroups.values.toList().asMap().entries.map((entry) {
                      final idx = entry.key;
                      final detectionsList = entry.value;
                      final det = detectionsList.first;
                      final maxConf = detectionsList
                          .map((d) => d.confidence)
                          .reduce((a, b) => a > b ? a : b);
                      final conf =
                          (maxConf * 100).toStringAsFixed(1);
                      final color =
                          det.isDefect ? AppColors.warning : AppColors.primary;

                      return Container(
                        margin: const EdgeInsets.only(bottom: 8),
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: AppColors.white,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: AppColors.cardBorder),
                        ),
                        child: Row(
                          children: [
                            Container(
                              width: 30,
                              height: 30,
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                color: color.withValues(alpha: .12),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                '${idx + 1}',
                                style: AppTextStyles.body.copyWith(
                                  color: color,
                                  fontWeight: FontWeight.w800,
                                  fontSize: 13,
                                ),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    det.displayName,
                                    style: AppTextStyles.body.copyWith(
                                      fontWeight: FontWeight.w700,
                                      fontSize: 14,
                                    ),
                                  ),
                                  Text(
                                    det.label,
                                    style: AppTextStyles.body.copyWith(
                                      color: AppColors.muted,
                                      fontSize: 11,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Text(
                              '$conf%',
                              style: AppTextStyles.heading2.copyWith(
                                color: color,
                                fontSize: 16,
                              ),
                            ),
                          ],
                        ),
                      );
                    }),

                  const SizedBox(height: 18),
                  Text(
                    'Saran Penanganan',
                    style: AppTextStyles.heading2.copyWith(fontSize: 17),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    hasDefect
                        ? 'Lakukan pengendalian dengan pestisida nabati atau insektisida sesuai dosis anjuran. '
                          'Periksa area yang terdeteksi dan tangani setiap titik kerusakan.'
                        : 'Tanaman terlihat sehat. Tetap jaga penyiraman, nutrisi, dan kebersihan area tanam.',
                    style: AppTextStyles.body,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      bottomSheet: Container(
        color: AppColors.white,
        padding: const EdgeInsets.fromLTRB(16, 10, 16, 16),
        child: PrimaryButton(
          text: 'Simpan Hasil',
          icon: Icons.save_alt_rounded,
          onPressed: () => _onSavePressed(context),
        ),
      ),
    );
  }
}
