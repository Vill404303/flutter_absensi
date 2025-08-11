import 'package:flutter/material.dart';
import 'package:hris_absensi/models/user_model.dart';
import 'package:hris_absensi/services/auth_service.dart';
import 'package:hris_absensi/services/supabase_service.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class AuthProvider extends ChangeNotifier {
  final AuthService _authService = AuthService();
  final SupabaseService _supabaseService = SupabaseService();

  UserModel? _user;
  UserModel? get user => _user;

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  AuthProvider() {
    _checkCurrentUser();
  }

  Future<void> _checkCurrentUser() async {
    final currentUser = _authService.getCurrentUser();
    if (currentUser != null) {
      await loadUserProfile(currentUser.id);
    }
  }
  
  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }

  Future<void> loadUserProfile(String userId) async {
    try {
      _user = await _supabaseService.getProfile(userId);
    } catch (e) {
      print("Gagal memuat profil pengguna: $e");
      _user = null;
    }
    notifyListeners();
  }

  Future<void> signIn(String email, String password) async {
    _setLoading(true);
    try {
      final response = await _authService.signIn(email, password);
      if (response.user != null) {
        await loadUserProfile(response.user!.id);
      } else {
        throw 'Login gagal. Email atau password salah.';
      }
    } catch (e) {
      rethrow;
    } finally {
      _setLoading(false);
    }
  }

  Future<void> signOut() async {
    _setLoading(true);
    await _authService.signOut();
    _user = null;
    _setLoading(false);
  }
}