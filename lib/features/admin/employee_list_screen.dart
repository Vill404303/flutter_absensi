import 'package:flutter/material.dart';
import 'package:hris_absensi/features/admin/register_face_screen.dart';
import 'package:hris_absensi/models/user_model.dart';
import 'package:hris_absensi/services/supabase_service.dart';

class EmployeeListScreen extends StatefulWidget {
  const EmployeeListScreen({super.key});

  @override
  State<EmployeeListScreen> createState() => _EmployeeListScreenState();
}

class _EmployeeListScreenState extends State<EmployeeListScreen> {
  final SupabaseService _supabaseService = SupabaseService();
  late Future<List<UserModel>> _employeesFuture;

  @override
  void initState() {
    super.initState();
    _refreshEmployeeList();
  }

  void _refreshEmployeeList() {
    setState(() {
      _employeesFuture = _supabaseService.getEmployees();
    });
  }

  void _navigateToRegisterFace(String userId, String userName) async {
    final result = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (context) => RegisterFaceScreen(
          userId: userId,
          userName: userName,
        ),
      ),
    );

    // Jika pendaftaran berhasil (result == true), refresh list
    if (result == true) {
      _refreshEmployeeList();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Daftar Karyawan"),
      ),
      body: FutureBuilder<List<UserModel>>(
        future: _employeesFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(child: Text("Error: ${snapshot.error}"));
          }
          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(child: Text("Belum ada data karyawan."));
          }

          final employees = snapshot.data!;
          return RefreshIndicator(
            onRefresh: () async => _refreshEmployeeList(),
            child: ListView.builder(
              itemCount: employees.length,
              itemBuilder: (context, index) {
                final employee = employees[index];
                final hasFaceData = employee.faceEmbedding != null && employee.faceEmbedding!.isNotEmpty;

                return Card(
                  margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  child: ListTile(
                    leading: CircleAvatar(
                      child: Text(employee.name.substring(0, 1)),
                    ),
                    title: Text(employee.name),
                    subtitle: Text(employee.email),
                    trailing: Icon(
                      Icons.check_circle,
                      color: hasFaceData ? Colors.green : Colors.grey,
                    ),
                    onTap: () => _navigateToRegisterFace(employee.id, employee.name),
                  ),
                );
              },
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          // TODO: Buat halaman tambah karyawan baru
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}