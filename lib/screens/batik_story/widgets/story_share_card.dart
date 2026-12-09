import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_fonts.dart';
import '../models/story_motif.dart';
import 'story_card.dart';
import 'story_ornaments.dart';

// Kartu gambar yang dibagikan, ukuran tetap biar hasil sama di semua HP.
class StoryShareCard extends StatelessWidget {
  const StoryShareCard({super.key, required this.motif, required this.quote});

  static const double designWidth = 360;
  static const double designHeight = 504;

  final StoryMotif motif;

  // Kutipan singkat di bawah.
  final String quote;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: designWidth,
      height: designHeight,
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(30),
          border: Border.all(color: AppColors.storyGold, width: 2.5),
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              AppColors.storyMahoganyLight,
              AppColors.storyMahogany,
              AppColors.storyMahoganyDark,
            ],
            stops: [0, 0.5, 1],
          ),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(27.5),
          child: Stack(
            children: [
              const Positioned(
                right: 0,
                top: 0,
                child: StoryOrnament(
                  alignment: Alignment.topRight,
                  width: 170,
                  height: 64,
                  opacity: 0.85,
                ),
              ),
              const Positioned(
                left: 0,
                bottom: 0,
                child: StoryOrnament(
                  alignment: Alignment.bottomLeft,
                  width: 130,
                  height: 80,
                  opacity: 0.9,
                ),
              ),
              const Positioned(
                right: 0,
                bottom: 0,
                child: StoryOrnament(
                  alignment: Alignment.bottomRight,
                  width: 130,
                  height: 80,
                  opacity: 0.9,
                ),
              ),
              const Positioned(left: 22, top: 20, child: _Brand()),
              // Foto motif dengan bingkai emas.
              Positioned(
                left: 18,
                right: 18,
                top: 76,
                height: 190,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(22),
                    border: Border.all(color: AppColors.storyGold, width: 2),
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(20),
                    child: StoryImage(url: motif.imageUrl),
                  ),
                ),
              ),
              // Panel krem bergelombang.
              Positioned(
                left: 10,
                right: 10,
                top: 196,
                height: 234,
                child: ClipPath(
                  clipper: _PanelClipper(),
                  child: DecoratedBox(
                    decoration: const BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          AppColors.navbarCream,
                          AppColors.storyShareSurface,
                        ],
                      ),
                    ),
                    child: Stack(
                      children: [
                        Padding(
                          padding: const EdgeInsets.fromLTRB(20, 36, 18, 30),
                          child: _PanelContent(motif: motif, quote: quote),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const Positioned(
                left: 0,
                right: 0,
                top: 424,
                child: _FooterText(),
              ),
              const Positioned(
                left: 0,
                right: 0,
                top: 448,
                child: Center(child: _BrandButton()),
              ),
              // Bunga emas di pojok foto.
              const Positioned(
                right: 10,
                top: 30,
                child: StoryFlowerMark(size: 70),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Brand extends StatelessWidget {
  const _Brand();

  @override
  Widget build(BuildContext context) {
    return const Row(
      children: [
        StoryLogoMark(size: 42),
        SizedBox(width: 10),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'ReBatik',
              style: TextStyle(
                fontFamily: AppFonts.garamond,
                fontSize: 26,
                fontWeight: FontWeight.bold,
                color: AppColors.navbarCream,
                height: 1.1,
              ),
            ),
            SizedBox(height: 3),
            Text(
              'Batik Story',
              style: TextStyle(
                fontSize: 13,
                color: AppColors.storyGold,
                height: 1.2,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _PanelContent extends StatelessWidget {
  const _PanelContent({required this.motif, required this.quote});

  final StoryMotif motif;
  final String quote;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.max,
      children: [
        Row(
          children: [
            const Icon(
              Icons.location_on,
              size: 16,
              color: AppColors.storyGoldDeep,
            ),
            const SizedBox(width: 3),
            Flexible(
              child: Text(
                motif.locationLabel,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: AppColors.storyGoldDeep,
                ),
              ),
            ),
          ],
        ),
        FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.centerLeft,
          child: Text(
            motif.name,
            maxLines: 1,
            style: const TextStyle(
              fontFamily: AppFonts.garamond,
              fontSize: 31,
              fontWeight: FontWeight.bold,
              color: AppColors.storyInk,
              height: 1.15,
            ),
          ),
        ),
        const SizedBox(height: 8),
        const Row(
          children: [
            _Chip(Icons.near_me_outlined, 'Filosofi'),
            SizedBox(width: 6),
            _Chip(Icons.account_balance_outlined, 'Warisan'),
            SizedBox(width: 6),
            _Chip(Icons.change_history, 'Nusantara'),
          ],
        ),
        const Spacer(),
        _Quote(text: quote),
      ],
    );
  }
}

class _Chip extends StatelessWidget {
  const _Chip(this.icon, this.label);

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
      decoration: BoxDecoration(
        color: AppColors.storyTagSurface,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 13, color: AppColors.storyMahogany),
          const SizedBox(width: 4),
          Text(
            label,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: AppColors.storyMahogany,
            ),
          ),
        ],
      ),
    );
  }
}

class _Quote extends StatelessWidget {
  const _Quote({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(10, 8, 10, 8),
      decoration: BoxDecoration(
        color: AppColors.storyPanel,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.storyGold, width: 1.2),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(
            Icons.format_quote,
            size: 28,
            color: AppColors.storyGoldDeep,
          ),
          const SizedBox(width: 6),
          Expanded(
            child: Text(
              text,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 14,
                height: 1.25,
                fontStyle: FontStyle.italic,
                fontWeight: FontWeight.w600,
                color: AppColors.storyInk,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _FooterText extends StatelessWidget {
  const _FooterText();

  @override
  Widget build(BuildContext context) {
    Widget line() => Container(
      width: 34,
      height: 1.4,
      color: AppColors.storyGold.withValues(alpha: 0.85),
    );
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        line(),
        const SizedBox(width: 10),
        const Text(
          'Jelajahi cerita lengkapnya di ReBatik',
          style: TextStyle(fontSize: 13, color: AppColors.storyHeroText),
        ),
        const SizedBox(width: 10),
        line(),
      ],
    );
  }
}

class _BrandButton extends StatelessWidget {
  const _BrandButton();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 8),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(999),
        gradient: const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [AppColors.storyBadgeStart, AppColors.storyActionEnd],
        ),
        boxShadow: const [
          BoxShadow(
            color: AppColors.deepBlackShadow,
            blurRadius: 8,
            offset: Offset(0, 3),
          ),
        ],
      ),
      child: const Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.menu_book_outlined, size: 20, color: AppColors.storyInk),
          SizedBox(width: 8),
          Text(
            'Batik Story',
            style: TextStyle(
              fontFamily: AppFonts.garamond,
              fontSize: 19,
              fontWeight: FontWeight.bold,
              color: AppColors.storyInk,
            ),
          ),
        ],
      ),
    );
  }
}

// Panel krem tepi bergelombang.
class _PanelClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    final w = size.width;
    final h = size.height;
    return Path()
      ..moveTo(0, 30)
      ..cubicTo(w * 0.18, 6, w * 0.34, 4, w * 0.5, 24)
      ..cubicTo(w * 0.68, 46, w * 0.84, 22, w, 20)
      ..lineTo(w, h - 34)
      ..cubicTo(w * 0.8, h - 6, w * 0.55, h - 30, w * 0.35, h - 18)
      ..cubicTo(w * 0.18, h - 8, w * 0.06, h - 26, 0, h - 24)
      ..close();
  }

  @override
  bool shouldReclip(covariant CustomClipper<Path> oldClipper) => false;
}
