import 'dart:io';
import 'package:csv/csv.dart';
import 'package:flutter/material.dart';
import 'package:hris_absensi/main.dart';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:intl/intl.dart';

class ExportService {

  // Mengambil data rekap absensi dari Supabase
  Future<List<Map<String, dynamic>>> _fetchAttendanceData() async {
    final response = await supabase
        .from('attendances')
        .select('*, profiles(name)')
        .order('created_at', ascending: true);
    return response;
  }

  // Fungsi utama untuk melakukan ekspor ke CSV
  Future<bool> exportToCsv() async {
    try {
      // 1. Meminta izin penyimpanan
      var status = await Permission.manageExternalStorage.status;
      if (!status.isGranted) {
        status = await Permission.manageExternalStorage.request();
      }
      if (!status.isGranted) {
        print("Izin penyimpanan ditolak.");
        return false;
      }

      // 2. Mengambil data
      final data = await _fetchAttendanceData();
      if (data.isEmpty) {
        print("Tidak ada data untuk diekspor.");
        return false;
      }

      // 3. Menyiapkan data untuk CSV
      List<List<dynamic>> rows = [];
      // Tambahkan baris header
      rows.add([
        "Nama Karyawan",
        "Tanggal",
        "Jam Masuk",
        "Status Masuk",
        "Jam Pulang",
        "Status Pulang"
      ]);

      // Tambahkan baris data
      for (var row in data) {
        rows.add([
          row['profiles']['name'] ?? 'N/A',
          DateFormat.yMd('id_ID').format(DateTime.parse(row['created_at'])),
          row['check_in_at'] != null ? DateFormat.Hms('id_ID').format(DateTime.parse(row['check_in_at'])) : '-',
          row['check_in_status'] ?? '-',
          row['check_out_at'] != null ? DateFormat.Hms('id_ID').format(DateTime.parse(row['check_out_at'])) : '-',
          row['check_out_status'] ?? '-'
        ]);
      }

      // 4. Konversi ke format CSV
      String csv = const ListToCsvConverter().convert(rows);

      // 5. Simpan file
      final directory = await getExternalStorageDirectory();
      // Buat folder 'Download' jika belum ada
      final downloadDir = Directory('${directory!.path}/Download');
      if (!await downloadDir.exists()) {
        await downloadDir.create(recursive: true);
      }

      final fileName = "rekap_absensi_${DateFormat('yyyy-MM-dd').format(DateTime.now())}.csv";
      final path = "${downloadDir.path}/$fileName";
      final file = File(path);
      await file.writeAsString(csv);
      
      print("File CSV berhasil disimpan di: $path");
      return true;

    } catch (e) {
      print("Terjadi error saat ekspor: $e");
      return false;
    }
  }
}