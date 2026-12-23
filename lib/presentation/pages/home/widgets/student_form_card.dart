import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../core/constants/letter_templates.dart';
import '../../../../data/models/student_model.dart';
import '../../../../data/repositories/suket_repository.dart';

class StudentFormCard extends StatefulWidget {
  final List<StudentModel> students;
  final SuketRepository repository;

  const StudentFormCard({
    super.key,
    required this.students,
    required this.repository,
  });

  @override
  State<StudentFormCard> createState() => _StudentFormCardState();
}

class _StudentFormCardState extends State<StudentFormCard> {
  final _formKey = GlobalKey<FormState>();

  StudentModel? _selectedStudent;
  final _kelasController = TextEditingController();
  final _nisController = TextEditingController();
  final _nisnController = TextEditingController();
  final _waController = TextEditingController();

  String _selectedJenisSuket = LetterTemplates.typeKelakuanBaik;
  bool _isSubmitting = false;

  @override
  void dispose() {
    _kelasController.dispose();
    _nisController.dispose();
    _nisnController.dispose();
    _waController.dispose();
    super.dispose();
  }

  void _onStudentSelected(StudentModel student) {
    setState(() {
      _selectedStudent = student;
      _kelasController.text = student.kelas;
      _nisController.text = student.nis;
      _nisnController.text = student.nisn;
    });
  }

  void _clearSelectedStudent() {
    if (_selectedStudent != null) {
      setState(() {
        _selectedStudent = null;
        _kelasController.clear();
        _nisController.clear();
        _nisnController.clear();
      });
    }
  }

  Future<void> _submitForm() async {
    if (_selectedStudent == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Silakan pilih nama Anda dari daftar terlebih dahulu.'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSubmitting = true);

    try {
      final reqId = await widget.repository.createSuketRequest(
        student: _selectedStudent!,
        jenisSuket: _selectedJenisSuket,
        noWa: _waController.text.trim(),
      );

      if (!mounted) return;
      _showSuccessDialog(reqId);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Gagal mengirim pengajuan: $e'),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  void _showSuccessDialog(String reqId) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Row(
          children: [
            Icon(Icons.check_circle, color: Colors.green, size: 28),
            SizedBox(width: 8),
            Text('Pengajuan Terkirim'),
          ],
        ),
        content: Text(
          'Permohonan $_selectedJenisSuket atas nama ${_selectedStudent!.nama} telah dicatat (ID: $reqId).\n\n'
          'File PDF yang sudah ditandatangani (TTE) akan dikirimkan ke nomor WhatsApp ${_waController.text} setelah diproses admin.',
        ),
        actions: [
          FilledButton(
            onPressed: () {
              Navigator.of(ctx).pop();
              // Reset formulir setelah berhasil
              setState(() {
                _selectedStudent = null;
                _kelasController.clear();
                _nisController.clear();
                _nisnController.clear();
                _waController.clear();
              });
            },
            child: const Text('Selesai'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                'Formulir Pengajuan Surat Keterangan',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 4),
              const Text(
                'Ketik dan pilih nama lengkap Anda agar Kelas, NIS, dan NISN terisi otomatis.',
                style: TextStyle(fontSize: 13, color: Colors.black54),
              ),
              const SizedBox(height: 20),

              // 1. AUTOCOMPLETE NAMA SISWA
              Autocomplete<StudentModel>(
                displayStringForOption: (StudentModel option) => option.nama,
                optionsBuilder: (TextEditingValue textEditingValue) {
                  if (textEditingValue.text.trim().isEmpty) {
                    return const Iterable<StudentModel>.empty();
                  }
                  final query = textEditingValue.text.toLowerCase();
                  return widget.students.where((student) {
                    return student.nama.toLowerCase().contains(query) ||
                        student.nis.contains(query);
                  });
                },
                onSelected: _onStudentSelected,
                fieldViewBuilder:
                    (context, controller, focusNode, onFieldSubmitted) {
                      return TextFormField(
                        controller: controller,
                        focusNode: focusNode,
                        onChanged: (_) => _clearSelectedStudent(),
                        decoration: InputDecoration(
                          labelText: 'Cari & Pilih Nama Siswa *',
                          hintText: 'Ketik minimal 2 huruf nama Anda...',
                          prefixIcon: const Icon(Icons.person_search),
                          suffixIcon: controller.text.isNotEmpty
                              ? IconButton(
                                  icon: const Icon(Icons.clear),
                                  onPressed: () {
                                    controller.clear();
                                    _clearSelectedStudent();
                                  },
                                )
                              : null,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                      );
                    },
                optionsViewBuilder: (context, onSelected, options) {
                  return Align(
                    alignment: Alignment.topLeft,
                    child: Material(
                      elevation: 4,
                      borderRadius: BorderRadius.circular(10),
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(
                          maxHeight: 240,
                          maxWidth: 520,
                        ),
                        child: ListView.separated(
                          padding: EdgeInsets.zero,
                          shrinkWrap: true,
                          itemCount: options.length,
                          separatorBuilder: (_, _) => const Divider(height: 1),
                          itemBuilder: (context, index) {
                            final student = options.elementAt(index);
                            return ListTile(
                              title: Text(
                                student.nama,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w600,
                                  fontSize: 14,
                                ),
                              ),
                              subtitle: Text(
                                '${student.kelas} • NIS: ${student.nis}',
                                style: const TextStyle(fontSize: 12),
                              ),
                              onTap: () => onSelected(student),
                            );
                          },
                        ),
                      ),
                    ),
                  );
                },
              ),
              const SizedBox(height: 16),

              // 2. DATA OTOMATIS (KELAS, NIS, NISN)
              TextFormField(
                controller: _kelasController,
                readOnly: true,
                decoration: InputDecoration(
                  labelText: 'Kelas (Terisi Otomatis)',
                  prefixIcon: const Icon(Icons.class_outlined),
                  filled: true,
                  fillColor: Colors.grey.shade100,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),
              const SizedBox(height: 16),

              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _nisController,
                      readOnly: true,
                      decoration: InputDecoration(
                        labelText: 'NIS',
                        filled: true,
                        fillColor: Colors.grey.shade100,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: TextFormField(
                      controller: _nisnController,
                      readOnly: true,
                      decoration: InputDecoration(
                        labelText: 'NISN',
                        filled: true,
                        fillColor: Colors.grey.shade100,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // 3. PILIHAN JENIS SURAT KETERANGAN
              DropdownButtonFormField<String>(
                initialValue: _selectedJenisSuket,
                isExpanded: true, // Wajib agar teks menyesuaikan lebar layar HP & tidak keluar garis
                decoration: const InputDecoration(
                  labelText: 'Jenis Surat Keterangan *',
                  prefixIcon: Icon(Icons.description_outlined),
                ),
                items: LetterTemplates.availableTypes.map((jenis) {
                  return DropdownMenuItem<String>(
                    value: jenis,
                    child: Text(
                      jenis,
                      overflow: TextOverflow.ellipsis, // Memotong rapi dengan "..." jika layar sangat sempit
                      maxLines: 1,
                    ),
                  );
                }).toList(),
                onChanged: (val) {
                  if (val != null) {
                    setState(() => _selectedJenisSuket = val);
                  }
                },
              ),

              const SizedBox(height: 16),

              // 4. NOMOR WHATSAPP PENGIRIMAN FILE TTE
              TextFormField(
                controller: _waController,
                keyboardType: TextInputType.phone,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                decoration: InputDecoration(
                  labelText: 'Nomor WhatsApp Aktif *',
                  hintText: 'Contoh: 081234567890',
                  helperText:
                      'File PDF yang sudah di-TTE akan dikirim ke nomor ini',
                  helperMaxLines: 2, //agar muat dalam kolom
                  prefixIcon: const Icon(Icons.chat_outlined),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                validator: (val) {
                  if (val == null || val.trim().isEmpty) {
                    return 'Nomor WhatsApp wajib diisi';
                  }
                  if (val.trim().length < 10) {
                    return 'Nomor WhatsApp tidak valid (minimal 10 digit)';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 24),

              // 5. TOMBOL KIRIM PENGAJUAN
              SizedBox(
                height: 48,
                child: FilledButton.icon(
                  onPressed: _isSubmitting ? null : _submitForm,
                  icon: _isSubmitting
                      ? SizedBox(
                          width: 24,
                          height: 24,
                          child: Image.asset('assets/images/logo_lebah.gif'),
                        )
                      : const Icon(Icons.send),
                  label: Text(
                    _isSubmitting
                        ? 'Mengirim Pengajuan...'
                        : 'Ajukan Surat Keterangan',
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
