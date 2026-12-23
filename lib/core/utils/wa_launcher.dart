import 'package:url_launcher/url_launcher.dart';

import '../../data/models/suket_request_model.dart';
import '../constants/school_data.dart';

class WaLauncher {
  /// Mengubah nomor HP awalan 0 atau +62 menjadi format standar 628xxx
  static String normalizePhoneNumber(String rawPhone) {
    String phone = rawPhone.replaceAll(RegExp(r'[^0-9]'), '');
    if (phone.startsWith('0')) {
      phone = '62${phone.substring(1)}';
    }
    return phone;
  }

  /// Membuka WhatsApp dengan template pesan resmi + link PDF TTE
  static Future<bool> sendSuketNotification(SuketRequestModel request) async {
    final phone = normalizePhoneNumber(request.noWa);

    final pesan = StringBuffer()
      ..writeln('Assalamualaikum Wr. Wb.')
      ..writeln('Halo *${request.nama}* (${request.kelas}),')
      ..writeln('')
      ..writeln(
        'Permohonan *Surat Keterangan (${request.jenisSuket})* dari ${SchoolData.schoolName} telah selesai diproses dan ditandatangani (TTE).',
      )
      ..writeln('Nomor Surat: ${request.nomorSurat}');

    if (request.linkPdfTte.isNotEmpty) {
      pesan
        ..writeln('')
        ..writeln('Silakan unduh file PDF resmi melalui tautan berikut:')
        ..writeln(request.linkPdfTte);
    }

    pesan
      ..writeln('')
      ..writeln('Terima kasih.');

    final encodedPesan = Uri.encodeComponent(pesan.toString());
    final waUrl = Uri.parse('https://wa.me/$phone?text=$encodedPesan');

    if (await canLaunchUrl(waUrl)) {
      return await launchUrl(waUrl, mode: LaunchMode.externalApplication);
    }
    return false;
  }
}
