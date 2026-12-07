import 'package:flutter/material.dart';

class MarketplaceColors {
  MarketplaceColors._();
  static const panel = Color(0xFFF1E9DF);
  static const panelBorder = Color(0xFFE8D2BC);
  static const surfaceBorder = Color(0xFFE8CDB2);
  static const summary = Color(0xFFFFF6E9);
}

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
