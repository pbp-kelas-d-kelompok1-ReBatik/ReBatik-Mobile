import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_fonts.dart';
import '../../core/widgets/primary_action_button.dart';
import '../../core/widgets/rebatik_scaffold.dart';
import '../../core/constants/app_assets.dart';
import '../marketplace/models/dropoff_point.dart';
import '../marketplace/models/order.dart' show DeliveryMethod;
import '../marketplace/services/marketplace_service.dart';
import '../marketplace/widgets/dropoff_picker_sheet.dart';
import 'models/custom_models.dart';
import 'models/payment_methods.dart';
import 'models/voice_voucher.dart';
import '../notifications/notification_store.dart';
import 'payment_instruction_page.dart';
import 'services/batik_custom_service.dart';
import 'widgets/custom_decor.dart';
import 'widgets/custom_widgets.dart';
import 'widgets/order_form_widgets.dart';
import 'widgets/payment_method_selector.dart';
import 'widgets/voice_voucher_card.dart';

final RegExp _phonePattern = RegExp(r'^\+?[0-9\s\-]{8,30}$');
final RegExp _postalPattern = RegExp(r'^\d{4,10}$');

// Validasi nomor telepon.
String? validatePhone(String? value) {
  final text = (value ?? '').trim();
  if (text.isEmpty) return 'Nomor telepon wajib diisi.';
  if (!_phonePattern.hasMatch(text)) return 'Nomor telepon tidak valid.';
  return null;
}

// Validasi kode pos.
String? validatePostalCode(String? value) {
  final text = (value ?? '').trim();
  if (text.isEmpty) return 'Kode pos wajib diisi.';
  if (!_postalPattern.hasMatch(text)) return 'Kode pos harus berupa angka.';
  return null;
}

// Pesanan drop-off tidak punya alamat rumah. Server Batik Custom masih
// mewajibkan alamat lengkap + kode pos, jadi untuk drop-off alamat diisi dari
// titik yang dipilih dan kode pos memakai nilai pengganti ini.
const String kDropOffPostalCode = '00000';

// Alamat satu baris dari titik drop-off (maks. 255 karakter seperti server).
String dropOffAddressLine(DropOffPoint point) {
  final line =
      'Drop-off Point ${point.name}'
      '${point.address.isEmpty ? '' : ', ${point.address}'}';
  return line.length <= 255 ? line : line.substring(0, 255);
}

// Jenis produk yang butuh ukuran / potongan / lengan.
const _garments = {'shirt', 'outer', 'dress', 'skirt', 'pants'};
const _sleeved = {'shirt', 'outer', 'dress'};

Map<String, String> _withoutBlank(Map<String, String> items) => {
  for (final e in items.entries)
    if (e.key.isNotEmpty) e.key: e.value,
};

// Bagian form yang dihitung kelengkapannya.
enum _Section { product, custom, delivery, payment }

const _sectionLabels = {
  _Section.product: '01. Pilih Produk',
  _Section.custom: '02. Detail Custom',
  _Section.delivery: '04. Penerimaan Pesanan',
  _Section.payment: '05. Metode Pembayaran',
};

// Form pesanan batik custom.
class OrderFormPage extends StatefulWidget {
  const OrderFormPage({
    required this.motif,
    required this.palette,
    required this.styleName,
    required this.settings,
    this.service,
    this.marketplaceService,
    super.key,
  });

  final RecommendedMotif motif;
  final ColorPaletteOption? palette;
  final String styleName;
  final PatternSettings settings;
  final BatikCustomService? service;

  // Sumber daftar Drop-off Point (API Marketplace).
  final MarketplaceService? marketplaceService;

  @override
  State<OrderFormPage> createState() => _OrderFormPageState();
}

class _OrderFormPageState extends State<OrderFormPage> {
  late final BatikCustomService _service =
      widget.service ?? BatikCustomService();
  late final MarketplaceService _marketplace =
      widget.marketplaceService ?? MarketplaceService();
  final _formKey = GlobalKey<FormState>();
  final Map<_Section, GlobalKey> _keys = {
    for (final s in _Section.values) s: GlobalKey(),
  };

  final _quantity = TextEditingController(text: '1');
  final _requirements = TextEditingController();
  final _notes = TextEditingController();
  final _recipient = TextEditingController();
  final _phone = TextEditingController();
  final _address = TextEditingController();
  final _province = TextEditingController();
  final _city = TextEditingController();
  final _district = TextEditingController();
  final _postal = TextEditingController();

  late final List<TextEditingController> _controllers = [
    _quantity,
    _requirements,
    _notes,
    _recipient,
    _phone,
    _address,
    _province,
    _city,
    _district,
    _postal,
  ];

  String _productType = 'fabric';
  String _material = kMaterials.first;
  String _unit = 'meter';
  String? _size;
  String? _sleeve;
  String? _fit;
  String? _placement;
  String? _payment;

  // Cara menerima pesanan: kurir (default) atau ambil di Drop-off Point.
  String _delivery = DeliveryMethod.courier;
  DropOffPoint? _dropoff;

  List<ProductOption> _options = const [];
  ProductOption? _selectedOption;
  bool _optionsLoading = true;
  String? _optionsError;

  Map<String, String> _serverErrors = {};
  bool _submitting = false;

  // Setelah user pernah menekan "Lanjut", kolom kosong ditandai merah dan
  // divalidasi ulang setiap kali berubah.
  bool _attempted = false;

  // Voucher suara yang dibagikan acak ke pengguna ini.
  VoiceVoucher? _voucher;
  bool _voucherClaimed = false;

  @override
  void initState() {
    super.initState();
    for (final c in _controllers) {
      c.addListener(_onTextChanged);
    }
    _loadOptions();
    _loadVoucher();
  }

  void _onTextChanged() {
    if (mounted) setState(() {});
  }

  Future<void> _loadVoucher() async {
    try {
      final voucher = await loadAssignedVoucher();
      if (mounted) setState(() => _voucher = voucher);
    } catch (_) {
      // Tanpa voucher, form tetap bisa dipakai.
    }
  }

  @override
  void dispose() {
    for (final c in _controllers) {
      c.dispose();
    }
    if (widget.marketplaceService == null) _marketplace.close();
    super.dispose();
  }

  // ---- Turunan state -------------------------------------------------------

  int get _quantityValue => int.tryParse(_quantity.text.trim()) ?? 0;

  int? get _unitPrice {
    if (_options.isEmpty) return null;
    return _selectedOption?.price ?? _options.first.price;
  }

  bool get _isDropOff => _delivery == DeliveryMethod.dropOff;
  bool get _needsSize => _garments.contains(_productType);
  bool get _needsFit => _garments.contains(_productType);
  bool get _needsSleeve => _sleeved.contains(_productType);

  AutovalidateMode get _autoMode => _attempted
      ? AutovalidateMode.always
      : AutovalidateMode.onUserInteraction;

  // Voucher berhasil diklaim: tandai dan kirim notifikasi ke lonceng.
  void _onVoucherClaimed() {
    final voucher = _voucher;
    if (_voucherClaimed || voucher == null) return;
    setState(() => _voucherClaimed = true);
    NotificationStore.add(
      AppNotification(
        key: 'voucher-${voucher.code}-${DateTime.now().millisecondsSinceEpoch}',
        kind: NotificationKind.promo,
        icon: Icons.local_offer_outlined,
        title: 'Voucher Berhasil Diklaim 🎉',
        message:
            'Voucher "${voucher.phrase}" aktif: diskon ${voucher.percent}% '
            'untuk pesanan Batik Custom kamu.',
        createdAt: DateTime.now(),
      ),
    );
  }

  // Potongan harga dari voucher yang sudah diklaim.
  int get _discount {
    final voucher = _voucher;
    final price = _unitPrice;
    if (!_voucherClaimed || voucher == null || price == null) return 0;
    return voucher.discountFor(
      price * (_quantityValue < 1 ? 1 : _quantityValue),
    );
  }

  // ---- Kelengkapan tiap bagian ---------------------------------------------

  bool get _productDone =>
      _selectedOption != null && _quantityValue >= 1 && _quantityValue <= 100;

  bool get _customDone =>
      _placement != null &&
      (!_needsSize || _size != null) &&
      (!_needsSleeve || _sleeve != null) &&
      (!_needsFit || _fit != null);

  bool get _recipientDone =>
      _recipient.text.trim().isNotEmpty && validatePhone(_phone.text) == null;

  bool get _addressDone =>
      _address.text.trim().isNotEmpty &&
      _province.text.trim().isNotEmpty &&
      _city.text.trim().isNotEmpty &&
      validatePostalCode(_postal.text) == null;

  bool get _deliveryDone =>
      _recipientDone && (_isDropOff ? _dropoff != null : _addressDone);

  bool get _paymentDone => _payment != null;

  bool _done(_Section section) => switch (section) {
    _Section.product => _productDone,
    _Section.custom => _customDone,
    _Section.delivery => _deliveryDone,
    _Section.payment => _paymentDone,
  };

  List<_Section> get _missing => [
    for (final s in _Section.values)
      if (!_done(s)) s,
  ];

  SectionStatus _status(_Section section) => _done(section)
      ? SectionStatus.complete
      : (_attempted ? SectionStatus.incomplete : SectionStatus.idle);

  // ---- Galat per pilihan ---------------------------------------------------

  String? get _optionError =>
      _serverErrors['design_option'] ??
      (_attempted && _selectedOption == null
          ? 'Pilih salah satu model produk.'
          : null);

  String? get _dropoffError =>
      _serverErrors['dropoff_point'] ??
      (_attempted && _isDropOff && _dropoff == null
          ? 'Pilih lokasi Drop-off Point pengambilan pesanan.'
          : null);

  String? get _paymentError =>
      _serverErrors['payment_method'] ??
      (_attempted && _payment == null ? 'Pilih metode pembayaran.' : null);

  // ---- Data dari server ----------------------------------------------------

  Future<void> _loadOptions() async {
    final type = _productType;
    setState(() {
      _optionsLoading = true;
      _optionsError = null;
      _options = const [];
      _selectedOption = null;
    });
    try {
      final options = await _service.fetchProductOptions(productType: type);
      if (!mounted || type != _productType) return;
      setState(() {
        _options = options;
        _optionsLoading = false;
      });
    } on BatikCustomException catch (e) {
      if (!mounted || type != _productType) return;
      setState(() {
        _optionsLoading = false;
        _optionsError = e.message;
      });
    }
  }

  void _onProductTypeChanged(String value) {
    if (value == _productType) return;
    setState(() {
      _productType = value;
      _unit = value == 'fabric' ? 'meter' : 'pcs';
      _serverErrors.remove('design_option');
    });
    _loadOptions();
  }

  String? _server(String key) => _serverErrors[key];

  void _clearServer(String key) {
    if (_serverErrors.containsKey(key)) {
      setState(() => _serverErrors.remove(key));
    }
  }

  // ---- Aksi ----------------------------------------------------------------

  void _setDelivery(String method) {
    if (method == _delivery) return;
    setState(() {
      _delivery = method;
      _serverErrors.remove('dropoff_point');
    });
  }

  Future<void> _pickDropOff() async {
    final picked = await showDropOffPicker(
      context,
      service: _marketplace,
      selected: _dropoff,
    );
    if (picked == null || !mounted) return;
    setState(() {
      _dropoff = picked;
      _serverErrors.remove('dropoff_point');
    });
  }

  void _scrollTo(_Section section) {
    final target = _keys[section]?.currentContext;
    if (target == null) return;
    Scrollable.ensureVisible(
      target,
      duration: const Duration(milliseconds: 350),
      curve: Curves.easeOutCubic,
      alignment: 0.04,
    );
  }

  void _stepQuantity(int delta) {
    final next = (_quantityValue + delta).clamp(1, 100);
    _quantity.text = '$next';
    _clearServer('quantity');
  }

  String get _productSummary {
    final option = _selectedOption;
    if (option == null) return '';
    return '${kProductTypes[_productType] ?? _productType} · ${option.name}';
  }

  int? get _estimatedTotal {
    final price = _unitPrice;
    if (price == null) return null;
    final total =
        price * (_quantityValue < 1 ? 1 : _quantityValue) - _discount;
    return total < 0 ? 0 : total;
  }

  Widget _confirmLine(IconData icon, String text) => Padding(
    padding: const EdgeInsets.only(bottom: 4),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 16, color: AppColors.button),
        const SizedBox(width: 6),
        Expanded(child: Text(text, style: const TextStyle(fontSize: 13))),
      ],
    ),
  );

  Future<bool> _confirm() async {
    final total = _estimatedTotal;
    final result = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.creamLight,
        title: Column(
          children: [
            Image.asset(AppAssets.happyMascot, height: 90),
            const SizedBox(height: 8),
            const Text(
              'Konfirmasi Pesanan',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: AppColors.brownDark,
                fontFamily: AppFonts.garamond,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Apakah Anda sudah yakin ingin membeli?',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 10),
              _confirmLine(Icons.checkroom_outlined, _productSummary),
              _confirmLine(
                Icons.numbers,
                '$_quantityValue ${kUnits[_unit] ?? _unit} · $_material',
              ),
              _confirmLine(
                _isDropOff
                    ? Icons.storefront_outlined
                    : Icons.local_shipping_outlined,
                _isDropOff
                    ? 'Ambil di ${_dropoff?.name ?? 'Drop-off Point'}'
                    : 'Dikirim kurir ke ${_city.text.trim()}',
              ),
              if (total != null)
                _confirmLine(
                  Icons.payments_outlined,
                  'Estimasi total ${rupiah(total)}',
                ),
              const SizedBox(height: 8),
              const Text(
                'Pastikan desain, jumlah, dan cara penerimaan sudah sesuai '
                'sebelum melanjutkan.',
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Periksa Kembali'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: AppColors.button),
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Ya, Lanjutkan Pesanan →'),
          ),
        ],
      ),
    );
    return result == true;
  }

  Future<void> _submit() async {
    setState(() {
      _attempted = true;
      _serverErrors = {};
    });
    final formValid = _formKey.currentState!.validate();
    final missing = _missing;
    if (!formValid || missing.isNotEmpty) {
      showCustomSnack(
        context,
        missing.isEmpty
            ? 'Periksa kembali kolom yang ditandai merah.'
            : 'Masih ada ${missing.length} bagian yang belum lengkap.',
      );
      if (missing.isNotEmpty) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) _scrollTo(missing.first);
        });
      }
      return;
    }
    if (!await _confirm() || !mounted) return;

    final point = _isDropOff ? _dropoff : null;
    setState(() => _submitting = true);
    try {
      final created = await _service.createOrder(
        OrderDraft(
          motifId: widget.motif.id,
          paletteId: widget.palette?.id,
          styleName: widget.styleName,
          designSettings: widget.settings.toOrderSnapshot(),
          productType: _productType,
          designOptionId: _selectedOption!.id,
          material: _material,
          size: _needsSize ? (_size ?? '') : '',
          sleeveType: _needsSleeve ? (_sleeve ?? '') : '',
          fitType: _needsFit ? (_fit ?? '') : '',
          motifPlacement: _placement ?? '',
          customRequirements: _requirements.text.trim(),
          quantity: _quantityValue,
          unit: _unit,
          notes: _notes.text.trim(),
          recipientName: _recipient.text.trim(),
          phone: _phone.text.trim(),
          address: point != null
              ? dropOffAddressLine(point)
              : _address.text.trim(),
          province: point != null
              ? (point.province.isEmpty ? '-' : point.province)
              : _province.text.trim(),
          city: point != null
              ? (point.city.isEmpty ? '-' : point.city)
              : _city.text.trim(),
          district: point != null ? '' : _district.text.trim(),
          postalCode: point != null ? kDropOffPostalCode : _postal.text.trim(),
          paymentMethod: _payment!,
          voucherCode: _voucherClaimed ? _voucher?.code : null,
          deliveryMethod: _delivery,
          dropoffPointId: point?.id,
        ),
      );
      // Server lama belum mengembalikan info drop-off: lengkapi dari pilihan.
      final order = created.withDelivery(
        method: _delivery,
        name: point?.name ?? '',
        address: point?.address ?? '',
        hours: point?.operatingHours ?? '',
      );
      // Pesanan baru langsung jadi notifikasi.
      NotificationStore.recordOrder(order, fresh: true);
      if (_voucherClaimed) clearAssignedVoucher();
      if (!mounted) return;
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => PaymentInstructionPage(order: order)),
      );
    } on BatikCustomException catch (e) {
      if (!mounted) return;
      setState(() {
        _submitting = false;
        _serverErrors = e.fieldErrors;
      });
      _formKey.currentState!.validate();
      showCustomSnack(context, e.message);
    }
  }

  // ---- Komponen input ------------------------------------------------------

  Widget _text(
    String key,
    TextEditingController controller,
    String label, {
    String? hint,
    bool required = false,
    int maxLines = 1,
    int? maxLength,
    TextInputType? keyboard,
    List<TextInputFormatter>? formatters,
    String? Function(String?)? validator,
    IconData? icon,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextFormField(
        controller: controller,
        maxLines: maxLines,
        maxLength: maxLength,
        keyboardType: keyboard,
        inputFormatters: formatters,
        autovalidateMode: _autoMode,
        textInputAction: maxLines == 1
            ? TextInputAction.next
            : TextInputAction.newline,
        decoration: orderInputDecoration(
          label,
          required: required,
          hint: hint,
          icon: icon,
        ),
        onChanged: (_) => _clearServer(key),
        validator:
            validator ??
            (value) {
              if (required && (value == null || value.trim().isEmpty)) {
                return '$label wajib diisi.';
              }
              return _server(key);
            },
      ),
    );
  }

  Widget _dropdown({
    required String key,
    required String label,
    required Map<String, String> items,
    required String? value,
    required ValueChanged<String> onChanged,
    String? hint,
    IconData? icon,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: DropdownButtonFormField<String>(
        key: ValueKey('$key-${value ?? ''}'),
        initialValue: value,
        isExpanded: true,
        autovalidateMode: _autoMode,
        hint: Text(hint ?? 'Pilih $label'),
        decoration: orderInputDecoration(label, required: true, icon: icon),
        items: [
          for (final e in items.entries)
            DropdownMenuItem(value: e.key, child: Text(e.value)),
        ],
        onChanged: (v) {
          if (v == null) return;
          onChanged(v);
          _clearServer(key);
        },
        validator: (v) => v == null ? '$label wajib dipilih.' : _server(key),
      ),
    );
  }

  // Judul pilihan non-teks (model produk, lokasi drop-off) dengan tanda *.
  Widget _fieldTitle(String text) => DefaultTextStyle.merge(
    style: const TextStyle(
      color: AppColors.brownDark,
      fontWeight: FontWeight.bold,
    ),
    child: requiredLabel(text),
  );

  Widget _quantityStepper() {
    Widget stepButton(IconData icon, String tooltip, VoidCallback onTap) =>
        Padding(
          padding: const EdgeInsets.only(top: 4),
          child: IconButton(
            tooltip: tooltip,
            visualDensity: VisualDensity.compact,
            style: IconButton.styleFrom(
              backgroundColor: AppColors.upcyclingSummary,
            ),
            icon: Icon(icon, color: AppColors.homeBrownDark, size: 20),
            onPressed: onTap,
          ),
        );

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          stepButton(Icons.remove, 'Kurangi', () => _stepQuantity(-1)),
          const SizedBox(width: 4),
          Expanded(
            child: TextFormField(
              controller: _quantity,
              textAlign: TextAlign.center,
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              autovalidateMode: _autoMode,
              decoration: orderInputDecoration('Jumlah', required: true),
              onChanged: (_) => _clearServer('quantity'),
              validator: (value) {
                final n = int.tryParse((value ?? '').trim());
                if (n == null || n < 1 || n > 100) {
                  return 'Jumlah 1 sampai 100.';
                }
                return _server('quantity');
              },
            ),
          ),
          const SizedBox(width: 4),
          stepButton(Icons.add, 'Tambah', () => _stepQuantity(1)),
        ],
      ),
    );
  }

  // ---- Bagian-bagian form --------------------------------------------------

  Widget _productSection() {
    final unitPrice = _unitPrice;
    final quantity = _quantityValue;
    final total = _estimatedTotal;

    return KeyedSubtree(
      key: _keys[_Section.product],
      child: FormSectionCard(
        number: '01',
        title: 'Pilih Produk',
        subtitle: 'Tentukan jenis produk, model, bahan, dan jumlahnya.',
        status: _status(_Section.product),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _dropdown(
              key: 'product_type',
              label: 'Jenis Produk',
              items: kProductTypes,
              value: _productType,
              icon: Icons.category_outlined,
              onChanged: _onProductTypeChanged,
            ),
            _fieldTitle('Model Produk'),
            const SizedBox(height: 8),
            _optionsBox(),
            const SizedBox(height: 14),
            _dropdown(
              key: 'material',
              label: 'Bahan',
              items: {for (final m in kMaterials) m: m},
              value: _material,
              icon: Icons.texture,
              onChanged: (v) => setState(() => _material = v),
            ),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(flex: 5, child: _quantityStepper()),
                const SizedBox(width: 10),
                Expanded(
                  flex: 3,
                  child: _dropdown(
                    key: 'unit',
                    label: 'Satuan',
                    items: kUnits,
                    value: _unit,
                    onChanged: (v) => setState(() => _unit = v),
                  ),
                ),
              ],
            ),
            if (unitPrice != null && total != null)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.upcyclingSummary,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Harga satuan ${rupiah(unitPrice)} × '
                      '${quantity < 1 ? 1 : quantity}',
                    ),
                    const SizedBox(height: 2),
                    if (_discount > 0)
                      Text(
                        'Voucher ${_voucher!.percent}%: -${rupiah(_discount)}',
                        style: const TextStyle(
                          color: AppColors.statusCompletedText,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    Text(
                      'Estimasi total ${rupiah(total)}',
                      style: const TextStyle(
                        color: AppColors.brownDark,
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _customSection() {
    return KeyedSubtree(
      key: _keys[_Section.custom],
      child: FormSectionCard(
        number: '02',
        title: 'Detail Custom',
        subtitle: _needsSize
            ? 'Pilih ukuran, potongan, dan posisi motif pada produkmu.'
            : 'Tentukan posisi motif dan permintaan khususmu.',
        status: _status(_Section.custom),
        child: Column(
          children: [
            if (_needsSize)
              _dropdown(
                key: 'size',
                label: 'Ukuran',
                items: _withoutBlank(kSizes),
                value: _size,
                hint: 'Pilih ukuran',
                icon: Icons.straighten,
                onChanged: (v) => setState(() => _size = v),
              ),
            if (_needsSleeve)
              _dropdown(
                key: 'sleeve_type',
                label: 'Model Lengan',
                items: _withoutBlank(kSleeves),
                value: _sleeve,
                hint: 'Pilih model lengan',
                icon: Icons.checkroom_outlined,
                onChanged: (v) => setState(() => _sleeve = v),
              ),
            if (_needsFit)
              _dropdown(
                key: 'fit_type',
                label: 'Potongan Pakaian',
                items: _withoutBlank(kFits),
                value: _fit,
                hint: 'Pilih potongan',
                icon: Icons.content_cut,
                onChanged: (v) => setState(() => _fit = v),
              ),
            _dropdown(
              key: 'motif_placement',
              label: 'Posisi Motif',
              items: _withoutBlank(kPlacements),
              value: _placement,
              hint: 'Pilih posisi motif',
              icon: Icons.filter_center_focus,
              onChanged: (v) => setState(() => _placement = v),
            ),
            _text(
              'custom_requirements',
              _requirements,
              'Detail Custom',
              hint:
                  'Tuliskan detail desain yang diinginkan, misalnya warna, '
                  'ukuran khusus, atau perubahan motif. (opsional)',
              maxLines: 3,
              icon: Icons.edit_note,
            ),
          ],
        ),
      ),
    );
  }

  Widget _notesSection() {
    return FormSectionCard(
      number: '03',
      title: 'Catatan Tambahan',
      subtitle: 'Opsional, tulis pesan untuk pengrajin jika perlu.',
      status: SectionStatus.idle,
      child: _text(
        'notes',
        _notes,
        'Catatan Tambahan',
        hint: 'Catatan tambahan untuk pesanan kamu...',
        maxLines: 3,
        icon: Icons.sticky_note_2_outlined,
      ),
    );
  }

  Widget _deliverySection() {
    final dropoffError = _dropoffError;

    return KeyedSubtree(
      key: _keys[_Section.delivery],
      child: FormSectionCard(
        number: '04',
        title: 'Penerimaan Pesanan',
        subtitle: 'Pilih dikirim ke alamatmu atau ambil di titik ReBatik.',
        status: _status(_Section.delivery),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(
                    child: DeliveryMethodTile(
                      icon: Icons.local_shipping_outlined,
                      title: 'Dikirim Kurir',
                      subtitle: 'Dikirim ke alamat rumah atau kantor.',
                      selected: !_isDropOff,
                      onTap: () => _setDelivery(DeliveryMethod.courier),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: DeliveryMethodTile(
                      icon: Icons.storefront_outlined,
                      title: 'Ambil di Drop-off',
                      subtitle: 'Ambil sendiri di titik ReBatik pilihanmu.',
                      selected: _isDropOff,
                      onTap: () => _setDelivery(DeliveryMethod.dropOff),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            _text(
              'recipient_name',
              _recipient,
              _isDropOff ? 'Nama Pengambil' : 'Nama Penerima',
              hint: 'Nama lengkap',
              required: true,
              maxLength: 120,
              icon: Icons.person_outline,
            ),
            _text(
              'phone',
              _phone,
              'Nomor Telepon',
              hint: 'Contoh: 081234567890',
              required: true,
              keyboard: TextInputType.phone,
              icon: Icons.phone_outlined,
              validator: (v) => validatePhone(v) ?? _server('phone'),
            ),
            if (_isDropOff) ...[
              _fieldTitle('Lokasi Drop-off Point'),
              const SizedBox(height: 8),
              DropOffPointField(
                point: _dropoff,
                hasError: dropoffError != null,
                onTap: _pickDropOff,
              ),
              if (dropoffError != null) FieldErrorText(dropoffError),
              const SizedBox(height: 8),
              const Text(
                'Kami menghubungi nomor teleponmu saat pesanan siap diambil. '
                'Jam ambil mengikuti jam operasional titik yang dipilih.',
                style: TextStyle(
                  color: AppColors.brownMuted,
                  fontSize: 12.5,
                  height: 1.35,
                ),
              ),
            ] else ...[
              _text(
                'address',
                _address,
                'Alamat Lengkap',
                hint: 'Jalan, nomor rumah, RT/RW, kelurahan...',
                required: true,
                maxLines: 3,
                icon: Icons.home_outlined,
              ),
              _text(
                'province',
                _province,
                'Provinsi',
                hint: 'Contoh: DKI Jakarta',
                required: true,
                icon: Icons.map_outlined,
              ),
              _text(
                'city',
                _city,
                'Kota/Kabupaten',
                hint: 'Contoh: Jakarta Barat',
                required: true,
                icon: Icons.location_city_outlined,
              ),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: _text(
                      'district',
                      _district,
                      'Kecamatan',
                      hint: 'Opsional',
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _text(
                      'postal_code',
                      _postal,
                      'Kode Pos',
                      hint: '11630',
                      required: true,
                      keyboard: TextInputType.number,
                      maxLength: 10,
                      formatters: [FilteringTextInputFormatter.digitsOnly],
                      validator: (v) =>
                          validatePostalCode(v) ?? _server('postal_code'),
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _summarySection() {
    final total = _estimatedTotal;
    final payment = _payment;
    final recipient = _recipient.text.trim();
    final q = _quantityValue;

    String? deliveryValue;
    if (_isDropOff) {
      final point = _dropoff;
      if (point != null) deliveryValue = 'Ambil di ${point.name}';
    } else if (_addressDone) {
      deliveryValue = 'Dikirim kurir ke ${_city.text.trim()}';
    }

    return OrderLiveSummary(
      entries: [
        SummaryEntry(
          'Desain',
          '${widget.motif.name} · ${widget.palette?.name ?? 'Palet pilihan'}',
        ),
        SummaryEntry('Produk', _selectedOption == null ? null : _productSummary),
        SummaryEntry('Bahan', _material),
        SummaryEntry(
          'Jumlah',
          q >= 1 && q <= 100 ? '$q ${kUnits[_unit] ?? _unit}' : null,
        ),
        SummaryEntry('Penerimaan', deliveryValue),
        SummaryEntry('Penerima', recipient.isEmpty ? null : recipient),
        SummaryEntry(
          'Pembayaran',
          payment == null ? null : paymentMethodFor(payment).label,
        ),
      ],
      checklist: [
        ChecklistEntry('Produk', _productDone),
        ChecklistEntry('Detail', _customDone),
        ChecklistEntry('Penerimaan', _deliveryDone),
        ChecklistEntry('Pembayaran', _paymentDone),
      ],
      totalText: total == null ? '-' : rupiah(total),
      discountText: _discount > 0
          ? 'Voucher ${_voucher!.percent}%: -${rupiah(_discount)}'
          : null,
    );
  }

  @override
  Widget build(BuildContext context) {
    final missing = _attempted ? _missing : const <_Section>[];

    return ReBatikScaffold(
      title: 'Pemesanan',
      body: OrnamentBackdrop(
        child: Form(
          key: _formKey,
          autovalidateMode: _autoMode,
          child: SingleChildScrollView(
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            padding: const EdgeInsets.fromLTRB(
              16,
              16,
              16,
              OrnamentBackdrop.bottomPadding,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const CustomHeader(
                  eyebrow: 'CUSTOM ORDER',
                  title: 'Wujudkan Batik Pilihanmu',
                  subtitle:
                      'Pilih detail produk, tentukan model custom, lalu '
                      'lengkapi penerimaanmu. Kolom bertanda * wajib diisi.',
                ),
                const SizedBox(height: 16),
                if (missing.isNotEmpty)
                  FormIncompleteBanner(
                    items: [
                      for (final s in missing)
                        IncompleteItem(_sectionLabels[s]!, () => _scrollTo(s)),
                    ],
                  ),
                SectionCard(
                  title: 'Detail Desain',
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      NetImage(
                        url: widget.motif.imageUrl,
                        width: 84,
                        height: 84,
                        radius: 10,
                        icon: Icons.texture,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          children: [
                            InfoRow(
                              'Motif Pilihan',
                              widget.motif.name,
                              colon: true,
                              labelWidth: 84,
                            ),
                            InfoRow(
                              'Palet Warna',
                              widget.palette?.name ?? 'Palet pilihan',
                              colon: true,
                              labelWidth: 84,
                            ),
                            InfoRow(
                              'Style',
                              widget.styleName.isEmpty
                                  ? 'Personal Style'
                                  : widget.styleName,
                              colon: true,
                              labelWidth: 84,
                            ),
                            InfoRow(
                              'Tata Letak',
                              kLayouts[widget.settings.layout] ??
                                  widget.settings.layout,
                              colon: true,
                              labelWidth: 84,
                            ),
                            InfoRow(
                              'Ukuran Motif',
                              '${widget.settings.scale}%',
                              colon: true,
                              labelWidth: 84,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                _productSection(),
                _customSection(),
                _notesSection(),
                _deliverySection(),
                if (_voucher != null)
                  VoiceVoucherCard(
                    voucher: _voucher!,
                    claimed: _voucherClaimed,
                    onClaimed: _onVoucherClaimed,
                  ),
                KeyedSubtree(
                  key: _keys[_Section.payment],
                  child: PaymentMethodSelector(
                    selected: _payment,
                    errorText: _paymentError,
                    onChanged: (key) {
                      setState(() {
                        _payment = key;
                        _serverErrors.remove('payment_method');
                      });
                    },
                  ),
                ),
                _summarySection(),
                PrimaryActionButton(
                  label: _submitting ? 'Mengirim...' : 'Lanjut ke Konfirmasi',
                  trailingIcon: Icons.arrow_forward,
                  expand: true,
                  onPressed: _submitting ? null : _submit,
                ),
                const SizedBox(height: 8),
                TextButton.icon(
                  onPressed: _submitting
                      ? null
                      : () => Navigator.of(context).maybePop(),
                  icon: const Icon(Icons.arrow_back, size: 18),
                  label: const Text('Kembali ke desain'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _optionsBox() {
    final error = _optionError;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: error == null ? EdgeInsets.zero : const EdgeInsets.all(8),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            border: error == null
                ? null
                : Border.all(color: kAlertRed, width: 1.6),
          ),
          child: _buildOptions(),
        ),
        if (error != null) FieldErrorText(error),
      ],
    );
  }

  Widget _buildOptions() {
    if (_optionsLoading) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 16),
        child: Center(
          child: CircularProgressIndicator(color: AppColors.button),
        ),
      );
    }
    if (_optionsError != null) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(_optionsError!, style: const TextStyle(color: AppColors.danger)),
          TextButton(onPressed: _loadOptions, child: const Text('Coba lagi')),
        ],
      );
    }
    if (_options.isEmpty) {
      return const Text(
        'Belum ada model untuk jenis produk ini.',
        style: TextStyle(color: AppColors.brownMuted),
      );
    }
    return LayoutBuilder(
      builder: (context, constraints) {
        const spacing = 10.0;
        final tileWidth = (constraints.maxWidth - spacing * 2) / 3;
        return Wrap(
          spacing: spacing,
          runSpacing: spacing,
          children: [
            for (final option in _options)
              SizedBox(
                width: tileWidth,
                child: OptionCard(
                  selected: _selectedOption?.id == option.id,
                  padding: const EdgeInsets.fromLTRB(8, 12, 8, 12),
                  onTap: () => setState(() {
                    _selectedOption = option;
                    _serverErrors.remove('design_option');
                  }),
                  child: Column(
                    children: [
                      NetImage(
                        url: option.imageUrl,
                        height: 48,
                        width: 48,
                        icon: Icons.checkroom_outlined,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        option.name,
                        textAlign: TextAlign.center,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: AppColors.homeBrownDark,
                          fontFamily: AppFonts.garamond,
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                          height: 1.1,
                        ),
                      ),
                      if (option.description.isNotEmpty)
                        Padding(
                          padding: const EdgeInsets.only(top: 3),
                          child: Text(
                            option.description,
                            textAlign: TextAlign.center,
                            maxLines: 3,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: AppColors.brownMuted,
                              fontSize: 11,
                              height: 1.25,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}
