import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'auth_service.dart';
import 'screens/quran_list_screen.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'screens/chat_screen.dart'; // <--- BARIS PERBAIKAN UNTUK MENGHILANGKAN ERROR

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  Stream<DocumentSnapshot> getUserData() {
    final uid = FirebaseAuth.instance.currentUser!.uid;
    return FirebaseFirestore.instance.collection('users').doc(uid).snapshots();
  }

  @override
  Widget build(BuildContext context) {
    final AuthService authService = AuthService();

    return Scaffold(
      appBar: AppBar(
        title: const Text('ImanAI - Menu Utama'),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () async {
              await authService.signOut();
            },
          ),
        ],
      ),
      body: StreamBuilder<DocumentSnapshot>(
        stream: getUserData(),
        builder: (context, snapshot) {
          if (!snapshot.hasData || !snapshot.data!.exists) {
            return const Center(child: CircularProgressIndicator());
          }

          final userData = snapshot.data!.data() as Map<String, dynamic>;
          final fullName = userData['full_name'] ?? 'Pengguna';

          return Padding(
            padding: const EdgeInsets.all(20.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  'Assalamu\'alaikum, $fullName',
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: Colors.teal,
                  ),
                ),
                const SizedBox(height: 30),
                // Tombol Menu Utama: Membaca Al-Qur'an
                ListTile(
                  leading: const Icon(Icons.menu_book, color: Colors.blueGrey),
                  title: const Text('Membaca Al-Qur\'an'),
                  subtitle: const Text('Daftar Surah dan Ayat'),
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (context) => const QuranListScreen(),
                      ),
                    );
                  },
                ),
                const Divider(),
                // Tombol Menu Lanjutan (Chat AI)
                ListTile(
                  leading: const Icon(
                    Icons.chat,
                    color: Colors.deepPurple,
                  ), // Ubah warna ikon
                  title: const Text('Asisten Islami (Chat AI)'),
                  subtitle: const Text('Bertanya seputar Islam dengan Gemini'),
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (context) =>
                            const ChatScreen(), // Tidak error lagi
                      ),
                    );
                  },
                ),
                const Divider(),
                // ... Menu lainnya
              ],
            ),
          );
        },
      ),
    );
  }
}
