import 'package:flutter/material.dart';

import '../core/app_colors.dart';
import '../models/detection.dart';
import '../models/detection_result.dart';

class DetectionImagePreview extends StatelessWidget {
  const DetectionImagePreview({super.key, required this.result});

  final DetectionResult result;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(18),
      child: Container(
        color: const Color(0xFFF6F6F6),
        child: Stack(
          children: [
            Image.memory(
              result.imageBytes,
              width: double.infinity,
              fit: BoxFit.contain,
            ),
            Positioned.fill(
              child: LayoutBuilder(
                builder: (context, constraints) {
                  return Stack(
                    children: [
                      for (final detection in result.detections)
                        DetectionOverlayBox(
                          detection: detection,
                          size: constraints.biggest,
                        ),
                    ],
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class DetectionOverlayBox extends StatelessWidget {
  const DetectionOverlayBox({
    super.key,
    required this.detection,
    required this.size,
  });

  final Detection detection;
  final Size size;

  @override
  Widget build(BuildContext context) {
    final rect = Rect.fromLTRB(
      detection.box.left * size.width,
      detection.box.top * size.height,
      detection.box.right * size.width,
      detection.box.bottom * size.height,
    );
    final color = detection.isDefect ? AppColors.red : AppColors.green;

    return Positioned(
      left: rect.left,
      top: (rect.top - 26).clamp(0, size.height),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(4),
            ),
            child: Text(
              '${detection.displayName} ${(detection.confidence * 100).toStringAsFixed(0)}%',
              style: const TextStyle(
                color: Colors.white,
                fontSize: 12,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          Container(
            width: rect.width,
            height: rect.height,
            decoration: BoxDecoration(
              border: Border.all(color: color, width: 2),
              borderRadius: BorderRadius.circular(3),
            ),
          ),
        ],
      ),
    );
  }
}

class ResultSummaryCard extends StatelessWidget {
  const ResultSummaryCard({super.key, required this.result});

  final DetectionResult result;

  @override
  Widget build(BuildContext context) {
    final groups = result.groupedDefects;

    return SoftCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Expanded(
                child: Text(
                  'Hasil Deteksi',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w900,
                    color: AppColors.text,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 15,
                  vertical: 10,
                ),
                decoration: BoxDecoration(
                  color: result.hasDefect
                      ? AppColors.softRed
                      : AppColors.lightGreen,
                  borderRadius: BorderRadius.circular(11),
                ),
                child: Text(
                  result.hasDefect ? 'Cacat' : 'Baik',
                  style: TextStyle(
                    color: result.hasDefect ? AppColors.red : AppColors.green,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            result.hasDefect
                ? '${groups.length} Jenis Cacat Terdeteksi'
                : 'Tidak Ada Cacat Terdeteksi',
            style: TextStyle(
              color: result.hasDefect ? AppColors.red : AppColors.green,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 22),
          if (groups.isEmpty)
            const Text(
              'Model mendeteksi daun sehat pada gambar ini.',
              style: TextStyle(color: AppColors.muted, height: 1.5),
            )
          else
            for (final entry in groups.entries) ...[
              DefectRow(
                detection: entry.value.first,
                total: entry.value.length,
              ),
              if (entry.key != groups.keys.last) const SizedBox(height: 20),
            ],
        ],
      ),
    );
  }
}

class DefectRow extends StatelessWidget {
  const DefectRow({super.key, required this.detection, required this.total});

  final Detection detection;
  final int total;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.only(top: 5),
          child: Icon(Icons.circle, color: AppColors.red, size: 10),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                detection.displayName,
                style: const TextStyle(
                  color: AppColors.text,
                  fontSize: 16,
                  fontWeight: FontWeight.w900,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                detection.description,
                style: const TextStyle(color: AppColors.muted, fontSize: 13),
              ),
            ],
          ),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
          decoration: BoxDecoration(
            color: AppColors.softRed,
            borderRadius: BorderRadius.circular(9),
          ),
          child: Text(
            '$total area',
            style: const TextStyle(
              color: AppColors.red,
              fontWeight: FontWeight.w900,
            ),
          ),
        ),
      ],
    );
  }
}

class DetectionDataCard extends StatelessWidget {
  const DetectionDataCard({super.key, required this.result});

  final DetectionResult result;

  @override
  Widget build(BuildContext context) {
    return SoftCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Data Riwayat',
            style: TextStyle(
              color: AppColors.text,
              fontSize: 18,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 14),
          _ResultMetaRow(
            label: 'Waktu deteksi',
            value: _formatDetectedAt(result.detectedAt),
          ),
          const SizedBox(height: 9),
          _ResultMetaRow(
            label: 'Jumlah prediksi',
            value: '${result.detections.length} area',
          ),
          if (result.id != null) ...[
            const SizedBox(height: 9),
            _ResultMetaRow(label: 'ID history', value: '#${result.id}'),
          ],
          const SizedBox(height: 18),
          const Text(
            'Detail Prediksi',
            style: TextStyle(
              color: AppColors.text,
              fontSize: 16,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 12),
          if (result.detections.isEmpty)
            const Text(
              'Tidak ada area prediksi yang lolos filter confidence.',
              style: TextStyle(color: AppColors.muted, height: 1.45),
            )
          else
            for (var index = 0; index < result.detections.length; index++) ...[
              _DetectionDataTile(
                order: index + 1,
                detection: result.detections[index],
              ),
              if (index != result.detections.length - 1)
                const SizedBox(height: 10),
            ],
        ],
      ),
    );
  }
}

class _DetectionDataTile extends StatelessWidget {
  const _DetectionDataTile({required this.order, required this.detection});

  final int order;
  final Detection detection;

  @override
  Widget build(BuildContext context) {
    final color = detection.isDefect ? AppColors.red : AppColors.green;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(
        color: const Color(0xFFF7FAF7),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: const Color(0xFFE2EAE2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 27,
                height: 27,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: color.withValues(alpha: .12),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  '$order',
                  style: TextStyle(color: color, fontWeight: FontWeight.w900),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  detection.displayName,
                  style: const TextStyle(
                    color: AppColors.text,
                    fontSize: 15,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
              Text(
                '${(detection.confidence * 100).toStringAsFixed(1)}%',
                style: TextStyle(color: color, fontWeight: FontWeight.w900),
              ),
            ],
          ),
          const SizedBox(height: 12),
          _ResultMetaRow(label: 'Label model', value: detection.label),
          const SizedBox(height: 7),
          _ResultMetaRow(
            label: 'Confidence',
            value: detection.confidence.toStringAsFixed(4),
          ),
          const SizedBox(height: 7),
          _ResultMetaRow(
            label: 'Bounding box',
            value:
                'L ${_boxValue(detection.box.left)}  T ${_boxValue(detection.box.top)}  '
                'R ${_boxValue(detection.box.right)}  B ${_boxValue(detection.box.bottom)}',
          ),
        ],
      ),
    );
  }
}

class _ResultMetaRow extends StatelessWidget {
  const _ResultMetaRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 112,
          child: Text(
            label,
            style: const TextStyle(
              color: AppColors.muted,
              fontSize: 13,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        Expanded(
          child: Text(
            value,
            style: const TextStyle(
              color: AppColors.text,
              fontSize: 13,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ],
    );
  }
}

class AdviceCard extends StatelessWidget {
  const AdviceCard({super.key, required this.hasDefect});

  final bool hasDefect;

  @override
  Widget build(BuildContext context) {
    return SoftCard(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.lightbulb_outline, color: AppColors.green, size: 25),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Saran',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w900,
                    color: AppColors.text,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  hasDefect
                      ? 'Pisahkan sawi dengan cacat dan simpan di tempat sejuk. Cuci sebelum dikonsumsi.'
                      : 'Sawi terlihat baik. Tetap cuci bersih dan simpan di tempat sejuk.',
                  style: const TextStyle(color: AppColors.muted, height: 1.5),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

String _formatDetectedAt(DateTime value) {
  String twoDigits(int number) => number.toString().padLeft(2, '0');
  return '${twoDigits(value.day)}/${twoDigits(value.month)}/${value.year} '
      '${twoDigits(value.hour)}:${twoDigits(value.minute)}:${twoDigits(value.second)}';
}

String _boxValue(double value) => value.toStringAsFixed(4);

class SoftCard extends StatelessWidget {
  const SoftCard({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: .08),
            blurRadius: 22,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: child,
    );
  }
}
