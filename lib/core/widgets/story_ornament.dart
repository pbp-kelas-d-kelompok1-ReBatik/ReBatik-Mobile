import 'package:flutter/material.dart';

import '../constants/app_assets.dart';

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
