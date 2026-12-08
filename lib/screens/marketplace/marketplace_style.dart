import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart' as theme;
import '../../core/widgets/rebatik_app_bar.dart';
import '../../core/widgets/rebatik_logo_badge.dart';

/// Warna modul Marketplace, mengikuti palet halaman ReBatik & Donasi.
class AppColors {
  static const brown = theme.AppColors.marketplaceBrown;
  static const brownDark = theme.AppColors.marketplaceBrownDark;
  static const brownLight = theme.AppColors.marketplaceBrownLight;
  static const gold = theme.AppColors.gold;
  static const cream = theme.AppColors.marketplaceCream;
  static const background = theme.AppColors.marketplaceBackground;
}

/// AppBar seragam untuk halaman-halaman Marketplace.
AppBar marketplaceAppBar(
  String title, {
  List<Widget>? actions,
  bool showMenu = false,
}) => AppBar(
  leading: showMenu ? const ReBatikDrawerButton() : null,
  toolbarHeight: kRebatikToolbarHeight,
  title: Row(
    children: [
      const RebatikLogoBadge(),
      const SizedBox(width: 10),
      Flexible(
        child: Text(
          title,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
    ],
  ),
  backgroundColor: AppColors.brown,
  foregroundColor: Colors.white,
  actions: actions,
);

/// Format angka ke Rupiah, contoh: 150000 -> "Rp150.000".
String formatRupiah(int value) {
  final digits = value.toString();
  final buffer = StringBuffer();
  for (var i = 0; i < digits.length; i++) {
    if (i > 0 && (digits.length - i) % 3 == 0) buffer.write('.');
    buffer.write(digits[i]);
  }
  return 'Rp$buffer';
}
