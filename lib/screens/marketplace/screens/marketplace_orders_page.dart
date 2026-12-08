import 'package:flutter/material.dart';

import 'package:rebatik_mobile/core/constants/app_assets.dart';
import 'package:rebatik_mobile/core/theme/app_colors.dart';
import 'package:rebatik_mobile/core/widgets/rebatik_home_app_bar.dart';
import 'package:rebatik_mobile/core/widgets/rebatik_page_background.dart';
import 'package:rebatik_mobile/screens/orders/my_orders_page.dart';
import 'package:rebatik_mobile/widgets/rebatik_bottom_nav.dart';

import '../marketplace_style.dart';
import '../models/order.dart';
import '../services/marketplace_service.dart';
import '../widgets/async_states.dart';
import '../widgets/cancel_order_sheet.dart';
import '../widgets/order_widgets.dart';
import 'order_detail_page.dart';

enum _Filter { all, ongoing, completed, cancelled }

// "Pesanan Saya" tab Marketplace. Tab Batik Custom membuka halaman
// Pesanan Saya milik modul Batik Custom.
class MarketplaceOrdersPage extends StatefulWidget {
  const MarketplaceOrdersPage({super.key});

  @override
  State<MarketplaceOrdersPage> createState() => _MarketplaceOrdersPageState();
}

class _MarketplaceOrdersPageState extends State<MarketplaceOrdersPage> {
  final _service = MarketplaceService();
  late Future<List<MarketplaceOrder>> _future = _service.fetchOrders();
  _Filter _filter = _Filter.all;

  Future<void> _reload() {
    final next = _service.fetchOrders();
    setState(() {
      _future = next;
    });
    return next.then((_) {}, onError: (_) {});
  }

  bool _match(MarketplaceOrder order, _Filter filter) => switch (filter) {
    _Filter.all => true,
    _Filter.ongoing => order.isOngoing,
    _Filter.completed => order.isCompleted,
    _Filter.cancelled => order.isCancelled,
  };

  Future<void> _open(MarketplaceOrder order) async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => OrderDetailPage(orderId: order.id)),
    );
    if (mounted) _reload();
  }

  Future<void> _cancel(MarketplaceOrder order) async {
    final cancelled = await showCancelOrderSheet(
      context,
      order: order,
      service: _service,
    );
    if (cancelled == null || !mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Pesanan #${order.referenceCode} dibatalkan.')),
    );
    _reload();
  }

  void _openBatikCustom() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const MyOrdersPage()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      bottomNavigationBar: const ReBatikBottomNav(
        selected: ReBatikTab.marketplace,
      ),
      appBar: const RebatikHomeAppBar(subtitle: 'Pesanan Saya'),
      body: ReBatikPageBackground(
        child: Column(
          children: [
            _TypeTabs(onBatikCustom: _openBatikCustom),
            Expanded(
              child: FutureBuilder<List<MarketplaceOrder>>(
                future: _future,
                builder: (context, snapshot) {
                  if (snapshot.connectionState != ConnectionState.done) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  if (snapshot.hasError) {
                    return ErrorRetry(
                      message: snapshot.error.toString(),
                      onRetry: _reload,
                    );
                  }
                  final all = snapshot.data!;
                  if (all.isEmpty) {
                    return EmptyState(
                      icon: Icons.receipt_long_outlined,
                      imageAsset: AppAssets.thinkingMascot,
                      title: 'Belum ada pesanan',
                      message:
                          'Karya upcycling yang kamu beli akan muncul di sini.',
                      actionLabel: 'Jelajahi Katalog',
                      onAction: () => Navigator.pop(context),
                    );
                  }
                  final shown = all.where((o) => _match(o, _filter)).toList();
                  return Column(
                    children: [
                      _FilterBar(
                        selected: _filter,
                        count: (f) => all.where((o) => _match(o, f)).length,
                        onChanged: (f) => setState(() => _filter = f),
                      ),
                      Expanded(
                        child: RefreshIndicator(
                          onRefresh: _reload,
                          child: shown.isEmpty
                              ? ListView(
                                  children: const [
                                    SizedBox(height: 80),
                                    Text(
                                      'Belum ada pesanan di status ini.',
                                      textAlign: TextAlign.center,
                                      style: TextStyle(
                                        fontSize: 18,
                                        color: AppColors.brownMuted,
                                      ),
                                    ),
                                  ],
                                )
                              : ListView.separated(
                                  padding: const EdgeInsets.fromLTRB(
                                    16,
                                    6,
                                    16,
                                    28,
                                  ),
                                  itemCount: shown.length,
                                  separatorBuilder: (_, _) =>
                                      const SizedBox(height: 14),
                                  itemBuilder: (context, i) => _OrderCard(
                                    order: shown[i],
                                    onOpen: () => _open(shown[i]),
                                    onCancel: () => _cancel(shown[i]),
                                  ),
                                ),
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// Pilihan jenis pesanan: Marketplace (halaman ini) atau Batik Custom.
class _TypeTabs extends StatelessWidget {
  const _TypeTabs({required this.onBatikCustom});

  final VoidCallback onBatikCustom;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 14, 16, 0),
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: MarketplaceColors.tabTrack,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          Expanded(
            child: Container(
              height: 44,
              decoration: BoxDecoration(
                color: AppColors.storyMahogany,
                borderRadius: BorderRadius.circular(999),
                boxShadow: const [
                  BoxShadow(
                    color: AppColors.warmActiveShadow,
                    blurRadius: 6,
                    offset: Offset(0, 2),
                  ),
                ],
              ),
              child: const _TabLabel(
                icon: Icons.storefront_outlined,
                label: 'Marketplace',
                color: AppColors.navbarCream,
              ),
            ),
          ),
          Expanded(
            child: InkWell(
              onTap: onBatikCustom,
              borderRadius: BorderRadius.circular(999),
              child: const SizedBox(
                height: 44,
                child: _TabLabel(
                  icon: Icons.brush_outlined,
                  label: 'Batik Custom',
                  color: AppColors.warmInk,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _TabLabel extends StatelessWidget {
  const _TabLabel({
    required this.icon,
    required this.label,
    required this.color,
  });

  final IconData icon;
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(icon, size: 18, color: color),
        const SizedBox(width: 8),
        Flexible(
          child: Text(
            label,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
        ),
      ],
    );
  }
}

class _FilterBar extends StatelessWidget {
  const _FilterBar({
    required this.selected,
    required this.count,
    required this.onChanged,
  });

  final _Filter selected;
  final int Function(_Filter) count;
  final ValueChanged<_Filter> onChanged;

  static const _labels = {
    _Filter.all: 'Semua',
    _Filter.ongoing: 'Berjalan',
    _Filter.completed: 'Selesai',
    _Filter.cancelled: 'Dibatalkan',
  };

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 10),
      child: Row(
        children: [
          for (final filter in _Filter.values) ...[
            ChoiceChip(
              label: Text('${_labels[filter]} (${count(filter)})'),
              selected: filter == selected,
              onSelected: (_) => onChanged(filter),
              showCheckmark: false,
              shape: const StadiumBorder(),
              side: BorderSide(
                color: filter == selected
                    ? AppColors.storyMahogany
                    : AppColors.border,
              ),
              backgroundColor: AppColors.warmSurface,
              selectedColor: AppColors.storyMahogany,
              labelStyle: TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.bold,
                color: filter == selected
                    ? AppColors.navbarCream
                    : AppColors.warmInk,
              ),
            ),
            const SizedBox(width: 10),
          ],
        ],
      ),
    );
  }
}

class _OrderCard extends StatelessWidget {
  const _OrderCard({
    required this.order,
    required this.onOpen,
    required this.onCancel,
  });

  final MarketplaceOrder order;
  final VoidCallback onOpen;
  final VoidCallback onCancel;

  // Label singkat untuk kartu, mis. "Menunggu" alih-alih "Menunggu Konfirmasi".
  String get _shortStatus => switch (order.status) {
    OrderStatus.pending => 'Menunggu',
    OrderStatus.processing => 'Diproses',
    OrderStatus.ready => order.isDropOff ? 'Siap Diambil' : 'Dikirim',
    OrderStatus.completed => 'Selesai',
    _ => 'Dibatalkan',
  };

  @override
  Widget build(BuildContext context) {
    final steps = [
      (label: 'Pesanan Dibuat', icon: Icons.receipt_long_outlined),
      (label: 'Diproses', icon: Icons.content_cut),
      order.isDropOff
          ? (label: 'Siap Diambil', icon: Icons.storefront_outlined)
          : (label: 'Dikirim', icon: Icons.local_shipping_outlined),
      (label: 'Selesai', icon: Icons.task_alt),
    ];
    final current = currentOrderStep(order.status, steps: steps.length);

    return Material(
      color: AppColors.warmSurface,
      borderRadius: BorderRadius.circular(20),
      elevation: 2,
      shadowColor: AppColors.warmCardShadow,
      child: InkWell(
        onTap: onOpen,
        borderRadius: BorderRadius.circular(20),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(14, 14, 10, 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ProductThumb(url: order.productImageUrl, size: 76),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                '#${order.referenceCode}',
                                style: const TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.w800,
                                  color: AppColors.warmInk,
                                ),
                              ),
                            ),
                            OrderStatusPill(
                              status: order.status,
                              label: _shortStatus,
                            ),
                          ],
                        ),
                        Text(
                          order.productName,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 19,
                            height: 1.2,
                            fontWeight: FontWeight.w800,
                            color: AppColors.warmInk,
                          ),
                        ),
                        Text(
                          '${order.quantity} × ${formatRupiah(order.unitPrice)}'
                          ' • ${order.isDropOff ? 'Drop-off Point' : 'Kurir'}',
                          style: const TextStyle(
                            fontSize: 16,
                            color: AppColors.brownMuted,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          formatRupiah(order.totalPrice),
                          style: const TextStyle(
                            fontSize: 21,
                            fontWeight: FontWeight.w800,
                            color: AppColors.warmInk,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              if (order.isCancelled)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 10,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.orderCancelledSurface,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Text(
                    'Pesanan ini telah dibatalkan. Dipesan '
                    '${formatShortDate(order.createdAt)}',
                    style: const TextStyle(
                      fontSize: 16,
                      color: AppColors.warmInk,
                    ),
                  ),
                )
              else
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    for (var i = 0; i < steps.length; i++) ...[
                      if (i > 0)
                        Expanded(
                          child: Container(
                            height: 2,
                            margin: const EdgeInsets.only(top: 15),
                            color: i <= current
                                ? AppColors.storyMahogany
                                : AppColors.border,
                          ),
                        ),
                      SizedBox(
                        width: 62,
                        child: Column(
                          children: [
                            OrderStepDot(
                              state: orderStepState(i, current),
                              icon: steps[i].icon,
                            ),
                            const SizedBox(height: 4),
                            Text(
                              steps[i].label,
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 13,
                                height: 1.05,
                                fontWeight: i <= current
                                    ? FontWeight.w800
                                    : FontWeight.normal,
                                color: i <= current
                                    ? AppColors.warmInk
                                    : AppColors.brownMuted,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ],
                ),
              if (order.canCancel)
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton.icon(
                    onPressed: onCancel,
                    icon: const Icon(Icons.close, size: 18),
                    label: const Text('Batalkan Pesanan'),
                    style: TextButton.styleFrom(
                      foregroundColor: AppColors.danger,
                      textStyle: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
