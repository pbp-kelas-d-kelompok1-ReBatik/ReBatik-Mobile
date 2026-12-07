import 'package:flutter/material.dart';

import 'package:rebatik_mobile/core/theme/app_colors.dart';

import '../../../core/theme/app_fonts.dart';

// Warna dan gaya khusus halaman autentikasi.
class AuthStyle {
  AuthStyle._();

  static const Color ink = AppColors.warmInk;
  static const Color accent = AppColors.authAccent;
  static const Color border = AppColors.authOutline;
  static const Color fieldFill = AppColors.authFieldFill;
  static const Color error = AppColors.authError;

  static const LinearGradient darkButton = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [AppColors.authPrimaryStart, AppColors.authPrimaryEnd],
  );

  static const LinearGradient orangeButton = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [AppColors.authAccentStart, AppColors.authAccentEnd],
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
