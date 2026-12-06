import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'package:rebatik_mobile/core/theme/app_colors.dart';

import '../../core/constants/app_assets.dart';
import '../../core/theme/app_fonts.dart';
import '../menu.dart';
import 'widgets/auth_scaffold.dart';
import 'widgets/auth_style.dart';
import 'widgets/auth_widgets.dart';

// Layar "Akun Berhasil Dibuat!" setelah registrasi sukses.
class RegisterSuccessPage extends StatelessWidget {
  const RegisterSuccessPage({super.key});

  void _start(BuildContext context) {
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const ReBatikPage()),
      (_) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    final circle = (size.width * 0.66).clamp(200.0, 300.0);

    return PopScope(
      canPop: false,
      child: AuthScaffold(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            const SizedBox(height: 22),
            const AuthLogo(iconSize: 62, fontSize: 36),
            const Spacer(flex: 2),
            TweenAnimationBuilder<double>(
              tween: Tween(begin: 0.6, end: 1),
              duration: const Duration(milliseconds: 900),
              curve: Curves.elasticOut,
              builder: (context, scale, child) =>
                  Transform.scale(scale: scale, child: child),
              child: SizedBox(
                width: circle + 60,
                height: circle + 36,
                child: Stack(
                  alignment: Alignment.center,
                  clipBehavior: Clip.none,
                  children: [
                    Container(
                      width: circle,
                      height: circle,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: AppColors.authSuccessHalo,
                          width: 2,
                        ),
                      ),
                    ),
                    Positioned(
                      top: 0,
                      child: Padding(
                        padding: const EdgeInsets.only(top: 22),
                        child: Image.asset(
                          AppAssets.smileRedMascot,
                          width: circle * 0.92,
                          height: circle * 0.92,
                        ),
                      ),
                    ),
                    Positioned(
                      right: 6,
                      top: 6,
                      child: CustomPaint(
                        size: const Size(60, 60),
                        painter: _SparklePainter(),
                      ),
                    ),
                    const Positioned(bottom: 0, child: _CheckBadge()),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 18),
            const Text(
              'Akun Berhasil Dibuat!',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: AppFonts.garamond,
                fontSize: 34,
                fontWeight: FontWeight.w800,
                color: AuthStyle.ink,
              ),
            ),
            const SizedBox(height: 10),
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 40),
              child: Text(
                'Selamat datang di ReBatik!\nSekarang kamu bisa menjelajahi berbagai fitur dan mulai berkreasi dengan batik.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontFamily: AppFonts.plusJakartaSans,
                  fontSize: 15.5,
                  height: 1.4,
                  color: AppColors.authSuccessInk,
                ),
              ),
            ),
            const SizedBox(height: 22),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: size.width * 0.14),
              child: AuthButton(
                label: 'Mulai Sekarang',
                gradient: AuthStyle.darkButton,
                onPressed: () => _start(context),
              ),
            ),
            const Spacer(flex: 2),
            SizedBox(height: size.height * 0.07),
          ],
        ),
      ),
    );
  }
}

// Lencana centang bergerigi berwarna oranye.
class _CheckBadge extends StatelessWidget {
  const _CheckBadge();

  @override
  Widget build(BuildContext context) {
    return Stack(
      alignment: Alignment.center,
      children: [
        const Icon(Icons.verified, size: 74, color: AppColors.card),
        ShaderMask(
          blendMode: BlendMode.srcIn,
          shaderCallback: (r) => AuthStyle.orangeButton.createShader(r),
          child: const Icon(Icons.verified, size: 66, color: Colors.white),
        ),
        const Icon(Icons.check_rounded, size: 40, color: Colors.white),
      ],
    );
  }
}

// Tiga garis kuning kilau di sisi kanan atas maskot.
class _SparklePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = AppColors.authConfetti
      ..strokeWidth = 7
      ..strokeCap = StrokeCap.round;
    final center = Offset(0, size.height);
    for (final angle in [-72.0, -40.0, -10.0]) {
      final rad = angle * math.pi / 180;
      final dir = Offset(math.cos(rad), math.sin(rad));
      canvas.drawLine(
        center + dir * (size.width * 0.55),
        center + dir * (size.width * 0.95),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
