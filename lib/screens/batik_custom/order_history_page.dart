import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/widgets/rebatik_scaffold.dart';
import '../marketplace/widgets/async_states.dart';
import 'models/custom_models.dart';
import 'order_confirmation_page.dart';
import 'services/batik_custom_service.dart';
import 'widgets/custom_widgets.dart';

/// Riwayat pesanan custom batik milik pengguna yang sedang login.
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
      'Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun',
      'Jul', 'Agu', 'Sep', 'Okt', 'Nov', 'Des',
    ];
    String two(int n) => n.toString().padLeft(2, '0');
    return '${two(d.day)} ${months[d.month - 1]} ${d.year}, ${two(d.hour)}:${two(d.minute)}';
  }

  @override
  Widget build(BuildContext context) {
    return ReBatikScaffold(
      title: 'Riwayat Pesanan',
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
            return const EmptyState(
              icon: Icons.receipt_long_outlined,
              message:
                  'Belum ada pesanan.\nMulai Batik Custom untuk membuat pesanan pertamamu.',
            );
          }
          return RefreshIndicator(
            onRefresh: () async {
              _reload();
              await _future;
            },
            child: ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: orders.length + 1,
              separatorBuilder: (context, index) => const SizedBox(height: 12),
              itemBuilder: (context, index) {
                if (index == 0) {
                  return const CustomHeader(
                    eyebrow: 'REBatik · AKUNMU',
                    title: 'Riwayat Pesanan',
                    subtitle: 'Lihat pesanan custom batik yang pernah kamu buat.',
                  );
                }
                final order = orders[index - 1];
                return OptionCard(
                  selected: false,
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => OrderConfirmationPage(
                        order: order,
                        fromHistory: true,
                      ),
                    ),
                  ),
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
                    ],
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }
}
