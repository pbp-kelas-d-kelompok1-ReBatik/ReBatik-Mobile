import 'package:flutter/material.dart';

/// Pembungkus latar halaman Batik Custom. Latarnya sengaja polos agar sama
class OrnamentBackdrop extends StatelessWidget {
  const OrnamentBackdrop({required this.child, super.key});

  final Widget child;

  /// Padding bawah konten yang bisa di-scroll.
  static const double bottomPadding = 24;

  @override
  Widget build(BuildContext context) => child;
}