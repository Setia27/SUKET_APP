class StudentModel {
  final String nama;
  final String kelas;
  final String nis;
  final String nisn;

  StudentModel({
    required this.nama,
    required this.kelas,
    required this.nis,
    required this.nisn,
  });

  factory StudentModel.fromJson(Map<String, dynamic> json) {
    String getVal(List<String> keys) {
      for (final entry in json.entries) {
        final cleanKey = entry.key.trim().toLowerCase();
        if (keys.contains(cleanKey)) {
          return (entry.value ?? '').toString().trim();
        }
      }
      return '';
    }

    return StudentModel(
      nama: getVal(['nama', 'nama siswa', 'nama lengkap']),
      kelas: getVal(['kelas', 'rombel']),
      nis: getVal(['nis', 'nipd']),
      nisn: getVal(['nisn']),
    );
  }

  Map<String, dynamic> toJson() => {
    'Nama': nama,
    'Kelas': kelas,
    'NIS': nis,
    'NISN': nisn,
  };

  @override
  String toString() => '$nama ($kelas)';
}
