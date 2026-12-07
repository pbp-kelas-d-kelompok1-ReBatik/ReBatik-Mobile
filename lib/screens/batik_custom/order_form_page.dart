import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_fonts.dart';
import '../../core/widgets/primary_action_button.dart';
import '../../core/widgets/rebatik_scaffold.dart';
import '../../core/constants/app_assets.dart';
import 'models/custom_models.dart';
import 'models/voice_voucher.dart';
import '../notifications/notification_store.dart';
import 'payment_instruction_page.dart';
import 'services/batik_custom_service.dart';
import 'widgets/custom_decor.dart';
import 'widgets/custom_widgets.dart';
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

// Form pesanan batik custom.
class OrderFormPage extends StatefulWidget {
  const OrderFormPage({
    required this.motif,
    required this.palette,
    required this.styleName,
    required this.settings,
    this.service,
    super.key,
  });

  final RecommendedMotif motif;
  final ColorPaletteOption? palette;
  final String styleName;
  final PatternSettings settings;
  final BatikCustomService? service;

  @override
  State<OrderFormPage> createState() => _OrderFormPageState();
}

class _OrderFormPageState extends State<OrderFormPage> {
  late final BatikCustomService _service =
      widget.service ?? BatikCustomService();
  final _formKey = GlobalKey<FormState>();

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

  String _productType = 'fabric';
  String _material = kMaterials.first;
  String _unit = 'meter';
  String _size = '';
  String _sleeve = '';
  String _fit = '';
  String _placement = '';
  String? _payment;
  String? _paymentError;

  List<ProductOption> _options = const [];
  ProductOption? _selectedOption;
  bool _optionsLoading = true;
  String? _optionsError;
  String? _optionRequiredError;

  Map<String, String> _serverErrors = {};
  bool _submitting = false;

  // Voucher suara yang dibagikan acak ke pengguna ini.
  VoiceVoucher? _voucher;
  bool _voucherClaimed = false;

  @override
  void initState() {
    super.initState();
    _loadOptions();
    _loadVoucher();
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
    for (final c in [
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
    ]) {
      c.dispose();
    }
    super.dispose();
  }

  int get _quantityValue => int.tryParse(_quantity.text.trim()) ?? 0;

  int? get _unitPrice {
    if (_options.isEmpty) return null;
    return _selectedOption?.price ?? _options.first.price;
  }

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
    return voucher.discountFor(price * (_quantityValue < 1 ? 1 : _quantityValue));
  }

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

  void _onProductTypeChanged(String? value) {
    if (value == null || value == _productType) return;
    setState(() {
      _productType = value;
      _unit = value == 'fabric' ? 'meter' : 'pcs';
      _optionRequiredError = null;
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

  Future<bool> _confirm() async {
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
        content: const SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Apakah Anda sudah yakin ingin membeli?',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              SizedBox(height: 8),
              Text(
                'Silakan cek kembali desain batik, model produk, jumlah, alamat pengiriman, dan estimasi total pesanan Anda sebelum melanjutkan.',
              ),
              SizedBox(height: 10),
              Text('✓ Desain batik dan model produk sudah sesuai'),
              Text('✓ Jumlah dan spesifikasi sudah benar'),
              Text('✓ Alamat pengiriman sudah lengkap'),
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
      _serverErrors = {};
      _optionRequiredError = _selectedOption == null
          ? 'Pilih model produk.'
          : null;
      _paymentError = _payment == null ? 'Pilih metode pembayaran.' : null;
    });
    final formValid = _formKey.currentState!.validate();
    if (!formValid || _selectedOption == null || _payment == null) {
      showCustomSnack(context, 'Periksa kembali kolom yang ditandai.');
      return;
    }
    if (!await _confirm() || !mounted) return;

    setState(() => _submitting = true);
    try {
      final order = await _service.createOrder(
        OrderDraft(
          motifId: widget.motif.id,
          paletteId: widget.palette?.id,
          styleName: widget.styleName,
          designSettings: widget.settings.toOrderSnapshot(),
          productType: _productType,
          designOptionId: _selectedOption!.id,
          material: _material,
          size: _size,
          sleeveType: _sleeve,
          fitType: _fit,
          motifPlacement: _placement,
          customRequirements: _requirements.text.trim(),
          quantity: _quantityValue,
          unit: _unit,
          notes: _notes.text.trim(),
          recipientName: _recipient.text.trim(),
          phone: _phone.text.trim(),
          address: _address.text.trim(),
          province: _province.text.trim(),
          city: _city.text.trim(),
          district: _district.text.trim(),
          postalCode: _postal.text.trim(),
          paymentMethod: _payment!,
          voucherCode: _voucherClaimed ? _voucher?.code : null,
        ),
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
        _optionRequiredError = e.fieldErrors['design_option'];
      });
      _formKey.currentState!.validate();
      showCustomSnack(context, e.message);
    }
  }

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
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextFormField(
        controller: controller,
        maxLines: maxLines,
        maxLength: maxLength,
        keyboardType: keyboard,
        inputFormatters: formatters,
        decoration: customInputDecoration(
          required ? '$label *' : label,
          hint: hint,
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

  Widget _dropdown(
    String key,
    String label,
    Map<String, String> items,
    String value,
    ValueChanged<String> onChanged,
  ) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: DropdownButtonFormField<String>(
        key: ValueKey('$key-$value'),
        initialValue: value,
        isExpanded: true,
        decoration: customInputDecoration(label),
        items: [
          for (final e in items.entries)
            DropdownMenuItem(value: e.key, child: Text(e.value)),
        ],
        onChanged: (v) {
          if (v == null) return;
          onChanged(v);
          _clearServer(key);
        },
        validator: (_) => _server(key),
      ),
    );
  }

  void _stepQuantity(int delta) {
    final next = (_quantityValue + delta).clamp(1, 100);
    setState(() => _quantity.text = '$next');
    _clearServer('quantity');
  }

  Widget _quantityStepper() {
    Widget stepButton(IconData icon, String tooltip, VoidCallback onTap) =>
        IconButton(
          tooltip: tooltip,
          visualDensity: VisualDensity.compact,
          icon: Icon(icon, color: AppColors.homeBrownDark),
          onPressed: onTap,
        );

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          stepButton(Icons.remove, 'Kurangi', () => _stepQuantity(-1)),
          Expanded(
            child: TextFormField(
              controller: _quantity,
              textAlign: TextAlign.center,
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              decoration: customInputDecoration('Jumlah *'),
              onChanged: (_) {
                _clearServer('quantity');
                setState(() {});
              },
              validator: (value) {
                final n = int.tryParse((value ?? '').trim());
                if (n == null || n < 1 || n > 100) {
                  return 'Jumlah 1 sampai 100.';
                }
                return _server('quantity');
              },
            ),
          ),
          stepButton(Icons.add, 'Tambah', () => _stepQuantity(1)),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final unitPrice = _unitPrice;
    final quantity = _quantityValue;

    return ReBatikScaffold(
      title: 'Pemesanan',
      body: OrnamentBackdrop(
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(
              16,
              16,
              16,
              OrnamentBackdrop.bottomPadding,
            ),
            children: [
              const CustomHeader(
                eyebrow: 'CUSTOM ORDER',
                title: 'Wujudkan Batik Pilihanmu',
                subtitle: 'Pilih detail produk, tentukan model custom, lalu lengkapi pengirimanmu.',
              ),
              const SizedBox(height: 16),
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
              SectionCard(
                title: '01. Pilih Produk',
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _dropdown(
                      'product_type',
                      'Jenis Produk *',
                      kProductTypes,
                      _productType,
                      (v) => _onProductTypeChanged(v),
                    ),
                    const Text(
                      'Model Produk *',
                      style: TextStyle(
                        color: AppColors.brownDark,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    _buildOptions(),
                    if (_optionRequiredError != null)
                      Padding(
                        padding: const EdgeInsets.only(top: 6),
                        child: Text(
                          _optionRequiredError!,
                          style: const TextStyle(
                            color: AppColors.danger,
                            fontSize: 12,
                          ),
                        ),
                      ),
                    const SizedBox(height: 14),
                    _dropdown(
                      'material',
                      'Bahan *',
                      {for (final m in kMaterials) m: m},
                      _material,
                      (v) => setState(() => _material = v),
                    ),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(child: _quantityStepper()),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _dropdown(
                            'unit',
                            'Satuan',
                            kUnits,
                            _unit,
                            (v) => setState(() => _unit = v),
                          ),
                        ),
                      ],
                    ),
                    if (unitPrice != null)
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
                            Text('Harga satuan ${rupiah(unitPrice)}'),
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
                              'Estimasi total ${rupiah(unitPrice * (quantity < 1 ? 1 : quantity) - _discount)}',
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
              SectionCard(
                title: '02. Detail Custom',
                child: Column(
                  children: [
                    _dropdown(
                      'size',
                      'Ukuran',
                      kSizes,
                      _size,
                      (v) => setState(() => _size = v),
                    ),
                    _dropdown(
                      'sleeve_type',
                      'Model Lengan',
                      kSleeves,
                      _sleeve,
                      (v) => setState(() => _sleeve = v),
                    ),
                    _dropdown(
                      'fit_type',
                      'Potongan Pakaian',
                      kFits,
                      _fit,
                      (v) => setState(() => _fit = v),
                    ),
                    _dropdown(
                      'motif_placement',
                      'Posisi Motif',
                      kPlacements,
                      _placement,
                      (v) => setState(() => _placement = v),
                    ),
                    _text(
                      'custom_requirements',
                      _requirements,
                      'Detail Custom',
                      hint: 'Tuliskan detail desain yang diinginkan, misalnya warna, ukuran khusus, atau perubahan motif.',
                      maxLines: 3,
                    ),
                  ],
                ),
              ),
              SectionCard(
                title: '03. Catatan Tambahan',
                child: _text(
                  'notes',
                  _notes,
                  'Catatan Tambahan',
                  hint: 'Catatan tambahan untuk pesanan kamu...',
                  maxLines: 3,
                ),
              ),
              SectionCard(
                title: '04. Alamat Pengiriman',
                child: Column(
                  children: [
                    _text(
                      'recipient_name',
                      _recipient,
                      'Nama Penerima',
                      hint: 'Nama lengkap penerima',
                      required: true,
                      maxLength: 120,
                    ),
                    _text(
                      'phone',
                      _phone,
                      'Nomor Telepon',
                      hint: 'Contoh: 081234567890',
                      required: true,
                      keyboard: TextInputType.phone,
                      validator: (v) => validatePhone(v) ?? _server('phone'),
                    ),
                    _text(
                      'address',
                      _address,
                      'Alamat Lengkap',
                      hint: 'Jalan, nomor rumah, RT/RW, kelurahan...',
                      required: true,
                      maxLines: 3,
                    ),
                    _text(
                      'province',
                      _province,
                      'Provinsi',
                      hint: 'Contoh: DKI Jakarta',
                      required: true,
                    ),
                    _text(
                      'city',
                      _city,
                      'Kota/Kabupaten',
                      hint: 'Contoh: Jakarta Barat',
                      required: true,
                    ),
                    _text(
                      'district',
                      _district,
                      'Kecamatan',
                      hint: 'Nama kecamatan',
                    ),
                    _text(
                      'postal_code',
                      _postal,
                      'Kode Pos',
                      hint: 'Contoh: 11630',
                      required: true,
                      keyboard: TextInputType.number,
                      maxLength: 10,
                      validator: (v) =>
                          validatePostalCode(v) ?? _server('postal_code'),
                    ),
                  ],
                ),
              ),
              if (_voucher != null)
                VoiceVoucherCard(
                  voucher: _voucher!,
                  claimed: _voucherClaimed,
                  onClaimed: _onVoucherClaimed,
                ),
              PaymentMethodSelector(
                selected: _payment,
                errorText: _paymentError ?? _server('payment_method'),
                onChanged: (key) {
                  setState(() {
                    _payment = key;
                    _paymentError = null;
                  });
                  _clearServer('payment_method');
                },
              ),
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
                    _optionRequiredError = null;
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
