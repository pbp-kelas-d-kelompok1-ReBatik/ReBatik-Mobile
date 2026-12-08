import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'package:rebatik_mobile/core/theme/app_colors.dart';
import 'package:rebatik_mobile/core/theme/app_fonts.dart';
import 'package:rebatik_mobile/core/widgets/primary_action_button.dart';
import 'package:rebatik_mobile/core/widgets/rebatik_home_app_bar.dart';
import 'package:rebatik_mobile/core/widgets/rebatik_page_background.dart';

import '../marketplace_style.dart';
import '../models/cart_item.dart';
import '../models/dropoff_point.dart';
import '../models/order.dart';
import '../models/product.dart';
import '../models/voucher.dart';
import '../services/marketplace_service.dart';
import '../widgets/dropoff_picker_sheet.dart';
import '../widgets/order_widgets.dart';

// Form checkout (POST /api/v1/marketplace/orders/). Validasinya sama dengan
// CheckoutForm di server.
//
// - `CheckoutPage(product:)`: satu produk dari "Beli Sekarang". Bila berhasil,
//   halaman ditutup dengan mengembalikan [MarketplaceOrder].
// - `CheckoutPage.cart(cartItems:)`: beberapa karya dari Keranjang. Backend
//   hanya menerima satu produk per pesanan, jadi dibuat satu pesanan per
//   karya; halaman ditutup dengan mengembalikan [CartCheckoutResult].
class CheckoutPage extends StatefulWidget {
  const CheckoutPage({
    super.key,
    required Product this.product,
    this.initialQuantity = 1,
  }) : cartItems = const [];

  const CheckoutPage.cart({super.key, required this.cartItems})
    : product = null,
      initialQuantity = 1;

  final Product? product;
  final int initialQuantity;
  final List<CartItem> cartItems;

  @override
  State<CheckoutPage> createState() => _CheckoutPageState();
}

class _CheckoutPageState extends State<CheckoutPage> {
  static final _phonePattern = RegExp(r'^(?:0|\+?62)8[1-9][0-9]{7,10}$');

  // Field form yang bisa ditolak server. Error di luar daftar ini menyangkut
  // produknya (mis. stok habis).
  static const _formFields = {
    'delivery_method',
    'dropoff_point',
    'address',
    'whatsapp',
    'notes',
    'voucher_code',
  };

  final _service = MarketplaceService();
  final _formKey = GlobalKey<FormState>();
  final _address = TextEditingController();
  final _whatsapp = TextEditingController();
  final _notes = TextEditingController();
  final _voucher = TextEditingController();

  late int _quantity = widget.initialQuantity.clamp(1, _maxQuantity);
  String _method = DeliveryMethod.dropOff;
  DropOffPoint? _dropoff;
  bool _dropoffMissing = false;
  List<MarketplaceVoucher> _vouchers = const [];
  Map<String, String> _serverErrors = const {};
  bool _submitting = false;

  // Pesanan ke berapa yang sedang dibuat saat checkout dari keranjang.
  int _progress = 0;

  bool get _fromCart => widget.product == null;

  // Karya dari keranjang, subtotal terbesar dulu: voucher dipakai di karya
  // pertama dan pesanannya dikirim paling awal, supaya error voucher atau
  // form muncul sebelum ada pesanan yang terbentuk.
  late final List<CartItem> _cartLines = [...widget.cartItems]
    ..sort((a, b) => b.subtotal.compareTo(a.subtotal));

  // Maksimal 10 per pesanan dan tidak melebihi stok.
  int get _maxQuantity => math.max(1, math.min(10, widget.product!.stock));

  int get _subtotal => _fromCart
      ? _cartLines.fold(0, (sum, item) => sum + item.subtotal)
      : widget.product!.price * _quantity;

  // Subtotal pesanan yang mendapat voucher.
  int get _voucherBase => _fromCart ? _cartLines.first.subtotal : _subtotal;

  // Perkiraan potongan dari voucher milik user; server tetap memeriksa ulang.
  int get _discount {
    final code = _voucher.text.trim().toUpperCase();
    for (final voucher in _vouchers) {
      if (voucher.code.toUpperCase() == code) {
        return math.min(voucher.discountValue, _voucherBase);
      }
    }
    return 0;
  }

  int get _total => _subtotal - _discount;

  @override
  void initState() {
    super.initState();
    _service
        .fetchVouchers()
        .then((value) {
          if (mounted) setState(() => _vouchers = value);
        })
        .catchError((_) {});
  }

  @override
  void dispose() {
    _address.dispose();
    _whatsapp.dispose();
    _notes.dispose();
    _voucher.dispose();
    super.dispose();
  }

  // Hapus error dari server untuk [field] begitu isinya diubah.
  void _edited(String field) {
    setState(() => _serverErrors = {..._serverErrors}..remove(field));
  }

  String? _validateWhatsapp(String? value) {
    final digits = (value ?? '').replaceAll(RegExp(r'[\s().-]'), '');
    if (digits.isEmpty) return 'Masukkan nomor WhatsApp.';
    if (!_phonePattern.hasMatch(digits)) {
      return 'Masukkan nomor HP Indonesia yang valid, misalnya +6281234567890.';
    }
    return null;
  }

  Future<void> _pickDropOff() async {
    final picked = await showDropOffPicker(
      context,
      service: _service,
      selected: _dropoff,
    );
    if (picked == null || !mounted) return;
    setState(() {
      _dropoff = picked;
      _dropoffMissing = false;
      _serverErrors = {..._serverErrors}..remove('dropoff_point');
    });
  }

  Future<void> _submit() async {
    final formValid = _formKey.currentState!.validate();
    final dropoffValid = _method != DeliveryMethod.dropOff || _dropoff != null;
    setState(() => _dropoffMissing = !dropoffValid);
    if (!formValid || !dropoffValid) return;

    setState(() {
      _submitting = true;
      _serverErrors = const {};
    });
    if (_fromCart) {
      await _submitCart();
      return;
    }
    try {
      final order = await _createOrder(
        widget.product!.id,
        _quantity,
        withVoucher: true,
      );
      if (mounted) Navigator.pop(context, order);
    } on MarketplaceException catch (e) {
      _fail(e, e.message);
    }
  }

  Future<MarketplaceOrder> _createOrder(
    int productId,
    int quantity, {
    required bool withVoucher,
  }) {
    final isDropOff = _method == DeliveryMethod.dropOff;
    return _service.createOrder(
      productId: productId,
      quantity: quantity,
      deliveryMethod: _method,
      dropoffPointId: isDropOff ? _dropoff!.id : null,
      address: isDropOff ? '' : _address.text.trim(),
      whatsapp: _whatsapp.text.trim(),
      notes: _notes.text.trim(),
      voucherCode: withVoucher ? _voucher.text.trim() : '',
    );
  }

  // Satu pesanan per karya. Bila pesanan pertama gagal, belum ada yang
  // terbentuk: error ditampilkan di form seperti checkout biasa. Kegagalan
  // berikutnya dicatat dan karya lain tetap diproses.
  Future<void> _submitCart() async {
    final orders = <MarketplaceOrder>[];
    final failures = <CartCheckoutFailure>[];
    for (var i = 0; i < _cartLines.length; i++) {
      final item = _cartLines[i];
      if (mounted) setState(() => _progress = i + 1);
      try {
        orders.add(
          await _createOrder(
            item.productId,
            item.quantity,
            withVoucher: i == 0,
          ),
        );
      } on MarketplaceException catch (e) {
        if (i == 0) {
          final aboutForm = e.fieldErrors.keys.any(_formFields.contains);
          _fail(e, aboutForm ? e.message : '${item.name}: ${e.message}');
          return;
        }
        failures.add(CartCheckoutFailure(item: item, message: e.message));
      }
    }
    if (!mounted) return;
    Navigator.pop(
      context,
      CartCheckoutResult(orders: orders, failures: failures),
    );
  }

  void _fail(MarketplaceException error, String message) {
    if (!mounted) return;
    setState(() {
      _submitting = false;
      _progress = 0;
      _serverErrors = error.fieldErrors;
    });
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  String get _submitLabel {
    final count = _cartLines.length;
    if (_submitting) {
      return _fromCart && count > 1
          ? 'Memproses $_progress/$count...'
          : 'Memproses...';
    }
    return _fromCart && count > 1 ? 'Buat $count Pesanan' : 'Buat Pesanan';
  }

  @override
  Widget build(BuildContext context) {
    final product = widget.product;
    final orderCount = _cartLines.length;
    // Nomor bagian bergeser satu bila tidak ada bagian Jumlah Produk.
    final first = product == null ? 1 : 2;
    return Scaffold(
      appBar: const RebatikHomeAppBar(subtitle: 'Checkout'),
      bottomNavigationBar: MarketplaceBottomBar(
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    _fromCart && orderCount > 1
                        ? 'Total $orderCount pesanan'
                        : 'Total pembayaran',
                    style: const TextStyle(
                      fontSize: 13,
                      color: AppColors.brownMuted,
                    ),
                  ),
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.baseline,
                      textBaseline: TextBaseline.alphabetic,
                      children: [
                        Text(
                          formatRupiah(_total),
                          style: const TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.w800,
                            color: AppColors.navbarInk,
                          ),
                        ),
                        if (_discount > 0) ...[
                          const SizedBox(width: 6),
                          Text(
                            formatRupiah(_subtotal),
                            style: const TextStyle(
                              fontSize: 14,
                              color: MarketplaceColors.strike,
                              decoration: TextDecoration.lineThrough,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            PrimaryActionButton(
              label: _submitLabel,
              padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 16),
              onPressed: _submitting ? null : _submit,
            ),
          ],
        ),
      ),
      body: ReBatikPageBackground(
        // SingleChildScrollView (bukan ListView) supaya semua field langsung
        // dibangun dan ikut divalidasi walau belum di-scroll.
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(12, 16, 12, 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Text(
                  'MARKETPLACE · PEMESANAN',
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
                  'Checkout Karya',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 34,
                    height: 1.1,
                    fontStyle: FontStyle.italic,
                    fontWeight: FontWeight.bold,
                    color: AppColors.navbarInk,
                  ),
                ),
                const SizedBox(height: 12),
                MarketplacePanel(
                  color: MarketplaceColors.panel,
                  borderColor: MarketplaceColors.panelBorder,
                  radius: 22,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      if (product == null)
                        _CartSummary(
                          items: _cartLines,
                          discount: _discount,
                          voucherCode: _voucher.text.trim().toUpperCase(),
                        )
                      else ...[
                        _ProductSummary(product: product),
                        const SizedBox(height: 10),
                        _quantitySection(product),
                      ],
                      const SizedBox(height: 10),
                      _deliverySection(first),
                      const SizedBox(height: 10),
                      _contactSection(first + 1),
                      const SizedBox(height: 10),
                      _voucherSection(first + 2),
                      const SizedBox(height: 10),
                      _summarySection(),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _quantitySection(Product product) {
    final error = _serverErrors['quantity'];
    return _Section(
      number: 1,
      title: 'Jumlah Produk',
      children: [
        Row(
          children: [
            QuantityStepper(
              value: _quantity,
              max: _maxQuantity,
              onChanged: (value) {
                _quantity = value;
                _edited('quantity');
              },
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                'Stok tersedia ${product.stock} buah.\n'
                'Maksimal 10 per pesanan.',
                style: const TextStyle(
                  fontSize: 14,
                  height: 1.3,
                  color: AppColors.brownMuted,
                ),
              ),
            ),
          ],
        ),
        if (error != null) _ErrorText(error),
      ],
    );
  }

  Widget _deliverySection(int number) {
    final isDropOff = _method == DeliveryMethod.dropOff;
    return _Section(
      number: number,
      title: 'Metode Penerimaan',
      children: [
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: _MethodOption(
                  icon: Icons.storefront_outlined,
                  title: 'Ambil di Drop-off Point',
                  subtitle: 'Ambil sendiri di titik ReBatik pilihanmu.',
                  selected: isDropOff,
                  onTap: () => setState(() => _method = DeliveryMethod.dropOff),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _MethodOption(
                  icon: Icons.local_shipping_outlined,
                  title: 'Dikirim Kurir',
                  subtitle: 'Dikirim ke alamat rumah atau kantor.',
                  selected: !isDropOff,
                  onTap: () => setState(() => _method = DeliveryMethod.courier),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        if (isDropOff) ...[
          const _Label('Lokasi Drop-off Point'),
          const SizedBox(height: 6),
          _DropOffField(
            point: _dropoff,
            hasError: _dropoffMissing || _serverErrors['dropoff_point'] != null,
            onTap: _pickDropOff,
          ),
          if (_dropoffMissing)
            const _ErrorText('Pilih lokasi Drop-off Point pengambilan produk.')
          else if (_serverErrors['dropoff_point'] != null)
            _ErrorText(_serverErrors['dropoff_point']!),
          const SizedBox(height: 6),
          _Hint(
            _fromCart
                ? 'Semua karya diambil di titik yang sama.'
                : 'Tempat kamu akan mengambil karya ini.',
          ),
        ] else ...[
          const _Label('Alamat Pengiriman'),
          const SizedBox(height: 6),
          TextFormField(
            controller: _address,
            minLines: 2,
            maxLines: 3,
            maxLength: 255,
            decoration: _inputDecoration(
              hint: 'Nama jalan, nomor rumah, kecamatan, kota',
            ),
            forceErrorText: _serverErrors['address'],
            onChanged: (_) => _edited('address'),
            validator: (value) => (value ?? '').trim().isEmpty
                ? 'Masukkan alamat pengiriman produk.'
                : null,
          ),
        ],
      ],
    );
  }

  Widget _contactSection(int number) {
    return _Section(
      number: number,
      title: 'Kontak & Catatan',
      children: [
        const _Label('Nomor WhatsApp'),
        const SizedBox(height: 6),
        TextFormField(
          controller: _whatsapp,
          keyboardType: TextInputType.phone,
          autofillHints: const [AutofillHints.telephoneNumber],
          decoration: _inputDecoration(
            hint: '+62 812 3456 7890',
            suffixIcon: const Icon(
              Icons.chat_outlined,
              color: AppColors.whatsAppGreen,
            ),
          ),
          forceErrorText: _serverErrors['whatsapp'],
          onChanged: (_) => _edited('whatsapp'),
          validator: _validateWhatsapp,
        ),
        const SizedBox(height: 5),
        const _Hint(
          'Admin menghubungi nomor ini untuk konfirmasi dan pembayaran manual.',
        ),
        const SizedBox(height: 12),
        const Text.rich(
          TextSpan(
            text: 'Catatan Pesanan ',
            children: [
              TextSpan(
                text: '(opsional)',
                style: TextStyle(
                  fontWeight: FontWeight.normal,
                  color: AppColors.brownMuted,
                ),
              ),
            ],
          ),
          style: TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.bold,
            color: AppColors.navbarInk,
          ),
        ),
        const SizedBox(height: 6),
        TextFormField(
          controller: _notes,
          minLines: 2,
          maxLines: 4,
          maxLength: 2000,
          decoration: _inputDecoration(
            hint: 'Mis. tolong dibungkus kertas cokelat.',
          ),
          forceErrorText: _serverErrors['notes'],
          onChanged: (_) => _edited('notes'),
        ),
      ],
    );
  }

  Widget _voucherSection(int number) {
    final code = _voucher.text.trim().toUpperCase();
    return _Section(
      number: number,
      title: 'Voucher Points & Rewards',
      children: [
        TextFormField(
          controller: _voucher,
          maxLength: 40,
          textCapitalization: TextCapitalization.characters,
          decoration: _inputDecoration(hint: 'Kode voucher (opsional)'),
          forceErrorText: _serverErrors['voucher_code'],
          onChanged: (_) => _edited('voucher_code'),
        ),
        if (_vouchers.isNotEmpty) ...[
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final voucher in _vouchers)
                ChoiceChip(
                  label: Text(
                    '${voucher.code} · ${formatRupiah(voucher.discountValue)}',
                  ),
                  selected: voucher.code.toUpperCase() == code,
                  onSelected: (selected) {
                    _voucher.text = selected ? voucher.code : '';
                    _edited('voucher_code');
                  },
                  showCheckmark: false,
                  avatar: voucher.code.toUpperCase() == code
                      ? const Icon(
                          Icons.local_offer,
                          size: 16,
                          color: AppColors.navbarCream,
                        )
                      : null,
                  shape: const StadiumBorder(),
                  side: BorderSide(
                    color: voucher.code.toUpperCase() == code
                        ? AppColors.storyMahogany
                        : AppColors.border,
                  ),
                  backgroundColor: AppColors.warmSurface,
                  selectedColor: AppColors.storyMahogany,
                  labelStyle: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                    color: voucher.code.toUpperCase() == code
                        ? AppColors.navbarCream
                        : AppColors.warmInk,
                  ),
                ),
            ],
          ),
        ],
        const SizedBox(height: 8),
        _Hint(
          _fromCart && _cartLines.length > 1
              ? 'Voucher dipakai untuk karya dengan subtotal terbesar. '
                    'Kode voucher ada di halaman Voucher Saya.'
              : 'Kode voucher ada di halaman Voucher Saya.',
        ),
      ],
    );
  }

  Widget _summarySection() {
    final product = widget.product;
    return MarketplacePanel(
      color: MarketplaceColors.summary,
      borderColor: MarketplaceColors.summaryBorder,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Ringkasan Pesanan',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: AppColors.navbarInk,
            ),
          ),
          const SizedBox(height: 8),
          if (product == null)
            SummaryRow(
              label: 'Subtotal (${_cartLines.length} karya)',
              value: formatRupiah(_subtotal),
            )
          else ...[
            SummaryRow(
              label: 'Harga satuan',
              value: formatRupiah(product.price),
            ),
            SummaryRow(label: 'Jumlah', value: '× $_quantity'),
            SummaryRow(label: 'Subtotal', value: formatRupiah(_subtotal)),
          ],
          if (_discount > 0)
            SummaryRow(
              label: 'Potongan voucher',
              value: '−${formatRupiah(_discount)}',
              color: AppColors.statusCompletedText,
            ),
          const Divider(height: 16, color: AppColors.border),
          SummaryRow(
            label: 'Total Harga',
            value: formatRupiah(_total),
            emphasize: true,
          ),
          const SizedBox(height: 8),
          const Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(Icons.info_outline, size: 16, color: AppColors.brownMuted),
              SizedBox(width: 6),
              Expanded(
                child: _Hint(
                  'Pembayaran manual setelah admin mengonfirmasi pesanan '
                  'lewat WhatsApp.',
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

InputDecoration _inputDecoration({required String hint, Widget? suffixIcon}) {
  OutlineInputBorder border(Color color) => OutlineInputBorder(
    borderRadius: BorderRadius.circular(12),
    borderSide: BorderSide(color: color, width: 1.5),
  );
  return InputDecoration(
    hintText: hint,
    suffixIcon: suffixIcon,
    filled: true,
    fillColor: Colors.white,
    counterText: '',
    contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
    border: border(AppColors.border),
    enabledBorder: border(AppColors.border),
    focusedBorder: border(AppColors.navbarCopper),
    errorBorder: border(AppColors.danger),
    focusedErrorBorder: border(AppColors.danger),
  );
}

class _ProductSummary extends StatelessWidget {
  const _ProductSummary({required this.product});

  final Product product;

  @override
  Widget build(BuildContext context) {
    final eyebrow = [
      product.motif,
      product.artisanOrigin,
    ].where((text) => text.isNotEmpty).join(' · ');
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: MarketplaceColors.summary,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: MarketplaceColors.summaryBorder),
      ),
      child: Row(
        children: [
          ProductThumb(url: product.imageUrl),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (eyebrow.isNotEmpty)
                  Text(
                    eyebrow.toUpperCase(),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 11,
                      letterSpacing: 1.3,
                      fontWeight: FontWeight.w600,
                      color: AppColors.brownMuted,
                    ),
                  ),
                Text(
                  product.name,
                  style: const TextStyle(
                    fontSize: 19,
                    height: 1.15,
                    fontWeight: FontWeight.bold,
                    color: AppColors.navbarInk,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Text(
            formatRupiah(product.price),
            style: const TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.w800,
              color: AppColors.brownDark,
            ),
          ),
        ],
      ),
    );
  }
}

// Daftar karya saat checkout dari keranjang. Karya pertama (subtotal
// terbesar) yang mendapat potongan voucher.
class _CartSummary extends StatelessWidget {
  const _CartSummary({
    required this.items,
    required this.discount,
    required this.voucherCode,
  });

  final List<CartItem> items;
  final int discount;
  final String voucherCode;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          padding: const EdgeInsets.fromLTRB(12, 10, 12, 4),
          decoration: BoxDecoration(
            color: MarketplaceColors.summary,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: MarketplaceColors.summaryBorder),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  const Expanded(
                    child: Text(
                      'Karya yang dipesan',
                      style: TextStyle(
                        fontSize: 19,
                        fontWeight: FontWeight.bold,
                        color: AppColors.navbarInk,
                      ),
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.brown,
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      '${items.length} karya',
                      style: const TextStyle(
                        fontFamily: AppFonts.plusJakartaSans,
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: AppColors.creamLight,
                      ),
                    ),
                  ),
                ],
              ),
              for (var i = 0; i < items.length; i++) ...[
                if (i > 0)
                  const Divider(
                    height: 1,
                    color: MarketplaceColors.summaryBorder,
                  ),
                _CartLine(
                  item: items[i],
                  discount: i == 0 ? discount : 0,
                  voucherCode: voucherCode,
                ),
              ],
            ],
          ),
        ),
        if (items.length > 1) ...[
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              color: AppColors.upcyclingSurface,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: MarketplaceColors.sectionBorder),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(
                  Icons.call_split_rounded,
                  size: 18,
                  color: AppColors.primaryActionStart,
                ),
                const SizedBox(width: 9),
                Expanded(
                  child: Text.rich(
                    TextSpan(
                      text: 'Dibuat sebagai ',
                      children: [
                        TextSpan(
                          text: '${items.length} pesanan terpisah',
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        const TextSpan(text: ', satu untuk tiap karya.'),
                      ],
                    ),
                    style: const TextStyle(
                      fontSize: 15,
                      height: 1.35,
                      color: AppColors.brown,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}

class _CartLine extends StatelessWidget {
  const _CartLine({
    required this.item,
    required this.discount,
    required this.voucherCode,
  });

  final CartItem item;
  final int discount;
  final String voucherCode;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              ProductThumb(url: item.imageUrl, size: 48),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.name,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 18,
                        height: 1.15,
                        fontWeight: FontWeight.bold,
                        color: AppColors.navbarInk,
                      ),
                    ),
                    Text(
                      '${item.quantity} × ${formatRupiah(item.price)}',
                      style: const TextStyle(
                        fontSize: 14,
                        color: AppColors.brownMuted,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    formatRupiah(item.subtotal - discount),
                    style: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w800,
                      color: AppColors.brownDark,
                    ),
                  ),
                  if (discount > 0)
                    Text(
                      formatRupiah(item.subtotal),
                      style: const TextStyle(
                        fontSize: 13,
                        color: MarketplaceColors.strike,
                        decoration: TextDecoration.lineThrough,
                      ),
                    ),
                ],
              ),
            ],
          ),
          if (discount > 0)
            Padding(
              padding: const EdgeInsets.only(left: 60, top: 6),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
                decoration: BoxDecoration(
                  color: AppColors.statusCompleted,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.local_offer_outlined,
                      size: 13,
                      color: AppColors.statusCompletedText,
                    ),
                    const SizedBox(width: 5),
                    Flexible(
                      child: Text(
                        'Pakai voucher $voucherCode',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontFamily: AppFonts.plusJakartaSans,
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                          color: AppColors.statusCompletedText,
                        ),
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

// Kotak bernomor untuk tiap bagian form checkout.
class _Section extends StatelessWidget {
  const _Section({
    required this.number,
    required this.title,
    required this.children,
  });

  final int number;
  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return MarketplacePanel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                width: 26,
                height: 26,
                alignment: Alignment.center,
                decoration: const BoxDecoration(
                  color: AppColors.brown,
                  shape: BoxShape.circle,
                ),
                child: Text(
                  '$number',
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                    color: AppColors.creamLight,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: AppColors.navbarInk,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ...children,
        ],
      ),
    );
  }
}

class _MethodOption extends StatelessWidget {
  const _MethodOption({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.selected,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected ? AppColors.upcyclingSoft : AppColors.upcyclingSurface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(
          color: selected ? AppColors.brown : AppColors.border,
          width: 2,
        ),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 34,
                    height: 34,
                    decoration: BoxDecoration(
                      color: selected
                          ? AppColors.brown
                          : AppColors.upcyclingSoft,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      icon,
                      size: 18,
                      color: selected
                          ? AppColors.creamLight
                          : AppColors.primaryActionStart,
                    ),
                  ),
                  const Spacer(),
                  Icon(
                    selected
                        ? Icons.radio_button_checked
                        : Icons.radio_button_off,
                    size: 20,
                    color: AppColors.brown,
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Text(
                title,
                style: const TextStyle(
                  fontSize: 16,
                  height: 1.15,
                  fontWeight: FontWeight.bold,
                  color: AppColors.navbarInk,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                subtitle,
                style: const TextStyle(
                  fontSize: 13,
                  height: 1.3,
                  color: AppColors.brownDark,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DropOffField extends StatelessWidget {
  const _DropOffField({
    required this.point,
    required this.hasError,
    required this.onTap,
  });

  final DropOffPoint? point;
  final bool hasError;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final point = this.point;
    return Material(
      color: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(
          color: hasError ? AppColors.danger : AppColors.border,
          width: 1.5,
        ),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
          child: Row(
            children: [
              const Icon(
                Icons.location_on_outlined,
                color: AppColors.brownMuted,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: point == null
                    ? const Text(
                        'Pilih titik Drop-off Point',
                        style: TextStyle(
                          fontSize: 16,
                          color: AppColors.brownMuted,
                        ),
                      )
                    : Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            point.name,
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: AppColors.navbarInk,
                            ),
                          ),
                          Text(
                            [
                              point.city,
                              point.operatingHours,
                            ].where((text) => text.isNotEmpty).join(' · '),
                            style: const TextStyle(
                              fontSize: 13,
                              color: AppColors.brownMuted,
                            ),
                          ),
                        ],
                      ),
              ),
              const Icon(Icons.chevron_right, color: AppColors.brownMuted),
            ],
          ),
        ),
      ),
    );
  }
}

class _Label extends StatelessWidget {
  const _Label(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: const TextStyle(
        fontSize: 15,
        fontWeight: FontWeight.bold,
        color: AppColors.navbarInk,
      ),
    );
  }
}

class _Hint extends StatelessWidget {
  const _Hint(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: const TextStyle(
        fontSize: 13,
        height: 1.3,
        color: AppColors.brownMuted,
      ),
    );
  }
}

class _ErrorText extends StatelessWidget {
  const _ErrorText(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 6),
      child: Text(
        text,
        style: const TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.bold,
          color: AppColors.danger,
        ),
      ),
    );
  }
}
