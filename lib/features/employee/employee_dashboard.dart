import 'package:flutter/material.dart';
import 'package:hris_absensi/core/utils.dart';
import 'package:hris_absensi/features/auth/login_screen.dart';
import 'package:hris_absensi/features/employee/check_in_out_screen.dart';
import 'package:hris_absensi/providers/auth_provider.dart';
import 'package:provider/provider.dart';
import 'package:hris_absensi/features/employee/attendance_history_screen.dart';

class EmployeeDashboard extends StatelessWidget {
  const EmployeeDashboard({super.key});

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);
    final user = authProvider.user;

    return Scaffold(
      appBar: AppBar(
        title: const Text("Dashboard Karyawan"),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () async {
              await authProvider.signOut();
              Navigator.of(context).pushAndRemoveUntil(
                MaterialPageRoute(builder: (_) => const LoginScreen()),
                (route) => false,
              );
            },
          )
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "Selamat Datang,",
              style: Theme.of(context).textTheme.titleLarge,
            ),
            if (user != null)
              Text(
                user.name,
                style: Theme.of(context)
                    .textTheme
                    .headlineMedium
                    ?.copyWith(fontWeight: FontWeight.bold),
              ),
            const SizedBox(height: 32),
            _buildDashboardCard(
              context,
              icon: Icons.fingerprint,
              title: "Absensi",
              subtitle: "Lakukan absensi masuk atau pulang",
              onTap: () {
                Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => const CheckInOutScreen()),
                );
              },
            ),
            const SizedBox(height: 16),
_buildDashboardCard(
  context,
  icon: Icons.history,
  title: "Riwayat Absensi",
  subtitle: "Lihat riwayat absensi Anda",
  onTap: () {
    // UBAH MENJADI NAVIGASI KE HALAMAN BARU
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => const AttendanceHistoryScreen()),
    );
  },
),
          ],
        ),
      ),
    );
  }

  Widget _buildDashboardCard(BuildContext context,
      {required IconData icon, required String title, required String subtitle, required VoidCallback onTap}) {
    return Card(
      elevation: 2,
      child: ListTile(
        leading: Icon(icon, size: 40, color: Theme.of(context).primaryColor),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Text(subtitle),
        trailing: const Icon(Icons.chevron_right),
        onTap: onTap,
      ),
    );
  }
}