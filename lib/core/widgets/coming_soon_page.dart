import 'package:flutter/material.dart';

import '../constants/app_assets.dart';
import '../theme/app_colors.dart';
import '../theme/app_fonts.dart';
import 'rebatik_scaffold.dart';

/// Halaman sementara untuk menu yang sudah ada di navigasi tetapi fiturnya
/// belum tersedia (Keranjang, Pesanan Saya, Impact Tracker, Notifikasi).
class ComingSoonPage extends StatelessWidget {
  const ComingSoonPage({
    required this.title,
    this.message = 'Fitur ini sedang disiapkan dan akan segera hadir.',
    super.key,
  });

  final String title;
  final String message;

  @override
  Widget build(BuildContext context) {
    return ReBatikScaffold(
      title: title,
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Image.asset(
                AppAssets.thinkingMascot,
                height: 190,
                errorBuilder: (context, error, stackTrace) =>
                    const SizedBox(height: 190),
              ),
              const SizedBox(height: 16),
              Text(
                '$title segera hadir',
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontFamily: AppFonts.garamond,
                  fontSize: 26,
                  fontWeight: FontWeight.w800,
                  color: AppColors.brownDark,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                message,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontFamily: AppFonts.plusJakartaSans,
                  fontSize: 14.5,
                  height: 1.45,
                  color: AppColors.brownMuted,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
