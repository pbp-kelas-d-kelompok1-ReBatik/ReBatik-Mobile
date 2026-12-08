import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import 'package:rebatik_mobile/core/theme/app_colors.dart';
import 'package:rebatik_mobile/core/widgets/rebatik_home_app_bar.dart';
import 'package:rebatik_mobile/core/widgets/rebatik_page_background.dart';
import 'package:rebatik_mobile/widgets/rebatik_bottom_nav.dart';

import '../marketplace_style.dart';
import '../models/order.dart';
import '../services/marketplace_service.dart';
import '../widgets/async_states.dart';
import '../widgets/cancel_order_sheet.dart';
import '../widgets/order_widgets.dart';
import 'product_detail_page.dart';

// Detail satu pesanan Marketplace: progres, riwayat status, rincian, dan
// tombol batal selama pesanan masih menunggu konfirmasi admin.
class OrderDetailPage extends StatefulWidget {
  const OrderDetailPage({super.key, required this.orderId});

  final String orderId;

  @override
  State<OrderDetailPage> createState() => _OrderDetailPageState();
}

class _OrderDetailPageState extends State<OrderDetailPage> {
  final _service = MarketplaceService();
  late Future<MarketplaceOrder> _future = _service.fetchOrder(widget.orderId);

  Future<void> _reload() {
    final next = _service.fetchOrder(widget.orderId);
    setState(() {
      _future = next;
    });
    return next.then((_) {}, onError: (_) {});
  }

  Future<void> _cancel(MarketplaceOrder order) async {
    final cancelled = await showCancelOrderSheet(
      context,
      order: order,
      service: _service,
    );
    if (cancelled == null || !mounted) return;
    setState(() {
      _future = Future.value(cancelled);
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Pesanan #${order.referenceCode} dibatalkan.')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      bottomNavigationBar: const ReBatikBottomNav(
        selected: ReBatikTab.marketplace,
      ),
      appBar: const RebatikHomeAppBar(subtitle: 'Detail Pesanan'),
      body: ReBatikPageBackground(
        child: FutureBuilder<MarketplaceOrder>(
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
            final order = snapshot.data!;
            return RefreshIndicator(
              onRefresh: _reload,
              child: ListView(
                padding: const EdgeInsets.fromLTRB(12, 14, 12, 24),
                children: [
                  _Header(order: order),
                  const SizedBox(height: 12),
                  _ProgressSection(order: order),
                  const SizedBox(height: 12),
                  _DetailSection(order: order, onCancel: () => _cancel(order)),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.order});

  final MarketplaceOrder order;

  @override
  Widget build(BuildContext context) {
    return MarketplacePanel(
      color: MarketplaceColors.panel,
      borderColor: MarketplaceColors.panelBorder,
      radius: 22,
      child: Row(
        children: [
          ProductThumb(url: order.productImageUrl, size: 70),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  order.productName,
                  style: const TextStyle(
                    fontSize: 25,
                    height: 1.1,
                    fontWeight: FontWeight.bold,
                    color: AppColors.navbarInk,
                  ),
                ),
                const SizedBox(height: 4),
                OrderStatusPill(
                  status: order.status,
                  label: order.statusDisplay,
                ),
                const SizedBox(height: 4),
                Text(
                  '#${order.referenceCode} · Dipesan ${formatDate(order.createdAt)}',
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
    );
  }
}

class _ProgressSection extends StatelessWidget {
  const _ProgressSection({required this.order});

  final MarketplaceOrder order;

  // Waktu perubahan ke [status] dari riwayat, bila ada.
  DateTime? _changedAt(String status) {
    for (final change in order.statusHistory) {
      if (change.toStatus == status) return change.changedAt;
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final steps = [
      (
        title: 'Pesanan Dibuat',
        icon: Icons.receipt_long_outlined,
        time: order.createdAt as DateTime?,
        hint: '',
      ),
      (
        title: 'Menunggu Konfirmasi Admin',
        icon: Icons.chat_outlined,
        time: null,
        hint: 'Admin akan menghubungi lewat WhatsApp',
      ),
      (
        title: 'Diproses Pengrajin',
        icon: Icons.content_cut,
        time: _changedAt(OrderStatus.processing),
        hint: 'Karya sedang disiapkan pengrajin',
      ),
      (
        title: order.isDropOff
            ? 'Siap Diambil di Drop-off Point'
            : 'Dikirim lewat Kurir',
        icon: order.isDropOff
            ? Icons.storefront_outlined
            : Icons.local_shipping_outlined,
        time: _changedAt(OrderStatus.ready),
        hint: order.isDropOff
            ? 'Ambil karya di lokasi Drop-off pilihanmu'
            : 'Kurir sedang menuju alamatmu',
      ),
      (
        title: 'Selesai',
        icon: Icons.task_alt,
        time: _changedAt(OrderStatus.completed),
        hint: '',
      ),
    ];
    // Tahap pertama selalu selesai, jadi progres digeser satu.
    final current = currentOrderStep(order.status, steps: 4) + 1;
    final history = order.statusHistory.reversed.toList();

    return MarketplacePanel(
      padding: const EdgeInsets.all(16),
      borderColor: MarketplaceColors.sectionBorder,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const _SectionTitle('Progres Pesanan'),
          const SizedBox(height: 14),
          if (order.isCancelled)
            const _CancelledNote()
          else
            for (var i = 0; i < steps.length; i++)
              _VerticalStep(
                title: steps[i].title,
                icon: steps[i].icon,
                subtitle: i == current
                    ? steps[i].hint
                    : steps[i].time == null || i > current
                    ? ''
                    : formatDateTime(steps[i].time!),
                state: orderStepState(i, current),
                isLast: i == steps.length - 1,
              ),
          if (history.isNotEmpty) ...[
            const Divider(height: 28, color: AppColors.border),
            const Text(
              'Riwayat Status',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: AppColors.navbarInk,
              ),
            ),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.only(left: 12),
              decoration: const BoxDecoration(
                border: Border(
                  left: BorderSide(color: AppColors.border, width: 2),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  for (final change in history)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 6),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            change.toStatusDisplay,
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: AppColors.navbarInk,
                            ),
                          ),
                          Text(
                            formatDateTime(change.changedAt),
                            style: const TextStyle(
                              fontSize: 13,
                              color: AppColors.brownMuted,
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _VerticalStep extends StatelessWidget {
  const _VerticalStep({
    required this.title,
    required this.icon,
    required this.subtitle,
    required this.state,
    required this.isLast,
  });

  final String title;
  final IconData icon;
  final String subtitle;
  final OrderStepState state;
  final bool isLast;

  @override
  Widget build(BuildContext context) {
    final active = state != OrderStepState.todo;
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Column(
            children: [
              OrderStepDot(state: state, icon: icon),
              if (!isLast)
                Expanded(
                  child: Container(
                    width: 2,
                    constraints: const BoxConstraints(minHeight: 14),
                    color: state == OrderStepState.done
                        ? AppColors.storyMahogany
                        : AppColors.border,
                  ),
                ),
            ],
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(top: 4, bottom: isLast ? 0 : 14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 17,
                      fontWeight: state == OrderStepState.current
                          ? FontWeight.w800
                          : active
                          ? FontWeight.bold
                          : FontWeight.normal,
                      color: active
                          ? AppColors.navbarInk
                          : AppColors.brownMuted,
                    ),
                  ),
                  if (subtitle.isNotEmpty)
                    Text(
                      subtitle,
                      style: const TextStyle(
                        fontSize: 14,
                        color: AppColors.brownMuted,
                      ),
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _CancelledNote extends StatelessWidget {
  const _CancelledNote();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.orderCancelledSurface,
        borderRadius: BorderRadius.circular(14),
      ),
      child: const Row(
        children: [
          Icon(Icons.cancel_outlined, color: AppColors.statusCancelledText),
          SizedBox(width: 10),
          Expanded(
            child: Text(
              'Pesanan ini telah dibatalkan. Stok produk sudah dikembalikan '
              'ke katalog.',
              style: TextStyle(fontSize: 16, color: AppColors.warmInk),
            ),
          ),
        ],
      ),
    );
  }
}

class _DetailSection extends StatelessWidget {
  const _DetailSection({required this.order, required this.onCancel});

  final MarketplaceOrder order;
  final VoidCallback onCancel;

  @override
  Widget build(BuildContext context) {
    final point = order.dropoffPoint;
    return MarketplacePanel(
      padding: const EdgeInsets.all(16),
      borderColor: MarketplaceColors.sectionBorder,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const _SectionTitle('Rincian Pesanan'),
          const Divider(height: 20, color: AppColors.border),
          Row(
            children: [
              const Text(
                'Produk',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: InkWell(
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) =>
                          ProductDetailPage(productId: order.productId),
                    ),
                  ),
                  child: Text(
                    order.productName,
                    textAlign: TextAlign.right,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      decoration: TextDecoration.underline,
                    ),
                  ),
                ),
              ),
            ],
          ),
          SummaryRow(
            label: 'Harga satuan',
            value: formatRupiah(order.unitPrice),
          ),
          SummaryRow(label: 'Jumlah', value: '${order.quantity} buah'),
          if (order.discountAmount > 0)
            SummaryRow(
              label: 'Potongan · ${order.voucherCode ?? 'voucher'}',
              value: '−${formatRupiah(order.discountAmount)}',
              color: AppColors.statusCompletedText,
            ),
          const Divider(height: 16, color: AppColors.border),
          SummaryRow(
            label: 'Total Harga',
            value: formatRupiah(order.totalPrice),
            emphasize: true,
          ),
          const Divider(height: 16, color: AppColors.border),
          _Field(
            label: 'Metode Penerimaan',
            child: Row(
              children: [
                Icon(
                  order.isDropOff
                      ? Icons.storefront_outlined
                      : Icons.local_shipping_outlined,
                  size: 18,
                  color: AppColors.brownDark,
                ),
                const SizedBox(width: 6),
                Text(
                  order.deliveryMethodDisplay,
                  style: const TextStyle(
                    fontSize: 16,
                    color: AppColors.brownDark,
                  ),
                ),
              ],
            ),
          ),
          if (point != null)
            _Field(
              label: 'Lokasi Drop-off',
              child: _DropOffBox(
                name: '${point.name} · ${point.city}',
                address: point.address,
                hours: point.operatingHours,
                mapsUrl: point.mapsUrl,
              ),
            )
          else if (order.address.isNotEmpty)
            _Field(label: 'Alamat Pengiriman', text: order.address),
          _Field(label: 'Nomor WhatsApp', text: order.whatsapp),
          if (order.notes.isNotEmpty)
            _Field(label: 'Catatan', text: order.notes),
          if (order.canCancel) ...[
            const Divider(height: 28, color: AppColors.border),
            const Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Icons.info_outline, size: 17, color: AppColors.brownMuted),
                SizedBox(width: 6),
                Expanded(
                  child: Text(
                    'Pesanan masih dapat dibatalkan selama belum dikonfirmasi '
                    'oleh admin.',
                    style: TextStyle(fontSize: 14, color: AppColors.brownMuted),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            OutlinedButton.icon(
              onPressed: onCancel,
              icon: const Icon(Icons.close, size: 18),
              label: const Text('Batalkan Pesanan'),
              style: OutlinedButton.styleFrom(
                minimumSize: const Size.fromHeight(50),
                shape: const StadiumBorder(),
                side: const BorderSide(color: AppColors.danger, width: 1.5),
                backgroundColor: AppColors.warmSurface,
                foregroundColor: AppColors.danger,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: const TextStyle(
        fontSize: 21,
        fontWeight: FontWeight.bold,
        color: AppColors.navbarInk,
      ),
    );
  }
}

// Judul kecil tebal dengan isi di bawahnya ([text] atau [child]).
class _Field extends StatelessWidget {
  const _Field({required this.label, this.text, this.child});

  final String label;
  final String? text;
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 2),
          child ??
              Text(
                text ?? '-',
                style: const TextStyle(
                  fontSize: 16,
                  color: AppColors.brownDark,
                ),
              ),
        ],
      ),
    );
  }
}

class _DropOffBox extends StatelessWidget {
  const _DropOffBox({
    required this.name,
    required this.address,
    required this.hours,
    required this.mapsUrl,
  });

  final String name;
  final String address;
  final String hours;
  final String? mapsUrl;

  Future<void> _openMaps(BuildContext context) async {
    final uri = Uri.tryParse(mapsUrl ?? '');
    final opened =
        uri != null &&
        await launchUrl(uri, mode: LaunchMode.externalApplication);
    if (!opened && context.mounted) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Peta tidak bisa dibuka.')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(top: 2),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: MarketplaceColors.summary,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: MarketplaceColors.summaryBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            name,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: AppColors.navbarInk,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            address,
            style: const TextStyle(fontSize: 15, color: AppColors.brownDark),
          ),
          const SizedBox(height: 6),
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 8,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.schedule,
                    size: 15,
                    color: AppColors.brownMuted,
                  ),
                  const SizedBox(width: 5),
                  Text(
                    hours.isEmpty ? '-' : hours,
                    style: const TextStyle(
                      fontSize: 14,
                      color: AppColors.brownMuted,
                    ),
                  ),
                ],
              ),
              if (mapsUrl != null)
                TextButton.icon(
                  onPressed: () => _openMaps(context),
                  icon: const Icon(Icons.open_in_new, size: 16),
                  label: const Text('Buka di Maps'),
                  iconAlignment: IconAlignment.end,
                  style: TextButton.styleFrom(
                    foregroundColor: AppColors.brown,
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    textStyle: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                      decoration: TextDecoration.underline,
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
