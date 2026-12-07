import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_fonts.dart';

class UpcyclingHero extends StatelessWidget {
  const UpcyclingHero({required this.title, required this.subtitle, super.key});

  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 24),
      child: Column(
        children: [
          const Text(
            'UPCYCLE · CULTURE · VALUE',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: AppColors.brownDark,
              fontFamily: AppFonts.garamond,
              fontSize: 12,
              letterSpacing: 2,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 4),
          LayoutBuilder(
            builder: (context, constraints) => Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Text(
                title,
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: AppColors.brownDark,
                  fontFamily: AppFonts.garamond,
                  fontSize: (constraints.maxWidth * 0.103).clamp(32.0, 54.0),
                  fontStyle: FontStyle.italic,
                  fontWeight: FontWeight.bold,
                  fontVariations: const [FontVariation.weight(700)],
                  height: 1.05,
                ),
              ),
            ),
          ),
          const SizedBox(height: 8),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Text(
              subtitle,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: AppColors.brownDark,
                fontFamily: AppFonts.garamond,
                fontSize: 18,
                height: 1.25,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
