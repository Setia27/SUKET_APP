import 'package:flutter/material.dart';

import '../../../data/models/student_model.dart';
import '../../../data/repositories/suket_repository.dart';
import 'widgets/admin_login_dialog.dart';
import 'widgets/student_form_card.dart';
import '../../widgets/bee_loading_widget.dart';
import '../../widgets/custom_header.dart';


class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final SuketRepository _repository = SuketRepository();
  late Future<List<StudentModel>> _studentsFuture;

  @override
  void initState() {
    super.initState();
    _studentsFuture = _repository.fetchStudents();
  }

  void _openAdminLogin() {
    showDialog(
      context: context,
      builder: (_) => AdminLoginDialog(repository: _repository),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F6F9),
      appBar: CustomHeader(
        title: 'Layanan Suket Online',
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: TextButton.icon(
              onPressed: _openAdminLogin,
              style: TextButton.styleFrom(
                foregroundColor: Colors.white,
                backgroundColor: Colors.white.withValues(alpha: 0.15),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              icon: const Icon(Icons.lock_person, size: 18),
              label: const Text('Admin'),
            ),
          ),
        ],
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 600),
            child: FutureBuilder<List<StudentModel>>(
              future: _studentsFuture,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Card(
                    child: Padding(
                      padding: EdgeInsets.all(40),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          BeeLoadingWidget(message: 'Memuat data siswa...'),
                        ],
                      ),
                    ),
                  );
                }

                if (snapshot.hasError) {
                  return Card(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.error_outline,
                            color: Colors.red,
                            size: 42,
                          ),
                          const SizedBox(height: 12),
                          Text(
                            'Gagal memuat data siswa:\n${snapshot.error}',
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 16),
                          FilledButton.icon(
                            onPressed: () {
                              setState(() {
                                _studentsFuture = _repository.fetchStudents(
                                  forceRefresh: true,
                                );
                              });
                            },
                            icon: const Icon(Icons.refresh),
                            label: const Text('Coba Lagi'),
                          ),
                        ],
                      ),
                    ),
                  );
                }

                final students = snapshot.data ?? [];
                return StudentFormCard(
                  students: students,
                  repository: _repository,
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}
