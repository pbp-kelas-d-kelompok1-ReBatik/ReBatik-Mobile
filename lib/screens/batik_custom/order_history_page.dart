import 'package:flutter/material.dart';

import '../../core/constants/app_assets.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_fonts.dart';
import '../../core/widgets/primary_action_button.dart';
import '../../core/widgets/rebatik_scaffold.dart';
import '../marketplace/screens/product_list_page.dart';
import '../marketplace/widgets/async_states.dart';
import 'fashion_preference_page.dart';
import 'models/custom_models.dart';
import 'order_confirmation_page.dart';
import 'services/batik_custom_service.dart';
import 'widgets/cancel_order.dart';
import 'widgets/custom_decor.dart';
import 'widgets/custom_widgets.dart';

// Riwayat pesanan user.
class OrderHistoryPage extends StatefulWidget {
  const OrderHistoryPage({this.service, super.key});

  final BatikCustomService? service;

  @override
  State<OrderHistoryPage> createState() => _OrderHistoryPageState();
}

class _OrderHistoryPageState extends State<OrderHistoryPage> {
  late final BatikCustomService _service =
      widget.service ?? BatikCustomService();
  late Future<List<BatikOrder>> _future = _service.fetchOrders();

  void _reload() => setState(() => _future = _service.fetchOrders());

  String _date(DateTime? d) {
    if (d == null) return '';
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'Mei',
      'Jun',
      'Jul',
      'Agu',
      'Sep',
      'Okt',
      'Nov',
      'Des',
    ];
    String two(int n) => n.toString().padLeft(2, '0');
    return '${two(d.day)} ${months[d.month - 1]} ${d.year}, ${two(d.hour)}:${two(d.minute)}';
  }

  @override
  Widget build(BuildContext context) {
    return ReBatikScaffold(
      title: 'Riwayat Pesanan',
      useGradientBackground: false,
      backgroundColor: AppColors.homeCreamLight,
      body: FutureBuilder<List<BatikOrder>>(
        future: _future,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const Center(
              child: CircularProgressIndicator(color: AppColors.button),
            );
          }
          if (snapshot.hasError) {
            return ErrorRetry(
              message: snapshot.error.toString(),
              onRetry: _reload,
            );
          }
          final orders = snapshot.data ?? const <BatikOrder>[];
          if (orders.isEmpty) {
            return const OrnamentBackdrop(child: _EmptyOrders());
          }
          return OrnamentBackdrop(
            child: RefreshIndicator(
              onRefresh: () async {
                _reload();
                await _future;
              },
              child: ListView.separated(
                padding: const EdgeInsets.fromLTRB(
                  16,
                  16,
                  16,
                  OrnamentBackdrop.bottomPadding,
                ),
                itemCount: orders.length + 1,
                separatorBuilder: (context, index) =>
                    const SizedBox(height: 12),
                itemBuilder: (context, index) {
                  if (index == 0) {
                    return const CustomHeader(
                      eyebrow: 'REBatik · AKUNMU',
                      title: 'Riwayat Pesanan',
                      subtitle:
                          'Lihat pesanan custom batik yang pernah kamu buat.',
                    );
                  }
                  final order = orders[index - 1];
                  return OptionCard(
                    selected: false,
                    onTap: () => Navigator.of(context)
                        .push(
                          MaterialPageRoute(
                            builder: (_) => OrderConfirmationPage(
                              order: order,
                              fromHistory: true,
                              service: _service,
                            ),
                          ),
                        )
                        .then((_) {
                          if (mounted) _reload();
                        }),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Pesanan ${order.code}',
                              style: const TextStyle(
                                color: AppColors.brownDark,
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            Pill(order.statusDisplay),
                          ],
                        ),
                        Text(
                          _date(order.createdAt),
                          style: const TextStyle(color: AppColors.brownMuted),
                        ),
                        const SizedBox(height: 10),
                        InfoRow('Motif', order.motifName),
                        InfoRow(
                          'Produk',
                          order.designOptionName.isEmpty
                              ? order.productTypeDisplay
                              : '${order.productTypeDisplay} · ${order.designOptionName}',
                        ),
                        InfoRow('Jumlah', '${order.quantity} ${order.unit}'),
                        InfoRow('Penerima', order.recipientName),
                        InfoRow('Total', rupiah(order.totalPrice)),
                        if (order.canCancel)
                          Align(
                            alignment: Alignment.centerRight,
                            child: TextButton.icon(
                              style: TextButton.styleFrom(
                                foregroundColor: AppColors.danger,
                              ),
                              onPressed: () async {
                                final done = await confirmCancelOrder(
                                  context,
                                  _service,
                                  order,
                                );
                                if (done && mounted) _reload();
                              },
                              icon: const Icon(Icons.cancel_outlined, size: 18),
                              label: const Text('Batalkan Pesanan'),
                            ),
                          ),
                      ],
                    ),
                  );
                },
              ),
            ),
          );
        },
      ),
    );
  }
}

// Tampilan kosong + ajakan mulai.
class _EmptyOrders extends StatelessWidget {
  const _EmptyOrders();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(
          28,
          16,
          28,
          OrnamentBackdrop.bottomPadding,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Image.asset(
              AppAssets.pointingMascot,
              height: 170,
              errorBuilder: (context, error, stackTrace) =>
                  const Icon(Icons.receipt_long_outlined, size: 72),
            ),
            const SizedBox(height: 14),
            const Text(
              'Belum ada pesanan',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: AppFonts.garamond,
                fontSize: 28,
                fontWeight: FontWeight.bold,
                color: AppColors.homeBrownDark,
              ),
            ),
            const SizedBox(height: 6),
            const Text(
              'Yuk, mulai Batik Custom untuk\nmembuat pesanan pertamamu!',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: AppFonts.garamond,
                fontSize: 17,
                height: 1.3,
                color: AppColors.homeBrownDark,
              ),
            ),
            const SizedBox(height: 22),
            PrimaryActionButton(
              label: 'Mulai Custom',
              trailingIcon: Icons.arrow_forward,
              expand: true,
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => const FashionPreferencePage(),
                ),
              ),
            ),
            const SizedBox(height: 10),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.homeBrownDark,
                  side: const BorderSide(color: AppColors.actionAccent),
                  shape: const StadiumBorder(),
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
                onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => const ProductListPage()),
                ),
                icon: const Icon(Icons.storefront_outlined),
                label: const Text(
                  'Jelajahi Marketplace',
                  style: TextStyle(
                    fontFamily: AppFonts.garamond,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
