import 'package:flutter/material.dart';

import '../constants/app_assets.dart';
import '../theme/app_colors.dart';

// Ukuran standar semua navbar atas ReBatik, supaya tinggi dan logonya sama
// di setiap halaman.
const double kRebatikToolbarHeight = 72;
const double kRebatikLogoSize = 46;

// Logo ReBatik bulat berbingkai emas untuk navbar atas.
class RebatikLogoBadge extends StatelessWidget {
  const RebatikLogoBadge({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: kRebatikLogoSize,
      height: kRebatikLogoSize,
      padding: const EdgeInsets.all(5),
      decoration: BoxDecoration(
        color: AppColors.headerSurface,
        shape: BoxShape.circle,
        border: Border.all(color: AppColors.brandOutline, width: 2.5),
      ),
      child: Image.asset(AppAssets.logo, semanticLabel: 'Logo ReBatik'),
    );
  }
}
