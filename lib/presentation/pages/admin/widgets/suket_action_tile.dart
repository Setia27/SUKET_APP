import 'package:flutter/material.dart';

import '../../../../core/utils/date_formatter.dart';
import '../../../../core/utils/wa_launcher.dart';
import '../../../../data/models/suket_request_model.dart';
import '../../../../data/repositories/suket_repository.dart';
import 'upload_tte_dialog.dart';

import 'package:url_launcher/url_launcher.dart';

class SuketActionTile extends StatefulWidget {
  final SuketRequestModel request;
  final SuketRepository repository;
  final VoidCallback onRefreshNeeded;

  const SuketActionTile({
    super.key,
    required this.request,
    required this.repository,
    required this.onRefreshNeeded,
  });

  @override
  State<SuketActionTile> createState() => _SuketActionTileState();
}

class _SuketActionTileState extends State<SuketActionTile> {
  bool _isSavingNumber = false;

  /// Dialog untuk input / edit nomor surat
  /// Dialog simpel: Admin cukup isi nomor urut saja, kode & bulan Romawi otomatis
  /// Dialog simpel: Admin cukup isi nomor urut saja, kode & bulan Romawi otomatis
  /// Dialog simpel: Admin cukup isi nomor urut saja, kode & bulan Romawi otomatis
  Future<void> _showEditNomorSuratDialog() async {
    String existingUrut = '';
    final parts = widget.request.nomorSurat.split('/');
    if (parts.length >= 2 && parts[1] != '....') {
      existingUrut = parts[1];
    }

    final urutController = TextEditingController(text: existingUrut);
    final messenger = ScaffoldMessenger.of(context);

    await showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (dialogContext, setDialogState) {
          final previewNomor = DateFormatter.buildNomorSurat(
            urutController.text,
          );
          return AlertDialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            title: const Text('Nomor Urut Surat'),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TextField(
                  controller: urutController,
                  autofocus: true,
                  onChanged: (_) => setDialogState(() {}),
                  decoration: const InputDecoration(
                    labelText: 'Masukkan Nomor Urut',
                    hintText: 'Contoh: 1234',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 12),
                const Text(
                  'Pratinjau Nomor Lengkap:',
                  style: TextStyle(fontSize: 12, color: Colors.black54),
                ),
                const SizedBox(height: 4),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: Colors.blue.shade50,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    previewNomor,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 13,
                      color: Color(0xFF1565C0),
                    ),
                  ),
                ),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(ctx).pop(),
                child: const Text('Batal'),
              ),
              FilledButton(
                onPressed: () async {
                  if (urutController.text.trim().isEmpty) return;
                  final nomorLengkap = DateFormatter.buildNomorSurat(
                    urutController.text,
                  );
                  Navigator.of(ctx).pop();

                  setState(() => _isSavingNumber = true);
                  try {
                    await widget.repository.saveLetterNumber(
                      idPengajuan: widget.request.idPengajuan,
                      nomorSurat: nomorLengkap,
                    );
                    messenger.showSnackBar(
                      const SnackBar(
                        content: Text('Nomor surat berhasil disimpan'),
                      ),
                    );
                    widget.onRefreshNeeded();
                  } catch (e) {
                    messenger.showSnackBar(
                      SnackBar(
                        content: Text('Gagal menyimpan: $e'),
                        backgroundColor: Colors.red,
                      ),
                    );
                  } finally {
                    if (mounted) setState(() => _isSavingNumber = false);
                  }
                },
                child: const Text('Simpan'),
              ),
            ],
          );
        },
      ),
    );
  }

  /// Dialog Cetak PDF dengan pilihan Titimangsa & Mode Tanda Tangan (TTE / TTD Basah)
  Future<void> _downloadDraftPdf() async {
    final titimangsaController = TextEditingController(
      text: DateFormatter.todayIndonesian(),
    );
    bool useTte = true;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (dialogContext, setDialogState) {
          return AlertDialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            title: const Text('Cetak PDF Surat Keterangan'),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TextField(
                  controller: titimangsaController,
                  decoration: const InputDecoration(
                    labelText: 'Titimangsa (Setelah "Lembang, ")',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 16),
                const Text(
                  'Jenis Tanda Tangan:',
                  style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
                ),
                const SizedBox(height: 8),
                SizedBox(
                  width: double.infinity,
                  child: SegmentedButton<bool>(
                    segments: const [
                      ButtonSegment<bool>(
                        value: true,
                        icon: Icon(Icons.verified_outlined, size: 18),
                        label: Text('TTE Elektronik'),
                      ),
                      ButtonSegment<bool>(
                        value: false,
                        icon: Icon(Icons.draw_outlined, size: 18),
                        label: Text('TTD Basah'),
                      ),
                    ],
                    selected: {useTte},
                    onSelectionChanged: (selection) {
                      setDialogState(() => useTte = selection.first);
                    },
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  useTte ? 'Menampilkan kotak spesimen TTE Kepala Sekolah.' : 'Menyisakan ruang kosong untuk tanda tangan & stempel basah.',
                  style: const TextStyle(fontSize: 12, color: Colors.black54),
                ),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(ctx).pop(false),
                child: const Text('Batal'),
              ),
              FilledButton.icon(
                onPressed: () => Navigator.of(ctx).pop(true),
                icon: const Icon(Icons.print, size: 18),
                label: const Text('Cetak PDF'),
              ),
            ],
          );
        },
      ),
    );

    if (confirmed != true || titimangsaController.text.trim().isEmpty) return;

    if (!mounted) return;
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Image.asset(
                'assets/images/logo_lebah.gif',
                width: 84,
                height: 84,
              ),
              const SizedBox(height: 12),
              const Text(
                'Menyiapkan dokumen PDF...',
                style: TextStyle(fontWeight: FontWeight.w600),
              ),
            ],
          ),
        ),
      ),
    );

    try {
      await widget.repository.generateDraftPdf(
        request: widget.request,
        nomorSurat: widget.request.nomorSurat,
        tanggalSurat: titimangsaController.text.trim(),
        useTte: useTte,
      );
    } finally {
      if (mounted) {
        Navigator.of(context, rootNavigator: true).pop();
      }
    }
  }

  /// Membuka pratinjau PDF TTE yang sudah diunggah ke Google Drive
  Future<void> _previewUploadedPdf() async {
    if (widget.request.linkPdfTte.isEmpty) return;
    final pdfUri = Uri.parse(widget.request.linkPdfTte);
    if (await canLaunchUrl(pdfUri)) {
      await launchUrl(pdfUri, mode: LaunchMode.externalApplication);
    } else if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Tidak dapat membuka tautan PDF')),
      );
    }
  }

  /// Membuka WhatsApp siswa dengan pesan + link PDF TTE otomatis
  Future<void> _sendToWhatsApp() async {
    final launched = await WaLauncher.sendSuketNotification(widget.request);
    if (!launched && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Tidak dapat membuka WhatsApp')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final req = widget.request;
    final isDone = req.isCompleted;

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 1.5,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // BARIS ATAS: Nama Siswa & Status Badge
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        req.nama,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${req.kelas}  •  NIS: ${req.nis}  •  NISN: ${req.nisn}',
                        style: const TextStyle(
                          fontSize: 13,
                          color: Colors.black54,
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: isDone
                        ? Colors.green.withValues(alpha: 0.12)
                        : Colors.orange.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    isDone ? 'Selesai (TTE)' : 'Menunggu',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: isDone
                          ? Colors.green.shade800
                          : Colors.orange.shade900,
                    ),
                  ),
                ),
              ],
            ),
            const Divider(height: 20),

            // INFO SURAT & NOMOR SURAT
            Wrap(
              spacing: 16,
              runSpacing: 6,
              children: [
                _infoChip(Icons.description, 'Jenis: ${req.jenisSuket}'),
                _infoChip(Icons.chat, 'WA: ${req.noWa}'),
                _infoChip(Icons.access_time, 'Ajuan: ${req.tanggalAjuan}'),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                const Icon(Icons.tag, size: 16, color: Color(0xFF1565C0)),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    req.nomorSurat.isEmpty
                        ? 'Nomor Surat: (Belum diatur)'
                        : 'Nomor Surat: ${req.nomorSurat}',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: req.nomorSurat.isEmpty
                          ? Colors.red.shade700
                          : Colors.black87,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),

            // TOMBOL AKSI ADMIN
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                // 1. Kelola Nomor Surat
                OutlinedButton.icon(
                  onPressed: _isSavingNumber ? null : _showEditNomorSuratDialog,
                  icon: const Icon(Icons.edit_note, size: 18),
                  label: const Text('Nomor Surat'),
                ),

                // 2. Cetak / Unduh Draf PDF siap TTE
                OutlinedButton.icon(
                  onPressed: _downloadDraftPdf,
                  icon: const Icon(Icons.picture_as_pdf, size: 18),
                  label: const Text('Draf PDF'),
                ),

                // 3. Upload PDF yang sudah TTD/TTE
                FilledButton.tonalIcon(
                  onPressed: () {
                    showDialog(
                      context: context,
                      builder: (_) => UploadTteDialog(
                        request: req,
                        repository: widget.repository,
                        onUploadSuccess: widget.onRefreshNeeded,
                      ),
                    );
                  },
                  icon: const Icon(Icons.upload_file, size: 18),
                  label: Text(isDone ? 'Ganti PDF TTE' : 'Upload TTE'),
                ),

                if (isDone && req.linkPdfTte.isNotEmpty)
                  OutlinedButton.icon(
                    onPressed: _previewUploadedPdf,
                    icon: const Icon(Icons.visibility, size: 18),
                    label: const Text('Preview PDF'),
                  ),

                // 4. Kirim ke WhatsApp Siswa
                FilledButton.icon(
                  onPressed: _sendToWhatsApp,
                  style: FilledButton.styleFrom(
                    backgroundColor: const Color(0xFF25D366),
                    foregroundColor: Colors.white,
                  ),
                  icon: const Icon(Icons.send, size: 16),
                  label: const Text('Kirim WA'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _infoChip(IconData icon, String label) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 15, color: Colors.black54),
        const SizedBox(width: 4),
        Text(
          label,
          style: const TextStyle(fontSize: 12.5, color: Colors.black87),
        ),
      ],
    );
  }
}
