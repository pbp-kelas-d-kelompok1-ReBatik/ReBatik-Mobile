import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_fonts.dart';

class DonasiHero extends StatelessWidget {
  final VoidCallback onDonate;

  const DonasiHero({super.key, required this.onDonate});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        gradient: const LinearGradient(
          colors: [AppColors.homeBrownLight, AppColors.homeBrownDark],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        boxShadow: const [
          BoxShadow(
            color: AppColors.cardShadow,
            blurRadius: 16,
            offset: Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: Colors.white.withAlpha(30),
              borderRadius: BorderRadius.circular(30),
            ),
            child: const Text(
              'GERAKAN PEDULI LINGKUNGAN',
              style: TextStyle(
                color: AppColors.homeGoldLight,
                fontSize: 10,
                letterSpacing: 1,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          const SizedBox(height: 20),
          const Icon(
            Icons.volunteer_activism_rounded,
            color: AppColors.homeGoldLight,
            size: 54,
          ),
          const SizedBox(height: 14),
          const Text(
            'Batikmu Masih\nBerarti.',
            style: TextStyle(
              fontFamily: AppFonts.garamond,
              color: AppColors.creamLight,
              fontSize: 38,
              height: 1,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 14),
          const Text(
            'Donasikan pakaian dan kain yang tidak '
            'lagi kamu gunakan. Bersama ReBatik, '
            'kita dapat mengurangi limbah tekstil '
            'dan mendukung lingkungan.',
            style: TextStyle(
              color: AppColors.navbarText,
              height: 1.7,
              fontSize: 13,
            ),
          ),
          const SizedBox(height: 22),
          SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              onPressed: onDonate,
              icon: const Icon(Icons.favorite_border_rounded),
              label: const Text('Mulai Berdonasi'),
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.homeGoldLight,
                foregroundColor: AppColors.brown,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
