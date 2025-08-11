// lib/services/auth_service.dart

import 'package:hris_absensi/main.dart'; // Akses global instance 'supabase'
import 'package:supabase_flutter/supabase_flutter.dart';

// HANYA ADA DEFINISI CLASS DI FILE INI
class AuthService {
  /// Fungsi untuk Sign In user
  Future<AuthResponse> signIn(String email, String password) async {
    return await supabase.auth.signInWithPassword(
      email: email,
      password: password,
    );
  }

  /// Fungsi untuk Sign Up user baru
  Future<AuthResponse> signUp(String name, String email, String password, {String role = 'employee'}) async {
    return await supabase.auth.signUp(
      email: email,
      password: password,
      data: {'name': name, 'role': role}, // Data tambahan yang akan ditangkap oleh trigger
    );
  }

  /// Fungsi untuk Sign Out
  Future<void> signOut() async {
    await supabase.auth.signOut();
  }

  /// Mendapatkan session user saat ini
  User? getCurrentUser() {
    return supabase.auth.currentUser;
  }

  /// Mendapatkan role dari user yang sedang login
  Future<String?> getUserRole() async {
    final user = getCurrentUser();
    if (user == null) return null;

    final response = await supabase
        .from('profiles')
        .select('role')
        .eq('id', user.id)
        .single();
        
    return response['role'] as String?;
  }
}