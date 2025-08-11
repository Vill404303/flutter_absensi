import 'dart:io';
import 'package:flutter/material.dart';
import 'package:camera/camera.dart';
import 'package:hris_absensi/core/utils.dart';
import 'package:hris_absensi/services/face_recognition_service.dart';
import 'package:hris_absensi/services/supabase_service.dart';
import 'package:path_provider/path_provider.dart';

class RegisterFaceScreen extends StatefulWidget {
  final String userId;
  final String userName;

  const RegisterFaceScreen({
    super.key,
    required this.userId,
    required this.userName,
  });

  @override
  State<RegisterFaceScreen> createState() => _RegisterFaceScreenState();
}

class _RegisterFaceScreenState extends State<RegisterFaceScreen> {
  final FaceRecognitionService _faceRecognitionService = FaceRecognitionService();
  final SupabaseService _supabaseService = SupabaseService();
  
  CameraController? _cameraController;
  bool _isCameraInitialized = false;
  bool _isProcessing = false;

  @override
  void initState() {
    super.initState();
    _initializeCamera();
  }

  @override
  void dispose() {
    _cameraController?.dispose();
    super.dispose();
  }

  Future<void> _initializeCamera() async {
    // PENTING: Baris loadModel() sudah dihapus dari sini untuk performa lebih baik.
    final cameras = await availableCameras();
    final frontCamera = cameras.firstWhere(
      (camera) => camera.lensDirection == CameraLensDirection.front,
      orElse: () => cameras.first,
    );

    _cameraController = CameraController(
      frontCamera,
      ResolutionPreset.medium,
      enableAudio: false,
    );

    try {
      await _cameraController!.initialize();
      setState(() { _isCameraInitialized = true; });
    } catch (e) {
      Utils.showSnackBar(context, "Gagal memuat kamera: $e", isError: true);
    }
  }

  Future<void> _captureAndRegisterFace() async {
    if (!_isCameraInitialized || _isProcessing) return;

    setState(() { _isProcessing = true; });

    try {
      final Directory extDir = await getApplicationDocumentsDirectory();
      final String dirPath = '${extDir.path}/Pictures/hris_absensi';
      await Directory(dirPath).create(recursive: true);
      final String filePath = '$dirPath/${DateTime.now().millisecondsSinceEpoch}.jpg';
      
      final XFile imageFile = await _cameraController!.takePicture();
      await imageFile.saveTo(filePath);

      final embedding = await _faceRecognitionService.processImage(filePath);
      await File(filePath).delete();

      if (embedding != null) {
        await _supabaseService.saveFaceEmbedding(widget.userId, embedding);
        Utils.showSnackBar(context, "Wajah ${widget.userName} berhasil didaftarkan!");
        Navigator.of(context).pop(true); // Return true to signal success
      } else {
        Utils.showSnackBar(context, "Wajah tidak terdeteksi. Coba lagi.", isError: true);
      }
    } catch (e) {
      Utils.showSnackBar(context, "Terjadi kesalahan: $e", isError: true);
    } finally {
      setState(() { _isProcessing = false; });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Daftarkan Wajah ${widget.userName}'),
        centerTitle: true,
      ),
      body: Column(
        children: [
          Expanded(
            child: Container(
              margin: const EdgeInsets.all(16.0),
              decoration: BoxDecoration(border: Border.all(color: Colors.grey, width: 2), borderRadius: BorderRadius.circular(12)),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: _isCameraInitialized
                    ? CameraPreview(_cameraController!)
                    : const Center(child: CircularProgressIndicator()),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
            child: Text(
              'Posisikan wajah Anda di dalam frame dan tekan tombol di bawah.',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(24.0),
            child: SizedBox(
              width: double.infinity,
              child: _isProcessing
                  ? const Center(child: CircularProgressIndicator())
                  : ElevatedButton.icon(
                      onPressed: _captureAndRegisterFace,
                      icon: const Icon(Icons.camera_alt),
                      label: const Text('AMBIL & DAFTARKAN WAJAH'),
                    ),
            ),
          ),
        ],
      ),
    );
  }
}