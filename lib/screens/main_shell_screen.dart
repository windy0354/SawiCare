import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../models/detection_result.dart';
import '../state/detection_session_controller.dart';
import '../widgets/custom_bottom_nav_bar.dart';
import 'camera_screen.dart';
import 'history_screen.dart';
import 'home_screen.dart';
import 'info_screen.dart';
import 'profile_screen.dart';
import 'result_screen.dart';

class MainShellScreen extends StatefulWidget {
  const MainShellScreen({super.key});

  @override
  State<MainShellScreen> createState() => _MainShellScreenState();
}

class _MainShellScreenState extends State<MainShellScreen> {
  final _sessionController = DetectionSessionController();
  int _currentIndex = 0;
  bool _isLoading = true;
  List<DetectionResult> _history = [];

  @override
  void initState() {
    super.initState();
    _loadHistory();
  }

  Future<void> _loadHistory() async {
    try {
      final results = await _sessionController.loadHistory();
      if (!mounted) return;
      setState(() {
        _history = results;
        _isLoading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() => _isLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Riwayat gagal dimuat. Coba lagi.')),
      );
    }
  }

  Future<void> _runDetection(ImageSource source) async {
    try {
      final saved = await _sessionController.runDetection(source);
      if (saved == null || !mounted) return;
      setState(() => _history = [saved, ..._history]);
      await Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => ResultScreen(result: saved)),
      );
    } catch (e, st) {
      debugPrint('Detection error: $e\n$st');
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Deteksi gagal: $e'),
          duration: const Duration(seconds: 4),
        ),
      );
    }
  }

  Future<void> _openCamera() async {
    final captureResult = await Navigator.push<CaptureResult>(
      context,
      MaterialPageRoute(
        builder: (_) => CameraScreen(
          onPickFromGallery: () {
            Navigator.pop(context);
            _runDetection(ImageSource.gallery);
          },
        ),
      ),
    );

    if (captureResult != null) {
      await _saveFromLiveDetection(captureResult);
    }
  }

  Future<void> _saveFromLiveDetection(CaptureResult result) async {
    try {
      final saved = await _sessionController.saveFromLiveDetection(
        result.imageBytes,
        result.detections,
      );
      if (!mounted) return;
      setState(() => _history = [saved, ..._history]);
      await Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => ResultScreen(result: saved)),
      );
    } catch (e, st) {
      debugPrint('Save error: $e\n$st');
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Gagal menyimpan: $e'),
          duration: const Duration(seconds: 4),
        ),
      );
    }
  }

  Future<void> _deleteItem(DetectionResult result) async {
    final id = result.id;
    if (id == null) return;
    await _sessionController.deleteById(id);
    await _loadHistory();
  }

  Future<void> _deleteAll() async {
    await _sessionController.clearAll();
    await _loadHistory();
  }

  void _onTapNav(int index) {
    setState(() => _currentIndex = index);
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      HomeScreen(
        onNavigate: _onTapNav,
        onOpenCamera: _openCamera,
        onOpenGallery: () => _runDetection(ImageSource.gallery),
      ),
      HistoryScreen(
        results: _history,
        isLoading: _isLoading,
        onOpen: (result) => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => ResultScreen(result: result)),
        ),
        onDeleteItem: _deleteItem,
        onDeleteAll: _deleteAll,
      ),
      InfoScreen(results: _history),
      const ProfileScreen(),
    ];

    return Scaffold(
      body: SafeArea(child: pages[_currentIndex]),
      bottomNavigationBar: CustomBottomNavBar(
        currentIndex: _currentIndex,
        onTap: _onTapNav,
      ),
    );
  }
}
