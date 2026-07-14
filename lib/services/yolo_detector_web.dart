import 'dart:typed_data';

import '../models/detection.dart';

class YoloDetector {
  YoloDetector._();

  static final YoloDetector instance = YoloDetector._();

  Future<List<Detection>> detect(Uint8List imageBytes) {
    throw UnsupportedError(
      'Deteksi TensorFlow Lite belum tersedia di Chrome. Jalankan aplikasi di Android, iOS, Windows, macOS, atau Linux.',
    );
  }
}
