import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:rebatik_mobile/core/constants/app_assets.dart';
import 'package:rebatik_mobile/core/theme/app_colors.dart';
import 'package:rebatik_mobile/core/theme/app_fonts.dart';
import 'package:rebatik_mobile/core/widgets/primary_action_button.dart';
import 'package:rebatik_mobile/core/widgets/rebatik_home_app_bar.dart';
import 'package:rebatik_mobile/core/widgets/rebatik_page_background.dart';

import '../marketplace_style.dart';
import '../models/cart_item.dart';
import '../models/order.dart';
import '../widgets/order_widgets.dart';
import 'marketplace_orders_page.dart';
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
      body: ReBatikPageBackground(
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

// Halaman setelah checkout dari Keranjang: satu pesanan per karya. Karya yang
// gagal dipesan ditampilkan di banner dan tetap tinggal di keranjang.
class MultiOrderSuccessPage extends StatelessWidget {
  const MultiOrderSuccessPage({
    super.key,
    required this.orders,
    this.failures = const [],
    this.cartBuilder,
  });

  final List<MarketplaceOrder> orders;
  final List<CartCheckoutFailure> failures;

  // Halaman Keranjang untuk tombol "Buka Keranjang" di banner kegagalan.
  final WidgetBuilder? cartBuilder;

  @override
  Widget build(BuildContext context) {
    final first = orders.first;
    final point = first.dropoffPoint;
    final total = orders.fold(0, (sum, order) => sum + order.totalPrice);
    final cartBuilder = this.cartBuilder;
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
                label: 'Lihat Pesanan Saya',
                expand: true,
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 16,
                ),
                fontSize: 15,
                onPressed: () => Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const MarketplaceOrdersPage(),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
      body: ReBatikPageBackground(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 24),
          children: [
            Center(
              child: Container(
                width: 104,
                height: 104,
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
            const SizedBox(height: 4),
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
            Text(
              '${orders.length} pesanan berhasil dibuat!',
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 27,
                height: 1.15,
                fontWeight: FontWeight.bold,
                color: AppColors.navbarInk,
              ),
            ),
            const SizedBox(height: 8),
            Text.rich(
              TextSpan(
                text: 'Admin ReBatik akan menghubungi Anda lewat WhatsApp ',
                children: [
                  TextSpan(
                    text: first.whatsapp,
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  const TextSpan(
                    text:
                        ' untuk konfirmasi dan pembayaran manual tiap '
                        'pesanan.',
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
            if (failures.isNotEmpty) ...[
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.fromLTRB(12, 11, 12, 6),
                decoration: BoxDecoration(
                  color: AppColors.statusCancelled,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: AppColors.statusCancelledText),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(
                      Icons.warning_amber_rounded,
                      size: 20,
                      color: AppColors.danger,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${failures.length} karya gagal dipesan.',
                            style: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.bold,
                              color: AppColors.statusCancelledText,
                            ),
                          ),
                          for (final failure in failures)
                            Text(
                              '${failure.item.name}: ${failure.message}',
                              style: const TextStyle(
                                fontSize: 15,
                                height: 1.35,
                                color: AppColors.statusCancelledText,
                              ),
                            ),
                          const Text(
                            'Karya ini tetap ada di keranjangmu.',
                            style: TextStyle(
                              fontSize: 15,
                              height: 1.35,
                              color: AppColors.statusCancelledText,
                            ),
                          ),
                          if (cartBuilder != null)
                            TextButton(
                              onPressed: () => Navigator.pushReplacement(
                                context,
                                MaterialPageRoute(builder: cartBuilder),
                              ),
                              style: TextButton.styleFrom(
                                foregroundColor: AppColors.danger,
                                padding: EdgeInsets.zero,
                                textStyle: const TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.bold,
                                  decoration: TextDecoration.underline,
                                ),
                              ),
                              child: const Text('Buka Keranjang'),
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
            const SizedBox(height: 12),
            MarketplacePanel(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Text(
                    'Daftar pesanan',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: AppColors.navbarInk,
                    ),
                  ),
                  for (final order in orders) _OrderLine(order: order),
                  const SizedBox(height: 8),
                  SummaryRow(
                    label: 'Metode',
                    value: first.deliveryMethodDisplay,
                  ),
                  if (point != null)
                    SummaryRow(
                      label: 'Lokasi',
                      value: '${point.name} · ${point.city}',
                    )
                  else
                    SummaryRow(label: 'Alamat', value: first.address),
                  SummaryRow(
                    label: 'Total semua pesanan',
                    value: formatRupiah(total),
                    emphasize: true,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// Satu pesanan di daftar; diketuk untuk membuka detailnya.
class _OrderLine extends StatelessWidget {
  const _OrderLine({required this.order});

  final MarketplaceOrder order;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => OrderDetailPage(orderId: order.id)),
      ),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 8),
        decoration: const BoxDecoration(
          border: Border(bottom: BorderSide(color: AppColors.border)),
        ),
        child: Row(
          children: [
            ProductThumb(url: order.productImageUrl, size: 48),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    order.productName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 17,
                      height: 1.15,
                      fontWeight: FontWeight.bold,
                      color: AppColors.navbarInk,
                    ),
                  ),
                  Text(
                    '#${order.referenceCode}',
                    style: const TextStyle(
                      fontFamily: AppFonts.plusJakartaSans,
                      fontSize: 12,
                      letterSpacing: 0.5,
                      fontWeight: FontWeight.bold,
                      color: AppColors.brownDark,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Text(
              formatRupiah(order.totalPrice),
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w800,
                color: AppColors.navbarInk,
              ),
            ),
            const Icon(Icons.chevron_right, color: AppColors.brownMuted),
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
