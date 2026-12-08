import 'dart:math' as math;

import 'package:flutter/material.dart';

/// Latar halaman Marketplace yang meniru `.home-hero` di web.
///
/// Gradient dasar krem-peach sudah dipasang global di `main.dart`. Widget ini
/// hanya menambahkan cahaya radial, pola titik, dan ornamen bunga di sudut.
class MarketplaceBackdrop extends StatelessWidget {
  const MarketplaceBackdrop({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        const Positioned.fill(
          child: IgnorePointer(child: CustomPaint(painter: _BackdropPainter())),
        ),
        child,
      ],
    );
  }
}

class _BackdropPainter extends CustomPainter {
  const _BackdropPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;

    // Cahaya terang di kanan-tengah dan kiri-atas.
    canvas.drawRect(
      rect,
      Paint()
        ..shader = const RadialGradient(
          center: Alignment(0.56, -0.04),
          radius: 0.75,
          colors: [Color(0xE0FFF5DC), Color(0x59FFECD0), Color(0x00FFECD0)],
          stops: [0, 0.34, 0.61],
        ).createShader(rect),
    );
    canvas.drawRect(
      rect,
      Paint()
        ..shader = const RadialGradient(
          center: Alignment(-0.56, -0.56),
          radius: 0.7,
          colors: [Color(0xFFFFF3DF), Color(0x00FFF3DF)],
          stops: [0, 0.55],
        ).createShader(rect),
    );

    // Dua lapis pola titik.
    _dots(canvas, size, spacing: 38, offset: 0.15, color: const Color(0x59FFFFFF));
    _dots(canvas, size, spacing: 47, offset: 0.70, color: const Color(0x127E4B2B));

    // Ornamen bunga di kiri atas dan kanan bawah.
    paintFlorette(canvas, const Offset(-34, 46), 170, angle: -20 * math.pi / 180);
    paintFlorette(
      canvas,
      Offset(size.width + 20, size.height - 50),
      170,
      angle: 25 * math.pi / 180,
    );
  }

  void _dots(
    Canvas canvas,
    Size size, {
    required double spacing,
    required double offset,
    required Color color,
  }) {
    final paint = Paint()..color = color;
    for (var y = spacing * offset; y < size.height; y += spacing) {
      for (var x = spacing * offset; x < size.width; x += spacing) {
        canvas.drawCircle(Offset(x, y), 2, paint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Bunga delapan kelopak khas ReBatik; tiap kelopak berupa cincin elips.
/// Dipakai di latar Marketplace dan di segel Upcycled halaman detail.
void paintFlorette(
  Canvas canvas,
  Offset center,
  double size, {
  double angle = 0,
  Color color = const Color(0x29894E27), // #894E27, opasitas 16%
}) {
  final scale = size / 120;
  final paint = Paint()..color = color;

  canvas.save();
  canvas.translate(center.dx, center.dy);
  canvas.rotate(angle);
  canvas.scale(scale);

  for (var i = 0; i < 8; i++) {
    canvas.save();
    canvas.rotate(i * math.pi / 4);
    final petal = Path()
      ..fillType = PathFillType.evenOdd
      ..addOval(Rect.fromCenter(center: const Offset(0, -34), width: 26, height: 48))
      ..addOval(Rect.fromCenter(center: const Offset(0, -32), width: 12, height: 30));
    canvas.drawPath(petal, paint);
    canvas.restore();
  }

  final middle = Path()
    ..fillType = PathFillType.evenOdd
    ..addOval(Rect.fromCircle(center: Offset.zero, radius: 10))
    ..addOval(Rect.fromCircle(center: Offset.zero, radius: 5));
  canvas.drawPath(middle, paint);

  canvas.restore();
}
