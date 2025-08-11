import 'package:flutter/material.dart';
import 'package:hris_absensi/models/user_model.dart';
import 'package:hris_absensi/services/supabase_service.dart';

class UserProvider extends ChangeNotifier {
  final SupabaseService _supabaseService = SupabaseService();
  
  List<UserModel> _employees = [];
  List<UserModel> get employees => _employees;
  
  bool _isLoading = false;
  bool get isLoading => _isLoading;

  Future<void> fetchEmployees() async {
    _isLoading = true;
    notifyListeners();
    try {
      _employees = await _supabaseService.getEmployees();
    } catch (e) {
      print("Gagal mengambil data karyawan: $e");
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}