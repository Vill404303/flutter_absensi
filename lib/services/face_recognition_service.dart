import 'dart:io';
import 'dart:typed_data';
import 'package:google_mlkit_face_detection/google_mlkit_face_detection.dart';
import 'package:image/image.dart' as img;
import 'package:tflite_flutter/tflite_flutter.dart';
import 'dart:math';

class FaceRecognitionService {
  late Interpreter _interpreter;
  final FaceDetector _faceDetector = FaceDetector(
    options: FaceDetectorOptions(
      performanceMode: FaceDetectorMode.accurate,
    ),
  );

  // Singleton pattern
  static final FaceRecognitionService _instance = FaceRecognitionService._internal();
  factory FaceRecognitionService() => _instance;
  FaceRecognitionService._internal();

  bool _isModelLoaded = false;

  Future<void> loadModel() async {
    if (_isModelLoaded) return;
    try {
      _interpreter = await Interpreter.fromAsset('assets/mobilefacenet.tflite');
      _isModelLoaded = true;
      print("Model MobileFaceNet berhasil dimuat.");
    } catch (e) {
      print('Gagal memuat model: $e');
    }
  }

  Future<List<double>?> processImage(String imagePath) async {
    if (!_isModelLoaded) await loadModel();

    final bytes = await File(imagePath).readAsBytes();
    final image = img.decodeImage(bytes);

    if (image == null) return null;

    final inputImage = InputImage.fromFilePath(imagePath);
    final faces = await _faceDetector.processImage(inputImage);

    if (faces.isEmpty) {
      print("Wajah tidak terdeteksi.");
      return null;
    }
    
    final face = faces.first;
    final rect = face.boundingBox;

    final croppedFace = img.copyCrop(
      image,
      x: rect.left.toInt(),
      y: rect.top.toInt(),
      width: rect.width.toInt(),
      height: rect.height.toInt(),
    );
    
    final resizedImage = img.copyResize(croppedFace, width: 112, height: 112);

    final imageMatrix = List.generate(
      112,
      (y) => List.generate(
        112,
        (x) {
          final pixel = resizedImage.getPixel(x, y);
          // Normalisasi pixel value
          return [ (pixel.r - 127.5) / 128.0, (pixel.g - 127.5) / 128.0, (pixel.b - 127.5) / 128.0 ];
        },
      ),
    );

    final input = [imageMatrix];
    final output = List.filled(1 * 192, 0.0).reshape([1, 192]);
    
    _interpreter.run(input, output);
    return (output[0] as List<dynamic>).map((e) => e as double).toList();
  }

  double compareEmbeddings(List<double> emb1, List<double> emb2) {
    if (emb1.isEmpty || emb2.isEmpty) return 0.0;

    // 1. Hitung Dot Product
    double dotProduct = 0;
    for (int i = 0; i < emb1.length; i++) {
      dotProduct += emb1[i] * emb2[i];
    }

    // 2. Hitung Magnitude (norm) untuk setiap vektor
    double mag1 = 0;
    for (int i = 0; i < emb1.length; i++) {
      mag1 += pow(emb1[i], 2);
    }
    mag1 = sqrt(mag1);

    double mag2 = 0;
    for (int i = 0; i < emb2.length; i++) {
      mag2 += pow(emb2[i], 2);
    }
    mag2 = sqrt(mag2);

    // Hindari pembagian dengan nol
    if (mag1 == 0 || mag2 == 0) return 0.0;
    
    // 3. Hitung Cosine Similarity
    final cosineSimilarity = dotProduct / (mag1 * mag2);
    
    // Normalisasi hasil ke rentang [0, 1] agar lebih mudah diinterpretasikan
    // (nilai asli cosine similarity adalah -1 sampai 1)
    return (cosineSimilarity + 1) / 2;
  }


  void dispose() {
    _faceDetector.close();
  }
}