import 'package:flutter/material.dart';

import '../../core/constants/app_assets.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/primary_action_button.dart';
import '../../core/widgets/rebatik_scaffold.dart';
import 'models/custom_models.dart';
import 'order_history_page.dart';
import 'widgets/custom_widgets.dart';

/// Ringkasan pesanan: dipakai setelah pesanan dibuat dan dari riwayat pesanan.
class OrderConfirmationPage extends StatelessWidget {
  const OrderConfirmationPage({
    required this.order,
    this.fromHistory = false,
    super.key,
  });

  final BatikOrder order;

  /// `true` bila dibuka dari riwayat (judul "Detail Pesanan", tanpa tombol
  /// menuju riwayat karena pengguna sudah di sana).
  final bool fromHistory;

  @override
  Widget build(BuildContext context) {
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
          if (!fromHistory) ...[
            PrimaryActionButton(
              label: 'Lihat Riwayat Pesanan',
              expand: true,
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const OrderHistoryPage()),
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
