import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _db =
      FirebaseFirestore.instance; // Instance Firestore

  // Stream untuk memantau status autentikasi
  Stream<User?> get user {
    return _auth.authStateChanges();
  }

  // --- 1. Fungsi Pendaftaran (Register) ---
  // TELAH DIPERBARUI: Menerima 3 parameter
  Future<User?> registerWithEmailPassword(
    String email,
    String password,
    String fullName,
  ) async {
    try {
      // 1. Otentikasi
      UserCredential result = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );
      User? user = result.user;

      // 2. Simpan Data Tambahan ke Firestore jika otentikasi berhasil
      if (user != null) {
        await saveUserDetails(user, fullName);
      }
      return user;
    } on FirebaseAuthException catch (e) {
      throw e.message ?? 'Terjadi kesalahan saat pendaftaran.';
    } catch (e) {
      throw 'Kesalahan tak terduga: ${e.toString()}';
    }
  }

  // --- Fungsi Menyimpan Detail Pengguna ke Firestore ---
  Future<void> saveUserDetails(User user, String fullName) async {
    // Menyimpan data ke koleksi 'users' dengan ID dokumen = UID pengguna
    await _db.collection("users").doc(user.uid).set({
      "uid": user.uid,
      "email": user.email,
      "full_name": fullName,
      "created_at": FieldValue.serverTimestamp(),
    });
  }

  // --- 3. Fungsi Login (Sign In) ---
  Future<User?> signInWithEmailPassword(String email, String password) async {
    try {
      UserCredential result = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      return result.user;
    } on FirebaseAuthException catch (e) {
      throw e.message ?? 'Terjadi kesalahan saat login.';
    } catch (e) {
      throw 'Kesalahan tak terduga: ${e.toString()}';
    }
  }

  // --- 4. Fungsi Logout (Sign Out) ---
  Future<void> signOut() async {
    await _auth.signOut();
  }
}
