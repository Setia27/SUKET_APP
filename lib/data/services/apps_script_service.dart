import 'dart:convert';
import 'dart:typed_data';
import 'package:http/http.dart' as http;
import '../../core/constants/app_constants.dart';
import '../models/student_model.dart';
import '../models/suket_request_model.dart';

class AppsScriptService {
  final String _baseUrl = AppConstants.gasWebAppUrl;

  // Header text/plain mencegah preflight OPTIONS request (CORS) di Flutter Web
  final Map<String, String> _postHeaders = {
    'Content-Type': 'text/plain;charset=utf-8',
  };

  /// Mengambil master data siswa untuk fitur auto-fill di halaman utama
  Future<List<StudentModel>> getStudents() async {
    final uri = Uri.parse('$_baseUrl?action=getStudents');
    final response = await http.get(uri);

    if (response.statusCode == 200) {
      final decoded = jsonDecode(response.body);
      if (decoded['status'] == 'success') {
        final List<dynamic> list = decoded['data'] ?? [];
        return list.map((e) => StudentModel.fromJson(e)).toList();
      }
      throw Exception(decoded['message'] ?? 'Gagal memuat data siswa');
    }
    throw Exception('HTTP Error ${response.statusCode}');
  }

  /// Mengirim pengajuan surat keterangan baru dari siswa
  Future<String> submitRequest({
    required StudentModel student,
    required String jenisSuket,
    required String noWa,
  }) async {
    final uri = Uri.parse(_baseUrl);
    final body = jsonEncode({
      'action': 'submitRequest',
      'nama': student.nama,
      'kelas': student.kelas,
      'nis': student.nis,
      'nisn': student.nisn,
      'jenisSuket': jenisSuket,
      'noWa': noWa,
    });

    final response = await http.post(uri, headers: _postHeaders, body: body);

    if (response.statusCode == 200 || response.statusCode == 302) {
      final decoded = jsonDecode(response.body);
      if (decoded['status'] == 'success') {
        return decoded['id'] ?? '';
      }
      throw Exception(decoded['message'] ?? 'Gagal mengirim pengajuan');
    }
    throw Exception('HTTP Error ${response.statusCode}');
  }

  /// Verifikasi sandi admin dari sheet Pengaturan
  Future<bool> loginAdmin(String password) async {
    final uri = Uri.parse(
      '$_baseUrl?action=loginAdmin&password=${Uri.encodeComponent(password)}',
    );
    final response = await http.get(uri);

    if (response.statusCode == 200) {
      final decoded = jsonDecode(response.body);
      return decoded['status'] == 'success';
    }
    return false;
  }

  /// Mengambil daftar pengajuan siswa untuk dasbor admin
  Future<List<SuketRequestModel>> getRequests() async {
    final uri = Uri.parse('$_baseUrl?action=getRequests');
    final response = await http.get(uri);

    if (response.statusCode == 200) {
      final decoded = jsonDecode(response.body);
      if (decoded['status'] == 'success') {
        final List<dynamic> list = decoded['data'] ?? [];
        return list
            .map((e) => SuketRequestModel.fromJson(e))
            .toList()
            .reversed
            .toList();
      }
      throw Exception(decoded['message'] ?? 'Gagal memuat data pengajuan');
    }
    throw Exception('HTTP Error ${response.statusCode}');
  }

  /// Menyimpan atau memperbarui nomor surat oleh admin
  Future<void> updateLetterNumber({
    required String idPengajuan,
    required String nomorSurat,
  }) async {
    final uri = Uri.parse(_baseUrl);
    final body = jsonEncode({
      'action': 'updateLetterNumber',
      'idPengajuan': idPengajuan,
      'nomorSurat': nomorSurat,
    });

    final response = await http.post(uri, headers: _postHeaders, body: body);

    if (response.statusCode == 200 || response.statusCode == 302) {
      final decoded = jsonDecode(response.body);
      if (decoded['status'] != 'success') {
        throw Exception(decoded['message'] ?? 'Gagal memperbarui nomor surat');
      }
    } else {
      throw Exception('HTTP Error ${response.statusCode}');
    }
  }

  /// Mengunggah PDF hasil TTE ke Google Drive akun belajar.id
  Future<String> uploadTtePdf({
    required SuketRequestModel request,
    required Uint8List pdfBytes,
    String? updatedNomorSurat,
  }) async {
    final uri = Uri.parse(_baseUrl);
    final body = jsonEncode({
      'action': 'uploadTtePdf',
      'idPengajuan': request.idPengajuan,
      'nama': request.nama,
      'jenisSuket': request.jenisSuket,
      'nomorSurat': updatedNomorSurat ?? request.nomorSurat,
      'pdfBase64': base64Encode(pdfBytes),
    });

    final response = await http.post(uri, headers: _postHeaders, body: body);

    if (response.statusCode == 200 || response.statusCode == 302) {
      final decoded = jsonDecode(response.body);
      if (decoded['status'] == 'success') {
        return decoded['fileUrl'] ?? '';
      }
      throw Exception(decoded['message'] ?? 'Gagal mengunggah PDF TTE');
    }
    throw Exception('HTTP Error ${response.statusCode}');
  }
}
