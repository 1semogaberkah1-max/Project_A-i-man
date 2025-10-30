import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'models/ayat.dart';

class FirebaseService {
  final _db = FirebaseFirestore.instance;
  final String uid = FirebaseAuth.instance.currentUser!.uid;

  // Mendapatkan stream data favorit pengguna
  Stream<List<int>> getFavoritesStream() {
    return _db
        .collection('users')
        .doc(uid)
        .collection('favorites')
        .snapshots()
        .map(
          (snapshot) =>
              snapshot.docs.map((doc) => doc.data()['ayatId'] as int).toList(),
        );
  }

  // Menambahkan ayat ke favorit
  Future<void> addFavorite(Ayat ayat) async {
    await _db
        .collection('users')
        .doc(uid)
        .collection('favorites')
        .doc(ayat.id.toString())
        .set({
          'ayatId': ayat.id,
          'surah': ayat.surah,
          'nomorAyat': ayat.nomorAyat,
          'text_ar': ayat.teksArab,
          'text_id': ayat.terjemahan,
          'timestamp': FieldValue.serverTimestamp(),
        });
  }

  // Menghapus ayat dari favorit
  Future<void> removeFavorite(Ayat ayat) async {
    await _db
        .collection('users')
        .doc(uid)
        .collection('favorites')
        .doc(ayat.id.toString())
        .delete();
  }
}
