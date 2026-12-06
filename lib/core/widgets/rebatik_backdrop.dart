import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../constants/app_assets.dart';
import '../theme/app_colors.dart';
import '../theme/app_gradients.dart';

/// Latar ReBatik dengan gradasi, pola titik, dan ornamen bunga.
class ReBatikBackdrop extends StatelessWidget {
  const ReBatikBackdrop({required this.child, this.expand = true, super.key});

  final Widget child;

  /// Set to false when the backdrop scrolls with its content.
  final bool expand;

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: expand ? StackFit.expand : StackFit.loose,
      children: [
        const Positioned.fill(
          child: DecoratedBox(
            decoration: BoxDecoration(gradient: AppGradients.hero),
          ),
        ),
        const Positioned.fill(
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: RadialGradient(
                center: Alignment(-0.58, -0.42),
                radius: 0.66,
                colors: [AppColors.creamLight, AppColors.heroFade],
              ),
            ),
          ),
        ),
        const Positioned.fill(
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: RadialGradient(
                center: Alignment(0.73, 0.13),
                radius: 0.50,
                colors: [AppColors.heroGlow, AppColors.heroFade],
              ),
            ),
          ),
        ),
        Positioned.fill(
          child: FittedBox(
            fit: BoxFit.cover,
            alignment: Alignment.topCenter,
            child: SvgPicture.asset(
              AppAssets.backgroundDots,
              width: 390,
              height: 1030,
            ),
          ),
        ),
        const Positioned(
          top: -100,
          left: -92,
          child: _CornerFlower(angle: -0.35),
        ),
        const Positioned(
          bottom: -112,
          right: -90,
          child: _CornerFlower(angle: 0.44),
        ),
        child,
      ],
    );
  }
}

class _CornerFlower extends StatelessWidget {
  const _CornerFlower({required this.angle});

  final double angle;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: Transform.rotate(
      angle: angle,
      child: Opacity(
        opacity: 0.16,
        child: SvgPicture.asset(
          AppAssets.cornerFlower,
          width: 190.26,
          height: 210,
        ),
      ),
    ),
  );
}
