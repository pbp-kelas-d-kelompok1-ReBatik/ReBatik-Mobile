import 'dart:async';

import 'package:flutter/foundation.dart' show SynchronousFuture;
import 'package:flutter/material.dart';
import 'package:rebatik_mobile/widgets/rebatik_bottom_nav.dart';

import '../../core/constants/app_assets.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_fonts.dart';
import '../../core/widgets/primary_action_button.dart';
import '../../core/widgets/rebatik_page_background.dart';
import '../../core/widgets/rebatik_home_app_bar.dart';
import '../../widgets/left_drawer.dart';
import '../batik_custom/fashion_preference_page.dart';
import '../batik_custom/models/custom_models.dart';
import '../batik_custom/order_confirmation_page.dart';
import '../batik_custom/services/batik_custom_service.dart';
import '../batik_custom/widgets/cancel_order.dart';
import '../marketplace/screens/marketplace_orders_page.dart';
import '../marketplace/widgets/async_states.dart';
import '../notifications/notification_store.dart';
import 'order_stage.dart';
import 'widgets/order_type_tabs.dart';

const Color _ink = AppColors.warmInk;
const Color _card = AppColors.warmSurface;

enum _Filter { all, processing, shipped, completed, cancelled }

// "Pesanan Saya" tab Batik Custom: semua pesanan Batik Custom milik pengguna, dengan filter
// status dan penanda tahap (dibuat, diproses, dikirim, selesai).
class MyOrdersPage extends StatefulWidget {
  const MyOrdersPage({this.service, this.showDrawer = false, super.key});

  final BatikCustomService? service;

  // `true` bila dibuka dari drawer (hamburger), `false` bila dari halaman lain
  // (panah kembali).
  final bool showDrawer;

  @override
  State<MyOrdersPage> createState() => _MyOrdersPageState();
}

class _MyOrdersPageState extends State<MyOrdersPage>
    with WidgetsBindingObserver {
  late final BatikCustomService _service =
      widget.service ?? BatikCustomService();
  late Future<List<BatikOrder>> _future = _load();
  _Filter _filter = _Filter.all;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    // cek status terbaru tiap 30 detik (mis. diubah admin)
    _timer = Timer.periodic(
      const Duration(seconds: 30),
      (_) => _silentRefresh(),
    );
  }

  @override
  void dispose() {
    _timer?.cancel();
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) _silentRefresh();
  }

  // refresh tanpa loading, kalau gagal data lama tetap tampil
  Future<void> _silentRefresh() async {
    try {
      final orders = await _load();
      if (!mounted) return;
      setState(() => _future = SynchronousFuture(orders));
    } catch (_) {}
  }

  Future<List<BatikOrder>> _load() async {
    final orders = await _service.fetchOrders();
    // Pesanan terbaru di atas, dan status terbaru ikut jadi notifikasi.
    orders.sort(
      (a, b) =>
          (b.createdAt ?? DateTime(0)).compareTo(a.createdAt ?? DateTime(0)),
    );
    NotificationStore.syncOrders(orders);
    return orders;
  }

  Future<void> _reload() {
    final next = _load();
    setState(() => _future = next);
    return next.then((_) {}, onError: (_) {});
  }

  bool _match(BatikOrder o) => switch (_filter) {
    _Filter.all => true,
    _Filter.processing => o.stage == OrderStage.processing,
    _Filter.shipped => o.stage == OrderStage.shipped,
    _Filter.completed => o.stage == OrderStage.completed,
    _Filter.cancelled => o.stage == OrderStage.cancelled,
  };

  int _count(List<BatikOrder> all, _Filter f) => switch (f) {
    _Filter.all => all.length,
    _Filter.processing =>
      all.where((o) => o.stage == OrderStage.processing).length,
    _Filter.shipped => all.where((o) => o.stage == OrderStage.shipped).length,
    _Filter.completed =>
      all.where((o) => o.stage == OrderStage.completed).length,
    _Filter.cancelled =>
      all.where((o) => o.stage == OrderStage.cancelled).length,
  };

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      bottomNavigationBar: const ReBatikBottomNav(),
      appBar: const RebatikHomeAppBar(subtitle: 'Pesanan Saya'),
      drawer: widget.showDrawer
          ? const LeftDrawer(active: DrawerDestination.myOrders)
          : null,
      body: ReBatikPageBackground(
        child: Column(
          children: [
            OrderTypeTabs(
              selected: OrderType.batikCustom,
              onSelected: (_) => Navigator.pushReplacement(
                context,
                MaterialPageRoute<void>(
                  builder: (_) =>
                      MarketplaceOrdersPage(showDrawer: widget.showDrawer),
                ),
              ),
            ),
            Expanded(
              child: FutureBuilder<List<BatikOrder>>(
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
            final all = snapshot.data ?? const <BatikOrder>[];
            if (all.isEmpty) return const _EmptyOrders();

            final shown = all.where(_match).toList();
            return Column(
              children: [
                _FilterBar(
                  selected: _filter,
                  count: (f) => _count(all, f),
                  onChanged: (f) => setState(() => _filter = f),
                ),
                Expanded(
                  child: RefreshIndicator(
                    onRefresh: _reload,
                    child: shown.isEmpty
                        ? ListView(
                            children: const [
                              SizedBox(height: 80),
                              Center(
                                child: Text(
                                  'Belum ada pesanan di status ini.',
                                  style: TextStyle(
                                    fontFamily: AppFonts.garamond,
                                    fontSize: 18,
                                    color: AppColors.brownMuted,
                                  ),
                                ),
                              ),
                            ],
                          )
                        : ListView.separated(
                            padding: const EdgeInsets.fromLTRB(16, 6, 16, 28),
                            itemCount: shown.length,
                            separatorBuilder: (_, _) =>
                                const SizedBox(height: 14),
                            itemBuilder: (context, i) => _OrderCard(
                              order: shown[i],
                              onOpen: () => Navigator.of(context)
                                  .push(
                                    MaterialPageRoute<void>(
                                      builder: (_) => OrderConfirmationPage(
                                        order: shown[i],
                                        fromHistory: true,
                                        service: _service,
                                      ),
                                    ),
                                  )
                                  .then((_) {
                                    if (mounted) _reload();
                                  }),
                              onCancel: () async {
                                final done = await confirmCancelOrder(
                                  context,
                                  _service,
                                  shown[i],
                                );
                                if (done && mounted) _reload();
                              },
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

class _FilterBar extends StatelessWidget {
  const _FilterBar({
    required this.selected,
    required this.count,
    required this.onChanged,
  });

  final _Filter selected;
  final int Function(_Filter) count;
  final ValueChanged<_Filter> onChanged;

  @override
  Widget build(BuildContext context) {
    const items = [
      (_Filter.all, 'Semua', null),
      (_Filter.processing, 'Diproses', Icons.inventory_2_outlined),
      (_Filter.shipped, 'Dikirim', Icons.local_shipping_outlined),
      (_Filter.completed, 'Selesai', Icons.check_circle_outline_rounded),
      (_Filter.cancelled, 'Dibatalkan', Icons.cancel_outlined),
    ];
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 10),
      child: Row(
        children: [
          for (final (f, label, icon) in items) ...[
            _Chip(
              selected: selected == f,
              icon: icon,
              label: '$label (${count(f)})',
              onTap: () => onChanged(f),
            ),
            const SizedBox(width: 10),
          ],
        ],
      ),
    );
  }
}

class _Chip extends StatelessWidget {
  const _Chip({
    required this.selected,
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final bool selected;
  final IconData? icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final fg = selected ? AppColors.navbarCream : _ink;
    return Material(
      color: selected ? AppColors.storyMahogany : _card,
      shape: StadiumBorder(
        side: BorderSide(
          color: selected ? AppColors.storyMahogany : AppColors.border,
        ),
      ),
      elevation: selected ? 2 : 0,
      shadowColor: AppColors.warmActiveShadow,
      child: InkWell(
        customBorder: const StadiumBorder(),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (icon != null) ...[
                Icon(icon, size: 20, color: fg),
                const SizedBox(width: 8),
              ],
              Text(
                label,
                style: TextStyle(
                  fontFamily: AppFonts.garamond,
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: fg,
                ),
              ),
            ],
          ),
        ),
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

  final BatikOrder order;
  final VoidCallback onOpen;
  final VoidCallback onCancel;

  String get _title => order.designOptionName.isEmpty
      ? order.productTypeDisplay
      : '${order.productTypeDisplay} · ${order.designOptionName}';

  String get _date {
    final d = order.createdAt;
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
    return 'Dipesan ${d.day} ${months[d.month - 1]} ${d.year}';
  }

  @override
  Widget build(BuildContext context) {
    final stage = order.stage;
    return Material(
      color: _card,
      borderRadius: BorderRadius.circular(20),
      elevation: 2,
      shadowColor: AppColors.warmCardShadow,
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: onOpen,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(14, 14, 10, 14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 76,
                    height: 76,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(14),
                      gradient: const LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [
                          AppColors.storyMahoganyLight,
                          AppColors.storyGoldDeep,
                        ],
                      ),
                    ),
                    child: const Icon(
                      Icons.palette_outlined,
                      color: AppColors.navbarCream,
                      size: 38,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                order.code,
                                style: const TextStyle(
                                  fontFamily: AppFonts.garamond,
                                  fontSize: 21,
                                  fontWeight: FontWeight.w800,
                                  color: _ink,
                                ),
                              ),
                            ),
                            _StatusPill(stage: stage, label: order.stageLabel),
                          ],
                        ),
                        Text(
                          _title,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontFamily: AppFonts.garamond,
                            fontSize: 19,
                            fontWeight: FontWeight.w800,
                            color: _ink,
                          ),
                        ),
                        Text(
                          'Motif ${order.motifName} • ${order.quantity} ${order.unit}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontFamily: AppFonts.garamond,
                            fontSize: 16,
                            color: AppColors.brownMuted,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          rupiah(order.totalPrice),
                          style: const TextStyle(
                            fontFamily: AppFonts.garamond,
                            fontSize: 21,
                            fontWeight: FontWeight.w800,
                            color: _ink,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Padding(
                    padding: EdgeInsets.only(top: 26),
                    child: Icon(Icons.chevron_right_rounded, color: _ink),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              if (stage == OrderStage.processing ||
                  stage == OrderStage.shipped) ...[
                _Stepper(order: order),
                if (order.canCancel)
                  Align(
                    alignment: Alignment.centerRight,
                    child: TextButton.icon(
                      style: TextButton.styleFrom(
                        foregroundColor: AppColors.danger,
                        visualDensity: VisualDensity.compact,
                      ),
                      onPressed: onCancel,
                      icon: const Icon(Icons.cancel_outlined, size: 18),
                      label: const Text('Batalkan Pesanan'),
                    ),
                  ),
              ] else if (stage == OrderStage.completed)
                _Banner(
                  color: AppColors.orderPendingSurface,
                  icon: Icons.inventory_2_outlined,
                  text: 'Pesanan telah selesai diterima. $_date',
                  action: OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      foregroundColor: _ink,
                      side: const BorderSide(color: _ink),
                      shape: const StadiumBorder(),
                      visualDensity: VisualDensity.compact,
                    ),
                    onPressed: () => Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => const FashionPreferencePage(),
                      ),
                    ),
                    icon: const Icon(Icons.shopping_cart_outlined, size: 18),
                    label: const Text('Beli Lagi'),
                  ),
                )
              else
                _Banner(
                  color: AppColors.orderCancelledSurface,
                  icon: Icons.cancel_outlined,
                  iconColor: AppColors.danger,
                  text: 'Pesanan ini telah dibatalkan. $_date',
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StatusPill extends StatelessWidget {
  const _StatusPill({required this.stage, required this.label});

  final OrderStage stage;
  final String label;

  @override
  Widget build(BuildContext context) {
    final (bg, fg, icon, _) = switch (stage) {
      OrderStage.processing => (
        AppColors.statusProcessing,
        AppColors.statusProcessingText,
        Icons.schedule_rounded,
        'Diproses',
      ),
      OrderStage.shipped => (
        AppColors.statusPending,
        AppColors.statusPendingText,
        Icons.local_shipping_outlined,
        'Dikirim',
      ),
      OrderStage.completed => (
        AppColors.statusCompleted,
        AppColors.statusCompletedText,
        Icons.check_circle_outline_rounded,
        'Selesai',
      ),
      OrderStage.cancelled => (
        AppColors.statusCancelled,
        AppColors.statusCancelledText,
        Icons.cancel_outlined,
        'Dibatalkan',
      ),
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: fg),
          const SizedBox(width: 4),
          Text(
            label,
            style: TextStyle(
              fontFamily: AppFonts.garamond,
              fontSize: 15,
              fontWeight: FontWeight.w800,
              color: fg,
            ),
          ),
        ],
      ),
    );
  }
}

// Empat langkah mengikuti status server: Dibuat → Dikonfirmasi → Diproses → Selesai.
class _Stepper extends StatelessWidget {
  const _Stepper({required this.order});

  final BatikOrder order;

  @override
  Widget build(BuildContext context) {
    final current = switch (order.status.toLowerCase()) {
      'pending' => 0,
      'confirmed' => 1,
      _ => 2,
    };
    const labels = ['Pesanan\nDibuat', 'Dikonfirmasi', 'Diproses', 'Selesai'];
    const icons = [
      Icons.receipt_long_outlined,
      Icons.thumb_up_alt_outlined,
      Icons.inventory_2_outlined,
      Icons.check_rounded,
    ];
    final children = <Widget>[];
    for (var i = 0; i < 4; i++) {
      children.add(
        _Step(
          label: labels[i],
          icon: icons[i],
          done: i < current,
          active: i == current,
        ),
      );
      if (i < 3) {
        children.add(
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(top: 15),
              child: Container(
                height: 2,
                color: i < current ? AppColors.storyMahogany : AppColors.border,
              ),
            ),
          ),
        );
      }
    }
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: children,
    );
  }
}

class _Step extends StatelessWidget {
  const _Step({
    required this.label,
    required this.icon,
    required this.done,
    required this.active,
  });

  final String label;
  final IconData icon;
  final bool done;
  final bool active;

  @override
  Widget build(BuildContext context) {
    final reached = done || active;
    return SizedBox(
      width: 62,
      child: Column(
        children: [
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: done
                  ? AppColors.storyMahogany
                  : active
                  ? AppColors.orderIconSurface
                  : Colors.transparent,
              border: Border.all(
                color: reached ? AppColors.storyGoldDeep : AppColors.border,
                width: active ? 2.5 : 1.5,
              ),
            ),
            child: Icon(
              done ? Icons.check_rounded : icon,
              size: 18,
              color: done
                  ? AppColors.navbarCream
                  : active
                  ? AppColors.storyMahogany
                  : AppColors.border,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontFamily: AppFonts.garamond,
              fontSize: 14,
              height: 1.05,
              fontWeight: reached ? FontWeight.w800 : FontWeight.w500,
              color: reached ? _ink : AppColors.brownMuted,
            ),
          ),
        ],
      ),
    );
  }
}

class _Banner extends StatelessWidget {
  const _Banner({
    required this.color,
    required this.icon,
    required this.text,
    this.iconColor = AppColors.brownMuted,
    this.action,
  });

  final Color color;
  final IconData icon;
  final Color iconColor;
  final String text;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(12, 10, 10, 10),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          Icon(icon, color: iconColor),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(
                fontFamily: AppFonts.garamond,
                fontSize: 16,
                height: 1.15,
                color: _ink,
              ),
            ),
          ),
          if (action != null) ...[const SizedBox(width: 8), action!],
        ],
      ),
    );
  }
}

class _EmptyOrders extends StatelessWidget {
  const _EmptyOrders();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(28),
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
                MaterialPageRoute<void>(
                  builder: (_) => const FashionPreferencePage(),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
