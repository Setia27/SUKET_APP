import 'dart:typed_data';

import 'package:flutter/services.dart' show rootBundle;
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

import '../../core/constants/letter_templates.dart';
import '../../core/constants/school_data.dart';
import '../models/suket_request_model.dart';

class PdfGeneratorService {
  static Future<pw.MemoryImage?> _loadAssetImage(String path) async {
    try {
      final byteData = await rootBundle.load(path);
      return pw.MemoryImage(byteData.buffer.asUint8List());
    } catch (_) {
      return null;
    }
  }

  static Future<Uint8List> generateSuketPdf({
    required SuketRequestModel request,
    required String nomorSurat,
    required String tanggalSurat,
    bool useTte = true,
  }) async {
    final pdf = pw.Document();

    // Muat Arial Bold (Kop) & Arial Narrow Regular/Bold (Isi Surat) sesuai nama file persis
    // Muat Arial Regular (jika ada, cadangan ARIALN.TTF), Arial Bold, & Arial Narrow
    final narrowRegData = await rootBundle.load('assets/fonts/ARIALN.TTF');
    final narrowBoldData = await rootBundle.load('assets/fonts/ARIALNB.TTF');
    final arialBoldData = await rootBundle.load('assets/fonts/arialbd.ttf');

    final fontRegular = pw.Font.ttf(narrowRegData);
    final fontBold = pw.Font.ttf(narrowBoldData);
    final arialBold = pw.Font.ttf(arialBoldData);

    pw.Font arialRegular = fontRegular;
    try {
      final arialRegData = await rootBundle.load('assets/fonts/arial.ttf');
      arialRegular = pw.Font.ttf(arialRegData);
    } catch (_) {}

    final logoDisdik = await _loadAssetImage('assets/images/logo_disdik.png');
    final logoTteKcd = useTte
        ? await _loadAssetImage('assets/images/logo_tte_kcd.png')
        : null;

    final bool isKelakuanBaik =
        request.jenisSuket == LetterTemplates.typeKelakuanBaik;
    final String judulSurat = LetterTemplates.getTitle(request.jenisSuket);
    final String nomorTampil = nomorSurat.trim().isEmpty
        ? '422/..../SMAN1LBG-CADISDIKWIL.VI/XII/2026'
        : nomorSurat.trim();

    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.symmetric(horizontal: 52, vertical: 38),
        build: (pw.Context context) {
          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              // 1. KOP SURAT (Font Arial)
              _buildKopSurat(arialRegular, arialBold, logoDisdik),
              pw.SizedBox(height: 18),

              // 2. JUDUL & NOMOR SURAT (Arial Narrow 12)
              pw.Center(
                child: pw.Column(
                  children: [
                    pw.Text(
                      judulSurat,
                      style: pw.TextStyle(
                        font: fontBold,
                        fontSize: 13,
                        decoration: pw.TextDecoration.underline,
                      ),
                    ),
                    pw.SizedBox(height: 3),
                    pw.Text(
                      'Nomor: $nomorTampil',
                      style: pw.TextStyle(font: fontRegular, fontSize: 12),
                    ),
                  ],
                ),
              ),
              pw.SizedBox(height: 20),

              // 3. DATA KEPALA SEKOLAH (Arial Narrow 12)
              pw.Text(
                'Yang bertanda tangan di bawah ini:',
                style: pw.TextStyle(font: fontRegular, fontSize: 12),
              ),
              pw.SizedBox(height: 8),
              _buildBiodataTable(
                fontRegular: fontRegular,
                rows: [
                  ['Nama', SchoolData.principalName],
                  ['NIP', SchoolData.principalNip],
                  ['Pangkat/Golongan', SchoolData.principalRank],
                  ['Jabatan', SchoolData.principalPosition],
                  ['Unit Kerja', SchoolData.schoolName],
                ],
              ),
              pw.SizedBox(height: 16),

              // 4. DATA SISWA (Arial Narrow 12)
              pw.Text(
                'Menerangkan dengan sesungguhnya bahwa:',
                style: pw.TextStyle(font: fontRegular, fontSize: 12),
              ),
              pw.SizedBox(height: 8),
              _buildBiodataTable(
                fontRegular: fontRegular,
                fontBoldValue: true,
                fontBold: fontBold,
                rows: [
                  ['Nama', request.nama.toUpperCase()],
                  ['Kelas', request.kelas.isEmpty ? '-' : request.kelas],
                  ['NISN / NIS', '${request.nisn} / ${request.nis}'],
                ],
              ),
              pw.SizedBox(height: 16),

              // 5. ISI SURAT (Arial Narrow 12)
              pw.Text(
                'Siswa tersebut di atas adalah benar siswa di ${SchoolData.schoolName} tahun pelajaran ${SchoolData.academicYear}.',
                style: pw.TextStyle(
                  font: fontRegular,
                  fontSize: 12,
                  lineSpacing: 3,
                ),
              ),

              if (isKelakuanBaik) ...[
                pw.SizedBox(height: 10),
                pw.Text(
                  'Berdasarkan catatan dan pengamatan kami, siswa tersebut',
                  style: pw.TextStyle(font: fontRegular, fontSize: 12),
                ),
                pw.SizedBox(height: 8),
                pw.Center(
                  child: pw.Text(
                    'Berkelakuan Baik dan Bebas NARKOBA',
                    style: pw.TextStyle(font: fontBold, fontSize: 12.5),
                  ),
                ),
              ],

              pw.SizedBox(height: 12),
              pw.Text(
                'Demikian surat keterangan ini dikeluarkan untuk digunakan sebagaimana mestinya.',
                style: pw.TextStyle(
                  font: fontRegular,
                  fontSize: 12,
                  lineSpacing: 3,
                ),
              ),
              pw.SizedBox(height: 28),

              // 6. TITIMANGSA & BLOK TANDA TANGAN (TTE atau TTD Basah)
              pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.end,
                children: [
                  pw.SizedBox(
                    width: 230,
                    child: pw.Column(
                      crossAxisAlignment: pw.CrossAxisAlignment.start,
                      children: [
                        pw.Text(
                          '${SchoolData.city}, $tanggalSurat',
                          style: pw.TextStyle(font: fontRegular, fontSize: 12),
                        ),
                        pw.Text(
                          '${SchoolData.principalPosition},',
                          style: pw.TextStyle(font: fontRegular, fontSize: 12),
                        ),
                        pw.SizedBox(height: 8),

                        if (useTte)
                          pw.Container(
                            width: 190,
                            padding: const pw.EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 10,
                            ),
                            decoration: pw.BoxDecoration(
                              border: pw.Border.all(
                                color: PdfColors.grey700,
                                width: 0.8,
                              ),
                              borderRadius: pw.BorderRadius.circular(6),
                            ),
                            child: pw.Row(
                              crossAxisAlignment: pw.CrossAxisAlignment.center,
                              children: [
                                if (logoTteKcd != null) ...[
                                  pw.SizedBox(
                                    width: 40,
                                    height: 46,
                                    child: pw.Image(
                                      logoTteKcd,
                                      fit: pw.BoxFit.contain,
                                    ),
                                  ),
                                  pw.SizedBox(width: 8),
                                ],
                                pw.Expanded(
                                  child: pw.Column(
                                    crossAxisAlignment:
                                        pw.CrossAxisAlignment.start,
                                    children: [
                                      pw.Text(
                                        'Ditandatangani secara elektronik oleh:',
                                        style: pw.TextStyle(
                                          font: fontRegular,
                                          fontSize: 8,
                                          color: PdfColors.grey800,
                                        ),
                                      ),
                                      pw.SizedBox(height: 2),
                                      pw.Text(
                                        'KEPALA ${SchoolData.schoolNameUpper}',
                                        style: pw.TextStyle(
                                          font: fontBold,
                                          fontSize: 8.5,
                                        ),
                                      ),
                                      pw.SizedBox(height: 8),
                                      pw.Text(
                                        SchoolData.principalName,
                                        style: pw.TextStyle(
                                          font: fontBold,
                                          fontSize: 9.5,
                                        ),
                                      ),
                                      pw.SizedBox(height: 1),
                                      pw.Text(
                                        SchoolData.principalRank,
                                        style: pw.TextStyle(
                                          font: fontRegular,
                                          fontSize: 8.5,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          )
                        else ...[
                          pw.SizedBox(height: 60),
                          pw.Text(
                            SchoolData.principalName,
                            style: pw.TextStyle(
                              font: fontBold,
                              fontSize: 12,
                              decoration: pw.TextDecoration.underline,
                            ),
                          ),
                          pw.Text(
                            'NIP ${SchoolData.principalNip}',
                            style: pw.TextStyle(
                              font: fontRegular,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
            ],
          );
        },
      ),
    );

    return pdf.save();
  }

  static Future<void> downloadOrPreviewPdf({
    required SuketRequestModel request,
    required String nomorSurat,
    required String tanggalSurat,
    bool useTte = true,
  }) async {
    final pdfBytes = await generateSuketPdf(
      request: request,
      nomorSurat: nomorSurat,
      tanggalSurat: tanggalSurat,
      useTte: useTte,
    );

    final prefix = useTte ? 'TTE' : 'TTD';
    final fileName =
        'Suket_${prefix}_${request.jenisSuket.replaceAll(' ', '_')}_${request.nama.replaceAll(' ', '_')}.pdf';

    await Printing.layoutPdf(
      onLayout: (PdfPageFormat format) async => pdfBytes,
      name: fileName,
    );
  }

  static pw.Widget _buildKopSurat(
    pw.Font arialRegular,
    pw.Font arialBold,
    pw.MemoryImage? logoDisdik,
  ) {
    return pw.Column(
      children: [
        pw.Row(
          crossAxisAlignment: pw.CrossAxisAlignment.center,
          children: [
            if (logoDisdik != null) ...[
              pw.SizedBox(
                width: 74,
                height: 84,
                child: pw.Image(logoDisdik, fit: pw.BoxFit.contain),
              ),
              pw.SizedBox(width: 10),
            ],
            pw.Expanded(
              child: pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.center,
                children: [
                  pw.Text(
                    SchoolData.government,
                    style: pw.TextStyle(font: arialRegular, fontSize: 12),
                  ),
                  pw.SizedBox(height: 1),
                  pw.Text(
                    SchoolData.department,
                    style: pw.TextStyle(font: arialRegular, fontSize: 12),
                  ),
                  pw.SizedBox(height: 2),
                  pw.Text(
                    SchoolData.schoolNameUpper,
                    style: pw.TextStyle(font: arialBold, fontSize: 16),
                  ),
                  pw.SizedBox(height: 2),
                  pw.Text(
                    SchoolData.address,
                    textAlign: pw.TextAlign.center,
                    style: pw.TextStyle(font: arialRegular, fontSize: 9.5),
                  ),
                  pw.SizedBox(height: 1),
                  pw.RichText(
                    textAlign: pw.TextAlign.center,
                    text: pw.TextSpan(
                      style: pw.TextStyle(font: arialRegular, fontSize: 9.5),
                      children: [
                        const pw.TextSpan(text: 'Website : '),
                        pw.TextSpan(
                          text: SchoolData.website,
                          style: pw.TextStyle(
                            font: arialRegular,
                            fontSize: 9.5,
                            color: PdfColors.blue800,
                            decoration: pw.TextDecoration.underline,
                          ),
                        ),
                        const pw.TextSpan(text: '  e-mail : '),
                        pw.TextSpan(
                          text: SchoolData.email,
                          style: pw.TextStyle(
                            font: arialRegular,
                            fontSize: 9.5,
                            color: PdfColors.blue800,
                            decoration: pw.TextDecoration.underline,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            if (logoDisdik != null) pw.SizedBox(width: 24),
          ],
        ),
        pw.SizedBox(height: 7),
        pw.Divider(thickness: 2.2, height: 2.2),
        pw.SizedBox(height: 1.5),
        pw.Divider(thickness: 1.0, height: 1.0),
      ],
    );
  }

  static pw.Widget _buildBiodataTable({
    required pw.Font fontRegular,
    required List<List<String>> rows,
    bool fontBoldValue = false,
    pw.Font? fontBold,
  }) {
    return pw.Padding(
      padding: const pw.EdgeInsets.only(left: 14),
      child: pw.Table(
        columnWidths: {
          0: const pw.FixedColumnWidth(125),
          1: const pw.FixedColumnWidth(14),
          2: const pw.FlexColumnWidth(),
        },
        children: rows.map((row) {
          final isFirstRowBold = fontBoldValue && row[0] == 'Nama';
          return pw.TableRow(
            children: [
              pw.Padding(
                padding: const pw.EdgeInsets.symmetric(vertical: 2),
                child: pw.Text(
                  row[0],
                  style: pw.TextStyle(font: fontRegular, fontSize: 12),
                ),
              ),
              pw.Padding(
                padding: const pw.EdgeInsets.symmetric(vertical: 2),
                child: pw.Text(
                  ':',
                  style: pw.TextStyle(font: fontRegular, fontSize: 12),
                ),
              ),
              pw.Padding(
                padding: const pw.EdgeInsets.symmetric(vertical: 2),
                child: pw.Text(
                  row[1],
                  style: pw.TextStyle(
                    font: isFirstRowBold
                        ? (fontBold ?? fontRegular)
                        : fontRegular,
                    fontSize: 12,
                  ),
                ),
              ),
            ],
          );
        }).toList(),
      ),
    );
  }
}
