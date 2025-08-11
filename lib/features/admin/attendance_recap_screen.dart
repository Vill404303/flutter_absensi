import 'package:flutter/material.dart';
import 'package:hris_absensi/main.dart'; // Untuk akses client supabase
import 'package:intl/intl.dart'; // Untuk memformat tanggal dan waktu

class AttendanceRecapScreen extends StatefulWidget {
  const AttendanceRecapScreen({super.key});

  @override
  State<AttendanceRecapScreen> createState() => _AttendanceRecapScreenState();
}

class _AttendanceRecapScreenState extends State<AttendanceRecapScreen> {
  late final Future<List<Map<String, dynamic>>> _recapFuture;

  @override
  void initState() {
    super.initState();
    _recapFuture = _fetchAttendanceRecap();
  }

  /// Mengambil data gabungan dari tabel 'attendances' dan 'profiles'
  Future<List<Map<String, dynamic>>> _fetchAttendanceRecap() async {
    // Query ini mengambil semua kolom dari 'attendances' dan kolom 'name' dari 'profiles'
    // Lalu menggabungkannya berdasarkan user_id
    final response = await supabase
        .from('attendances')
        .select('*, profiles(name)')
        .order('created_at', ascending: false) // Urutkan dari yang terbaru
        .order('check_in_at', ascending: false);

    return response;
  }

  /// Helper untuk memformat waktu atau menampilkan strip jika null
  String _formatTime(String? timeString) {
    if (timeString == null) {
      return '-';
    }
    try {
      final dateTime = DateTime.parse(timeString);
      return DateFormat.Hms('id_ID').format(dateTime);
    } catch (e) {
      return '-';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Rekap Absensi Karyawan"),
      ),
      body: FutureBuilder<List<Map<String, dynamic>>>(
        future: _recapFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(child: Text("Terjadi error: ${snapshot.error}"));
          }
          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(
              child: Text(
                "Belum ada data absensi.",
                style: TextStyle(fontSize: 16),
              ),
            );
          }

          final recaps = snapshot.data!;

          return ListView.builder(
            padding: const EdgeInsets.all(16.0),
            itemCount: recaps.length,
            itemBuilder: (context, index) {
              final recap = recaps[index];
              // Akses nama dari data 'profiles' yang sudah digabung
              final employeeName = recap['profiles']['name'] ?? 'Nama Tidak Ditemukan';
              final date = DateTime.parse(recap['created_at']);
              
              return Card(
                elevation: 2,
                margin: const EdgeInsets.only(bottom: 16.0),
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Tampilkan Nama Karyawan dan Tanggal
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Flexible(
                            child: Text(
                              employeeName,
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          Text(
                            DateFormat.yMd('id_ID').format(date),
                            style: const TextStyle(color: Colors.grey),
                          ),
                        ],
                      ),
                      const Divider(height: 20),
                      // Tampilkan Jam Masuk dan Pulang
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text("Jam Masuk", style: TextStyle(color: Colors.grey)),
                              Text(
                                _formatTime(recap['check_in_at']),
                                style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w500),
                              ),
                            ],
                          ),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              const Text("Jam Pulang", style: TextStyle(color: Colors.grey)),
                              Text(
                                _formatTime(recap['check_out_at']),
                                style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w500),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}