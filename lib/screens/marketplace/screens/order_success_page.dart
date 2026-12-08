import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:rebatik_mobile/core/constants/app_assets.dart';
import 'package:rebatik_mobile/core/theme/app_colors.dart';
import 'package:rebatik_mobile/core/widgets/primary_action_button.dart';
import 'package:rebatik_mobile/core/widgets/rebatik_backdrop.dart';
import 'package:rebatik_mobile/core/widgets/rebatik_home_app_bar.dart';

import '../marketplace_style.dart';
import '../models/order.dart';
import '../widgets/order_widgets.dart';
import 'order_detail_page.dart';

// Halaman setelah checkout berhasil. Dibuka dengan pushReplacement dari
// Detail Produk, jadi "Belanja Lagi" (pop) kembali ke katalog.
class OrderSuccessPage extends StatelessWidget {
  const OrderSuccessPage({super.key, required this.order});

  final MarketplaceOrder order;

  void _copyCode(BuildContext context) {
    Clipboard.setData(ClipboardData(text: order.referenceCode));
    ScaffoldMessenger.of(context)
        .showSnackBar(const SnackBar(content: Text('Kode pesanan disalin.')));
  }

  @override
  Widget build(BuildContext context) {
    final point = order.dropoffPoint;
    return Scaffold(
      appBar: const RebatikHomeAppBar(subtitle: 'Pesanan Berhasil'),
      bottomNavigationBar: MarketplaceBottomBar(
        child: Row(
          children: [
            Expanded(
              flex: 2,
              child: OutlinePillButton(
                label: 'Belanja Lagi',
                onPressed: () => Navigator.pop(context),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              flex: 3,
              child: PrimaryActionButton(
                label: 'Lihat Detail Pesanan',
                expand: true,
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 16,
                ),
                fontSize: 15,
                onPressed: () => Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(
                    builder: (_) => OrderDetailPage(orderId: order.id),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
      body: ReBatikBackdrop(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 24),
          children: [
            Center(
              child: Container(
                width: 128,
                height: 128,
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [
                      Color(0xFFFFF7E6),
                      Color(0xD9FFF3DF),
                      Color(0x00FFF3DF),
                    ],
                    stops: [0, 0.55, 0.72],
                  ),
                ),
                child: Image.asset(AppAssets.happyMascot),
              ),
            ),
            const SizedBox(height: 6),
            const Text(
              'PESANAN DITERIMA',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 11,
                letterSpacing: 2.4,
                fontWeight: FontWeight.bold,
                color: AppColors.brownMuted,
              ),
            ),
            const SizedBox(height: 4),
            const Text(
              'Pesanan Anda berhasil dibuat!',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 27,
                height: 1.15,
                fontWeight: FontWeight.bold,
                color: AppColors.navbarInk,
              ),
            ),
            const SizedBox(height: 12),
            Center(
              child: Container(
                padding: const EdgeInsets.fromLTRB(14, 4, 4, 4),
                decoration: BoxDecoration(
                  color: AppColors.upcyclingSurface,
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(color: AppColors.actionAccent, width: 1.5),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text(
                      'Kode Pesanan ',
                      style: TextStyle(
                        fontSize: 15,
                        color: AppColors.brownMuted,
                      ),
                    ),
                    Text(
                      '#${order.referenceCode}',
                      style: const TextStyle(
                        fontSize: 15,
                        letterSpacing: 0.6,
                        fontWeight: FontWeight.bold,
                        color: AppColors.navbarInk,
                      ),
                    ),
                    const SizedBox(width: 6),
                    IconButton.filledTonal(
                      tooltip: 'Salin kode pesanan',
                      onPressed: () => _copyCode(context),
                      icon: const Icon(Icons.copy_rounded, size: 18),
                      style: IconButton.styleFrom(
                        backgroundColor: AppColors.upcyclingSoft,
                        foregroundColor: AppColors.brown,
                        fixedSize: const Size.square(36),
                        minimumSize: const Size.square(36),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 10),
            Text.rich(
              TextSpan(
                text: 'Admin ReBatik akan menghubungi Anda lewat WhatsApp ',
                children: [
                  TextSpan(
                    text: order.whatsapp,
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  const TextSpan(
                    text: ' untuk konfirmasi pesanan dan pembayaran manual.',
                  ),
                ],
              ),
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 15,
                height: 1.4,
                color: AppColors.brown,
              ),
            ),
            const SizedBox(height: 14),
            MarketplacePanel(
              child: Column(
                children: [
                  Row(
                    children: [
                      ProductThumb(url: order.productImageUrl, size: 50),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              order.productName,
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: AppColors.navbarInk,
                              ),
                            ),
                            Text(
                              '${order.quantity} × ${formatRupiah(order.unitPrice)}',
                              style: const TextStyle(
                                fontSize: 14,
                                color: AppColors.brownMuted,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const Divider(height: 20, color: AppColors.border),
                  if (order.discountAmount > 0)
                    SummaryRow(
                      label: 'Potongan · ${order.voucherCode ?? 'voucher'}',
                      value: '−${formatRupiah(order.discountAmount)}',
                      color: AppColors.statusCompletedText,
                    ),
                  SummaryRow(
                    label: 'Total pembayaran',
                    value: formatRupiah(order.totalPrice),
                    color: AppColors.navbarInk,
                  ),
                  SummaryRow(
                    label: 'Metode',
                    value: order.deliveryMethodDisplay,
                  ),
                  if (point != null)
                    SummaryRow(
                      label: 'Lokasi',
                      value: '${point.name} · ${point.city}',
                    )
                  else
                    SummaryRow(label: 'Alamat', value: order.address),
                ],
              ),
            ),
            const SizedBox(height: 14),
            const Text(
              'Apa selanjutnya?',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: AppColors.navbarInk,
              ),
            ),
            const SizedBox(height: 8),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Expanded(
                  child: _NextStep(
                    icon: Icons.chat_outlined,
                    label: '1. Konfirmasi via WhatsApp',
                    active: true,
                  ),
                ),
                const SizedBox(width: 8),
                const Expanded(
                  child: _NextStep(
                    icon: Icons.payments_outlined,
                    label: '2. Bayar manual',
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _NextStep(
                    icon: order.isDropOff
                        ? Icons.storefront_outlined
                        : Icons.local_shipping_outlined,
                    label: order.isDropOff
                        ? '3. Ambil di Drop-off'
                        : '3. Terima paket',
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

class _NextStep extends StatelessWidget {
  const _NextStep({
    required this.icon,
    required this.label,
    this.active = false,
  });

  final IconData icon;
  final String label;
  final bool active;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.upcyclingSurface.withValues(alpha: 0.8),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.upcyclingCardBorder),
      ),
      child: Column(
        children: [
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              color: active
                  ? AppColors.storyMahogany
                  : AppColors.orderIconSurface,
              shape: BoxShape.circle,
              border: active
                  ? null
                  : Border.all(color: AppColors.storyGoldDeep, width: 2),
            ),
            child: Icon(
              icon,
              size: 17,
              color: active ? AppColors.navbarCream : AppColors.storyMahogany,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 14,
              height: 1.15,
              fontWeight: FontWeight.bold,
              color: AppColors.navbarInk,
            ),
          ),
        ],
      ),
    );
  }
}
