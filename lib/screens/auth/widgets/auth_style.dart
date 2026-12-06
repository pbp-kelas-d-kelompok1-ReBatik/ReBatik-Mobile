import 'package:flutter/material.dart';

import '../../../core/theme/app_fonts.dart';

/// Warna dan gaya khusus halaman autentikasi.
class AuthStyle {
  AuthStyle._();

  static const Color ink = Color(0xFF4A2412);
  static const Color accent = Color(0xFFB35A12);
  static const Color border = Color(0xFFE6BC92);
  static const Color fieldFill = Color(0xD9FFF9F0);
  static const Color error = Color(0xFFA32A1D);

  static const LinearGradient darkButton = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [Color(0xFF93511F), Color(0xFF5A2D12)],
  );

  static const LinearGradient orangeButton = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [Color(0xFFDC8A30), Color(0xFFB8621A)],
  );

  static const TextStyle title = TextStyle(
    fontFamily: AppFonts.garamond,
    fontSize: 46,
    height: 1.0,
    fontWeight: FontWeight.w800,
    color: ink,
  );

  static const TextStyle subtitle = TextStyle(
    fontFamily: AppFonts.plusJakartaSans,
    fontSize: 15,
    height: 1.3,
    fontWeight: FontWeight.w500,
    color: ink,
  );

  static const TextStyle body = TextStyle(
    fontFamily: AppFonts.plusJakartaSans,
    fontSize: 14,
    color: ink,
  );

  static const TextStyle link = TextStyle(
    fontFamily: AppFonts.garamond,
    fontSize: 19,
    fontWeight: FontWeight.w800,
    color: accent,
  );
}
