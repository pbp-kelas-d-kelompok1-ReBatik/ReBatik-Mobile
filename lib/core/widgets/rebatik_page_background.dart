import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_gradients.dart';

class ReBatikPageBackground extends StatelessWidget {
  const ReBatikPageBackground({required this.child, super.key});

  final Widget child;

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
              padding: const EdgeInsets.only(top: 18),
              child: child,
            ),
          ),
        ),
      ),
    );
  }
}
