import 'package:hris_absensi/main.dart'; // Akses global instance 'supabase'
import 'package:hris_absensi/models/attendance_model.dart';
import 'package:hris_absensi/models/user_model.dart';

class SupabaseService {
  /// Mengambil data profil user dari tabel 'profiles' berdasarkan ID
  Future<UserModel?> getProfile(String userId) async {
    final response = await supabase
        .from('profiles')
        .select()
        .eq('id', userId)
        .single();
    
    return UserModel.fromJson(response);
  }
  
  /// Mengambil daftar semua karyawan (role 'employee')
  Future<List<UserModel>> getEmployees() async {
      final response = await supabase
        .from('profiles')
        .select()
        .eq('role', 'employee')
        .order('name', ascending: true);

      final employees = (response as List)
        .map((data) => UserModel.fromJson(data))
        .toList();
        
      return employees;
  }

  /// Menyimpan embedding wajah ke profil user
  Future<void> saveFaceEmbedding(String userId, List<double> embedding) async {
    await supabase
        .from('profiles')
        .update({'face_embedding': embedding})
        .eq('id', userId);
  }

  /// Menyimpan data absensi (check-in atau check-out)
  Future<void> saveAttendance(AttendanceModel attendance) async {
    // Cek apakah sudah ada data absensi untuk hari ini
    final today = DateTime.now();
    final dateStr = "${today.year}-${today.month.toString().padLeft(2, '0')}-${today.day.toString().padLeft(2, '0')}";

    final existing = await supabase
      .from('attendances')
      .select('id')
      .eq('user_id', attendance.userId)
      .eq('created_at', dateStr)
      .maybeSingle();

    if (existing != null) {
      // Jika sudah ada, update data yang ada (misal: saat checkout)
      await supabase
        .from('attendances')
        .update(attendance.toUpdateJson())
        .eq('id', existing['id']);
    } else {
      // Jika belum ada, buat record baru (saat checkin)
      await supabase
        .from('attendances')
        .insert(attendance.toInsertJson());
    }
  }
}