import 'dart:async';

import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_fonts.dart';

/// Teks pembuka hero, sama dengan `ket1` di view web.
const String storyHeroTagline =
    'Jelajahi kisah di balik batik Indonesia. Kenali sejarah, filosofi, dan '
    'makna dari berbagai motif batik Nusantara.';

/// Hero halaman Batik Story: eyebrow, judul, ornamen, deskripsi, teks ketik,
/// dan tombol "Jelajahi Cerita Batik".
class StoryHero extends StatelessWidget {
  const StoryHero({super.key, required this.onExplore, this.animate = true});

  final VoidCallback onExplore;

  /// Animasi mengetik. Otomatis mati bila pengguna mengaktifkan reduce motion,
  /// seperti `prefers-reduced-motion` di web.
  final bool animate;

  @override
  Widget build(BuildContext context) {
    final reduceMotion = MediaQuery.disableAnimationsOf(context);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(22, 28, 22, 26),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            AppColors.homeBrownDark,
            AppColors.homeBrown,
            AppColors.homeBrownLight,
          ],
        ),
        boxShadow: const [
          BoxShadow(
            color: AppColors.cardShadow,
            blurRadius: 14,
            offset: Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        children: [
          const Text(
            'WARISAN · KREATIVITAS · MASA DEPAN',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 11,
              letterSpacing: 1.6,
              fontWeight: FontWeight.w700,
              color: AppColors.navbarGold,
            ),
          ),
          const SizedBox(height: 10),
          const Text.rich(
            TextSpan(
              children: [
                TextSpan(
                  text: 'BATIK ',
                  style: TextStyle(color: AppColors.navbarCream),
                ),
                TextSpan(
                  text: 'STORY',
                  style: TextStyle(color: AppColors.gold),
                ),
              ],
            ),
            textAlign: TextAlign.center,
            style: TextStyle(
              fontFamily: AppFonts.garamond,
              fontSize: 42,
              fontWeight: FontWeight.bold,
              height: 1.05,
            ),
          ),
          const SizedBox(height: 12),
          const _Ornament(),
          const SizedBox(height: 14),
          const Text(
            'Jelajahi kisah di balik setiap motif batik Nusantara. Temukan '
            'makna, sejarah, dan nilai budaya yang terus hidup dalam setiap '
            'helai kain.',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: AppColors.navbarText,
              fontSize: 14,
              height: 1.55,
            ),
          ),
          const SizedBox(height: 14),
          _TypingText(
            message: storyHeroTagline,
            animate: animate && !reduceMotion,
          ),
          const SizedBox(height: 20),
          FilledButton.icon(
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.gold,
              foregroundColor: AppColors.navbarInk,
              padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 14),
            ),
            onPressed: onExplore,
            icon: const Icon(Icons.menu_book, size: 18),
            label: const Text(
              'Jelajahi Cerita Batik',
              style: TextStyle(fontWeight: FontWeight.w700),
            ),
          ),
        ],
      ),
    );
  }
}

class _Ornament extends StatelessWidget {
  const _Ornament();

  @override
  Widget build(BuildContext context) {
    final line = Container(
      width: 48,
      height: 1.5,
      color: AppColors.navbarGold.withValues(alpha: 0.7),
    );
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        line,
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 10),
          child: Text(
            '✥',
            style: TextStyle(color: AppColors.navbarGold, fontSize: 18),
          ),
        ),
        line,
      ],
    );
  }
}

/// Teks yang diketik lalu dihapus berulang, mengikuti `typeWriter()` di
/// `batik_story.js`. Tinggi area dipertahankan agar layout tidak melompat.
class _TypingText extends StatefulWidget {
  const _TypingText({required this.message, required this.animate});

  final String message;
  final bool animate;

  @override
  State<_TypingText> createState() => _TypingTextState();
}

class _TypingTextState extends State<_TypingText> {
  Timer? _timer;
  int _length = 0;
  bool _deleting = false;

  @override
  void initState() {
    super.initState();
    if (widget.animate) {
      _timer = Timer(const Duration(milliseconds: 400), _tick);
    } else {
      _length = widget.message.length;
    }
  }

  void _tick() {
    if (!mounted) return;
    var delay = 65;
    setState(() {
      if (!_deleting) {
        _length++;
        if (_length >= widget.message.length) {
          _length = widget.message.length;
          _deleting = true;
          delay = 2400;
        }
      } else {
        _length--;
        delay = 30;
        if (_length <= 0) {
          _length = 0;
          _deleting = false;
          delay = 650;
        }
      }
    });
    _timer = Timer(Duration(milliseconds: delay), _tick);
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    const style = TextStyle(
      color: AppColors.navbarCream,
      fontSize: 14,
      fontStyle: FontStyle.italic,
      height: 1.5,
    );
    final visible = widget.message.substring(0, _length);

    return Semantics(
      label: widget.message,
      child: ExcludeSemantics(
        child: Stack(
          children: [
            Opacity(
              opacity: 0,
              child: SizedBox(
                width: double.infinity,
                child: Text(
                  '${widget.message}|',
                  textAlign: TextAlign.center,
                  style: style,
                ),
              ),
            ),
            SizedBox(
              width: double.infinity,
              child: Text(
                widget.animate ? '$visible|' : visible,
                textAlign: TextAlign.center,
                style: style,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
