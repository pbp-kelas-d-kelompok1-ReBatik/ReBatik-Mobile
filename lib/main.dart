import 'package:flutter/material.dart';

import 'package:rebatik_mobile/core/theme/app_theme.dart';
import 'package:rebatik_mobile/core/theme/app_gradients.dart';
import 'package:rebatik_mobile/screens/auth/forgot_password_page.dart';
import 'package:rebatik_mobile/screens/auth/login_page.dart';
import 'package:rebatik_mobile/screens/auth/services/auth_service.dart';
import 'package:rebatik_mobile/screens/auth/register_page.dart';
import 'package:rebatik_mobile/screens/menu.dart';
import 'package:rebatik_mobile/screens/splash/splash_page.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Pulihkan sesi tersimpan: pengguna yang sudah masuk langsung ke beranda.
  final restored = await AuthSession.restore();
  // Sign In hanya tampil sekali di pembukaan pertama; setelah itu aplikasi
  // langsung ke beranda (sebagai tamu bila belum ada akun).
  if (!restored) await AuthSession.markLoginSeen();
  // Splash hanya untuk pembukaan tanpa sesi; yang sudah masuk langsung ke
  // beranda tanpa menunggu splash.
  runApp(MyApp(startAtLogin: !restored, showSplash: !restored));
}

class MyApp extends StatelessWidget {
  const MyApp({this.startAtLogin = true, this.showSplash = true, super.key});

  /// `true`: aplikasi dibuka di halaman Sign In. `false`: langsung ke beranda.
  final bool startAtLogin;

  /// `true`: tampilkan splash screen 2 detik sebelum halaman awal. Dilewati
  /// saat sesi tersimpan berhasil dipulihkan.
  final bool showSplash;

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
      home: showSplash
          ? SplashPage(
              next: startAtLogin ? const LoginPage() : const ReBatikPage(),
            )
          : (startAtLogin ? const LoginPage() : const ReBatikPage()),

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