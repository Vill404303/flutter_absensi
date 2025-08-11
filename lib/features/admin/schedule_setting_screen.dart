import 'package:flutter/material.dart';
import 'package:hris_absensi/core/utils.dart';
import 'package:hris_absensi/main.dart'; // Untuk akses client supabase

class ScheduleSettingScreen extends StatefulWidget {
  const ScheduleSettingScreen({super.key});

  @override
  State<ScheduleSettingScreen> createState() => _ScheduleSettingScreenState();
}

class _ScheduleSettingScreenState extends State<ScheduleSettingScreen> {
  bool _isLoading = true;
  TimeOfDay? _checkInTime;
  TimeOfDay? _checkOutTime;
  String? _scheduleId; // <-- VARIABEL BARU UNTUK MENYIMPAN ID

  @override
  void initState() {
    super.initState();
    _fetchWorkSchedule();
  }

  /// Mengambil data jadwal kerja dari Supabase
  Future<void> _fetchWorkSchedule() async {
    try {
      final response = await supabase.from('work_schedules').select().limit(1).single();

      // SIMPAN ID DARI DATABASE
      _scheduleId = response['id'] as String;

      final checkInStr = response['check_in_time'] as String;
      final checkOutStr = response['check_out_time'] as String;

      setState(() {
        _checkInTime = TimeOfDay(
          hour: int.parse(checkInStr.split(':')[0]),
          minute: int.parse(checkInStr.split(':')[1]),
        );
        _checkOutTime = TimeOfDay(
          hour: int.parse(checkOutStr.split(':')[0]),
          minute: int.parse(checkOutStr.split(':')[1]),
        );
        _isLoading = false;
      });
    } catch (e) {
      if(mounted) {
        Utils.showSnackBar(context, "Gagal memuat jadwal: $e", isError: true);
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  /// Menampilkan time picker dan mengupdate state
  Future<void> _selectTime(BuildContext context, bool isCheckIn) async {
    final initialTime = isCheckIn ? _checkInTime : _checkOutTime;
    final pickedTime = await showTimePicker(
      context: context,
      initialTime: initialTime ?? TimeOfDay.now(),
    );

    if (pickedTime != null) {
      setState(() {
        if (isCheckIn) {
          _checkInTime = pickedTime;
        } else {
          _checkOutTime = pickedTime;
        }
      });
    }
  }
  
  /// Menyimpan perubahan jadwal ke Supabase
  Future<void> _saveSchedule() async {
      if (_checkInTime == null || _checkOutTime == null) {
          Utils.showSnackBar(context, "Jam masuk dan pulang tidak boleh kosong.", isError: true);
          return;
      }
      // Pastikan ID sudah diambil sebelum menyimpan
      if (_scheduleId == null) {
          Utils.showSnackBar(context, "Gagal menyimpan: ID jadwal tidak ditemukan.", isError: true);
          return;
      }

      setState(() { _isLoading = true; });

      try {
        final checkInStr = '${_checkInTime!.hour.toString().padLeft(2, '0')}:${_checkInTime!.minute.toString().padLeft(2, '0')}';
        final checkOutStr = '${_checkOutTime!.hour.toString().padLeft(2, '0')}:${_checkOutTime!.minute.toString().padLeft(2, '0')}';

        // GUNAKAN ID DINAMIS YANG SUDAH DISIMPAN
        await supabase.from('work_schedules').update({
            'check_in_time': checkInStr,
            'check_out_time': checkOutStr,
        }).eq('id', _scheduleId!); 

        if(mounted) {
          Utils.showSnackBar(context, "Jadwal berhasil diperbarui!");
          Navigator.of(context).pop();
        }

      } catch (e) {
          if(mounted) {
            Utils.showSnackBar(context, "Gagal menyimpan jadwal: $e", isError: true);
          }
      } finally {
        if(mounted) {
          setState(() { _isLoading = false; });
        }
      }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Atur Jam Kerja"),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : Padding(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _buildTimePickerTile(
                    label: "Jam Masuk",
                    time: _checkInTime,
                    onTap: () => _selectTime(context, true),
                  ),
                  const SizedBox(height: 24),
                  _buildTimePickerTile(
                    label: "Jam Pulang",
                    time: _checkOutTime,
                    onTap: () => _selectTime(context, false),
                  ),
                  const Spacer(),
                  ElevatedButton.icon(
                    onPressed: _saveSchedule,
                    icon: const Icon(Icons.save),
                    label: const Text("SIMPAN PERUBAHAN"),
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 16)
                    ),
                  ),
                ],
              ),
            ),
    );
  }

  Widget _buildTimePickerTile({required String label, required TimeOfDay? time, required VoidCallback onTap}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontSize: 16, color: Colors.grey)),
        const SizedBox(height: 8),
        InkWell(
          onTap: onTap,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 16),
            decoration: BoxDecoration(
              border: Border.all(color: Colors.grey.shade400),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  time?.format(context) ?? 'Pilih waktu',
                  style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w500),
                ),
                const Icon(Icons.timer_outlined, color: Colors.grey),
              ],
            ),
          ),
        ),
      ],
    );
  }
}