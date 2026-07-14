import 'dart:typed_data';

import 'package:camera/camera.dart';
import 'package:flutter/material.dart';

import '../core/app_colors.dart';
import '../core/app_theme.dart';
import '../models/detection.dart';
import '../models/detection_result.dart';
import '../services/yolo_detector_native.dart';

/// Hasil capture: foto + deteksi live yang sudah ada.
class CaptureResult {
  final Uint8List imageBytes;
  final List<Detection> detections;
  CaptureResult(this.imageBytes, this.detections);
}

class CameraScreen extends StatefulWidget {
  const CameraScreen({super.key, required this.onPickFromGallery});

  final VoidCallback onPickFromGallery;

  @override
  State<CameraScreen> createState() => _CameraScreenState();
}

class _CameraScreenState extends State<CameraScreen>
    with WidgetsBindingObserver {
  CameraController? _controller;
  List<CameraDescription> _cameras = const [];
  int _cameraIndex = 0;
  bool _isInitializing = true;
  bool _isCapturing = false;
  bool _isDetecting = false;
  String? _errorMessage;

  // Gunakan ValueNotifier agar update overlay tidak rebuild CameraPreview.
  final _detectionsNotifier = ValueNotifier<List<Detection>>(const []);

  // Throttle: minimal jeda antar frame yang dikirim ke detektor.
  // 150 ms → ~6-7 fps deteksi; bisa turunkan jika device lebih kencang.
  static const _minFrameIntervalMs = 150;
  int _lastFrameMs = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _initializeCamera();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    final controller = _controller;
    if (controller == null || !controller.value.isInitialized) {
      return;
    }

    if (state == AppLifecycleState.inactive ||
        state == AppLifecycleState.paused) {
      _disposeCamera();
    } else if (state == AppLifecycleState.resumed) {
      _initializeCamera();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _detectionsNotifier.dispose();
    _disposeCamera();
    super.dispose();
  }

  Future<void> _initializeCamera() async {
    setState(() {
      _isInitializing = true;
      _errorMessage = null;
    });

    try {
      _cameras = await availableCameras();
      if (_cameras.isEmpty) {
        throw CameraException('no_camera', 'Tidak ada kamera tersedia.');
      }

      final controller = CameraController(
        _cameras[_cameraIndex.clamp(0, _cameras.length - 1)],
        ResolutionPreset.medium,
        enableAudio: false,
        // Matikan koreksi otomatis agar frame lebih ringan diproses.
        imageFormatGroup: ImageFormatGroup.yuv420,
      );

      await _disposeCamera();
      _controller = controller;
      await controller.initialize();

      if (!mounted) {
        await controller.dispose();
        return;
      }

      await controller.startImageStream(_processFrame);

      setState(() => _isInitializing = false);
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _isInitializing = false;
        _errorMessage = 'Kamera tidak bisa dibuka, coba muat ulang.';
      });
    }
  }

  Future<void> _processFrame(CameraImage image) async {
    debugPrint('[YOLO-CAM] Frame received: ${image.width}x${image.height}');
    // Jika inferensi sebelumnya masih berjalan, buang frame ini.
    if (_isDetecting) return;

    // Throttle berbasis waktu — stabilkan jeda antar frame.
    final now = DateTime.now().millisecondsSinceEpoch;
    if (now - _lastFrameMs < _minFrameIntervalMs) return;

    _isDetecting = true;
    _lastFrameMs = now;
    debugPrint('[YOLO-CAM] Starting detection...');

    try {
      final detections = await YoloDetector.instance.detectFrame(image);
      // DEBUG: Tampilkan di console berapa hasil deteksi yang ditemukan
      debugPrint('[YOLO] Frame processed. Detections: ${detections.length}');
      if (detections.isNotEmpty) {
        debugPrint('[YOLO] Best: ${detections.first.label} (${(detections.first.confidence * 100).toStringAsFixed(1)}%)');
      }
      if (mounted) {
        // Langsung update notifier — TIDAK pakai setState sehingga
        // CameraPreview tidak ikut di-rebuild.
        _detectionsNotifier.value = detections;
      }
    } catch (e, st) {
      debugPrint('[YOLO] Error: $e\n$st');
    } finally {
      _isDetecting = false;
    }
  }

  Future<void> _disposeCamera() async {
    final controller = _controller;
    _controller = null;
    if (controller == null) {
      return;
    }
    if (controller.value.isStreamingImages) {
      await controller.stopImageStream();
    }
    await controller.dispose();
  }

  Future<void> _capture() async {
    final controller = _controller;
    if (_isCapturing || controller == null || !controller.value.isInitialized) {
      return;
    }

    setState(() => _isCapturing = true);
    bool didPop = false;
    try {
      final file = await controller.takePicture();
      final bytes = await file.readAsBytes();
      if (!mounted) return;
      // Kembalikan foto + hasil live detection saat ini (tanpa YOLO ulang)
      final currentDetections = List<Detection>.from(_detectionsNotifier.value);
      Navigator.pop(context, CaptureResult(bytes, currentDetections));
      didPop = true;
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Foto gagal diambil. Coba ulangi dengan cahaya cukup.'),
        ),
      );
    } finally {
      if (mounted && !didPop) {
        setState(() => _isCapturing = false);
      }
    }
  }

  Future<void> _flipCamera() async {
    if (_cameras.length < 2 || _isInitializing) {
      return;
    }
    _cameraIndex = (_cameraIndex + 1) % _cameras.length;
    await _initializeCamera();
  }

  @override
  Widget build(BuildContext context) {
    final controller = _controller;

    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        title: const Text('Deteksi Kamera'),
        actions: const [
          Padding(
            padding: EdgeInsets.only(right: 14),
            child: Icon(Icons.flash_on_rounded),
          ),
        ],
      ),
      body: Stack(
        children: [
          Positioned.fill(child: _buildPreview(controller)),
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: _CameraBottomPanel(
              isCapturing: _isCapturing,
              onCapture: _capture,
              onFlip: _flipCamera,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPreview(CameraController? controller) {
    if (_isInitializing) {
      return const Center(
        child: CircularProgressIndicator(color: AppColors.secondary),
      );
    }

    final errorMessage = _errorMessage;
    if (errorMessage != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.videocam_off_rounded,
                color: AppColors.white,
                size: 54,
              ),
              const SizedBox(height: 12),
              Text(
                errorMessage,
                textAlign: TextAlign.center,
                style: AppTextStyles.body.copyWith(color: AppColors.white),
              ),
              const SizedBox(height: 16),
              OutlinedButton.icon(
                onPressed: _initializeCamera,
                icon: const Icon(Icons.refresh_rounded),
                label: const Text('Muat Ulang'),
              ),
            ],
          ),
        ),
      );
    }

    if (controller == null || !controller.value.isInitialized) {
      return const SizedBox.shrink();
    }

    return Stack(
      fit: StackFit.expand,
      children: [
        // CameraPreview diberi RepaintBoundary sendiri agar tidak ikut
        // repaint saat overlay deteksi diperbarui.
        RepaintBoundary(child: CameraPreview(controller)),

        // Overlay deteksi: bounding box + label chip di atas layar.
        ValueListenableBuilder<List<Detection>>(
          valueListenable: _detectionsNotifier,
          builder: (_, detections, _) {
            // ignore: avoid_print
            print('[YOLO-UI] Builder triggered. Detections count: ${detections.length}');
            if (detections.isEmpty) return const SizedBox.shrink();
            final d = detections.first;
            final Color chipColor = d.label == 'daun sehat'
                ? const Color(0xFF2E7D32)
                : const Color(0xFFC62828);

            return Stack(
              fit: StackFit.expand,
              children: [
                // Bounding box
                Positioned.fill(
                  child: CustomPaint(
                    painter: _BoundingBoxPainter(d, chipColor),
                    child: Container(),
                  ),
                ),
                // Label chip di atas layar
                Positioned(
                  top: 16,
                  left: 16,
                  right: 16,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                    decoration: BoxDecoration(
                      color: chipColor.withOpacity(0.85),
                      borderRadius: BorderRadius.circular(12),
                      boxShadow: [
                        BoxShadow(
                          color: chipColor.withOpacity(0.5),
                          blurRadius: 8,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          d.label == 'daun sehat'
                              ? Icons.check_circle_rounded
                              : Icons.warning_rounded,
                          color: Colors.white,
                          size: 20,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            '${d.displayName}  ${(d.confidence * 100).toStringAsFixed(1)}%',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 15,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ],
    );
  }
}

// Painter khusus untuk menggambar bounding box se-daun
class _BoundingBoxPainter extends CustomPainter {
  final Detection detection;
  final Color color;

  _BoundingBoxPainter(this.detection, this.color);

  @override
  void paint(Canvas canvas, Size size) {
    // DEBUG: Cetak ukuran kanvas dan kordinat bounding box
    // ignore: avoid_print
    print('[YOLO-BOX] Canvas: ${size.width}x${size.height}, Box: left=${detection.box.left}, top=${detection.box.top}, right=${detection.box.right}, bottom=${detection.box.bottom}');

    final rect = Rect.fromLTRB(
      detection.box.left * size.width,
      detection.box.top * size.height,
      detection.box.right * size.width,
      detection.box.bottom * size.height,
    );

    // Clamp agar kotak tidak keluar layar
    final clampedRect = Rect.fromLTRB(
      rect.left.clamp(0.0, size.width),
      rect.top.clamp(0.0, size.height),
      rect.right.clamp(0.0, size.width),
      rect.bottom.clamp(0.0, size.height),
    );

    // Jika kotak terlalu kecil atau invalid, skip
    if (clampedRect.width < 10 || clampedRect.height < 10) {
      // ignore: avoid_print
      print('[YOLO-BOX] Skipped because too small: ${clampedRect.width} x ${clampedRect.height}');
      return;
    }

    // Garis bounding box
    final boxPaint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.0;

    // Isi semi-transparan
    final fillPaint = Paint()
      ..color = color.withOpacity(0.08)
      ..style = PaintingStyle.fill;

    final rrect = RRect.fromRectAndRadius(clampedRect, const Radius.circular(8));
    canvas.drawRRect(rrect, fillPaint);
    canvas.drawRRect(rrect, boxPaint);

    // Gambar "sudut" tebal di tiap pojok agar lebih jelas
    final cornerPaint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 5.0
      ..strokeCap = StrokeCap.round;

    const cornerLen = 20.0;
    // Kiri atas
    canvas.drawLine(clampedRect.topLeft, clampedRect.topLeft.translate(cornerLen, 0), cornerPaint);
    canvas.drawLine(clampedRect.topLeft, clampedRect.topLeft.translate(0, cornerLen), cornerPaint);
    // Kanan atas
    canvas.drawLine(clampedRect.topRight, clampedRect.topRight.translate(-cornerLen, 0), cornerPaint);
    canvas.drawLine(clampedRect.topRight, clampedRect.topRight.translate(0, cornerLen), cornerPaint);
    // Kiri bawah
    canvas.drawLine(clampedRect.bottomLeft, clampedRect.bottomLeft.translate(cornerLen, 0), cornerPaint);
    canvas.drawLine(clampedRect.bottomLeft, clampedRect.bottomLeft.translate(0, -cornerLen), cornerPaint);
    // Kanan bawah
    canvas.drawLine(clampedRect.bottomRight, clampedRect.bottomRight.translate(-cornerLen, 0), cornerPaint);
    canvas.drawLine(clampedRect.bottomRight, clampedRect.bottomRight.translate(0, -cornerLen), cornerPaint);
  }

  @override
  bool shouldRepaint(covariant _BoundingBoxPainter old) {
    // ignore: avoid_print
    print('[YOLO-BOX] shouldRepaint called');
    return true; // Paksa selalu repaint untuk debug
  }
}



class _DetectionOverlayPainter extends CustomPainter {
  final List<Detection> detections;

  _DetectionOverlayPainter(this.detections);

  @override
  void paint(Canvas canvas, Size size) {
    if (detections.isEmpty) return;

    final paint = Paint()
      ..color = AppColors.secondary
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.0;

    final bgPaint = Paint()..color = AppColors.secondary;
    const textStyle = TextStyle(
      color: Colors.white,
      fontSize: 14,
      fontWeight: FontWeight.bold,
    );

    for (final d in detections) {
      final rect = Rect.fromLTRB(
        d.box.left * size.width,
        d.box.top * size.height,
        d.box.right * size.width,
        d.box.bottom * size.height,
      );
      canvas.drawRect(rect, paint);

      final textSpan = TextSpan(
        text: '${d.label} ${(d.confidence * 100).toStringAsFixed(0)}%',
        style: textStyle,
      );
      final textPainter = TextPainter(
        text: textSpan,
        textDirection: TextDirection.ltr,
      );
      textPainter.layout();

      final labelBgRect = Rect.fromLTWH(
        rect.left,
        rect.top - textPainter.height - 4,
        textPainter.width + 8,
        textPainter.height + 4,
      );
      canvas.drawRect(labelBgRect, bgPaint);

      textPainter.paint(
        canvas,
        Offset(rect.left + 4, rect.top - textPainter.height - 2),
      );
    }
  }

  @override
  bool shouldRepaint(covariant _DetectionOverlayPainter oldDelegate) {
    return oldDelegate.detections != detections;
  }
}


class _CameraBottomPanel extends StatelessWidget {
  const _CameraBottomPanel({
    required this.isCapturing,
    required this.onCapture,
    required this.onFlip,
  });

  final bool isCapturing;
  final VoidCallback onCapture;
  final VoidCallback onFlip;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 22, 20, 32),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Colors.black.withValues(alpha: .62),
            Colors.black.withValues(alpha: .92),
          ],
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          const SizedBox(width: 56), // Placeholder agar tombol tengah tetap seimbang
          GestureDetector(
            onTap: isCapturing ? null : onCapture,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
              decoration: BoxDecoration(
                color: AppColors.primary,
                borderRadius: BorderRadius.circular(30),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.primary.withValues(alpha: .4),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: isCapturing
                  ? const SizedBox(
                      width: 24,
                      height: 24,
                      child: CircularProgressIndicator(
                        strokeWidth: 3,
                        color: AppColors.white,
                      ),
                    )
                  : const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.save_alt_rounded, color: AppColors.white),
                        SizedBox(width: 8),
                        Text(
                          'Simpan Laporan',
                          style: TextStyle(
                            color: AppColors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
            ),
          ),
          _CameraAction(
            icon: Icons.flip_camera_ios_rounded,
            label: 'Flip',
            onTap: onFlip,
          ),
        ],
      ),
    );
  }
}

class _CameraAction extends StatelessWidget {
  const _CameraAction({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
          width: 56,
          height: 56,
          child: IconButton(
            onPressed: onTap,
            icon: Icon(icon, color: AppColors.white),
          ),
        ),
        Text(label, style: const TextStyle(color: AppColors.white)),
      ],
    );
  }
}
