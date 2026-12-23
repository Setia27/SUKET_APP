import 'dart:typed_data';

import '../models/student_model.dart';
import '../models/suket_request_model.dart';
import '../services/apps_script_service.dart';
import '../services/pdf_generator_service.dart';

class SuketRepository {
  final AppsScriptService _apiService;

  SuketRepository({AppsScriptService? apiService})
    : _apiService = apiService ?? AppsScriptService();

  // Cache lokal di memori agar pencarian nama siswa terasa instan
  List<StudentModel>? _cachedStudents;

  /// Mengambil daftar siswa (menggunakan cache jika sudah pernah dimuat)
  Future<List<StudentModel>> fetchStudents({bool forceRefresh = false}) async {
    if (!forceRefresh &&
        _cachedStudents != null &&
        _cachedStudents!.isNotEmpty) {
      return _cachedStudents!;
    }
    _cachedStudents = await _apiService.getStudents();
    return _cachedStudents!;
  }

  /// Mengirim pengajuan Suket dari halaman utama siswa
  Future<String> createSuketRequest({
    required StudentModel student,
    required String jenisSuket,
    required String noWa,
  }) {
    return _apiService.submitRequest(
      student: student,
      jenisSuket: jenisSuket,
      noWa: noWa,
    );
  }

  /// Mengecek sandi login admin
  Future<bool> verifyAdminPassword(String password) {
    return _apiService.loginAdmin(password);
  }

  /// Mengambil seluruh pengajuan untuk halaman admin
  Future<List<SuketRequestModel>> fetchAllRequests() {
    return _apiService.getRequests();
  }

  /// Menyimpan perubahan nomor surat
  Future<void> saveLetterNumber({
    required String idPengajuan,
    required String nomorSurat,
  }) {
    return _apiService.updateLetterNumber(
      idPengajuan: idPengajuan,
      nomorSurat: nomorSurat,
    );
  }

  /// Membuat draf PDF siap TTE untuk diunduh admin
  Future<void> generateDraftPdf({
    required SuketRequestModel request,
    required String nomorSurat,
    required String tanggalSurat,
    required bool useTte,
  }) {
    return PdfGeneratorService.downloadOrPreviewPdf(
      request: request,
      nomorSurat: nomorSurat,
      tanggalSurat: tanggalSurat,
      useTte: useTte,
    );
  }

  /// Mengunggah PDF yang sudah di-TTD/TTE ke Google Drive & update status
  Future<String> uploadSignedPdf({
    required SuketRequestModel request,
    required Uint8List pdfBytes,
    String? nomorSurat,
  }) {
    return _apiService.uploadTtePdf(
      request: request,
      pdfBytes: pdfBytes,
      updatedNomorSurat: nomorSurat,
    );
  }
}
