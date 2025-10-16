import 'package:flutter/material.dart';
import 'package:kemara_school/dashboard.dart';
import 'package:kemara_school/login.dart';
import 'package:kemara_school/nav_bottom.dart';
import 'splash_screen.dart';
import 'aktivasi_akun.dart';
import 'register_notification.dart';

void main() {
  runApp(const KemaraSchoolApp());
}

class KemaraSchoolApp extends StatelessWidget {
  const KemaraSchoolApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Kemara School',
      theme: ThemeData(
        primarySwatch: Colors.blue,
      ),
      home: const SplashScreen(),
      routes: {
        '/register_notification': (context) => RegisterNotificationPage(),
        '/aktivasi_akun': (context) => AktivasiAkunPage(), // <-- daftarkan route di sini
        '/dashboard': (context) => NavBottom(), // <-- daftarkan route di sini
        '/login': (context) => LoginPage(), // <-- daftarkan route di sini
      },
    );
  }
}
