import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../../core/api_config.dart';
import '../../../core/constants/app_assets.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_fonts.dart';
import '../../../core/widgets/primary_action_button.dart';
import '../../marketplace/marketplace_style.dart' show formatRupiah;
import '../utils/rewards_format.dart';
import '../models/rewards_voucher.dart';
import 'rewards_widgets.dart';

class RewardsVoucherGrid extends StatelessWidget {
  const RewardsVoucherGrid({required this.vouchers, super.key});

  final List<RewardsVoucher> vouchers;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      const spacing = 8.0;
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
              child: _VoucherCard(voucher, alternate: index.isOdd),
            ),
        ],
      );
    },
  );
}

class _VoucherCard extends StatelessWidget {
  const _VoucherCard(this.voucher, {required this.alternate});

  final RewardsVoucher voucher;
  final bool alternate;

  @override
  Widget build(BuildContext context) {
    final discount = voucher.discount;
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
            discount == null || !discount.isFinite
                ? 'Voucher diskon'
                : 'Diskon ${_formatDiscount(discount)}',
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
            onPressed: () => ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Penukaran poin sedang dikembangkan.'),
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _formatDiscount(num discount) {
    final parts = discount.toStringAsFixed(2).split('.');
    final rupiah = formatRupiah(int.parse(parts.first));
    return parts.last == '00' ? rupiah : '$rupiah,${parts.last}';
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
