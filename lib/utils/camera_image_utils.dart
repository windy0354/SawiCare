
import 'package:camera/camera.dart';
import 'package:flutter/foundation.dart';

class ImageConversionParams {
  final int width;
  final int height;
  final ImageFormatGroup format;
  final List<Uint8List> planes;
  final List<int> bytesPerRow;
  final List<int?> bytesPerPixel;
  final int inputSize;

  ImageConversionParams({
    required this.width,
    required this.height,
    required this.format,
    required this.planes,
    required this.bytesPerRow,
    required this.bytesPerPixel,
    required this.inputSize,
  });
}

class CameraImageUtils {
  /// Mengkonversi CameraImage ke Float32List datar [H*W*3] di compute isolate.
  /// Float32List bisa di-transfer ke isolate lain tanpa copy (TransferableTypedData).
  static Future<Float32List> processCameraImage(
      CameraImage image, int inputSize) async {
    final params = ImageConversionParams(
      width: image.width,
      height: image.height,
      format: image.format.group,
      planes: image.planes.map((p) => p.bytes).toList(),
      bytesPerRow: image.planes.map((p) => p.bytesPerRow).toList(),
      bytesPerPixel: image.planes.map((p) => p.bytesPerPixel).toList(),
      inputSize: inputSize,
    );
    return compute(_processImageIsolate, params);
  }

  static Float32List _processImageIsolate(ImageConversionParams params) {
    if (params.format == ImageFormatGroup.yuv420) {
      return _processYUV420Direct(params);
    } else if (params.format == ImageFormatGroup.bgra8888) {
      return _processBGRADirect(params);
    }
    return Float32List(0);
  }

  /// YUV420 → RGB → Float32List datar [H*W*3].
  static Float32List _processYUV420Direct(ImageConversionParams params) {
    final width = params.width;
    final height = params.height;
    final uvRowStride = params.bytesPerRow[1];
    final uvPixelStride = params.bytesPerPixel[1]!;
    final inputSize = params.inputSize;

    final result = Float32List(inputSize * inputSize * 3);
    int idx = 0;

    for (var y = 0; y < inputSize; y++) {
      // Rotasi 90 derajat searah jarum jam:
      // X asal diambil dari Y tujuan
      final srcX = (y * width) ~/ inputSize;

      for (var x = 0; x < inputSize; x++) {
        // Y asal diambil dari X tujuan yang dibalik
        final srcY = ((inputSize - 1 - x) * height) ~/ inputSize;
        
        final pY = srcY * params.bytesPerRow[0];
        final pUV = (srcY >> 1) * uvRowStride;
        final uvOffset = pUV + (srcX >> 1) * uvPixelStride;

        final yp = params.planes[0][pY + srcX];
        final up = params.planes[1][uvOffset];
        final vp = params.planes[2][uvOffset];

        final r = (yp + vp * 1436 ~/ 1024 - 179).clamp(0, 255);
        final g = (yp - up * 46549 ~/ 131072 + 44 - vp * 93604 ~/ 131072 + 91)
            .clamp(0, 255);
        final b = (yp + up * 1814 ~/ 1024 - 227).clamp(0, 255);

        result[idx++] = r / 255.0;
        result[idx++] = g / 255.0;
        result[idx++] = b / 255.0;
      }
    }

    return result;
  }

  /// BGRA8888 → RGB → Float32List datar [H*W*3].
  static Float32List _processBGRADirect(ImageConversionParams params) {
    final width = params.width;
    final height = params.height;
    final inputSize = params.inputSize;
    final bytes = params.planes[0];

    final result = Float32List(inputSize * inputSize * 3);
    int idx = 0;

    for (var y = 0; y < inputSize; y++) {
      final srcX = (y * width) ~/ inputSize;
      
      for (var x = 0; x < inputSize; x++) {
        final srcY = ((inputSize - 1 - x) * height) ~/ inputSize;
        final index = (srcY * width + srcX) * 4;

        final b = bytes[index];
        final g = bytes[index + 1];
        final r = bytes[index + 2];

        result[idx++] = r / 255.0;
        result[idx++] = g / 255.0;
        result[idx++] = b / 255.0;
      }
    }

    return result;
  }
}
