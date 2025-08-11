// lib/features/employee/attendance_history_screen.dart

import 'package:flutter/material.dart';
import 'package:hris_absensi/main.dart';
import 'package:intl/intl.dart';
import 'package:timezone/timezone.dart' as tz;

class AttendanceHistoryScreen extends StatefulWidget {
  const AttendanceHistoryScreen({super.key});

  @override
  State<AttendanceHistoryScreen> createState() => _AttendanceHistoryScreenState();
}

class _AttendanceHistoryScreenState extends State<AttendanceHistoryScreen> {
  late final Future<List<Map<String, dynamic>>> _historyFuture;

  @override
  void initState() {
    super.initState();
    _historyFuture = _fetchAttendanceHistory();
  }

  Future<List<Map<String, dynamic>>> _fetchAttendanceHistory() async {
    final userId = supabase.auth.currentUser!.id;
    final response = await supabase
        .from('attendances')
        .select()
        .eq('user_id', userId)
        .order('created_at', ascending: false);

    return response;
  }

  String _formatTime(String? timeString) {
    if (timeString == null) {
      return '-';
    }
    try {
      final jakartaLocation = tz.getLocation('Asia/Jakarta');
      
      final utcTime = DateTime.parse(timeString);

      final jakartaTime = tz.TZDateTime.from(utcTime, jakartaLocation);
      
      return DateFormat.Hms('id_ID').format(jakartaTime);
    } catch (e) {
      print("Error formatting time: $e");
      return '-';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Riwayat Absensi"),
      ),
      body: FutureBuilder<List<Map<String, dynamic>>>(
        future: _historyFuture,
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
                "Belum ada riwayat absensi.",
                style: TextStyle(fontSize: 16),
              ),
            );
          }

          final histories = snapshot.data!;

          return ListView.builder(
            padding: const EdgeInsets.all(16.0),
            itemCount: histories.length,
            itemBuilder: (context, index) {
              final history = histories[index];
              final date = DateTime.parse(history['created_at']);
              final jakartaLocation = tz.getLocation('Asia/Jakarta');
              final displayDate = tz.TZDateTime.from(date, jakartaLocation);
              
              return Card(
                elevation: 2,
                margin: const EdgeInsets.only(bottom: 16.0),
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        DateFormat.yMMMMEEEEd('id_ID').format(displayDate),
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                      const Divider(height: 20),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text("Jam Masuk", style: TextStyle(color: Colors.grey)),
                              Text(
                                _formatTime(history['check_in_at']),
                                style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w500),
                              ),
                              Text(history['check_in_status'] ?? '-', style: const TextStyle(fontStyle: FontStyle.italic)),
                            ],
                          ),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              const Text("Jam Pulang", style: TextStyle(color: Colors.grey)),
                              Text(
                                _formatTime(history['check_out_at']),
                                style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w500),
                              ),
                              Text(history['check_out_status'] ?? '-', style: const TextStyle(fontStyle: FontStyle.italic)),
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