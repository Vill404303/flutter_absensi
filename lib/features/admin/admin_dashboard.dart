import 'package:flutter/material.dart';
import 'package:hris_absensi/core/utils.dart';
import 'package:hris_absensi/features/admin/employee_list_screen.dart';
import 'package:hris_absensi/features/auth/login_screen.dart';
import 'package:hris_absensi/providers/auth_provider.dart';
import 'package:provider/provider.dart';
import 'package:hris_absensi/features/admin/attendance_recap_screen.dart';
import 'package:hris_absensi/features/admin/schedule_setting_screen.dart';
import 'package:hris_absensi/services/export_service.dart';

class AdminDashboard extends StatefulWidget {
  const AdminDashboard({super.key});

  @override
  State<AdminDashboard> createState() => _AdminDashboardState();
}

class _AdminDashboardState extends State<AdminDashboard> {
  bool _isExporting = false;
  final ExportService _exportService = ExportService();

  Future<void> _handleExport() async {
    setState(() {
      _isExporting = true;
    });

    final success = await _exportService.exportToCsv();

    if (mounted) {
      if (success) {
        Utils.showSnackBar(context, "Data berhasil diekspor ke folder Download Anda!");
      } else {
        Utils.showSnackBar(context, "Gagal mengekspor data. Cek izin penyimpanan.", isError: true);
      }
      setState(() {
        _isExporting = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text("Dashboard Admin"),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () async {
              await authProvider.signOut();
              // Pastikan widget masih ada sebelum navigasi
              if(mounted) {
                Navigator.of(context).pushAndRemoveUntil(
                  MaterialPageRoute(builder: (_) => const LoginScreen()),
                  (route) => false,
                );
              }
            },
          )
        ],
      ),
      body: _isExporting
          ? const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CircularProgressIndicator(),
                  SizedBox(height: 20),
                  Text("Mengekspor data, mohon tunggu..."),
                ],
              ),
            )
          : Padding(
              padding: const EdgeInsets.all(16.0),
              child: GridView.count(
                crossAxisCount: 2,
                crossAxisSpacing: 16,
                mainAxisSpacing: 16,
                children: [
                  _buildDashboardItem(
                    context,
                    icon: Icons.people,
                    label: "Kelola Karyawan",
                    onTap: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(builder: (_) => const EmployeeListScreen()),
                      );
                    },
                  ),
                  _buildDashboardItem(
                    context,
                    icon: Icons.calendar_today,
                    label: "Rekap Absensi",
                    onTap: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(builder: (_) => const AttendanceRecapScreen()),
                      );
                    },
                  ),
                  _buildDashboardItem(
                    context,
                    icon: Icons.schedule,
                    label: "Atur Jam Kerja",
                    onTap: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(builder: (_) => const ScheduleSettingScreen()),
                      );
                    },
                  ),
                  _buildDashboardItem(
                    context,
                    icon: Icons.download,
                    label: "Export Data",
                    onTap: _handleExport,
                  ),
                ],
              ),
            ),
    );
  }

  Widget _buildDashboardItem(BuildContext context, {required IconData icon, required String label, required VoidCallback onTap}) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Card(
        elevation: 2,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 48, color: Theme.of(context).primaryColor),
            const SizedBox(height: 12),
            Text(label, textAlign: TextAlign.center, style: const TextStyle(fontWeight: FontWeight.bold)),
          ],
        ),
      ),
    );
  }
}