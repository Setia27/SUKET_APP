class SuketRequestModel {
  final String idPengajuan;
  final String tanggalAjuan;
  final String nama;
  final String kelas;
  final String nis;
  final String nisn;
  final String jenisSuket;
  final String noWa;
  final String nomorSurat;
  final String status;
  final String linkPdfTte;

  SuketRequestModel({
    required this.idPengajuan,
    required this.tanggalAjuan,
    required this.nama,
    required this.kelas,
    required this.nis,
    required this.nisn,
    required this.jenisSuket,
    required this.noWa,
    required this.nomorSurat,
    required this.status,
    required this.linkPdfTte,
  });

  factory SuketRequestModel.fromJson(Map<String, dynamic> json) {
    return SuketRequestModel(
      idPengajuan: (json['ID_Pengajuan'] ?? '').toString(),
      tanggalAjuan: (json['Tanggal_Ajuan'] ?? '').toString(),
      nama: (json['Nama'] ?? '').toString(),
      kelas: (json['Kelas'] ?? '').toString(),
      nis: (json['NIS'] ?? '').toString(),
      nisn: (json['NISN'] ?? '').toString(),
      jenisSuket: (json['Jenis_Suket'] ?? '').toString(),
      noWa: (json['No_WA'] ?? '').toString(),
      nomorSurat: (json['Nomor_Surat'] ?? '').toString(),
      status: (json['Status'] ?? 'Menunggu').toString(),
      linkPdfTte: (json['Link_PDF_TTE'] ?? '').toString(),
    );
  }

  bool get isCompleted => status.toLowerCase() == 'selesai';
}
