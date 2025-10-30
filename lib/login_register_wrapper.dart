import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'auth_service.dart';
import 'home_screen.dart';
import 'login_screen.dart';

class LoginRegisterWrapper extends StatelessWidget {
  const LoginRegisterWrapper({super.key});

  @override
  Widget build(BuildContext context) {
    // Memantau status user: login (User) atau logout (null)
    return StreamBuilder<User?>(
      stream: AuthService().user,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        final User? user = snapshot.data;

        if (user == null) {
          // Belum login: tampilkan LoginScreen
          return const LoginScreen();
        } else {
          // Sudah login: tampilkan HomeScreen
          return const HomeScreen();
        }
      },
    );
  }
}
