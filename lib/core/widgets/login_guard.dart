import 'package:flutter/material.dart';

import '../../screens/auth/services/auth_service.dart';
import '../../screens/batik_story/widgets/story_dialogs.dart'
    show showLoginRequired;

// Mengembalikan `true` bila pengguna sudah masuk. Bila masih tamu, tampilkan
// ajakan Sign In (snackbar dengan tombol "Masuk") dan kembalikan `false`.
bool requireLogin(BuildContext context, String message) {
  if (AuthSession.isLoggedIn) return true;
  showLoginRequired(context, message);
  return false;
}
