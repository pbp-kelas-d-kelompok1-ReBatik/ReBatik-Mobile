import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_fonts.dart';
import 'story_ornaments.dart';

/// Empat kartu pintasan di bawah hero: Sejarah & Makna, Eksplorasi Motif,
/// Buat Custom, dan Dukung Pengrajin, tersusun satu baris.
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
    final items = [
      (Icons.menu_book_outlined, 'Sejarah &\nMakna', onExplore),
      (Icons.explore_outlined, 'Eksplorasi\nMotif', onExplore),
      (Icons.edit_outlined, 'Buat\nCustom', onCustom),
      (Icons.storefront_outlined, 'Dukung\nPengrajin', onMarketplace),
    ];
    // IntrinsicHeight: keempat kartu sama tinggi walau ListView tak membatasi.
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (var i = 0; i < items.length; i++) ...[
            if (i > 0) const SizedBox(width: 8),
            Expanded(
              child: _FeatureCard(
                icon: items[i].$1,
                label: items[i].$2,
                onTap: items[i].$3,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _FeatureCard extends StatelessWidget {
  const _FeatureCard({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(18);
    return Semantics(
      button: true,
      label: label.replaceAll('\n', ' '),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: radius,
          boxShadow: const [
            BoxShadow(
              color: Color(0x2E6B2B14),
              blurRadius: 10,
              offset: Offset(0, 5),
            ),
          ],
        ),
        child: Material(
          color: AppColors.storyCard,
          borderRadius: radius,
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            child: Stack(
              children: [
                const Positioned(
                  left: 0,
                  bottom: 0,
                  child: StoryOrnament(
                    alignment: Alignment.bottomLeft,
                    width: 34,
                    height: 26,
                    opacity: 0.55,
                  ),
                ),
                const Positioned(
                  right: 0,
                  bottom: 0,
                  child: StoryOrnament(
                    alignment: Alignment.bottomRight,
                    width: 34,
                    height: 26,
                    opacity: 0.55,
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(4, 14, 4, 22),
                  // Selebar kartu agar ikon dan teks benar-benar di tengah.
                  child: SizedBox(
                    width: double.infinity,
                    child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Icon(icon, color: AppColors.storyGoldDeep, size: 32),
                      const SizedBox(height: 8),
                      Text(
                        label,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontFamily: AppFonts.garamond,
                          fontSize: 14,
                          height: 1.15,
                          fontWeight: FontWeight.bold,
                          color: AppColors.storyInk,
                        ),
                      ),
                    ],
                  ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
