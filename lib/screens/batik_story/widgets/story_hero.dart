import 'package:flutter/material.dart';

import '../../../core/constants/app_assets.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_fonts.dart';
import 'story_ornaments.dart';

/// Hero halaman Batik Story: foto kain batik di kanan, teks di kiri, dan
/// tombol "Jelajahi Cerita Batik".
class StoryHero extends StatelessWidget {
  const StoryHero({super.key, required this.onExplore});

  final VoidCallback onExplore;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(26),
        boxShadow: const [
          BoxShadow(
            color: AppColors.cardShadow,
            blurRadius: 16,
            offset: Offset(0, 8),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(26),
        child: Stack(
          children: [
            // Foto kain: bagian kanan gambar yang berisi lipatan kain.
            Positioned.fill(
              child: Image.asset(
                AppAssets.storyHeroBg,
                fit: BoxFit.cover,
                alignment: const Alignment(0.75, 0.2),
                errorBuilder: (context, error, stackTrace) =>
                    const ColoredBox(color: AppColors.storyMahoganyDark),
              ),
            ),
            // Gelap di kiri agar teks terbaca, memudar ke kanan.
            const Positioned.fill(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.centerLeft,
                    end: Alignment.centerRight,
                    colors: [
                      Color(0xF23A180B),
                      Color(0xD93A180B),
                      Color(0x663A180B),
                      Color(0x00000000),
                    ],
                    stops: [0, 0.42, 0.68, 1],
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(22, 24, 16, 22),
              child: FractionallySizedBox(
                widthFactor: 0.66,
                alignment: Alignment.centerLeft,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerLeft,
                      child: Text(
                        'WARISAN · KREATIVITAS · MASA DEPAN',
                        maxLines: 1,
                        style: TextStyle(
                          fontSize: 10,
                          letterSpacing: 1.5,
                          fontWeight: FontWeight.w600,
                          color: AppColors.storyGold,
                        ),
                      ),
                    ),
                    const SizedBox(height: 6),
                    const FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerLeft,
                      child: Text.rich(
                        TextSpan(
                          children: [
                            TextSpan(
                              text: 'BATIK ',
                              style: TextStyle(color: Color(0xFFFFF4E2)),
                            ),
                            TextSpan(
                              text: 'STORY',
                              style: TextStyle(color: AppColors.storyGold),
                            ),
                          ],
                        ),
                        maxLines: 1,
                        style: TextStyle(
                          fontFamily: AppFonts.garamond,
                          fontSize: 38,
                          fontWeight: FontWeight.bold,
                          height: 1.05,
                        ),
                      ),
                    ),
                    const SizedBox(height: 6),
                    const Align(
                      alignment: Alignment.centerLeft,
                      child: StoryDivider(lineWidth: 44),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Jelajahi kisah di balik setiap motif batik Nusantara. '
                      'Temukan makna, sejarah, dan nilai budaya yang terus '
                      'hidup dalam setiap helai kain.',
                      style: TextStyle(
                        color: Color(0xFFFFEEDB),
                        fontSize: 13,
                        height: 1.4,
                      ),
                    ),
                    const SizedBox(height: 12),
                    _ExploreButton(onPressed: onExplore),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ExploreButton extends StatelessWidget {
  const _ExploreButton({required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: Ink(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(999),
          gradient: const LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFFFFD27A), Color(0xFFF0A93A)],
          ),
          boxShadow: const [
            BoxShadow(
              color: Color(0x55000000),
              blurRadius: 8,
              offset: Offset(0, 3),
            ),
          ],
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(999),
          onTap: onPressed,
          child: const Padding(
            padding: EdgeInsets.symmetric(horizontal: 14, vertical: 9),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.menu_book_outlined,
                  size: 17,
                  color: AppColors.storyInk,
                ),
                SizedBox(width: 7),
                Flexible(
                  child: Text(
                    'Jelajahi Cerita Batik',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.bold,
                      color: AppColors.storyInk,
                    ),
                  ),
                ),
                SizedBox(width: 6),
                Icon(Icons.arrow_forward, size: 16, color: AppColors.storyInk),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
