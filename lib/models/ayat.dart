// lib/models/ayat.dart

class Ayat {
  final int id;
  final int surah;
  final int nomorAyat;
  final String teksArab;
  final String teksLatin;
  final String terjemahan;
  final String audio;

  Ayat({
    required this.id,
    required this.surah,
    required this.nomorAyat,
    required this.teksArab,
    required this.teksLatin,
    required this.terjemahan,
    required this.audio,
  });

  // Helper function untuk konversi String/int/null ke int secara aman
  static int _safeParseInt(dynamic value) {
    if (value == null) return 0;
    if (value is String) return int.tryParse(value) ?? 0;
    if (value is int) return value;
    return 0;
  }

  // --- REVISI BESAR DI SINI ---
  // Kita tambahkan parameter 'nomorSurah' karena API tidak menyediakannya
  factory Ayat.fromJson(Map<String, dynamic> json, {int nomorSurah = 0}) {
    return Ayat(
      // FIX 1: 'id' (int) kita ambil dari 'nomor' (karena 'id' API adalah string)
      id: _safeParseInt(json['nomor']),

      // FIX 2: 'surah' kita ambil dari parameter
      surah: nomorSurah,

      // 'nomorAyat' diambil dari 'nomor'
      nomorAyat: _safeParseInt(json['nomor']),

      teksArab: (json['ar'] as String?) ?? '',
      teksLatin: (json['tr'] as String?) ?? '',

      // FIX 3 (MASALAH UTAMA): 'terjemahan' diambil dari 'id'
      terjemahan: (json['id'] as String?) ?? '',

      // API Anda sepertinya tidak menyediakan audio, ini akan jadi string kosong
      audio: (json['audio'] as String?) ?? '',
    );
  }
}
