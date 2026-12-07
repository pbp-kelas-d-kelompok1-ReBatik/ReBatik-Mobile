import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/constants/app_assets.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_fonts.dart';
import '../../core/widgets/rebatik_scaffold.dart';
import 'models/custom_models.dart';
import 'models/payment_methods.dart';
import 'order_confirmation_page.dart';
import 'widgets/custom_widgets.dart';

const _days = ['Sen', 'Sel', 'Rab', 'Kam', 'Jum', 'Sab', 'Min'];
const _months = [
  'Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun',
  'Jul', 'Agu', 'Sep', 'Okt', 'Nov', 'Des',
];

// Format batas waktu, mis. "Sen, 8 Des 2026, 17.30 WIB".
String formatDeadlineWib(DateTime time) {
  final wib = time.toUtc().add(const Duration(hours: 7));
  final hh = wib.hour.toString().padLeft(2, '0');
  final mm = wib.minute.toString().padLeft(2, '0');
  return '${_days[wib.weekday - 1]}, ${wib.day} ${_months[wib.month - 1]} '
      '${wib.year}, $hh.$mm WIB';
}

// Format sisa waktu "HH:MM:SS".
String formatCountdown(Duration d) {
  final left = d.isNegative ? Duration.zero : d;
  String two(int n) => n.toString().padLeft(2, '0');
  return '${two(left.inHours)}:${two(left.inMinutes % 60)}:'
      '${two(left.inSeconds % 60)}';
}

// Halaman setelah pesanan dibuat: total, langkah bayar, dan batas waktu.
class PaymentInstructionPage extends StatefulWidget {
  const PaymentInstructionPage({required this.order, this.now, super.key});

  final BatikOrder order;

  // Untuk pengujian; default waktu saat ini.
  final DateTime Function()? now;

  @override
  State<PaymentInstructionPage> createState() =>
      _PaymentInstructionPageState();
}

class _PaymentInstructionPageState extends State<PaymentInstructionPage> {
  Timer? _ticker;
  bool _reported = false;

  DateTime _now() => (widget.now ?? DateTime.now)();

  late final PaymentMethodInfo _method = paymentMethodFor(
    widget.order.paymentMethod,
  );
  late final DateTime _deadline =
      (widget.order.createdAt ?? _now()).add(kPaymentDeadline);

  @override
  void initState() {
    super.initState();
    if (_method.needsProof) {
      _ticker = Timer.periodic(const Duration(seconds: 1), (_) {
        if (mounted) setState(() {});
      });
    }
  }

  @override
  void dispose() {
    _ticker?.cancel();
    super.dispose();
  }

  Future<void> _copy(String number) async {
    await Clipboard.setData(
      ClipboardData(text: number.replaceAll(' ', '')),
    );
    if (mounted) showCustomSnack(context, 'Nomor disalin.');
  }

  Future<void> _paid() async {
    await showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.creamLight,
        title: const Text(
          'Terima kasih!',
          style: TextStyle(
            color: AppColors.brownDark,
            fontFamily: AppFonts.garamond,
            fontWeight: FontWeight.bold,
          ),
        ),
        content: const Text(
          'Admin akan memeriksa pembayaranmu secara manual lalu memperbarui '
          'status pesanan. Unggah bukti pembayaran otomatis belum tersedia '
          'di versi ini; simpan buktinya sampai pesananmu dikonfirmasi.',
        ),
        actions: [
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: AppColors.button),
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Mengerti'),
          ),
        ],
      ),
    );
    if (mounted) setState(() => _reported = true);
  }

  void _openDetail() {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) =>
            OrderConfirmationPage(order: widget.order, fromHistory: true),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final order = widget.order;
    final total = rupiah(order.totalPrice);

    return ReBatikScaffold(
      title: 'Instruksi Pembayaran',
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
        children: [
          _successCard(order),
          _totalCard(order),
          _methodCard(),
          _stepsCard(total),
          if (_method.needsProof) _deadlineCard(),
          _buttons(),
        ],
      ),
    );
  }

  Widget _card({required Widget child, EdgeInsets? padding}) => Container(
    width: double.infinity,
    margin: const EdgeInsets.only(bottom: 14),
    padding: padding ?? const EdgeInsets.all(16),
    decoration: BoxDecoration(
      color: AppColors.card,
      borderRadius: BorderRadius.circular(18),
      border: Border.all(color: AppColors.border),
      boxShadow: const [
        BoxShadow(
          color: AppColors.cardShadow,
          blurRadius: 8,
          offset: Offset(0, 3),
        ),
      ],
    ),
    child: child,
  );

  Widget _title(IconData icon, String text) => Row(
    children: [
      Icon(icon, color: AppColors.homeBrown, size: 26),
      const SizedBox(width: 10),
      Text(
        text,
        style: const TextStyle(
          color: AppColors.brownDark,
          fontFamily: AppFonts.garamond,
          fontSize: 19,
          fontWeight: FontWeight.bold,
        ),
      ),
    ],
  );

  Widget _successCard(BatikOrder order) {
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.fromLTRB(8, 12, 12, 12),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFFFBE9C8), AppColors.creamLight],
        ),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          Image.asset(AppAssets.happyMascot, height: 96),
          const SizedBox(width: 6),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Row(
                  children: [
                    Icon(Icons.check_circle, color: AppColors.homeGold),
                    SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        'Pesanan Berhasil Dibuat!',
                        style: TextStyle(
                          color: AppColors.homeBrownDark,
                          fontFamily: AppFonts.garamond,
                          fontSize: 19,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                const Text(
                  'Nomor Pesanan',
                  style: TextStyle(color: AppColors.brownMuted, fontSize: 12.5),
                ),
                const SizedBox(height: 4),
                InkWell(
                  borderRadius: BorderRadius.circular(20),
                  onTap: () => _copy(order.code),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 7,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.copy_rounded,
                          size: 16,
                          color: AppColors.homeBrown,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          order.code,
                          style: const TextStyle(
                            color: AppColors.homeBrownDark,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _line(String label, String value, {Color? color}) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 3),
    child: Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Flexible(
          child: Text(label, style: TextStyle(color: color)),
        ),
        const SizedBox(width: 8),
        Text(value, style: TextStyle(color: color)),
      ],
    ),
  );

  Widget _totalCard(BatikOrder order) {
    final discount = order.discountAmount;
    final voucher = order.voucherCode.isEmpty
        ? 'Voucher'
        : order.voucherCode.replaceFirst('REBATIK ', '');
    final percent = order.subtotal == 0
        ? 0
        : (discount * 100 / order.subtotal).round();

    return _card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(child: _title(Icons.receipt_long_outlined, 'Total Pembayaran')),
              if (discount > 0)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.button,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Text(
                    'Hemat $percent%',
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 12.5,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 10),
          _line(
            'Subtotal Produk (${order.quantity} ${order.unit})',
            rupiah(order.subtotal),
          ),
          if (discount > 0)
            _line(
              'Diskon Voucher ($voucher)',
              '- ${rupiah(discount)}',
              color: AppColors.statusCompletedText,
            ),
          const Divider(height: 22),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Total Akhir',
                style: TextStyle(
                  color: AppColors.brownDark,
                  fontFamily: AppFonts.garamond,
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFFFBE9C8),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Text(
                  rupiah(order.totalPrice),
                  style: const TextStyle(
                    color: AppColors.brownDark,
                    fontFamily: AppFonts.garamond,
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _methodCard() {
    return _card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _title(Icons.account_balance_wallet_outlined, 'Metode Pembayaran'),
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: AppColors.button),
            ),
            child: Row(
              children: [
                Icon(_method.icon, color: AppColors.homeBrown, size: 30),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _method.label,
                        style: const TextStyle(
                          color: AppColors.homeBrownDark,
                          fontFamily: AppFonts.garamond,
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                      Text(
                        _method.subtitle,
                        style: const TextStyle(
                          color: AppColors.brownMuted,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
                if (_method.badge != null)
                  Text(
                    _method.badge!,
                    style: const TextStyle(
                      color: AppColors.button,
                      fontWeight: FontWeight.w800,
                      fontSize: 16,
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _stepsCard(String total) {
    final steps = _method.steps(total);
    return _card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _title(Icons.local_shipping_outlined, 'Langkah Pembayaran'),
          const SizedBox(height: 12),
          for (var i = 0; i < steps.length; i++)
            IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Column(
                    children: [
                      CircleAvatar(
                        radius: 14,
                        backgroundColor: AppColors.homeGold,
                        child: Text(
                          '${i + 1}',
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      if (i < steps.length - 1)
                        Expanded(
                          child: Container(
                            width: 2,
                            color: AppColors.homeGold,
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.only(bottom: 14, top: 4),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(steps[i], style: const TextStyle(height: 1.3)),
                          if (i == 0 && _method.accountNumber != null)
                            _accountBox(),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget _accountBox() {
    return Container(
      margin: const EdgeInsets.only(top: 8),
      padding: const EdgeInsets.fromLTRB(12, 10, 10, 10),
      decoration: BoxDecoration(
        color: const Color(0xFFFBE9C8),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _method.accountNumber!,
                  style: const TextStyle(
                    color: AppColors.homeBrownDark,
                    fontFamily: AppFonts.garamond,
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  'a.n. ${_method.accountName}',
                  style: const TextStyle(
                    color: AppColors.brownMuted,
                    fontSize: 12.5,
                  ),
                ),
              ],
            ),
          ),
          FilledButton.icon(
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.homeBrown,
              padding: const EdgeInsets.symmetric(horizontal: 12),
            ),
            onPressed: () => _copy(_method.accountNumber!),
            icon: const Icon(Icons.copy_rounded, size: 16),
            label: const Text('Salin Nomor', style: TextStyle(fontSize: 12.5)),
          ),
        ],
      ),
    );
  }

  Widget _deadlineCard() {
    final left = _deadline.difference(_now());
    return _card(
      padding: const EdgeInsets.all(14),
      child: Row(
        children: [
          const Icon(Icons.info_outline, color: AppColors.homeGold),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Batas Waktu Pembayaran',
                  style: TextStyle(
                    color: AppColors.homeBrownDark,
                    fontFamily: AppFonts.garamond,
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
                const Text(
                  'Selesaikan pembayaran sebelum:',
                  style: TextStyle(fontSize: 12, color: AppColors.brownMuted),
                ),
                const SizedBox(height: 4),
                Text(
                  formatDeadlineWib(_deadline),
                  style: const TextStyle(
                    color: AppColors.homeBrownDark,
                    fontWeight: FontWeight.bold,
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: AppColors.button),
            ),
            child: Column(
              children: [
                const Text('Sisa Waktu', style: TextStyle(fontSize: 11)),
                Text(
                  left.isNegative ? 'Habis' : formatCountdown(left),
                  style: const TextStyle(
                    color: AppColors.homeBrownDark,
                    fontFamily: AppFonts.garamond,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buttons() {
    final paidButton = FilledButton.icon(
      style: FilledButton.styleFrom(
        backgroundColor: AppColors.homeBrown,
        padding: const EdgeInsets.symmetric(vertical: 16),
        shape: const StadiumBorder(),
      ),
      onPressed: _reported ? null : _paid,
      icon: Icon(_reported ? Icons.check : Icons.upload_rounded, size: 20),
      label: FittedBox(
        fit: BoxFit.scaleDown,
        child: Text(_reported ? 'Menunggu Verifikasi' : 'Saya Sudah Membayar'),
      ),
    );
    final detailButton = OutlinedButton.icon(
      style: OutlinedButton.styleFrom(
        foregroundColor: AppColors.homeBrownDark,
        side: const BorderSide(color: AppColors.button),
        padding: const EdgeInsets.symmetric(vertical: 16),
        shape: const StadiumBorder(),
      ),
      onPressed: _openDetail,
      icon: const Icon(Icons.shopping_bag_outlined, size: 20),
      label: const FittedBox(
        fit: BoxFit.scaleDown,
        child: Text('Lihat Detail Pesanan'),
      ),
    );
    if (!_method.needsProof) return SizedBox(width: double.infinity, child: detailButton);
    return Row(
      children: [
        Expanded(child: paidButton),
        const SizedBox(width: 10),
        Expanded(child: detailButton),
      ],
    );
  }
}
