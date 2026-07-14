import 'dart:typed_data';

import 'detection.dart';

class DetectionResult {
  const DetectionResult({
    this.id,
    required this.imageBytes,
    required this.detections,
    required this.detectedAt,
  });

  final int? id;
  final Uint8List imageBytes;
  final List<Detection> detections;
  final DateTime detectedAt;

  DetectionResult copyWith({int? id}) {
    return DetectionResult(
      id: id ?? this.id,
      imageBytes: imageBytes,
      detections: detections,
      detectedAt: detectedAt,
    );
  }

  List<Detection> get defects =>
      detections.where((detection) => detection.isDefect).toList();

  bool get hasDefect => defects.isNotEmpty;

  Map<String, List<Detection>> get groupedDefects {
    final groups = <String, List<Detection>>{};
    for (final detection in defects) {
      groups.putIfAbsent(detection.label, () => []).add(detection);
    }
    return groups;
  }
}
