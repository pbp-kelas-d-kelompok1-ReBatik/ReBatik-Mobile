import 'package:flutter/material.dart';

import '../../core/constants/app_assets.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/primary_action_button.dart';
import '../../core/widgets/rebatik_scaffold.dart';
import 'models/custom_models.dart';
import '../orders/my_orders_page.dart';
import 'services/batik_custom_service.dart';
import 'widgets/cancel_order.dart';
import 'widgets/custom_widgets.dart';

/// Ringkasan pesanan: dipakai setelah pesanan dibuat dan dari riwayat pesanan.
class OrderConfirmationPage extends StatefulWidget {
  const OrderConfirmationPage({
    required this.order,
    this.fromHistory = false,
    this.service,
    super.key,
  });

  final BatikOrder order;
  final BatikCustomService? service;

  /// `true` bila dibuka dari riwayat (judul "Detail Pesanan", tanpa tombol
  /// menuju riwayat karena pengguna sudah di sana).
  final bool fromHistory;

  @override
  State<OrderConfirmationPage> createState() => _OrderConfirmationPageState();
}

class _OrderConfirmationPageState extends State<OrderConfirmationPage> {
  late BatikOrder _order = widget.order;
  late final BatikCustomService _service =
      widget.service ?? BatikCustomService();
  bool _cancelling = false;

  bool get fromHistory => widget.fromHistory;

  Future<void> _cancel() async {
    setState(() => _cancelling = true);
    final done = await confirmCancelOrder(context, _service, _order);
    if (!mounted) return;
    setState(() {
      _cancelling = false;
      if (done) _order = _order.asCancelled();
    });
  }

  @override
  Widget build(BuildContext context) {
    final order = _order;
    final district = order.district.isEmpty ? '' : '${order.district}, ';

    return ReBatikScaffold(
      title: fromHistory ? 'Detail Pesanan' : 'Ringkasan Pesanan',
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          CustomHeader(
            eyebrow: fromHistory ? 'REBatik · PESANAN' : 'REBatik · RINGKASAN',
            title: fromHistory ? 'Detail Pesanan' : 'Pesananmu Tercatat!',
            subtitle: fromHistory
                ? null
                : 'Pesanan tersimpan dan menunggu konfirmasi. Pembayaran belum diproses otomatis.',
          ),
          const SizedBox(height: 16),
          SectionCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Column(
                    children: [
                      if (!fromHistory)
                        Image.asset(AppAssets.happyMascot, height: 110),
                      const SizedBox(height: 8),
                      const Text(
                        'NOMOR PESANAN',
                        style: TextStyle(
                          color: AppColors.brownMuted,
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 1.4,
                        ),
                      ),
                      Text(
                        order.code,
                        style: const TextStyle(
                          color: AppColors.brownDark,
                          fontSize: 28,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Pill(order.statusDisplay),
                    ],
                  ),
                ),
                const Divider(height: 28),
                const Text(
                  'Desain Batik',
                  style: TextStyle(
                    color: AppColors.brownDark,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                InfoRow('Motif', order.motifName),
                InfoRow(
                  'Palet',
                  order.paletteName.isEmpty ? 'Palet pilihan' : order.paletteName,
                ),
                InfoRow('Produk', order.productTypeDisplay),
                if (order.designOptionName.isNotEmpty)
                  InfoRow('Model', order.designOptionName),
                InfoRow('Bahan', order.material),
                InfoRow('Jumlah', '${order.quantity} ${order.unit}'),
                InfoRow('Pembayaran', order.paymentMethodDisplay),
                const Divider(height: 28),
                const Text(
                  'Pengiriman',
                  style: TextStyle(
                    color: AppColors.brownDark,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Text(order.recipientName),
                Text(order.phone),
                Text(order.address),
                Text(
                  '$district${order.city}, ${order.province} ${order.postalCode}',
                ),
                const Divider(height: 28),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('Estimasi total'),
                    Text(
                      rupiah(order.totalPrice),
                      style: const TextStyle(
                        color: AppColors.brownDark,
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                const Text(
                  'Harga di atas merupakan harga awal contoh untuk pengembangan. Sesuaikan dengan harga katalog sebelum dipublikasikan.',
                  style: TextStyle(color: AppColors.brownMuted, fontSize: 12),
                ),
              ],
            ),
          ),
          if (order.canCancel) ...[
            OutlinedButton.icon(
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.danger,
                side: const BorderSide(color: AppColors.danger),
                shape: const StadiumBorder(),
                padding: const EdgeInsets.symmetric(vertical: 14),
              ),
              onPressed: _cancelling ? null : _cancel,
              icon: _cancelling
                  ? const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.cancel_outlined),
              label: const Text('Batalkan Pesanan'),
            ),
            const SizedBox(height: 12),
          ] else if (order.isCancelled) ...[
            const Padding(
              padding: EdgeInsets.only(bottom: 12),
              child: Text(
                'Pesanan ini telah dibatalkan.',
                textAlign: TextAlign.center,
                style: TextStyle(color: AppColors.danger),
              ),
            ),
          ],
          if (!fromHistory) ...[
            PrimaryActionButton(
              label: 'Lihat di Pesanan Saya',
              expand: true,
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const MyOrdersPage()),
              ),
            ),
            const SizedBox(height: 8),
            TextButton(
              onPressed: () =>
                  Navigator.of(context).popUntil((route) => route.isFirst),
              child: const Text('Kembali ke ReBatik'),
            ),
          ],
        ],
      ),
    );
  }
}