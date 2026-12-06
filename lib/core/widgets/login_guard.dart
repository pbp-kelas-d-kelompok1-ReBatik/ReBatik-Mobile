import 'package:flutter/material.dart';

import '../../screens/auth/services/auth_service.dart';
import '../../screens/batik_story/widgets/story_dialogs.dart'
    show showLoginRequired;

/// Mengembalikan `true` bila pengguna sudah login. Bila masih tamu, menampilkan
/// ajakan "Masuk" dengan [message] dan mengembalikan `false`.
///
/// Contoh: `if (!requireLogin(context, 'Masuk dulu ...')) return;`
bool requireLogin(BuildContext context, String message) {
  if (AuthSession.isLoggedIn) return true;
  showLoginRequired(context, message);
  return false;
}
