import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:provider/provider.dart';
import 'firebase_options.dart';
import 'login_register_wrapper.dart';
// Import Provider
import 'providers/surah_provider.dart';
// import 'providers/audio_provider.dart'; // <--- DIHAPUS
import 'providers/chat_provider.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  // Daftarkan semua Provider di sini
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => SurahProvider()),
        // ChangeNotifierProvider(create: (_) => AudioProvider()), // <--- DIHAPUS
        ChangeNotifierProvider(create: (_) => ChatProvider()),
      ],
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'ImanAI - Asisten Islami Pintar',
      theme: ThemeData(primarySwatch: Colors.teal, useMaterial3: false),
      home: const LoginRegisterWrapper(),
    );
  }
}
