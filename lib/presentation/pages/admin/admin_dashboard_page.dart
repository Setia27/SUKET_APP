import 'package:flutter/material.dart';

import '../../../data/models/suket_request_model.dart';
import '../../../data/repositories/suket_repository.dart';
import 'widgets/suket_action_tile.dart';
import '../../widgets/bee_loading_widget.dart';
import '../../widgets/custom_header.dart';


class AdminDashboardPage extends StatefulWidget {
  final SuketRepository repository;

  const AdminDashboardPage({super.key, required this.repository});

  @override
  State<AdminDashboardPage> createState() => _AdminDashboardPageState();
}

class _AdminDashboardPageState extends State<AdminDashboardPage> {
  late Future<List<SuketRequestModel>> _requestsFuture;
  String _searchQuery = '';
  String _statusFilter = 'Semua'; // 'Semua', 'Menunggu', 'Selesai'

  @override
  void initState() {
    super.initState();
    _loadRequests();
  }

  void _loadRequests() {
    setState(() {
      _requestsFuture = widget.repository.fetchAllRequests();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F6F9),
      appBar: CustomHeader(
        title: 'Dasbor Admin Suket',
        subtitle: 'Kelola Pengajuan & TTE',
        showLogo: false,
        actions: [
          IconButton(
            tooltip: 'Muat Ulang Data',
            onPressed: _loadRequests,
            icon: const Icon(Icons.refresh),
          ),
          IconButton(
            tooltip: 'Keluar Admin',
            onPressed: () => Navigator.of(context).pop(),
            icon: const Icon(Icons.logout),
          ),
        ],
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 850),
          child: Column(
            children: [
              // BAR PENCARIAN & FILTER STATUS
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                child: Column(
                  children: [
                    TextField(
                      onChanged: (val) =>
                          setState(() => _searchQuery = val.toLowerCase()),
                      decoration: InputDecoration(
                        hintText: 'Cari nama siswa, kelas, atau nomor surat...',
                        prefixIcon: const Icon(Icons.search),
                        filled: true,
                        fillColor: Colors.white,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide.none,
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: ['Semua', 'Menunggu', 'Selesai'].map((status) {
                        final isSelected = _statusFilter == status;
                        return Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: ChoiceChip(
                            label: Text(status),
                            selected: isSelected,
                            onSelected: (_) =>
                                setState(() => _statusFilter = status),
                          ),
                        );
                      }).toList(),
                    ),
                  ],
                ),
              ),

              // DAFTAR PENGAJUAN SISWA
              Expanded(
                child: FutureBuilder<List<SuketRequestModel>>(
                  future: _requestsFuture,
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return const Center(child: BeeLoadingWidget());
                    }

                    if (snapshot.hasError) {
                      return Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text('Gagal memuat data: ${snapshot.error}'),
                            const SizedBox(height: 12),
                            FilledButton(
                              onPressed: _loadRequests,
                              child: const Text('Coba Lagi'),
                            ),
                          ],
                        ),
                      );
                    }

                    final allRequests = snapshot.data ?? [];
                    final filtered = allRequests.where((req) {
                      final matchesSearch =
                          req.nama.toLowerCase().contains(_searchQuery) ||
                          req.kelas.toLowerCase().contains(_searchQuery) ||
                          req.nomorSurat.toLowerCase().contains(_searchQuery);

                      if (_statusFilter == 'Menunggu') {
                        return matchesSearch && !req.isCompleted;
                      } else if (_statusFilter == 'Selesai') {
                        return matchesSearch && req.isCompleted;
                      }
                      return matchesSearch;
                    }).toList();

                    if (filtered.isEmpty) {
                      return const Center(
                        child: Text(
                          'Belum ada data pengajuan yang sesuai.',
                          style: TextStyle(color: Colors.black54),
                        ),
                      );
                    }

                    return ListView.builder(
                      padding: const EdgeInsets.all(16),
                      itemCount: filtered.length,
                      itemBuilder: (context, index) {
                        return SuketActionTile(
                          request: filtered[index],
                          repository: widget.repository,
                          onRefreshNeeded: _loadRequests,
                        );
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
