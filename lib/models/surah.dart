// lib/models/surah.dart

class Surah {
  final int nomor;
  final String nama;
  final String namaLatin;
  final int jumlahAyat; // <--- Akan diisi dari hitungan actual
  final String tempatTurun;
  final String arti;
  final String deskripsi;

  Surah({
    required this.nomor,
    required this.nama,
    required this.namaLatin,
    required this.jumlahAyat,
    required this.tempatTurun,
    required this.arti,
    required this.deskripsi,
  });

  // Helper function untuk konversi String/int/null ke int secara aman
  static int _safeParseInt(dynamic value) {
    if (value == null) return 0;
    if (value is String) return int.tryParse(value) ?? 0;
    if (value is int) return value;
    return 0;
  }

  factory Surah.fromJson(Map<String, dynamic> json) {
    return Surah(
      nomor: _safeParseInt(json['nomor']),
      nama: (json['nama'] as String?) ?? '',
      namaLatin: (json['nama_latin'] as String?) ?? '',

      // Jumlah Ayat diambil dari data mentah, yang kemungkinan 0/null
      jumlahAyat: _safeParseInt(json['jumlah_ayat']),

      tempatTurun: (json['tempat_turun'] as String?) ?? '',
      arti: (json['arti'] as String?) ?? '',
      deskripsi: (json['deskripsi'] as String?) ?? '',
    );
  }
}
