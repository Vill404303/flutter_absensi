import 'package:flutter/material.dart';
import 'package:hris_absensi/features/admin/admin_dashboard.dart';
import 'package:hris_absensi/features/auth/login_screen.dart';
import 'package:hris_absensi/features/employee/employee_dashboard.dart';
import 'package:hris_absensi/main.dart'; // Akses supabase client
import 'package:hris_absensi/services/face_recognition_service.dart'; // <-- Pastikan import ini ada

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _initializeApp();
  }

  Future<void> _initializeApp() async {
    // PENTING: Model dimuat di sini saat aplikasi pertama kali berjalan.
    await FaceRecognitionService().loadModel();

    // Tunggu beberapa saat agar splash screen terlihat (opsional)
    await Future.delayed(const Duration(seconds: 1));
    if (!mounted) return;

    // Lanjutkan proses redirect seperti biasa
    final session = supabase.auth.currentSession;

    if (session == null) {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => const LoginScreen()),
      );
    } else {
      try {
        final data = await supabase
            .from('profiles')
            .select('role')
            .eq('id', session.user.id)
            .single();
        
        final role = data['role'];

        if (!mounted) return;

        if (role == 'admin') {
          Navigator.of(context).pushReplacement(
            MaterialPageRoute(builder: (_) => const AdminDashboard()),
          );
        } else {
          Navigator.of(context).pushReplacement(
            MaterialPageRoute(builder: (_) => const EmployeeDashboard()),
          );
        }
      } catch (e) {
        if (!mounted) return;
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(builder: (_) => const LoginScreen()),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircularProgressIndicator(),
            SizedBox(height: 20),
            Text("Mempersiapkan Aplikasi..."),
          ],
        ),
      ),
    );
  }
}