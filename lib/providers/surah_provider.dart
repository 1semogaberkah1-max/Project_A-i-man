import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import '../models/surah.dart';
import '../models/ayat.dart';
// import '../firebase_service.dart'; // <--- DIHAPUS

class SurahProvider with ChangeNotifier {
  final String _baseUrl = 'https://api.npoint.io/99c279bb173a6e28359c';

  List<Surah> surahList = [];
  List<Ayat> ayatList = [];
  String errorMessage = '';

  bool isSurahListLoading = false;
  bool isLoading = false;

  int currentAyatCount = 0;

  SurahProvider() {
    // ...
  }

  // 1. Ambil Daftar Surah
  Future<void> fetchSurahList() async {
    isSurahListLoading = true;
    notifyListeners();
    surahList.clear();
    try {
      final response = await http.get(Uri.parse('$_baseUrl/data'));
      if (response.statusCode == 200) {
        final decodedData = json.decode(response.body);
        if (decodedData is List) {
          surahList = decodedData
              .map((json) => Surah.fromJson(json as Map<String, dynamic>))
              .toList();
        } else {
          errorMessage = 'Format respons API daftar surah tidak sesuai.';
          surahList.clear();
        }
      } else {
        errorMessage =
            'Gagal memuat daftar surah (Status: ${response.statusCode})';
        surahList.clear();
      }
    } catch (e) {
      errorMessage = 'Error saat memproses surah: ${e.toString()}';
      surahList.clear();
    }
    isSurahListLoading = false;
    notifyListeners();
  }

  // 2. Ambil Daftar Ayat
  Future<void> fetchAyatList(int nomorSurah) async {
    isLoading = true;
    notifyListeners();
    ayatList.clear();
    currentAyatCount = 0;
    try {
      final response = await http.get(Uri.parse('$_baseUrl/surat/$nomorSurah'));

      // Kode 'print' debug sudah dihapus

      if (response.statusCode == 200) {
        final dynamic decodedData = json.decode(response.body);
        List listAyat = [];

        if (decodedData is Map<String, dynamic>) {
          if (decodedData.containsKey('ayat') && decodedData['ayat'] is List) {
            listAyat = decodedData['ayat'] as List;
          }
        } else if (decodedData is List) {
          listAyat = decodedData;
        }

        if (listAyat.isNotEmpty) {
          // --- REVISI DI SINI ---
          // Kita 'pass' nomorSurah ke dalam factory .fromJson
          ayatList = listAyat
              .map(
                (json) => Ayat.fromJson(
                  json as Map<String, dynamic>,
                  nomorSurah: nomorSurah, // <-- Tambahkan ini
                ),
              )
              .toList();

          currentAyatCount = ayatList.length;
        }
      } else {
        errorMessage =
            'Gagal memuat ayat surah $nomorSurah (Status: ${response.statusCode})';
      }
    } catch (e) {
      errorMessage = e.toString();
    }
    isLoading = false;
    notifyListeners();
  }
}
