import 'package:flutter/material.dart';
import 'screens/login_screen.dart';

// Titik masuk (entry point) aplikasi Flutter
void main() {
  runApp(const MyApp());
}

// Widget utama aplikasi
class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Secure Storage Demo',
      // Mengatur tema aplikasi (warna utama, dll)
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue),
        useMaterial3: true,
      ),
      // Layar pertama yang ditampilkan adalah LoginScreen
      // Di aplikasi production, Anda mungkin ingin mengecek token di sini
      // untuk menentukan apakah langsung ke Home atau Login
      home: const LoginScreen(),
    );
  }
}
