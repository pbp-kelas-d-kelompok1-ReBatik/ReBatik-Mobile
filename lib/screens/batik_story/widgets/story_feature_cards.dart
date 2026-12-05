import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_fonts.dart';

/// Empat kartu pintasan di bawah hero web: Sejarah & Makna, Eksplorasi Motif,
/// Buat Custom, dan Dukung Pengrajin.
class StoryFeatureCards extends StatelessWidget {
  const StoryFeatureCards({
    super.key,
    required this.onExplore,
    required this.onCustom,
    required this.onMarketplace,
  });

  final VoidCallback onExplore;
  final VoidCallback onCustom;
  final VoidCallback onMarketplace;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        const gap = 12.0;
        final width = (constraints.maxWidth - gap) / 2;
        final items = [
          (Icons.menu_book, 'Sejarah & Makna', 'Pelajari filosofi setiap motif', onExplore),
          (Icons.explore_outlined, 'Eksplorasi Motif', 'Kenali ragam batik Nusantara', onExplore),
          (Icons.edit_outlined, 'Buat Custom', 'Rancang motif versi Anda', onCustom),
          (Icons.storefront_outlined, 'Dukung Pengrajin', 'Beli dan lestarikan batik lokal', onMarketplace),
        ];
        return Wrap(
          spacing: gap,
          runSpacing: gap,
          children: [
            for (final item in items)
              SizedBox(
                width: width,
                child: _FeatureCard(
                  icon: item.$1,
                  title: item.$2,
                  subtitle: item.$3,
                  onTap: item.$4,
                ),
              ),
          ],
        );
      },
    );
  }
}

class _FeatureCard extends StatelessWidget {
  const _FeatureCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.card,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(icon, color: AppColors.button, size: 26),
              const SizedBox(height: 8),
              Text(
                title,
                style: const TextStyle(
                  fontFamily: AppFonts.garamond,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: AppColors.brown,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                subtitle,
                style: const TextStyle(
                  fontSize: 12,
                  height: 1.4,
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
