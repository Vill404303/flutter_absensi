// lib/features/employee/check_in_out_screen.dart

import 'dart:io';
import 'package:flutter/material.dart';
import 'package:camera/camera.dart';
import 'package:hris_absensi/core/app_constants.dart';
import 'package:hris_absensi/core/utils.dart';
import 'package:hris_absensi/main.dart';
import 'package:hris_absensi/models/attendance_model.dart';
import 'package:hris_absensi/providers/auth_provider.dart';
import 'package:hris_absensi/services/face_recognition_service.dart';
import 'package:hris_absensi/services/supabase_service.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:provider/provider.dart';
import 'package:path_provider/path_provider.dart';

class CheckInOutScreen extends StatefulWidget {
  const CheckInOutScreen({super.key});

  @override
  State<CheckInOutScreen> createState() => _CheckInOutScreenState();
}

class _CheckInOutScreenState extends State<CheckInOutScreen> {
  final FaceRecognitionService _faceRecognitionService = FaceRecognitionService();
  final SupabaseService _supabaseService = SupabaseService();
  
  CameraController? _cameraController;
  bool _isCameraInitialized = false;
  bool _isProcessing = false;
  List<double>? _storedEmbedding;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _initializeCameraAndLoadEmbedding();
    });
  }

  @override
  void dispose() {
    _cameraController?.dispose();
    super.dispose();
  }

  Future<void> _initializeCameraAndLoadEmbedding() async {
    var status = await Permission.camera.status;
    if (!status.isGranted) {
      status = await Permission.camera.request();
    }

    if (!mounted) return;

    if (!status.isGranted) {
      Utils.showSnackBar(context, "Izin kamera diperlukan untuk absensi.", isError: true);
      Navigator.of(context).pop();
      return;
    }
    
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final user = authProvider.user;

    if (!mounted) return;

    if (user?.faceEmbedding == null) {
      Utils.showSnackBar(context, "Wajah Anda belum terdaftar. Hubungi Admin.", isError: true);
      Navigator.of(context).pop();
      return;
    }
    
    setState(() {
      _storedEmbedding = user!.faceEmbedding;
    });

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
      if (!mounted) return;
      setState(() {
        _isCameraInitialized = true;
      });
    } catch (e) {
      if (!mounted) return;
      Utils.showSnackBar(context, "Gagal memuat kamera: $e", isError: true);
    }
  }

  Future<void> _performAttendance(String type) async {
    if (!_isCameraInitialized || _isProcessing || _storedEmbedding == null) return;

    setState(() { _isProcessing = true; });

    try {
      final scheduleResponse = await supabase.from('work_schedules').select().limit(1).single();
      final checkInStr = scheduleResponse['check_in_time'] as String;
      final checkOutStr = scheduleResponse['check_out_time'] as String;

      final now = DateTime.now();
      
      final checkInParts = checkInStr.split(':');
      final checkOutParts = checkOutStr.split(':');

      var scheduleCheckInTime = DateTime(now.year, now.month, now.day, int.parse(checkInParts[0]), int.parse(checkInParts[1]));
      var scheduleCheckOutTime = DateTime(now.year, now.month, now.day, int.parse(checkOutParts[0]), int.parse(checkOutParts[1]));
      

      if (scheduleCheckOutTime.hour < scheduleCheckInTime.hour) {
        scheduleCheckOutTime = scheduleCheckOutTime.add(const Duration(days: 1));
      }
      
      final checkInWindowStart = scheduleCheckInTime.subtract(const Duration(hours: 1));
      
      if (type == 'in') {

        if (now.isBefore(checkInWindowStart) || now.isAfter(scheduleCheckOutTime)) {
          Utils.showSnackBar(context, "Sesi absensi masuk tidak aktif.", isError: true);
          setState(() { _isProcessing = false; });
          return;
        }
      } else { 
        if (now.isBefore(scheduleCheckOutTime)) {
          Utils.showSnackBar(context, "Waktu pulang belum tiba.", isError:true);
          setState(() { _isProcessing = false; });
          return;
        }
      }

      final Directory extDir = await getApplicationDocumentsDirectory();
      final String dirPath = '${extDir.path}/Pictures/hris_absensi';
      await Directory(dirPath).create(recursive: true);
      final String filePath = '$dirPath/${DateTime.now().millisecondsSinceEpoch}.jpg';

      final XFile imageFile = await _cameraController!.takePicture();
      await imageFile.saveTo(filePath);

      final currentEmbedding = await _faceRecognitionService.processImage(filePath);
      await File(filePath).delete();

      if (currentEmbedding == null) {
        if (!mounted) return;
        Utils.showSnackBar(context, "Wajah tidak terdeteksi. Coba lagi.", isError: true);
        setState(() { _isProcessing = false; });
        return;
      }

      final similarity = _faceRecognitionService.compareEmbeddings(_storedEmbedding!, currentEmbedding);
      print("Similarity: $similarity");

      if (!mounted) return;

      if (similarity >= AppConstants.faceSimilarityThreshold) {
        Utils.showSnackBar(context, "Wajah cocok! Kemiripan: ${(similarity * 100).toStringAsFixed(2)}%");
        await _saveAttendanceRecord(type, scheduleCheckInTime, scheduleCheckOutTime);
        if (!mounted) return;
        Navigator.of(context).pop();
      } else {
        Utils.showSnackBar(context, "Wajah tidak cocok! Kemiripan: ${(similarity * 100).toStringAsFixed(2)}%", isError: true);
      }

    } catch (e) {
      if (!mounted) return;
      Utils.showSnackBar(context, "Terjadi kesalahan: $e", isError: true);
    } finally {
      if (!mounted) return;
      setState(() { _isProcessing = false; });
    }
  }
  
  Future<void> _saveAttendanceRecord(String type, DateTime scheduleCheckIn, DateTime scheduleCheckOut) async {
    final now = DateTime.now();
    final userId = Provider.of<AuthProvider>(context, listen: false).user!.id;

    final attendance = AttendanceModel(
      userId: userId,
      createdAt: now,
    );
    
    if (type == 'in') {
      attendance.checkInAt = now;
      if (now.isAfter(scheduleCheckIn)) {
        attendance.checkInStatus = "Terlambat";
      } else {
        attendance.checkInStatus = "Tepat Waktu";
      }
    } else {
      attendance.checkOutAt = now;
      if (now.isBefore(scheduleCheckOut)) {
        attendance.checkOutStatus = "Pulang Cepat";
      } else {
        attendance.checkOutStatus = "Tepat Waktu";
      }
    }
    
    await _supabaseService.saveAttendance(attendance);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Absensi Wajah")),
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
            padding: const EdgeInsets.all(16.0),
            child: _isProcessing 
              ? const CircularProgressIndicator()
              : Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    ElevatedButton.icon(
                      onPressed: () => _performAttendance('in'),
                      icon: const Icon(Icons.login),
                      label: const Text("Check-In"),
                      style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
                    ),
                    ElevatedButton.icon(
                      onPressed: () => _performAttendance('out'),
                      icon: const Icon(Icons.logout),
                      label: const Text("Check-Out"),
                      style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
                    ),
                  ],
                ),
          ),
          const SizedBox(height: 20),
        ],
      ),
    );
  }
}