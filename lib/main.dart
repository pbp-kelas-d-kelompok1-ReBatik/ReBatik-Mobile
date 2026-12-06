import 'package:flutter/material.dart';

import 'package:rebatik_mobile/core/theme/app_theme.dart';
import 'package:rebatik_mobile/core/theme/app_gradients.dart';
import 'package:rebatik_mobile/screens/auth/forgot_password_page.dart';
import 'package:rebatik_mobile/screens/auth/login_page.dart';
import 'package:rebatik_mobile/screens/auth/services/auth_service.dart';
import 'package:rebatik_mobile/screens/auth/register_page.dart';
import 'package:rebatik_mobile/screens/menu.dart';
import 'package:rebatik_mobile/screens/notifications/notification_store.dart';
import 'package:rebatik_mobile/screens/splash/splash_page.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Pulihkan sesi tersimpan: pengguna yang sudah masuk langsung ke beranda.
  final restored = await AuthSession.restore();
  // Sign In hanya tampil sekali di pembukaan pertama; setelah itu aplikasi
  // langsung ke beranda (sebagai tamu bila belum ada akun).
  if (!restored) await AuthSession.markLoginSeen();
  // Splash tampil di setiap pembukaan. Kalau sesi tersimpan, splash cuma
  // 2 detik lalu langsung ke beranda.
  NotificationStore.startOrderWatch();
  runApp(
    MyApp(
      startAtLogin: !restored,
      splashSeconds: restored ? 2 : 5,
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({
    this.startAtLogin = true,
    this.showSplash = true,
    this.splashSeconds = 5,
    super.key,
  });

  /// `true`: aplikasi dibuka di halaman Sign In. `false`: langsung ke beranda.
  final bool startAtLogin;

  /// `true`: tampilkan splash screen sebelum halaman awal.
  final bool showSplash;

  /// Lama splash (detik).
  final int splashSeconds;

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
              duration: Duration(seconds: splashSeconds),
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