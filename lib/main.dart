import 'package:flutter/material.dart';

import 'package:rebatik_mobile/core/theme/app_theme.dart';
import 'package:rebatik_mobile/core/theme/app_gradients.dart';
import 'package:rebatik_mobile/screens/auth/forgot_password_page.dart';
import 'package:rebatik_mobile/screens/auth/login_page.dart';
import 'package:rebatik_mobile/screens/auth/register_page.dart';
import 'package:rebatik_mobile/screens/menu.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({this.startAtLogin = true, super.key});

  /// `true`: aplikasi dibuka di halaman Sign In. `false`: langsung ke beranda.
  final bool startAtLogin;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'ReBatik',

      // Tema bersama menjaga warna, font, dan komponen seluruh modul konsisten.
      theme: AppTheme.light,

      // Gradient web dipasang di belakang seluruh route aplikasi.
      builder: (context, child) => DecoratedBox(
        decoration: const BoxDecoration(gradient: AppGradients.hero),
        child: child ?? const SizedBox.shrink(),
      ),

      // Pengguna disambut halaman Sign In terlebih dahulu.
      home: startAtLogin ? const LoginPage() : const ReBatikPage(),

      // Daftar navigasi halaman
      routes: {
        '/login': (context) => const LoginPage(),
        '/register': (context) => const RegisterPage(),
        '/forgot-password': (context) => const ForgotPasswordPage(),
        '/rebatik': (context) => const ReBatikPage(),
      },
    );
  }
}
