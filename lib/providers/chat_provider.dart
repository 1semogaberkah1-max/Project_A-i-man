import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_generative_ai/google_generative_ai.dart';
import 'package:flutter/foundation.dart';
import '../models/chat_message.dart';

class ChatProvider with ChangeNotifier {
  // GANTI INI DENGAN KUNCI API GEMINI ANDA
  static const String _apiKey = 'AIzaSyA-Z69kuZ5p0Fb-hvB-goA7UehHb3Gs_-g';

  final _db = FirebaseFirestore.instance;
  final _auth = FirebaseAuth.instance;

  List<ChatMessage> messages = [];
  bool isSending = false;
  String? errorMessage;

  late final GenerativeModel _model;
  late final ChatSession _chat;

  ChatProvider() {
    if (_apiKey.isNotEmpty) {
      final systemInstructionText =
          "Anda adalah Asisten Islami Pintar (ImanAI). Tugas Anda adalah menjawab semua pertanyaan pengguna dalam BAHASA INDONESIA, dengan sopan dan akurat berdasarkan ajaran Islam dan sumber-sumber terpercaya. Jawab dengan singkat dan jelas.";

      // 1. Inisialisasi model (paling sederhana)
      _model = GenerativeModel(model: 'gemini-2.5-flash', apiKey: _apiKey);

      // 2. Buat history manual untuk instruksi (Cara Kuno yang Stabil)
      // Kita "memulai" chat dengan model yang memberikan instruksi.
      final List<Content> history = [
        Content("model", [TextPart(systemInstructionText)]),
      ];

      // 3. Mulai chat dengan history (FIX ERROR KOMPILASI)
      _chat = _model.startChat(
        history: history, // <--- Menggunakan parameter 'history'
      );

      fetchChatHistory();
    } else {
      errorMessage = "Error: API Key Gemini belum diatur!";
      if (kDebugMode) {
        print(errorMessage);
      }
    }
  }

  // Ambil riwayat chat dari Firestore
  void fetchChatHistory() {
    final user = _auth.currentUser;
    if (user == null) return;

    _db
        .collection('users')
        .doc(user.uid)
        .collection('chats')
        .orderBy('timestamp', descending: true)
        .limit(20)
        .snapshots()
        .listen((snapshot) {
          messages = snapshot.docs
              .map((doc) => ChatMessage.fromFirestore(doc))
              .toList()
              .reversed
              .toList();
          notifyListeners();
        });
  }

  // Kirim pesan ke Gemini dan simpan ke Firestore
  Future<void> sendMessage(String text) async {
    if (text.trim().isEmpty || isSending || _apiKey.isEmpty) return;

    isSending = true;
    notifyListeners();

    final uid = _auth.currentUser!.uid;

    // 1. Simpan Pesan Pengguna (user) ke Firestore
    final userMessage = ChatMessage(
      id: '',
      role: 'user',
      text: text,
      timestamp: Timestamp.now(),
    );
    await _db
        .collection('users')
        .doc(uid)
        .collection('chats')
        .add(userMessage.toFirestore());

    try {
      // 2. Kirim Pesan ke Gemini
      final response = await _chat.sendMessage(Content.text(text));

      // 3. Ambil respons teks dari Gemini
      final modelResponseText =
          response.text ?? "Maaf, Asisten Islami Pintar sedang sibuk.";

      // 4. Simpan Pesan Model (model) ke Firestore
      final modelMessage = ChatMessage(
        id: '',
        role: 'model',
        text: modelResponseText,
        timestamp: Timestamp.now(),
      );
      await _db
          .collection('users')
          .doc(uid)
          .collection('chats')
          .add(modelMessage.toFirestore());
    } on Exception catch (e) {
      errorMessage =
          "Gagal menghubungi AI. Cek kunci API, rules Firestore, atau koneksi.";
      if (kDebugMode) {
        print("Gemini Error: $e");
      }
    }

    isSending = false;
    notifyListeners();
  }
}
