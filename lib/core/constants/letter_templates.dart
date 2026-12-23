class LetterTemplates {
  static const String typeKelakuanBaik = 'Kelakuan Baik';
  static const String typeKeteranganAktif = 'Keterangan Aktif';

  static const List<String> availableTypes = [
    typeKelakuanBaik,
    typeKeteranganAktif,
  ];

  static String getTitle(String jenisSuket) {
    if (jenisSuket == typeKelakuanBaik) {
      return 'SURAT KETERANGAN KELAKUAN BAIK';
    }
    return 'SURAT KETERANGAN';
  }
}
