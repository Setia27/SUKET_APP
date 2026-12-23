import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';

import '../../../../data/models/suket_request_model.dart';
import '../../../../data/repositories/suket_repository.dart';

class UploadTteDialog extends StatefulWidget {
  final SuketRequestModel request;
  final SuketRepository repository;
  final VoidCallback onUploadSuccess;

  const UploadTteDialog({
    super.key,
    required this.request,
    required this.repository,
    required this.onUploadSuccess,
  });

  @override
  State<UploadTteDialog> createState() => _UploadTteDialogState();
}

class _UploadTteDialogState extends State<UploadTteDialog> {
  Uint8List? _selectedPdfBytes;
  String? _selectedFileName;
  bool _isUploading = false;
  String? _errorMessage;

  Future<void> _pickPdfFile() async {
    try {
      final files = await FilePicker.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['pdf'],
      );

      if (files.isNotEmpty) {
        final pickedFile = files.first;
        final fileBytes = await pickedFile.readAsBytes();
        setState(() {
          _selectedPdfBytes = fileBytes;
          _selectedFileName = pickedFile.name;
          _errorMessage = null;
        });
      }
    } catch (e) {
      setState(() => _errorMessage = 'Gagal memilih file: $e');
    }
  }

  Future<void> _handleUpload() async {
    if (_selectedPdfBytes == null) {
      setState(
        () => _errorMessage = 'Pilih file PDF yang sudah ditandatangani dulu.',
      );
      return;
    }

    setState(() {
      _isUploading = true;
      _errorMessage = null;
    });

    try {
      await widget.repository.uploadSignedPdf(
        request: widget.request,
        pdfBytes: _selectedPdfBytes!,
      );

      if (!mounted) return;
      Navigator.of(context).pop();
      widget.onUploadSuccess();

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('File PDF resmi berhasil diunggah ke Google Drive!'),
          backgroundColor: Colors.green,
        ),
      );
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _errorMessage = 'Gagal mengunggah PDF: $e';
        _isUploading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      title: const Row(
        children: [
          Icon(Icons.cloud_upload_outlined, color: Color(0xFF1565C0)),
          SizedBox(width: 8),
          Text(
            'Upload PDF Resmi',
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
        ],
      ),
      content: SizedBox(
        width: 400,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Siswa: ${widget.request.nama}',
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
            if (widget.request.nomorSurat.isNotEmpty) ...[
              const SizedBox(height: 4),
              Text(
                'No. Surat: ${widget.request.nomorSurat}',
                style: const TextStyle(fontSize: 12.5, color: Colors.black54),
              ),
            ],
            const SizedBox(height: 16),
            OutlinedButton.icon(
              onPressed: _isUploading ? null : _pickPdfFile,
              style: OutlinedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              icon: const Icon(Icons.picture_as_pdf, color: Colors.red),
              label: Text(
                _selectedFileName ?? 'Pilih File PDF TTE / TTD (.pdf)',
                overflow: TextOverflow.ellipsis,
              ),
            ),
            if (_errorMessage != null) ...[
              const SizedBox(height: 10),
              Text(
                _errorMessage!,
                style: const TextStyle(color: Colors.red, fontSize: 12.5),
              ),
            ],
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: _isUploading ? null : () => Navigator.of(context).pop(),
          child: const Text('Batal'),
        ),
        FilledButton.icon(
          onPressed: _isUploading ? null : _handleUpload,
          icon: _isUploading
              ? SizedBox(
                  width: 24,
                  height: 24,
                  child: Image.asset('assets/images/logo_lebah.gif'),
                )
              : const Icon(Icons.upload),

          label: Text(_isUploading ? 'Mengunggah...' : 'Upload PDF'),
        ),
      ],
    );
  }
}
