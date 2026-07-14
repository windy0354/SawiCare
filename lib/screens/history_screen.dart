import 'package:flutter/material.dart';

import '../core/app_colors.dart';
import '../core/app_theme.dart';
import '../models/detection_result.dart';
import '../widgets/delete_confirmation_dialog.dart';
import '../widgets/disease_info_card_widget.dart';

class HistoryScreen extends StatelessWidget {
  const HistoryScreen({
    super.key,
    required this.results,
    required this.isLoading,
    required this.onOpen,
    required this.onDeleteItem,
    required this.onDeleteAll,
  });

  final List<DetectionResult> results;
  final bool isLoading;
  final ValueChanged<DetectionResult> onOpen;
  final ValueChanged<DetectionResult> onDeleteItem;
  final VoidCallback onDeleteAll;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Riwayat Deteksi'),
        actions: [
          IconButton(
            onPressed: () async {
              final yes = await showDeleteConfirmationDialog(
                context,
                message:
                    'Apakah Anda yakin ingin menghapus riwayat ini? Data yang dihapus tidak bisa dikembalikan.',
              );
              if (yes) onDeleteAll();
            },
            icon: const Icon(Icons.cleaning_services_rounded),
          ),
        ],
      ),
      body: isLoading
          ? const Center(
              child: CircularProgressIndicator(color: AppColors.primary),
            )
          : results.isEmpty
          ? const _EmptyHistory()
          : ListView.builder(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
              itemCount: results.length,
              itemBuilder: (_, index) {
                final result = results[index];
                final detection = result.detections.isEmpty
                    ? null
                    : result.detections.first;
                return DiseaseInfoCardWidget(
                  onTap: () => onOpen(result),
                  imageBytes: result.imageBytes,
                  title: detection?.displayName ?? 'Tidak Terdeteksi',
                  subtitle:
                      '${result.detectedAt.day}/${result.detectedAt.month}/${result.detectedAt.year} ${result.detectedAt.hour.toString().padLeft(2, '0')}:${result.detectedAt.minute.toString().padLeft(2, '0')}',
                  badge:
                      '${((detection?.confidence ?? 0) * 100).toStringAsFixed(0)}%',
                  badgeColor: detection?.isDefect ?? false
                      ? AppColors.warning
                      : AppColors.primary,
                  trailing: IconButton(
                    onPressed: () async {
                      final yes = await showDeleteConfirmationDialog(
                        context,
                        message:
                            'Apakah Anda yakin ingin menghapus riwayat ini? Data yang dihapus tidak bisa dikembalikan.',
                      );
                      if (yes) onDeleteItem(result);
                    },
                    icon: const Icon(
                      Icons.delete_outline_rounded,
                      color: AppColors.danger,
                    ),
                  ),
                );
              },
            ),
    );
  }
}

class _EmptyHistory extends StatelessWidget {
  const _EmptyHistory();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Container(
          padding: const EdgeInsets.all(22),
          decoration: BoxDecoration(
            color: AppColors.white,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: AppColors.cardBorder),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.history_rounded,
                color: AppColors.primary,
                size: 52,
              ),
              const SizedBox(height: 12),
              Text(
                'Riwayat masih kosong',
                style: AppTextStyles.heading2.copyWith(fontSize: 18),
              ),
              const SizedBox(height: 8),
              Text(
                'Hasil deteksi yang sudah disimpan akan tampil di sini.',
                textAlign: TextAlign.center,
                style: AppTextStyles.body.copyWith(color: AppColors.textSoft),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
