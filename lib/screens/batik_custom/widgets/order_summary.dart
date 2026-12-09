import 'package:flutter/material.dart';

import '../../../core/constants/app_assets.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_fonts.dart';
import '../models/custom_models.dart';
import 'custom_widgets.dart';

// Info penerimaan pesanan: alamat kurir atau titik Drop-off Point.
class OrderDeliveryInfo extends StatelessWidget {
  const OrderDeliveryInfo({required this.order, super.key});

  final BatikOrder order;

  Widget _line(IconData icon, String text) => Padding(
    padding: const EdgeInsets.only(top: 3),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 2),
          child: Icon(icon, size: 15, color: AppColors.brownMuted),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(text, style: const TextStyle(color: AppColors.brownDark)),
        ),
      ],
    ),
  );

  @override
  Widget build(BuildContext context) {
    final order = this.order;
    final district = order.district.isEmpty ? '' : '${order.district}, ';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(
              order.isDropOff
                  ? Icons.storefront_outlined
                  : Icons.local_shipping_outlined,
              size: 18,
              color: AppColors.button,
            ),
            const SizedBox(width: 6),
            Text(
              order.isDropOff ? 'Ambil di Drop-off Point' : 'Dikirim Kurir',
              style: const TextStyle(
                color: AppColors.brownDark,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        if (order.isDropOff) ...[
          _line(
            Icons.place_outlined,
            order.dropoffName.isNotEmpty ? order.dropoffName : order.address,
          ),
          if (order.dropoffAddress.isNotEmpty)
            _line(Icons.map_outlined, order.dropoffAddress),
          if (order.dropoffHours.isNotEmpty)
            _line(Icons.schedule_outlined, order.dropoffHours),
          _line(
            Icons.person_outline,
            '${order.recipientName} · ${order.phone}',
          ),
        ] else ...[
          _line(Icons.person_outline, order.recipientName),
          _line(Icons.phone_outlined, order.phone),
          _line(Icons.home_outlined, order.address),
          _line(
            Icons.location_city_outlined,
            '$district${order.city}, ${order.province} ${order.postalCode}',
          ),
        ],
      ],
    );
  }
}

// Ringkasan pesanan setelah transaksi berhasil, dengan maskot tersenyum.
class OrderSummaryCard extends StatelessWidget {
  const OrderSummaryCard({required this.order, this.onCopyCode, super.key});

  final BatikOrder order;

  // Dipanggil saat nomor pesanan diketuk (salin ke papan klip).
  final VoidCallback? onCopyCode;

  @override
  Widget build(BuildContext context) {
    final order = this.order;
    final first = order.recipientName.trim().split(RegExp(r'\s+')).first;
    final model = order.designOptionName.isEmpty
        ? order.productTypeDisplay
        : '${order.productTypeDisplay} · ${order.designOptionName}';

    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFFFBE9C8), AppColors.creamLight],
        ),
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
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Image.asset(
                AppAssets.happyMascot,
                height: 104,
                semanticLabel: 'Maskot ReBatik tersenyum',
              ),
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
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                              height: 1.1,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      first.isEmpty
                          ? 'Terima kasih! Transaksimu sudah kami terima.'
                          : 'Terima kasih, $first! Transaksimu sudah kami terima.',
                      style: const TextStyle(
                        color: AppColors.brownMuted,
                        fontSize: 12.5,
                        height: 1.3,
                      ),
                    ),
                    const SizedBox(height: 8),
                    InkWell(
                      borderRadius: BorderRadius.circular(20),
                      onTap: onCopyCode,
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
          const Divider(height: 28),
          const Text(
            'RINGKASAN PESANAN',
            style: TextStyle(
              color: AppColors.brownMuted,
              fontSize: 12,
              fontWeight: FontWeight.bold,
              letterSpacing: 1.4,
            ),
          ),
          const SizedBox(height: 6),
          InfoRow(
            'Desain',
            order.paletteName.isEmpty
                ? order.motifName
                : '${order.motifName} · ${order.paletteName}',
          ),
          InfoRow('Produk', model),
          InfoRow('Bahan', order.material),
          InfoRow('Jumlah', '${order.quantity} ${order.unit}'),
          InfoRow('Pembayaran', order.paymentMethodDisplay),
          const Divider(height: 28),
          OrderDeliveryInfo(order: order),
          const Divider(height: 28),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Total pesanan',
                style: TextStyle(color: AppColors.brownDark),
              ),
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
        ],
      ),
    );
  }
}
