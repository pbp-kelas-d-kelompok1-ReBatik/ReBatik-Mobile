import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../auth/services/auth_service.dart';
import '../../marketplace/marketplace_style.dart' show formatShortDate;
import '../models/rewards_voucher.dart';
import '../services/rewards_service.dart';
import '../utils/rewards_format.dart';
import 'rewards_widgets.dart';

class RewardsVouchersView extends StatefulWidget {
  const RewardsVouchersView({
    required this.onSectionChanged,
    required this.onSignIn,
    super.key,
  });

  final ValueChanged<RewardsSection> onSectionChanged;
  final VoidCallback onSignIn;

  @override
  State<RewardsVouchersView> createState() => RewardsVouchersViewState();
}

class RewardsVouchersViewState extends State<RewardsVouchersView> {
  final _service = const RewardsService();
  Future<List<RewardsRedemption>>? _vouchers;

  @override
  void initState() {
    super.initState();
    if (AuthSession.isLoggedIn) _vouchers = _service.fetchVouchers();
  }

  Future<void> refresh() async {
    final request = _service.fetchVouchers();
    setState(() {
      _vouchers = request;
    });
    try {
      await request;
    } on RewardsException {
      // The FutureBuilder displays the error and its retry action.
    }
  }

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: 14,
    children: [
      const RewardsHeading(
        title: 'Voucher Saya',
        description: 'Kode voucher yang sudah kamu tukarkan.',
      ),
      RewardsTabs(
        section: RewardsSection.vouchers,
        onChanged: widget.onSectionChanged,
      ),
      if (_vouchers == null)
        RewardsCard(
          child: TextButton(
            onPressed: widget.onSignIn,
            child: const Text('Masuk untuk melihat voucher'),
          ),
        )
      else
        FutureBuilder<List<RewardsRedemption>>(
          future: _vouchers,
          builder: (context, snapshot) {
            if (snapshot.connectionState != ConnectionState.done) {
              return const RewardsCard(child: Text('Memuat voucher…'));
            }
            final error = snapshot.error;
            if (error is RewardsException) {
              return RewardsCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(error.message),
                    TextButton(
                      onPressed: error.requiresLogin
                          ? widget.onSignIn
                          : refresh,
                      child: Text(
                        error.requiresLogin ? 'Masuk kembali' : 'Coba lagi',
                      ),
                    ),
                  ],
                ),
              );
            }
            final vouchers = snapshot.data ?? const <RewardsRedemption>[];
            if (vouchers.isEmpty) {
              return const RewardsCard(child: Text('Belum ada voucher.'));
            }
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 14,
              children: [
                for (final voucher in vouchers) _OwnedVoucher(voucher),
              ],
            );
          },
        ),
    ],
  );
}

class _OwnedVoucher extends StatelessWidget {
  const _OwnedVoucher(this.redemption);

  final RewardsRedemption redemption;

  @override
  Widget build(BuildContext context) {
    final discount = formatVoucherDiscount(redemption.discount);
    final code = redemption.code;
    final status = switch ((redemption.status, redemption.voucherStatus)) {
      ('CANCELLED', _) => 'Dibatalkan',
      (_, 'USED') => 'Sudah digunakan',
      (_, 'AVAILABLE') => 'Belum digunakan',
      ('PENDING', _) => 'Menunggu pemenuhan',
      _ => 'Selesai',
    };
    return RewardsCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 8,
        children: [
          RewardsSectionTitle(redemption.voucher.name),
          Text(
            discount == null ? status : 'Diskon $discount · $status',
            style: const TextStyle(fontSize: 17),
          ),
          if (code != null)
            SelectableText(
              code,
              style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
          Text(
            'Ditukar ${formatShortDate(redemption.redeemedAt)} · '
            '${formatRewardPoints(-redemption.pointsSpent)} poin',
            style: const TextStyle(fontSize: 15, color: AppColors.brownMuted),
          ),
          if (code != null &&
              redemption.status != 'CANCELLED' &&
              redemption.voucherStatus == 'AVAILABLE')
            const Text(
              'Gunakan kode saat checkout di Marketplace.',
              style: TextStyle(fontSize: 17),
            ),
        ],
      ),
    );
  }
}
