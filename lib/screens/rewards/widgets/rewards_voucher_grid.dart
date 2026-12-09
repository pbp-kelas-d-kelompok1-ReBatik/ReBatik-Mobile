import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../../core/api_config.dart';
import '../../../core/constants/app_assets.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_fonts.dart';
import '../../../core/widgets/primary_action_button.dart';
import '../models/rewards_voucher.dart';
import '../utils/rewards_format.dart';
import 'rewards_widgets.dart';

class RewardsVoucherGrid extends StatelessWidget {
  const RewardsVoucherGrid({
    required this.vouchers,
    required this.availablePoints,
    required this.onRedeem,
    super.key,
  });

  final List<RewardsVoucher> vouchers;
  final int? availablePoints;
  final ValueChanged<RewardsVoucher> onRedeem;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      const spacing = 8.0;
      final balance = availablePoints;
      final columns = constraints.maxWidth < 240 ? 1 : 2;
      final width = (constraints.maxWidth - spacing * (columns - 1)) / columns;
      return Wrap(
        spacing: spacing,
        runSpacing: spacing,
        children: [
          for (final (index, voucher) in vouchers.indexed)
            SizedBox(
              key: ValueKey(voucher.id),
              width: width,
              child: _VoucherCard(
                voucher,
                alternate: index.isOdd,
                onRedeem:
                    balance != null &&
                        balance >= voucher.pointsRequired &&
                        voucher.stock > 0
                    ? () => onRedeem(voucher)
                    : null,
              ),
            ),
        ],
      );
    },
  );
}

class _VoucherCard extends StatelessWidget {
  const _VoucherCard(
    this.voucher, {
    required this.alternate,
    required this.onRedeem,
  });

  final RewardsVoucher voucher;
  final bool alternate;
  final VoidCallback? onRedeem;

  @override
  Widget build(BuildContext context) {
    final discount = formatVoucherDiscount(voucher.discount);
    return RewardsCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 8,
        children: [
          _cover(),
          Text(
            voucher.name,
            style: const TextStyle(fontSize: 19, fontWeight: FontWeight.bold),
          ),
          Text(
            discount == null ? 'Voucher diskon' : 'Diskon $discount',
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
          Text(
            '${formatRewardPoints(voucher.pointsRequired)} poin · Kuota ${formatRewardPoints(voucher.stock)}',
            style: const TextStyle(color: AppColors.brownMuted, fontSize: 14),
          ),
          PrimaryActionButton(
            label: 'Tukar poin',
            expand: true,
            fontSize: 14,
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
            onPressed: onRedeem,
          ),
        ],
      ),
    );
  }

  Widget _cover() {
    final image = voucher.image;
    final fallback = ColoredBox(
      color: alternate ? AppColors.brownMuted : AppColors.homeBrown,
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          spacing: 4,
          children: [
            SvgPicture.asset(
              AppAssets.rewardsVoucher,
              excludeFromSemantics: true,
            ),
            const Text(
              'VOUCHER REBATIK',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: AppColors.navbarCream,
                fontFamily: AppFonts.plusJakartaSans,
                fontSize: 9,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
    return ClipRRect(
      borderRadius: BorderRadius.circular(10),
      child: SizedBox(
        height: 82,
        child: image == null || image.isEmpty
            ? fallback
            : Image.network(
                ApiConfig.uri('/').resolve(image).toString(),
                fit: BoxFit.cover,
                errorBuilder: (_, _, _) => fallback,
              ),
      ),
    );
  }
}
