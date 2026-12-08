import 'package:flutter/material.dart';

class MarketplaceColors {
  MarketplaceColors._();
  static const panel = Color(0xFFF1E9DF);
  static const panelBorder = Color(0xFFE8D2BC);
  static const surfaceBorder = Color(0xFFE8CDB2);
  static const summary = Color(0xFFFFF6E9);
  static const summaryBorder = Color(0xFFEED9C2);
  static const sectionBorder = Color(0xFFD9A97A);
  static const sheetBorder = Color(0xFFDFB67D);
  static const selected = Color(0xFFF3E3CF);
  static const tabTrack = Color(0xFFF3E6D3);
  static const muted = Color(0xFFD3B9A0);
  static const strike = Color(0xFF8A6E60);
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


const _months = [
  'Jan',
  'Feb',
  'Mar',
  'Apr',
  'Mei',
  'Jun',
  'Jul',
  'Agu',
  'Sep',
  'Okt',
  'Nov',
  'Des',
];

String _two(int value) => value.toString().padLeft(2, '0');

/// Contoh: "06/12/2026".
String formatDate(DateTime date) =>
    '${_two(date.day)}/${_two(date.month)}/${date.year}';

/// Contoh: "06/12/2026 · 19:21".
String formatDateTime(DateTime date) =>
    '${formatDate(date)} · ${_two(date.hour)}:${_two(date.minute)}';

/// Contoh: "27 Okt 2026".
String formatShortDate(DateTime date) =>
    '${date.day} ${_months[date.month - 1]} ${date.year}';
