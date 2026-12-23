class DateFormatter {
  static const List<String> _monthsIndo = [
    '',
    'Januari',
    'Februari',
    'Maret',
    'April',
    'Mei',
    'Juni',
    'Juli',
    'Agustus',
    'September',
    'Oktober',
    'November',
    'Desember',
  ];

  static const List<String> _romanMonths = [
    '',
    'I',
    'II',
    'III',
    'IV',
    'V',
    'VI',
    'VII',
    'VIII',
    'IX',
    'X',
    'XI',
    'XII',
  ];

  static String toIndonesianDate(DateTime date) {
    return '${date.day} ${_monthsIndo[date.month]} ${date.year}';
  }

  static String todayIndonesian() {
    return toIndonesianDate(DateTime.now());
  }

  /// Mengambil bulan Romawi saat ini, contoh Desember -> "XII"
  static String currentRomanMonth([DateTime? date]) {
    final target = date ?? DateTime.now();
    return _romanMonths[target.month];
  }

  /// Merangkai nomor surat resmi SMAN 1 Lembang secara otomatis
  static String buildNomorSurat(String nomorUrut, [DateTime? date]) {
    final target = date ?? DateTime.now();
    final urut = nomorUrut.trim().isEmpty ? '....' : nomorUrut.trim();
    final bulanRomawi = _romanMonths[target.month];
    return '422/$urut/SMAN1LBG-CADISDIKWIL.VI/$bulanRomawi/${target.year}';
  }
}
