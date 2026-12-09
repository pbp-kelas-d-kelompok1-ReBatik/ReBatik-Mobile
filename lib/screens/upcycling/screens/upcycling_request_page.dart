import 'package:flutter/material.dart';

import '../../../core/constants/app_assets.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_fonts.dart';
import '../../../core/widgets/primary_action_button.dart';
import '../../../core/widgets/rebatik_home_app_bar.dart';
import '../../../core/widgets/rebatik_page_background.dart';
import '../../../widgets/rebatik_bottom_nav.dart';
import '../../marketplace/marketplace_style.dart' show formatRupiah;
import '../../marketplace/widgets/async_states.dart';
import '../models/upcycling_request.dart';
import '../services/upcycling_service.dart';
import '../widgets/upcycling_fabric_image.dart';
import '../widgets/upcycling_handoff_form.dart';
import '../widgets/upcycling_hero.dart';
import '../widgets/upcycling_product_delivery_form.dart';
import 'upcycling_form_page.dart';

class UpcyclingRequestPage extends StatefulWidget {
  const UpcyclingRequestPage({
    super.key,
    required this.requestId,
    this.onChanged,
  });

  final String requestId;
  final VoidCallback? onChanged;

  @override
  State<UpcyclingRequestPage> createState() => _UpcyclingRequestPageState();
}

class _UpcyclingRequestPageState extends State<UpcyclingRequestPage> {
  final _service = const UpcyclingService();
  late Future<UpcyclingRequestDetail> _detail = _service.fetchRequest(
    widget.requestId,
  );
  _DetailAction? _activeAction;

  Future<void> _edit(UpcyclingRequestDetail detail) async {
    final saved = await Navigator.of(context).push<bool>(
      MaterialPageRoute(builder: (_) => UpcyclingFormPage.edit(detail: detail)),
    );
    if (!mounted || saved != true) return;
    _reload();
    widget.onChanged?.call();
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Perubahan permintaan berhasil disimpan.')),
    );
  }

  Future<void> _confirmCancellation() async {
    if (_activeAction != null) return;
    final confirmed = await _confirmAction(
      title: 'Batalkan permintaan?',
      message: 'Permintaan yang dibatalkan tetap tersimpan di riwayat.',
      actionLabel: 'Ya, batalkan',
    );
    if (!mounted || confirmed != true) return;

    await _runAction(
      _DetailAction.cancel,
      () => _service.cancelRequest(widget.requestId),
      'Permintaan berhasil dibatalkan.',
    );
  }

  Future<void> _reviewQuote(UpcyclingQuote quote, bool approve) async {
    if (_activeAction != null) return;
    final confirmed = await _confirmAction(
      title: approve ? 'Setujui harga?' : 'Tolak penawaran?',
      message: approve
          ? 'Setujui total ${_formatQuoteAmount(quote.total)}? Status akan berubah menjadi Menunggu detail penerimaan produk.'
          : 'Menolak penawaran akan membatalkan permintaan. Jika kain sudah diterima, admin akan mengatur pengembaliannya.',
      actionLabel: approve ? 'Ya, setujui' : 'Ya, tolak',
    );
    if (!mounted || confirmed != true) return;
    await _runAction(
      approve ? _DetailAction.approveQuote : _DetailAction.rejectQuote,
      () => approve
          ? _service.approveQuote(widget.requestId)
          : _service.rejectQuote(widget.requestId),
      approve
          ? 'Penawaran harga disetujui.'
          : 'Penawaran ditolak dan permintaan dibatalkan.',
    );
  }

  Future<bool?> _confirmAction({
    required String title,
    required String message,
    required String actionLabel,
  }) => showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(title),
      content: Text(message),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: const Text('Kembali'),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(context, true),
          child: Text(actionLabel),
        ),
      ],
    ),
  );

  Future<void> _saveHandoff(FabricHandoffMethod method, String note) {
    return _runAction(
      _DetailAction.saveHandoff,
      () => _service.saveFabricHandoff(widget.requestId, method, note),
      'Rencana penyerahan kain disimpan.',
    );
  }

  Future<void> _saveProductDelivery(
    ProductDeliveryMethod method,
    String address,
  ) {
    return _runAction(
      _DetailAction.saveProductDelivery,
      () => _service.saveProductDelivery(widget.requestId, method, address),
      'Detail penerimaan disimpan. Produksi dimulai.',
    );
  }

  Future<void> _confirmReceipt() async {
    if (_activeAction != null) return;
    final confirmed = await _confirmAction(
      title: 'Konfirmasi produk diterima?',
      message: 'Pastikan produk sudah diterima. Konfirmasi ini akan menyelesaikan permintaan.',
      actionLabel: 'Ya, sudah diterima',
    );
    if (!mounted || confirmed != true) return;
    await _runAction(
      _DetailAction.confirmReceipt,
      () => _service.confirmCompletion(widget.requestId),
      'Penerimaan produk dikonfirmasi. Permintaan selesai.',
    );
  }

  Future<void> _runAction(
    _DetailAction action,
    Future<UpcyclingRequestDetail> Function() submit,
    String successMessage,
  ) async {
    if (_activeAction != null) return;
    final onChanged = widget.onChanged;
    setState(() => _activeAction = action);
    try {
      final detail = await submit();
      onChanged?.call();
      if (!mounted) return;
      setState(() {
        _detail = Future.value(detail);
      });
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(successMessage)));
    } on UpcyclingException catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(error.message),
          action: SnackBarAction(label: 'Muat ulang', onPressed: _reload),
        ),
      );
    } finally {
      if (mounted) setState(() => _activeAction = null);
    }
  }

  Future<void> _reload() async {
    if (!mounted || _activeAction != null) return;
    final detail = _service.fetchRequest(widget.requestId);
    setState(() {
      _detail = detail;
    });
    try {
      await detail;
    } on UpcyclingException {
      // FutureBuilder menampilkan pesan dan tombol coba lagi.
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const RebatikHomeAppBar(subtitle: 'Upcycling'),
      bottomNavigationBar: const ReBatikBottomNav(),
      body: ReBatikPageBackground(
        child: RefreshIndicator(
          color: AppColors.homeBrown,
          onRefresh: _reload,
          notificationPredicate: (notification) =>
              _activeAction == null &&
              defaultScrollNotificationPredicate(notification),
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(14, 0, 14, 24),
            children: [
              Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 720),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const UpcyclingHero(
                        title: 'Detail Permintaan',
                        subtitle:
                            'Lihat perkembangan permintaan upcycling Anda.',
                      ),
                      DecoratedBox(
                        decoration: BoxDecoration(
                          color: AppColors.upcyclingPanel,
                          borderRadius: BorderRadius.circular(24),
                          border: Border.all(
                            color: AppColors.upcyclingCardBorder,
                          ),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(14, 8, 14, 20),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Align(
                                alignment: Alignment.centerLeft,
                                child: TextButton.icon(
                                  onPressed: () =>
                                      Navigator.of(context).maybePop(),
                                  icon: const Icon(Icons.arrow_back, size: 17),
                                  label: const Text(
                                    'Permintaan Saya',
                                    style: TextStyle(
                                      decoration: TextDecoration.underline,
                                    ),
                                  ),
                                ),
                              ),
                              FutureBuilder<UpcyclingRequestDetail>(
                                future: _detail,
                                builder: (context, snapshot) {
                                  if (snapshot.connectionState !=
                                          ConnectionState.done &&
                                      !snapshot.hasData) {
                                    return const Padding(
                                      padding: EdgeInsets.all(20),
                                      child: Center(
                                        child: CircularProgressIndicator(),
                                      ),
                                    );
                                  }
                                  if (snapshot.hasError) {
                                    return ErrorRetry(
                                      message: snapshot.error.toString(),
                                      onRetry: _reload,
                                    );
                                  }
                                  return _RequestDetails(
                                    detail: snapshot.requireData,
                                    activeAction: _activeAction,
                                    onEdit: () => _edit(snapshot.requireData),
                                    onCancel: _confirmCancellation,
                                    onSaveHandoff: _saveHandoff,
                                    onReviewQuote: _reviewQuote,
                                    onSaveProductDelivery: _saveProductDelivery,
                                    onConfirmReceipt: _confirmReceipt,
                                  );
                                },
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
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

enum _DetailAction {
  cancel,
  saveHandoff,
  approveQuote,
  rejectQuote,
  saveProductDelivery,
  confirmReceipt,
}

String _formatQuoteAmount(double amount) {
  final hundredths = (amount * 100).round();
  final whole = formatRupiah(hundredths ~/ 100);
  final fraction = hundredths % 100;
  return fraction == 0
      ? whole
      : '$whole,${fraction.toString().padLeft(2, '0')}';
}

const _sectionStyle = TextStyle(
  fontFamily: AppFonts.garamond,
  fontSize: 24,
  fontWeight: FontWeight.bold,
  color: AppColors.brownDark,
);

class _RequestDetails extends StatelessWidget {
  const _RequestDetails({
    required this.detail,
    required this.activeAction,
    required this.onEdit,
    required this.onCancel,
    required this.onSaveHandoff,
    required this.onReviewQuote,
    required this.onSaveProductDelivery,
    required this.onConfirmReceipt,
  });

  final UpcyclingRequestDetail detail;
  final _DetailAction? activeAction;
  final VoidCallback onEdit;
  final VoidCallback onCancel;
  final void Function(FabricHandoffMethod method, String note) onSaveHandoff;
  final void Function(UpcyclingQuote quote, bool approve) onReviewQuote;
  final void Function(ProductDeliveryMethod method, String address)
  onSaveProductDelivery;
  final VoidCallback onConfirmReceipt;

  @override
  Widget build(BuildContext context) {
    final request = detail.request;
    final date = MaterialLocalizations.of(context)
        .formatShortDate(request.createdAt.toLocal());
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: 12,
          runSpacing: 4,
          children: [
            Text(request.product, style: _sectionStyle.copyWith(fontSize: 30)),
            Text(
              '${request.code} · Diajukan $date',
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
        ),
        const Divider(height: 24, color: AppColors.upcyclingCardBorder),
        _DetailSection(
          title: 'Status',
          children: [
            if (detail.timeline.isEmpty) Text(request.status),
            if (detail.awaitsFabric) ...[
              UpcyclingHandoffForm(
                key: ValueKey((detail.handoffMethod, detail.handoffLocation)),
                detail: detail,
                saving: activeAction == _DetailAction.saveHandoff,
                onSave: activeAction == null ? onSaveHandoff : null,
              ),
              const Divider(height: 24, color: AppColors.upcyclingCardBorder),
            ],
            for (final step in detail.timeline) _StatusStep(step: step),
            const Align(
              alignment: Alignment.centerRight,
              child: Padding(
                padding: EdgeInsets.only(top: 10),
                child: Image(
                  image: AssetImage(AppAssets.shirtMascot),
                  width: 62,
                  height: 62,
                  excludeFromSemantics: true,
                ),
              ),
            ),
          ],
        ),
        if (detail.quote case final quote?) ...[
          const SizedBox(height: 14),
          _QuoteSection(
            quote: quote,
            showActions: detail.canReviewQuote,
            showBatik: detail.wantsBatikAccent,
            activeAction: activeAction,
            onReview: (approve) => onReviewQuote(quote, approve),
          ),
        ],
        if (detail.awaitsDeliveryDetails) ...[
          const SizedBox(height: 14),
          _DetailSection(
            title: 'Detail Penerimaan Produk',
            children: [
              UpcyclingProductDeliveryForm(
                saving: activeAction == _DetailAction.saveProductDelivery,
                detail: detail,
                onSave: activeAction == null ? onSaveProductDelivery : null,
              ),
            ],
          ),
        ],
        const SizedBox(height: 14),
        _RequestSummary(detail: detail),
        const Divider(height: 28, color: AppColors.upcyclingCardBorder),
        if (detail.canEdit || detail.canCancel) ...[
          const Text(
            'Jika dibatalkan, permintaan tetap tersimpan di riwayat.',
            style: TextStyle(color: AppColors.brownMuted),
          ),
          const SizedBox(height: 8),
        ],
        if (detail.canEdit) ...[
          OutlinedButton(
            onPressed: activeAction == null ? onEdit : null,
            child: const Text('Edit permintaan'),
          ),
          const SizedBox(height: 8),
        ],
        if (detail.canCancel) ...[
          OutlinedButton(
            onPressed: activeAction == null ? onCancel : null,
            style: OutlinedButton.styleFrom(
              foregroundColor: AppColors.statusCancelledText,
              side: const BorderSide(color: AppColors.statusCancelledText),
            ),
            child: Text(
              activeAction == _DetailAction.cancel
                  ? 'Membatalkan…'
                  : 'Batalkan permintaan',
            ),
          ),
          const SizedBox(height: 8),
        ],
        if (detail.canConfirmReceipt) ...[
          PrimaryActionButton(
            label: activeAction == _DetailAction.confirmReceipt
                ? 'Mengonfirmasi…'
                : 'Konfirmasi produk diterima',
            onPressed: activeAction == null ? onConfirmReceipt : null,
            expand: true,
            fontSize: 14,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 13),
          ),
          const SizedBox(height: 8),
        ],
        const Tooltip(
          message: 'Kontak tim sedang disiapkan',
          child: PrimaryActionButton(
            label: 'Hubungi Tim via WhatsApp',
            onPressed: null,
            expand: true,
            fontSize: 14,
            padding: EdgeInsets.symmetric(horizontal: 12, vertical: 13),
          ),
        ),
      ],
    );
  }
}

class _QuoteSection extends StatelessWidget {
  const _QuoteSection({
    required this.quote,
    required this.showActions,
    required this.showBatik,
    required this.activeAction,
    required this.onReview,
  });

  final UpcyclingQuote quote;
  final bool showActions;
  final bool showBatik;
  final _DetailAction? activeAction;
  final ValueChanged<bool> onReview;

  @override
  Widget build(BuildContext context) {
    final components = [
      if (quote.work case final work?) ('Harga pengerjaan', work),
      if (showBatik && quote.batik != null)
        ('Biaya kain batik tambahan', quote.batik!),
      if (quote.additionalFee case final extra? when extra > 0)
        (quote.additionalFeeLabel ?? 'Biaya tambahan', extra),
    ];
    return _DetailSection(
      title: 'Penawaran Harga',
      children: [
        for (final (label, amount) in components)
          _SummaryRow(label: label, value: _formatQuoteAmount(amount)),
        if (components.isNotEmpty)
          const Divider(color: AppColors.upcyclingCardBorder),
        _SummaryRow(
          label: 'Total penawaran',
          value: _formatQuoteAmount(quote.total),
        ),
        if (quote.notes case final notes?) ...[
          const SizedBox(height: 8),
          _SummaryRow(label: 'Catatan penawaran', value: notes),
        ],
        if (showActions) ...[
          const SizedBox(height: 12),
          PrimaryActionButton(
            label: activeAction == _DetailAction.approveQuote
                ? 'Menyetujui…'
                : 'Setujui harga',
            onPressed: activeAction == null ? () => onReview(true) : null,
            expand: true,
            fontSize: 14,
          ),
          const SizedBox(height: 8),
          OutlinedButton(
            onPressed: activeAction == null ? () => onReview(false) : null,
            style: OutlinedButton.styleFrom(
              foregroundColor: AppColors.statusCancelledText,
              side: const BorderSide(color: AppColors.statusCancelledText),
            ),
            child: Text(
              activeAction == _DetailAction.rejectQuote
                  ? 'Menolak…'
                  : 'Tolak penawaran',
            ),
          ),
        ],
      ],
    );
  }
}

class _DetailSection extends StatelessWidget {
  const _DetailSection({required this.title, required this.children});

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: EdgeInsets.zero,
      color: AppColors.upcyclingSurface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: AppColors.upcyclingCardBorder),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(title, style: _sectionStyle),
            const SizedBox(height: 10),
            ...children,
          ],
        ),
      ),
    );
  }
}

class _StatusStep extends StatelessWidget {
  const _StatusStep({required this.step});

  final UpcyclingStatusStep step;

  @override
  Widget build(BuildContext context) {
    final (icon, background, status) = switch (step.state) {
      'done' => (Icons.check, AppColors.brownDark, 'Selesai'),
      'current' => (null, AppColors.upcyclingSelectedStart, 'Tahap saat ini'),
      'cancelled' => (Icons.close, AppColors.statusCancelledText, 'Berakhir'),
      _ => (null, AppColors.upcyclingSurface, 'Tahap berikutnya'),
    };
    final time = step.recordedAt?.toLocal();
    final locale = MaterialLocalizations.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 7),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Semantics(
            label: status,
            child: Container(
              width: 26,
              height: 26,
              decoration: BoxDecoration(
                color: background,
                shape: BoxShape.circle,
                border: Border.all(color: AppColors.upcyclingSelectedStart),
              ),
              child: icon == null
                  ? null
                  : Icon(icon, size: 16, color: AppColors.creamLight),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  step.label,
                  style: TextStyle(
                    color: AppColors.brownDark,
                    fontWeight: step.state == 'current'
                        ? FontWeight.bold
                        : FontWeight.normal,
                  ),
                ),
                if (time != null)
                  Text(
                    '${locale.formatShortDate(time)}, ${locale.formatTimeOfDay(TimeOfDay.fromDateTime(time))}',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _RequestSummary extends StatelessWidget {
  const _RequestSummary({required this.detail});

  final UpcyclingRequestDetail detail;

  @override
  Widget build(BuildContext context) {
    final request = detail.request;
    final fields = <String, String?>{
      'Kain': [request.fabric, detail.fabricDescription].nonNulls.join(' · '),
      'Barang awal': detail.originalItem,
      'Motif batik': detail.batikPattern,
      'Ukuran kain': detail.fabricDimensions,
      'Kategori produk': request.category,
      'Model produk': request.product,
      'Jumlah produk': '${request.quantity} produk',
      'Catatan': detail.notes,
      'Alasan pembatalan': detail.cancellationReason,
      'Pengembalian kain': detail.returnStatus,
      'Cara menerima produk': detail.deliveryMethod?.label,
      if (detail.deliveryAddress != null)
        (detail.deliveryMethod == ProductDeliveryMethod.dropOff
                ? 'Lokasi pengambilan'
                : 'Alamat pengiriman'):
            detail.deliveryAddress,
    };
    return _DetailSection(
      title: 'Ringkasan',
      children: [
        if (detail.fabricPhotos.isNotEmpty) ...[
          _DetailPhotos(photos: detail.fabricPhotos),
          const SizedBox(height: 12),
        ],
        if (detail.referencePhotos.isNotEmpty) ...[
          const Text(
            'Foto referensi produk',
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          _DetailPhotos(photos: detail.referencePhotos),
          const SizedBox(height: 12),
        ],
        for (final field in fields.entries)
          if (field.value case final value? when value.isNotEmpty)
            _SummaryRow(label: field.key, value: value),
        if (detail.handoff case final method?) ...[
          const Divider(color: AppColors.upcyclingCardBorder),
          const Text(
            'Penyerahan kain',
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 4),
          Text(
            '$method · ${detail.handoffLocation ?? 'Lokasi akan dikoordinasikan admin.'}',
          ),
        ],
      ],
    );
  }
}

class _SummaryRow extends StatelessWidget {
  const _SummaryRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: 2,
            child: Text(
              label,
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(flex: 3, child: Text(value)),
        ],
      ),
    );
  }
}

class _DetailPhotos extends StatelessWidget {
  const _DetailPhotos({required this.photos});

  final List<String> photos;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (final photo in photos)
          SizedBox(
            width: 146,
            height: 106,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: UpcyclingFabricImage(path: photo),
            ),
          ),
      ],
    );
  }
}
