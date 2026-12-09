import 'package:flutter/material.dart';

import '../../../core/constants/app_assets.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_fonts.dart';
import '../models/rewards_overview.dart';
import '../models/rewards_voucher.dart';
import '../services/rewards_service.dart';
import '../utils/rewards_format.dart';
import 'rewards_widgets.dart';

class RewardsRedemptionFlow extends StatefulWidget {
  const RewardsRedemptionFlow({
    required this.voucher,
    required this.overview,
    required this.overviewStatus,
    required this.redeem,
    required this.onRefresh,
    required this.onSectionChanged,
    required this.onSignIn,
    super.key,
  });

  final RewardsVoucher voucher;
  final Future<RewardsOverview>? overview;
  final Widget? Function(AsyncSnapshot<RewardsOverview>) overviewStatus;
  final Future<RewardsRedemption> Function(int) redeem;
  final VoidCallback onRefresh;
  final ValueChanged<RewardsSection> onSectionChanged;
  final VoidCallback onSignIn;

  @override
  State<RewardsRedemptionFlow> createState() => _RewardsRedemptionFlowState();
}

class _RewardsRedemptionFlowState extends State<RewardsRedemptionFlow> {
  bool _submitting = false;
  RewardsException? _error;
  RewardsRedemption? _result;

  void _backToCatalog() => widget.onSectionChanged(RewardsSection.catalog);
  void _showVouchers() => widget.onSectionChanged(RewardsSection.vouchers);

  Future<void> _confirm() async {
    if (_submitting || _error?.outcomeUnknown == true) return;
    setState(() {
      _submitting = true;
      _error = null;
    });
    try {
      final result = await widget.redeem(widget.voucher.id);
      if (!mounted) return;
      setState(() {
        _result = result;
        _submitting = false;
      });
      widget.onRefresh();
    } on RewardsException catch (error) {
      if (!mounted) return;
      setState(() {
        _error = error;
        _submitting = false;
      });
      if (error.outcomeUnknown) widget.onRefresh();
    }
  }

  @override
  Widget build(BuildContext context) {
    final result = _result;
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && !_submitting) _backToCatalog();
      },
      child: result == null
          ? FutureBuilder<RewardsOverview>(
              future: widget.overview,
              builder: (context, snapshot) => _confirmation(snapshot),
            )
          : _success(result),
    );
  }

  Widget _confirmation(AsyncSnapshot<RewardsOverview> snapshot) {
    final voucher = widget.voucher;
    final discount = formatVoucherDiscount(voucher.discount);
    final balance = snapshot.data?.availablePoints;
    final remaining = balance == null ? null : balance - voucher.pointsRequired;
    final error = _error;
    final balanceReady =
        snapshot.connectionState == ConnectionState.done && !snapshot.hasError;
    final canConfirm = balanceReady && remaining != null && remaining >= 0;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 14,
      children: [
        const RewardsHeading(
          title: 'Tukar voucher ini?',
          description: 'Periksa detail penukaran sebelum melanjutkan.',
        ),
        RewardsCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 8,
            children: [
              RewardsSectionTitle(voucher.name),
              if (discount != null)
                Text('Nilai diskon · $discount', style: _detailStyle),
              Text(
                'Biaya penukaran · ${formatRewardPoints(voucher.pointsRequired)} poin',
                style: _detailStyle,
              ),
              if (balance != null)
                Text(
                  'Saldo sebelum penukaran · ${formatRewardPoints(balance)} poin',
                  style: _detailStyle,
                ),
              if (remaining != null)
                Text(
                  remaining < 0
                      ? 'Poin belum cukup untuk voucher ini.'
                      : 'Sisa setelah penukaran · ${formatRewardPoints(remaining)} poin',
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ?widget.overviewStatus(snapshot),
              if (error != null)
                Semantics(liveRegion: true, child: Text(error.message)),
            ],
          ),
        ),
        Row(
          spacing: 8,
          children: [
            Expanded(
              child: _RedemptionButton(
                label: 'Batal',
                onPressed: _submitting ? null : _backToCatalog,
              ),
            ),
            Expanded(
              child: _RedemptionButton(
                label: error?.outcomeUnknown == true
                    ? 'Lihat Voucher Saya'
                    : error?.requiresLogin == true
                    ? 'Masuk kembali'
                    : _submitting
                    ? 'Sedang menukar…'
                    : 'Konfirmasi dan tukar',
                onPressed: error?.outcomeUnknown == true
                    ? _showVouchers
                    : error?.requiresLogin == true
                    ? widget.onSignIn
                    : canConfirm && !_submitting
                    ? _confirm
                    : null,
                primary: true,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _success(RewardsRedemption result) {
    final discount = formatVoucherDiscount(result.discount);
    final code = result.code;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 14,
      children: [
        RewardsHeading(
          title: 'Penukaran Berhasil!',
          description: code == null
              ? 'Lihat detail penukaran di Voucher Saya.'
              : 'Vouchermu siap dipakai di Marketplace.',
        ),
        RewardsCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 8,
            children: [
              Center(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: SizedBox.square(
                    dimension: 100,
                    child: Transform.scale(
                      scale: 1.48,
                      alignment: const Alignment(0, 0.2),
                      child: Image.asset(
                        AppAssets.happyMascot,
                        fit: BoxFit.contain,
                        excludeFromSemantics: true,
                      ),
                    ),
                  ),
                ),
              ),
              Text(
                discount == null
                    ? result.voucher.name
                    : '${result.voucher.name} · Diskon $discount',
                style: const TextStyle(
                  fontSize: 21,
                  fontWeight: FontWeight.bold,
                ),
              ),
              if (code != null)
                SelectableText(
                  code,
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              _RedemptionButton(
                label: 'Lihat Voucher Saya',
                onPressed: _showVouchers,
                primary: true,
              ),
              _RedemptionButton(
                label: 'Kembali ke katalog',
                onPressed: _backToCatalog,
              ),
            ],
          ),
        ),
      ],
    );
  }

  static const _detailStyle = TextStyle(fontSize: 17);
}

class _RedemptionButton extends StatelessWidget {
  const _RedemptionButton({
    required this.label,
    required this.onPressed,
    this.primary = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final bool primary;

  @override
  Widget build(BuildContext context) => FilledButton(
    onPressed: onPressed,
    style: FilledButton.styleFrom(
      backgroundColor: primary ? AppColors.homeBrown : AppColors.homeCream,
      foregroundColor: primary ? AppColors.homeCream : AppColors.navbarInk,
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
      minimumSize: const Size(0, 44),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      textStyle: const TextStyle(
        fontFamily: AppFonts.plusJakartaSans,
        fontSize: 12,
        fontWeight: FontWeight.bold,
      ),
    ),
    child: Text(label, textAlign: TextAlign.center),
  );
}
