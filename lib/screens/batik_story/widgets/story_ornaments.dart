import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../core/constants/app_assets.dart';
import '../../../core/theme/app_colors.dart';

// Ornamen bunga emas di sudut.
class StoryOrnament extends StatelessWidget {
  const StoryOrnament({
    super.key,
    this.alignment = Alignment.bottomLeft,
    this.width = 120,
    this.height = 120,
    this.opacity = 0.9,
  });

  // Sudut tempat ornamen menempel.
  final Alignment alignment;
  final double width;
  final double height;
  final double opacity;

  @override
  Widget build(BuildContext context) {
    final flipX = alignment.x > 0;
    final flipY = alignment.y < 0;
    return IgnorePointer(
      child: ExcludeSemantics(
        child: SizedBox(
          width: width,
          height: height,
          child: Opacity(
            opacity: opacity,
            child: Transform.flip(
              flipX: flipX,
              flipY: flipY,
              child: ClipRect(
                child: Image.asset(
                  AppAssets.storyOrnament,
                  fit: BoxFit.cover,
                  alignment: Alignment.bottomLeft,
                  errorBuilder: (context, error, stackTrace) =>
                      const SizedBox.shrink(),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// Garis emas pemisah.
class StoryDivider extends StatelessWidget {
  const StoryDivider({
    super.key,
    this.lineWidth = 56,
    this.color = AppColors.storyGold,
  });

  final double lineWidth;
  final Color color;

  @override
  Widget build(BuildContext context) {
    Widget line(bool reverse) => Container(
      width: lineWidth,
      height: 1.4,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: reverse
              ? [color, color.withValues(alpha: 0)]
              : [color.withValues(alpha: 0), color],
        ),
      ),
    );
    return ExcludeSemantics(
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          line(false),
          const SizedBox(width: 8),
          CustomPaint(
            size: const Size(18, 18),
            painter: _DiamondPainter(color),
          ),
          const SizedBox(width: 8),
          line(true),
        ],
      ),
    );
  }
}

class _DiamondPainter extends CustomPainter {
  _DiamondPainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    final paint = Paint()..color = color;
    final r = size.width * 0.3;
    final path = Path()
      ..moveTo(c.dx, c.dy - r)
      ..lineTo(c.dx + r, c.dy)
      ..lineTo(c.dx, c.dy + r)
      ..lineTo(c.dx - r, c.dy)
      ..close();
    canvas.drawPath(path, paint);
    final dot = size.width * 0.09;
    final reach = size.width * 0.43;
    for (final o in [
      Offset(c.dx, c.dy - reach),
      Offset(c.dx + reach, c.dy),
      Offset(c.dx, c.dy + reach),
      Offset(c.dx - reach, c.dy),
    ]) {
      canvas.drawCircle(o, dot, paint);
    }
  }

  @override
  bool shouldRepaint(covariant _DiamondPainter oldDelegate) =>
      oldDelegate.color != color;
}

// Logo ReBatik dalam lingkaran krem berbingkai emas (app bar & kartu share).
class StoryLogoMark extends StatelessWidget {
  const StoryLogoMark({super.key, this.size = 36});

  final double size;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'Logo ReBatik',
      image: true,
      child: Container(
        width: size,
        height: size,
        padding: EdgeInsets.all(size * 0.14),
        decoration: BoxDecoration(
          color: AppColors.navbarCream,
          shape: BoxShape.circle,
          border: Border.all(
            color: AppColors.storyGold,
            width: size >= 40 ? 2 : 1.5,
          ),
        ),
        child: Image.asset(AppAssets.logo, fit: BoxFit.contain),
      ),
    );
  }
}

// Bunga emas dekoratif (pojok kartu).
class StoryFlowerMark extends StatelessWidget {
  const StoryFlowerMark({super.key, this.size = 34});

  final double size;

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: CustomPaint(size: Size.square(size), painter: _FlowerPainter()),
    );
  }
}

class _FlowerPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    final r = size.width / 2;
    final fill = Paint()
      ..shader = const RadialGradient(
        colors: [AppColors.storyGoldLight, AppColors.storyGold],
      ).createShader(Rect.fromCircle(center: c, radius: r));
    final line = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = size.width * 0.03
      ..color = AppColors.storyGoldDeep;

    for (var i = 0; i < 8; i++) {
      canvas.save();
      canvas.translate(c.dx, c.dy);
      canvas.rotate(i * math.pi / 4);
      final petal = Rect.fromCenter(
        center: Offset(0, -r * 0.58),
        width: r * 0.62,
        height: r * 0.92,
      );
      canvas.drawOval(petal, fill);
      canvas.drawOval(petal, line);
      canvas.restore();
    }
    canvas.drawCircle(c, r * 0.24, Paint()..color = AppColors.storyMahogany);
    canvas.drawCircle(c, r * 0.14, Paint()..color = AppColors.storyGold);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

// Pola Kawung buat pengganti foto motif.
class KawungPattern extends StatelessWidget {
  const KawungPattern({super.key, this.cell = 46});

  // Ukuran satu sel pola.
  final double cell;

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: CustomPaint(
        painter: _KawungPainter(cell),
        child: const SizedBox.expand(),
      ),
    );
  }
}

class _KawungPainter extends CustomPainter {
  _KawungPainter(this.cell);

  final double cell;

  static const _petal = AppColors.kawungPetal;
  static const _ground = AppColors.storyMahogany;

  void _lens(
    Canvas canvas,
    Offset a,
    Offset b,
    double bulge,
    Paint fill,
    Paint stroke,
  ) {
    final mid = Offset.lerp(a, b, 0.5)!;
    final d = b - a;
    final n = Offset(-d.dy, d.dx) / d.distance;
    final path = Path()
      ..moveTo(a.dx, a.dy)
      ..quadraticBezierTo(
        mid.dx + n.dx * bulge * 2,
        mid.dy + n.dy * bulge * 2,
        b.dx,
        b.dy,
      )
      ..quadraticBezierTo(
        mid.dx - n.dx * bulge * 2,
        mid.dy - n.dy * bulge * 2,
        a.dx,
        a.dy,
      );
    canvas.drawPath(path, fill);
    canvas.drawPath(path, stroke);
  }

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(Offset.zero & size, Paint()..color = _ground);
    canvas.clipRect(Offset.zero & size);

    final fill = Paint()..color = _petal;
    final stroke = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = math.max(1, cell * 0.035)
      ..color = _ground;
    final dot = Paint()..color = _petal;
    final bulge = cell * 0.2;

    final cols = (size.width / cell).ceil() + 1;
    final rows = (size.height / cell).ceil() + 1;
    for (var j = -1; j <= rows; j++) {
      for (var i = -1; i <= cols; i++) {
        final v = Offset(i * cell, j * cell);
        _lens(canvas, v, v + Offset(cell, 0), bulge, fill, stroke);
        _lens(canvas, v, v + Offset(0, cell), bulge, fill, stroke);
      }
    }
    for (var j = -1; j <= rows; j++) {
      for (var i = -1; i <= cols; i++) {
        canvas.drawCircle(Offset(i * cell, j * cell), cell * 0.045, stroke);
        canvas.drawCircle(
          Offset(i * cell + cell / 2, j * cell + cell / 2),
          cell * 0.04,
          dot,
        );
      }
    }
  }

  @override
  bool shouldRepaint(covariant _KawungPainter oldDelegate) =>
      oldDelegate.cell != cell;
}

// Ilustrasi candi & awan.
class TempleSilhouette extends StatelessWidget {
  const TempleSilhouette({super.key, this.width = 170});

  final double width;

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: ExcludeSemantics(
        child: Image.asset(
          AppAssets.storyTemple,
          width: width,
          fit: BoxFit.contain,
          errorBuilder: (context, error, stackTrace) => SizedBox(width: width),
        ),
      ),
    );
  }
}
