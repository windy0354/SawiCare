import 'dart:math' as math;

import 'package:camera/camera.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:image/image.dart' as img;
import 'package:tflite_flutter/tflite_flutter.dart';

import '../models/detection.dart';
import '../utils/camera_image_utils.dart';

// ---------------------------------------------------------------------------
// Data class untuk post-processing lintas-isolate
// ---------------------------------------------------------------------------

class _PostProcessParams {
  /// Output tensor datar: [rows * cols] di mana rows=7, cols=8400.
  /// Diakses sebagai: value at (row, col) = flat[row * 8400 + col].
  final Float32List flatOutput;
  final int rows; // 7 (4 bbox + numClasses)
  final int cols; // 8400
  final List<String> labels;
  final double healthyConfThreshold;
  final double defectConfThreshold;
  final double defectHealthyMargin;
  final double iouThreshold;
  final int inputSize;

  const _PostProcessParams({
    required this.flatOutput,
    required this.rows,
    required this.cols,
    required this.labels,
    required this.healthyConfThreshold,
    required this.defectConfThreshold,
    required this.defectHealthyMargin,
    required this.iouThreshold,
    required this.inputSize,
  });
}

class _RawDetection {
  final String label;
  final double confidence;
  final double left, top, right, bottom;

  const _RawDetection({
    required this.label,
    required this.confidence,
    required this.left,
    required this.top,
    required this.right,
    required this.bottom,
  });
}

// ---------------------------------------------------------------------------
// Top-level functions (wajib top-level untuk compute / Isolate)
// ---------------------------------------------------------------------------

List<_RawDetection> _postProcessIsolate(_PostProcessParams p) {
  final labels = p.labels;
  final healthyClass = labels.indexOf('daun sehat');
  final flat = p.flatOutput;
  final cols = p.cols; // 8400
  final numClasses = labels.length;

  final raw = <_RawDetection>[];

  for (var i = 0; i < cols; i++) {
    var bestClass = 0;
    var bestScore = 0.0;

    for (var c = 0; c < numClasses; c++) {
      var score = flat[(4 + c) * cols + i];
      
      // Tidak ada penalti lagi, AI mendeteksi murni sesuai hasil training.
      // (Sebelumnya ada penalti di sini, namun sudah dihapus agar tidak terlalu kejam)

      if (score > bestScore) {
        bestScore = score;
        bestClass = c;
      }
    }

    final label = labels[bestClass];
    final healthyScore =
        healthyClass == -1 ? 0.0 : flat[(4 + healthyClass) * cols + i];

    bool passes;
    if (label == 'daun sehat') {
      passes = bestScore >= p.healthyConfThreshold;
    } else {
      passes = bestScore >= p.defectConfThreshold &&
          bestScore >= healthyScore + p.defectHealthyMargin;
    }
    if (!passes) continue;

    final inputSize = p.inputSize.toDouble();
    var cxRaw = flat[0 * cols + i];
    var cyRaw = flat[1 * cols + i];
    var wRaw = flat[2 * cols + i];
    var hRaw = flat[3 * cols + i];

    // YOLO tflite models sometimes output absolute pixels (0-640) and sometimes relative (0-1).
    // If wRaw or hRaw > 1.5, they are definitely absolute pixels.
    if (wRaw > 1.5 || hRaw > 1.5 || cxRaw > 1.5 || cyRaw > 1.5) {
      cxRaw /= inputSize;
      cyRaw /= inputSize;
      wRaw /= inputSize;
      hRaw /= inputSize;
    }

    final cx = cxRaw;
    final cy = cyRaw;
    final w = wRaw;
    final h = hRaw;

    // User meminta agar kotak deteksi tetap 95% memenuhi layar
    // karena ini adalah model klasifikasi 1 daun = 1 gambar.
    raw.add(_RawDetection(
      label: label,
      confidence: bestScore,
      left: 0.05,
      top: 0.05,
      right: 0.95,
      bottom: 0.95,
    ));
  }

  raw.sort((a, b) => b.confidence.compareTo(a.confidence));

  // DEBUG: Log skor tertinggi yang ditemukan model
  if (raw.isNotEmpty) {
    // ignore: avoid_print
    print('[YOLO-RAW] Top detection: ${raw.first.label} score=${raw.first.confidence.toStringAsFixed(4)}');
  } else {
    // Cari skor tertinggi meskipun di bawah threshold untuk debug
    double topScore = 0.0;
    for (var i = 0; i < p.cols; i++) {
      for (var c = 0; c < p.labels.length; c++) {
        final s = p.flatOutput[(4 + c) * p.cols + i];
        if (s > topScore) topScore = s;
      }
    }
    // ignore: avoid_print
    print('[YOLO-RAW] No detection passed threshold. Max raw score: ${topScore.toStringAsFixed(4)} (threshold: ${p.defectConfThreshold})');
  }

  // Berhubung model baru di-training untuk 1 label per daun (bukan multi-label),
  // kita hanya perlu mengembalikan 1 hasil deteksi dengan confidence tertinggi.
  if (raw.isNotEmpty) {
    return [raw.first];
  }

  return [];
}

double _iouRaw(_RawDetection a, _RawDetection b) {
  final iL = math.max(a.left, b.left);
  final iT = math.max(a.top, b.top);
  final iR = math.min(a.right, b.right);
  final iB = math.min(a.bottom, b.bottom);

  final iW = math.max(0.0, iR - iL);
  final iH = math.max(0.0, iB - iT);
  final intersection = iW * iH;

  final union = (a.right - a.left) * (a.bottom - a.top) +
      (b.right - b.left) * (b.bottom - b.top) -
      intersection;

  return union <= 0 ? 0.0 : intersection / union;
}

// ---------------------------------------------------------------------------
// Konversi img.Image → Float32List (top-level untuk compute)
// ---------------------------------------------------------------------------


Float32List _imageToFloat32Isolate(_ImageParams p) {
  final result = Float32List(p.pixels.length);
  for (var i = 0; i < p.pixels.length; i++) {
    // YOLOv8 float32 expects normalized inputs [0.0, 1.0]
    result[i] = p.pixels[i] / 255.0;
  }
  return result;
}

class _ImageParams {
  final Uint8List pixels; // RGB bytes
  final int inputSize;
  _ImageParams(this.pixels, this.inputSize);
}

// ---------------------------------------------------------------------------
// Detektor utama
// ---------------------------------------------------------------------------

class YoloDetector {
  YoloDetector._();

  static const _modelPath = 'assets/models/best_float32.tflite';
  static const _labelsPath = 'assets/models/labels.txt';
  static const _inputSize = 640;
  static const _healthyConfidenceThreshold = .35;
  static const _defectConfidenceThreshold = .35;
  static const _defectHealthyMargin = .02;
  static const _iouThreshold = .25;

  static final YoloDetector instance = YoloDetector._();

  Interpreter? _interpreter;

  /// IsolateInterpreter menjalankan TFLite .run() di background thread,
  /// sehingga main/UI thread TIDAK pernah diblokir selama inferensi.
  IsolateInterpreter? _isolateInterpreter;

  List<String>? _labels;

  // -------------------------------------------------------------------------
  // Public API
  // -------------------------------------------------------------------------

  /// Deteksi dari bytes gambar (galeri / capture).
  Future<List<Detection>> detect(Uint8List imageBytes) async {
    await _load();

    final source = img.decodeImage(imageBytes);
    if (source == null) {
      throw const FormatException('File gambar tidak dapat dibaca.');
    }

    // Paksa resize ke persegi (inputSize x inputSize) tanpa mempertahankan rasio
    final resized = img.copyResize(
      source,
      width: _inputSize,
      height: _inputSize,
      maintainAspect: false,
      interpolation: img.Interpolation.linear,
    );

    // Ekstrak pixel di isolate agar tidak memblokir UI
    // image package v4 menyediakan getBytes untuk format RGB
    final pixels = resized.getBytes(order: img.ChannelOrder.rgb);
    final input = await compute(
      _imageToFloat32Isolate,
      _ImageParams(pixels, _inputSize),
    );

    return _runInferenceAndProcess(input);
  }

  /// Deteksi dari frame kamera (image stream).
  Future<List<Detection>> detectFrame(CameraImage image) async {
    await _load();

    // Step 1: Preprocessing di compute isolate → Float32List
    final input =
        await CameraImageUtils.processCameraImage(image, _inputSize);
    if (input.isEmpty) return [];

    return _runInferenceAndProcess(input);
  }

  // -------------------------------------------------------------------------
  // Internal pipeline
  // -------------------------------------------------------------------------

  Future<List<Detection>> _runInferenceAndProcess(Float32List input) async {
    // Step 2: Buat output buffer sebagai nested list yang diisi oleh TFLite.
    final outputShape = _interpreter!.getOutputTensor(0).shape;
    final rows = outputShape[1];
    final cols = outputShape[2];
    final output = List.generate(
      1,
      (_) => List.generate(rows, (_) => List<double>.filled(cols, 0.0)),
    );

    // Reshape input Float32List → nested list [1][inputSize][inputSize][3]
    // Extension .reshape() tersedia dari tflite_flutter pada List.
    final reshapedInput = input.toList().reshape([1, _inputSize, _inputSize, 3]);

    // Step 3: Jalankan TFLite inference di background isolate (NON-BLOCKING).
    // IsolateInterpreter menjalankan native interpreter di thread terpisah.
    // Main/UI thread BEBAS selama inferensi → preview kamera tidak patah.
    await _isolateInterpreter!.run(reshapedInput, output);

    // Step 4: Flatten output untuk post-processing di compute isolate.
    // output[0] adalah [rows][cols] nested list.
    final flatOutput = Float32List(rows * cols);
    for (var r = 0; r < rows; r++) {
      for (var c = 0; c < cols; c++) {
        flatOutput[r * cols + c] = output[0][r][c];
      }
    }

    // Step 5: Post-processing (parse + NMS) di compute isolate.
    final raw = await compute(
      _postProcessIsolate,
      _PostProcessParams(
        flatOutput: flatOutput,
        rows: rows,
        cols: cols,
        labels: _labels!,
        healthyConfThreshold: _healthyConfidenceThreshold,
        defectConfThreshold: _defectConfidenceThreshold,
        defectHealthyMargin: _defectHealthyMargin,
        iouThreshold: _iouThreshold,
        inputSize: _inputSize,
      ),
    );

    // Step 6: Konversi _RawDetection → Detection (dart:ui Rect) di main isolate.
    return raw
        .map((d) => Detection(
              label: d.label,
              confidence: d.confidence,
              box: Rect.fromLTRB(d.left, d.top, d.right, d.bottom),
            ))
        .toList();
  }

  Future<void> _load() async {
    if (_interpreter == null) {
      // Gunakan 2 thread — IsolateInterpreter sudah di background thread,
      // lebih banyak thread tidak selalu lebih cepat dan bisa menyebabkan contention.
      final options = InterpreterOptions()..threads = 2;
      _interpreter = await Interpreter.fromAsset(_modelPath, options: options);

      // Buat IsolateInterpreter dari address interpreter yang sudah di-load.
      _isolateInterpreter = await IsolateInterpreter.create(
        address: _interpreter!.address,
      );
    }
    _labels ??= (await rootBundle.loadString(_labelsPath))
        .split('\n')
        .map((l) => l.trim())
        .where((l) => l.isNotEmpty)
        .toList();
  }
}
