import 'package:flutter/material.dart';

import '../../menu.dart';
import '../register_success_page.dart';
import '../services/auth_service.dart';
import 'auth_widgets.dart';

/// Alur tombol "Google": pilih akun, masuk ke server, lalu pindah halaman.
///
/// Akun baru diarahkan ke layar "Akun Berhasil Dibuat!", akun lama langsung
/// ke beranda. Bila pengguna membatalkan pemilih akun, tidak terjadi apa-apa.
Future<void> signInWithGoogleFlow(
  BuildContext context,
  AuthService auth,
) async {
  try {
    final result = await auth.loginWithGoogle();
    if (result == null || !context.mounted) return;
    if (AuthSession.saveError != null) {
      showAuthSnack(context, AuthSession.saveFailedMessage);
    }
    final Widget next = result.isNew
        ? const RegisterSuccessPage()
        : const ReBatikPage();
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => next),
      (_) => false,
    );
  } on AuthException catch (e) {
    if (context.mounted) showAuthSnack(context, e.message);
  }
}
