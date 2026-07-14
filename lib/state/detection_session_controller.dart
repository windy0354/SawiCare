import 'dart:typed_data';

import 'package:image_picker/image_picker.dart';

import '../models/detection.dart';
import '../models/detection_result.dart';
import '../services/detection_history_store.dart';
import '../services/inference_throttle.dart';
import '../services/yolo_detector.dart';

class DetectionSessionController {
  DetectionSessionController({
    ImagePicker? picker,
    DetectionHistoryStore? historyStore,
    YoloDetector? detector,
    InferenceThrottle? throttle,
  }) : _picker = picker ?? ImagePicker(),
       _historyStore = historyStore ?? DetectionHistoryStore.instance,
       _detector = detector ?? YoloDetector.instance,
       _throttle = throttle ?? InferenceThrottle();

  final ImagePicker _picker;
  final DetectionHistoryStore _historyStore;
  final YoloDetector _detector;
  final InferenceThrottle _throttle;

  Future<List<DetectionResult>> loadHistory() {
    return _historyStore.fetchAll();
  }

  Future<DetectionResult?> runDetection(ImageSource source) async {
    final image = await _picker.pickImage(
      source: source,
      imageQuality: 95,
      maxWidth: 1600,
    );
    if (image == null) {
      return null;
    }

    final bytes = await image.readAsBytes();
    return runDetectionFromBytes(bytes);
  }

  Future<DetectionResult> runDetectionFromBytes(Uint8List bytes) async {
    await _throttle.waitTurn();
    final detections = await _detector.detect(bytes);
    return _historyStore.insert(
      DetectionResult(
        imageBytes: bytes,
        detections: detections,
        detectedAt: DateTime.now(),
      ),
    );
  }

  /// Simpan langsung dari hasil live detection tanpa menjalankan YOLO ulang.
  Future<DetectionResult> saveFromLiveDetection(
    Uint8List imageBytes,
    List<Detection> detections,
  ) {
    return _historyStore.insert(
      DetectionResult(
        imageBytes: imageBytes,
        detections: detections,
        detectedAt: DateTime.now(),
      ),
    );
  }

  Future<void> deleteById(int id) {
    return _historyStore.deleteById(id);
  }

  Future<void> clearAll() {
    return _historyStore.clearAll();
  }
}
