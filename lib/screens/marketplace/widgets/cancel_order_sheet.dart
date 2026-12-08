import 'package:flutter/material.dart';

import 'package:rebatik_mobile/core/theme/app_colors.dart';
import 'package:rebatik_mobile/core/theme/app_fonts.dart';

import '../marketplace_style.dart';
import '../models/order.dart';
import '../services/marketplace_service.dart';
import 'order_widgets.dart';

// Bottom sheet "Batalkan pesanan?". Mengembalikan pesanan yang sudah
// dibatalkan bila berhasil, atau `null` bila pengguna memilih "Kembali".
Future<MarketplaceOrder?> showCancelOrderSheet(
  BuildContext context, {
  required MarketplaceOrder order,
  required MarketplaceService service,
}) {
  return showModalBottomSheet<MarketplaceOrder>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (_) => _CancelOrderSheet(order: order, service: service),
  );
}

class _CancelOrderSheet extends StatefulWidget {
  const _CancelOrderSheet({required this.order, required this.service});

  final MarketplaceOrder order;
  final MarketplaceService service;

  @override
  State<_CancelOrderSheet> createState() => _CancelOrderSheetState();
}

class _CancelOrderSheetState extends State<_CancelOrderSheet> {
  bool _busy = false;
  String? _error;

  Future<void> _confirm() async {
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final cancelled = await widget.service.cancelOrder(widget.order.id);
      if (mounted) Navigator.pop(context, cancelled);
    } on MarketplaceException catch (e) {
      if (mounted) {
        setState(() {
          _busy = false;
          _error = e.message;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final order = widget.order;
    return Container(
      padding: EdgeInsets.fromLTRB(
        20,
        10,
        20,
        24 + MediaQuery.paddingOf(context).bottom,
      ),
      decoration: const BoxDecoration(
        color: MarketplaceColors.summary,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        border: Border(
          top: BorderSide(color: MarketplaceColors.sheetBorder, width: 2),
        ),
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: AppColors.shareDragHandle,
                borderRadius: BorderRadius.circular(999),
              ),
            ),
            const SizedBox(height: 18),
            Container(
              width: 64,
              height: 64,
              decoration: BoxDecoration(
                color: AppColors.statusCancelled,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: AppColors.statusCancelled.withValues(alpha: 0.45),
                    spreadRadius: 6,
                  ),
                ],
              ),
              child: const Icon(
                Icons.remove_shopping_cart_outlined,
                size: 30,
                color: AppColors.danger,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              'KONFIRMASI PEMBATALAN · #${order.referenceCode}',
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 12,
                letterSpacing: 2,
                fontWeight: FontWeight.w600,
                color: AppColors.danger,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              'Batalkan ${order.productName}?',
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 30,
                height: 1.1,
                fontWeight: FontWeight.bold,
                color: AppColors.navbarInk,
              ),
            ),
            const SizedBox(height: 16),
            MarketplacePanel(
              padding: const EdgeInsets.all(12),
              radius: 16,
              child: Row(
                children: [
                  ProductThumb(url: order.productImageUrl, size: 60),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _Figure(
                      label: 'Jumlah produk',
                      value: '${order.quantity} buah',
                    ),
                  ),
                  Expanded(
                    child: _Figure(
                      label: 'Total harga',
                      value: formatRupiah(order.totalPrice),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            const Text(
              'Apakah Anda yakin ingin membatalkan pesanan ini? Stok produk '
              'akan dikembalikan ke katalog.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 17,
                height: 1.4,
                color: AppColors.brownDark,
              ),
            ),
            const SizedBox(height: 12),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
              decoration: BoxDecoration(
                color: AppColors.upcyclingSoft,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.border),
              ),
              child: const Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.info_outline,
                    size: 16,
                    color: AppColors.brownMuted,
                  ),
                  SizedBox(width: 7),
                  Flexible(
                    child: Text(
                      'Pesanan yang dibatalkan tidak bisa diaktifkan lagi.',
                      style: TextStyle(
                        fontSize: 14,
                        color: AppColors.brownMuted,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            if (_error != null) ...[
              const SizedBox(height: 12),
              Text(
                _error!,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                  color: AppColors.danger,
                ),
              ),
            ],
            const SizedBox(height: 18),
            Row(
              children: [
                Expanded(
                  flex: 2,
                  child: OutlinePillButton(
                    label: 'Kembali',
                    onPressed: _busy ? null : () => Navigator.pop(context),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  flex: 3,
                  child: FilledButton(
                    onPressed: _busy ? null : _confirm,
                    style: FilledButton.styleFrom(
                      minimumSize: const Size.fromHeight(52),
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      backgroundColor: AppColors.danger,
                      foregroundColor: AppColors.creamLight,
                      disabledBackgroundColor: AppColors.danger.withValues(
                        alpha: 0.6,
                      ),
                      disabledForegroundColor: AppColors.creamLight,
                      side: const BorderSide(color: AppColors.dangerHover),
                      textStyle: const TextStyle(
                        fontFamily: AppFonts.plusJakartaSans,
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    child: _busy
                        ? const SizedBox.square(
                            dimension: 18,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: AppColors.creamLight,
                            ),
                          )
                        : const Text(
                            'Ya, batalkan pesanan',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _Figure extends StatelessWidget {
  const _Figure({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(fontSize: 13, color: AppColors.brownMuted),
        ),
        Text(
          value,
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: AppColors.navbarInk,
          ),
        ),
      ],
    );
  }
}
