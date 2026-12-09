import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_gradients.dart';

class ReBatikPageBackground extends StatelessWidget {
  const ReBatikPageBackground({
    required this.child,
    this.topPadding = 18,
    super.key,
  });

  final Widget child;

  // Jarak krem di atas isi. Isi 0 supaya gambar hero menempel penuh ke atas.
  final double topPadding;

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: AppColors.storyMahogany,
      child: ClipRRect(
        borderRadius: const BorderRadius.vertical(top: Radius.circular(30)),
        child: DecoratedBox(
          decoration: const BoxDecoration(gradient: AppGradients.storySheet),
          child: SizedBox.expand(
            child: Padding(
              padding: EdgeInsets.only(top: topPadding),
              child: child,
            ),
          ),
        ),
      ),
    );
  }
}
