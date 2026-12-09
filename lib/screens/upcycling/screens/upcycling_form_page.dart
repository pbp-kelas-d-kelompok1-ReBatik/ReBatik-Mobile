import 'package:file_selector/file_selector.dart';
import 'package:flutter/material.dart';

import '../../../core/api_config.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_fonts.dart';
import '../../../core/widgets/primary_action_button.dart';
import '../../../core/widgets/rebatik_scaffold.dart';
import '../../../widgets/rebatik_bottom_nav.dart';
import '../models/upcycling_draft.dart';
import '../models/upcycling_request.dart';
import '../services/upcycling_service.dart';
import '../utils/upcycling_photo_picker.dart';
import '../widgets/upcycling_form_fields.dart';

enum _FormStep {
  fabric('Barang & Bahan Milik Anda'),
  product('Produk & Desain'),
  review('Detail & Konfirmasi');

  const _FormStep(this.title);

  final String title;
  int get number => index + 1;
}

class UpcyclingFormPage extends StatefulWidget {
  const UpcyclingFormPage({super.key, this.pickPhotos = pickUpcyclingPhotos})
    : _step = _FormStep.fabric,
      _draft = null;

  UpcyclingFormPage.edit({
    required UpcyclingRequestDetail detail,
    super.key,
    this.pickPhotos = pickUpcyclingPhotos,
  }) : _step = _FormStep.fabric,
       _draft = UpcyclingDraft.edit(detail);

  const UpcyclingFormPage._(this._step, this._draft, this.pickPhotos);

  final _FormStep _step;
  final UpcyclingDraft? _draft;
  final Future<List<XFile>> Function() pickPhotos;

  @override
  State<UpcyclingFormPage> createState() => _UpcyclingFormPageState();
}

class _UpcyclingFormPageState extends State<UpcyclingFormPage> {
  final _formKey = GlobalKey<FormState>();
  late final _draft = widget._draft ?? UpcyclingDraft();
  bool _submitting = false;
  bool _advancing = false;

  Future<void> _continue() async {
    if (_submitting || _advancing) return;
    FocusScope.of(context).unfocus();
    final invalidFields = _formKey.currentState?.validateGranularly();
    if (invalidFields == null) return;
    if (invalidFields.isNotEmpty) {
      final messages = invalidFields.map((field) => field.errorText).nonNulls;
      _showError(messages.map((message) => '• $message').join('\n'));
      await Scrollable.ensureVisible(
        invalidFields.first.context,
        duration: const Duration(milliseconds: 200),
        alignment: 0.15,
      );
      return;
    }
    ScaffoldMessenger.of(context).removeCurrentSnackBar();
    if (widget._step == _FormStep.review) {
      await _submit();
      return;
    }
    _advancing = true;
    try {
      final next = _FormStep.values[widget._step.index + 1];
      final result = await Navigator.of(context).push<bool>(
        MaterialPageRoute(
          builder: (_) => UpcyclingFormPage._(next, _draft, widget.pickPhotos),
        ),
      );
      if (mounted && result == true) Navigator.of(context).pop(true);
    } finally {
      _advancing = false;
    }
  }

  Future<void> _submit() async {
    setState(() => _submitting = true);
    try {
      await const UpcyclingService().saveRequest(_draft);
      if (mounted) Navigator.of(context).pop(true);
    } on UpcyclingException catch (error) {
      _showError(error.message);
    } on ApiConfigurationException catch (error) {
      _showError(error.toString());
    } on Exception {
      _showError(
        'Permintaan belum bisa disimpan. Periksa kembali foto dan koneksi internetmu.',
      );
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  void _showError(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..removeCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message), showCloseIcon: true));
  }

  @override
  Widget build(BuildContext context) {
    final step = widget._step;
    return PopScope(
      canPop: !_submitting,
      child: ReBatikScaffold(
        title: 'Upcycling',
        bottomNavigationBar: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ColoredBox(
              color: AppColors.creamLight,
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 560),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 10,
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: OutlinedButton(
                            onPressed: _submitting
                                ? null
                                : () => Navigator.of(context).maybePop(),
                            style: OutlinedButton.styleFrom(
                              minimumSize: const Size(0, 48),
                              side: const BorderSide(
                                color: AppColors.actionAccent,
                              ),
                              foregroundColor: AppColors.brownDark,
                            ),
                            child: const Text('← Kembali'),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: PrimaryActionButton(
                            label: _submitting
                                ? 'Mengirim…'
                                : step == _FormStep.review
                                ? (_draft.isEditing
                                      ? 'Simpan Perubahan'
                                      : 'Ajukan Upcycling →')
                                : 'Lanjut →',
                            expand: true,
                            fontSize: 14,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 14,
                            ),
                            onPressed: _submitting ? null : _continue,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            IgnorePointer(
              ignoring: _submitting,
              child: const ReBatikBottomNav(),
            ),
          ],
        ),
        body: ListView(
          padding: const EdgeInsets.fromLTRB(16, 20, 16, 24),
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          children: [
            Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 560),
                child: Form(
                  key: _formKey,
                  autovalidateMode: AutovalidateMode.onUserInteraction,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _StepProgress(step: step, isEditing: _draft.isEditing),
                      const SizedBox(height: 16),
                      _FormPanel(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            _StepHeading(step: step),
                            const SizedBox(height: 17),
                            ...switch (step) {
                              _FormStep.fabric => _fabricFields(),
                              _FormStep.product => _productFields(),
                              _FormStep.review => _reviewFields(),
                            },
                          ],
                        ),
                      ),
                      if (step == _FormStep.review) ...[
                        const SizedBox(height: 16),
                        _RequestPreview(draft: _draft),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  List<Widget> _fabricFields() => [
    _choice(
      'current_item_form',
      'Barang atau kain apa yang ingin Anda olah? *',
      upcyclingItemForms,
      missingMessage: 'Pilih bentuk barang yang ingin diolah.',
      help: 'Pilih bentuk barang yang Anda miliki saat ini.',
    ),
    if (_draft.value('current_item_form') == 'OTHER') ...[
      const SizedBox(height: 10),
      _input(
        'current_item_form_other',
        'Bentuk barang lainnya *',
        'Sebutkan bentuk barang',
        maxLength: 120,
        validator: _required('Sebutkan bentuk barang lainnya.'),
      ),
    ],
    const SizedBox(height: 17),
    const Text(
      'Apa jenis bahan utama barang atau kain Anda? Pilih yang paling mendekati. Jika tidak tahu, artisan akan memeriksanya nanti.',
      style: upcyclingFieldText,
    ),
    const SizedBox(height: 17),
    _choice(
      'fabric',
      'Jenis bahan utama *',
      upcyclingFabrics,
      missingMessage: 'Pilih jenis bahan utama.',
    ),
    if (_draft.value('fabric') == 'OTHER') ...[
      const SizedBox(height: 10),
      _input(
        'fabric_other_description',
        'Jenis bahan lainnya *',
        'Sebutkan jenis bahan',
        maxLength: 100,
        validator: _required('Sebutkan jenis bahan lainnya.'),
      ),
    ],
    const SizedBox(height: 17),
    _choice(
      'has_batik_pattern',
      'Apakah barang atau kain bermotif batik? *',
      upcyclingPatterns,
      missingMessage: 'Pilih apakah barang atau kain bermotif batik.',
      stretchLast: true,
    ),
    const SizedBox(height: 17),
    UpcyclingPhotosField(
      label: 'Foto barang atau kain *',
      help: 'Unggah 1–3 foto barang atau kain yang ingin diolah.',
      initialPhotos: _draft.fabricPhotos,
      savedPhotos: _draft.savedFabricPhotos,
      onChanged: (photos) => _draft.fabricPhotos = photos,
      pickPhotos: widget.pickPhotos,
      isRequired: true,
    ),
    const SizedBox(height: 17),
    _dropdown(
      'fabric_condition',
      'Kondisi barang atau kain (opsional)',
      'Pilih kondisi',
      upcyclingConditions,
      optional: true,
    ),
    const SizedBox(height: 17),
    _input(
      'fabric_dimensions',
      'Berapa banyak barang atau bahan yang ingin diolah?',
      'Contoh: 1 celana jeans ukuran L atau kain sekitar 1 × 2 m',
      lines: 3,
      maxLength: 120,
    ),
  ];

  List<Widget> _productFields() {
    final category = _draft.value('category');
    final products = category == null
        ? const <String, String>{}
        : {
            ...upcyclingProducts[category]!,
            'LAINNYA': upcyclingCustomProductLabel,
          };
    return [
      const Text(
        'Pilih kategori dan produk akhir yang ingin dibuat. Jika belum tersedia, pilih Tulis sendiri.',
        style: upcyclingFieldText,
      ),
      const SizedBox(height: 17),
      _choice(
        'category',
        'Kategori Produk *',
        upcyclingCategories,
        missingMessage: 'Pilih kategori produk.',
      ),
      const SizedBox(height: 17),
      _dropdown(
        'product',
        'Model Produk *',
        category == null
            ? 'Pilih kategori terlebih dahulu'
            : 'Pilih model produk',
        products,
        key: ValueKey(category),
        missingMessage: 'Pilih model produk.',
      ),
      if (_draft.value('product') == 'LAINNYA') ...[
        const SizedBox(height: 12),
        _input(
          'custom_product',
          'Produk yang diinginkan *',
          'Tuliskan produk pilihan Anda',
          maxLength: 100,
          validator: _required('Tuliskan produk yang diinginkan.'),
        ),
      ],
      const SizedBox(height: 6),
      CheckboxListTile(
        contentPadding: EdgeInsets.zero,
        controlAffinity: ListTileControlAffinity.leading,
        title: const Text(
          'Tambahkan aksen batik (opsional)',
          style: upcyclingFieldLabel,
        ),
        value: _draft.wantsBatikAccent,
        onChanged: (selected) =>
            setState(() => _draft.wantsBatikAccent = selected ?? false),
      ),
      if (_draft.wantsBatikAccent) ...[
        _input(
          'batik_motif',
          'Motif batik (opsional)',
          'Contoh: motif kawung',
          maxLength: 150,
        ),
        const SizedBox(height: 12),
        _input(
          'motif_placement',
          'Penempatan motif (opsional)',
          'Contoh: bagian depan',
          maxLength: 150,
        ),
      ],
    ];
  }

  List<Widget> _reviewFields() => [
    _input(
      'quantity',
      'Jumlah produk *',
      '1',
      type: TextInputType.number,
      validator: (value) {
        final quantity = int.tryParse(value?.trim() ?? '');
        return quantity == null || quantity < 1 || quantity > 20
            ? 'Masukkan jumlah produk antara 1 dan 20.'
            : null;
      },
    ),
    const SizedBox(height: 17),
    _input(
      'whatsapp',
      'Nomor WhatsApp *',
      'Contoh: +6281234567890',
      type: TextInputType.phone,
      validator: (value) =>
          RegExp(r'^(?:0|\+?62)8[1-9][0-9]{7,10}$')
              .hasMatch((value ?? '').replaceAll(RegExp(r'[\s().-]'), ''))
          ? null
          : 'Masukkan nomor WhatsApp Indonesia yang valid.',
    ),
    const SizedBox(height: 17),
    _input(
      'notes',
      'Catatan tambahan untuk artisan (opsional)',
      'Preferensi warna, ukuran, atau permintaan lain',
      maxLength: 2000,
      lines: 3,
    ),
    const SizedBox(height: 17),
    UpcyclingPhotosField(
      label: 'Foto contoh hasil yang Anda inginkan (opsional)',
      help: 'Tambahkan contoh produk, model, atau detail desain.',
      initialPhotos: _draft.referencePhotos,
      savedPhotos: _draft.savedReferencePhotos,
      onChanged: (photos) => _draft.referencePhotos = photos,
      pickPhotos: widget.pickPhotos,
    ),
  ];

  FormFieldValidator<String> _required(String message) =>
      (value) => value == null || value.trim().isEmpty ? message : null;

  Widget _choice(
    String field,
    String label,
    Map<String, String> options, {
    required String missingMessage,
    String? help,
    bool stretchLast = false,
  }) => UpcyclingChoiceField(
    label: label,
    help: help,
    options: options,
    missingMessage: missingMessage,
    value: _draft.value(field),
    stretchLast: stretchLast,
    onChanged: (value) => setState(() {
      if (field == 'category' && _draft.value(field) != value) {
        _draft.update('product', null);
        _draft.update('custom_product', null);
      }
      _draft.update(field, value);
    }),
  );

  Widget _input(
    String field,
    String label,
    String hint, {
    int lines = 1,
    int? maxLength,
    TextInputType? type,
    String? Function(String?)? validator,
  }) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Text(label, style: upcyclingFieldLabel),
      const SizedBox(height: 7),
      TextFormField(
        key: ValueKey(field),
        initialValue: _draft.value(field),
        maxLines: lines,
        maxLength: maxLength,
        keyboardType:
            type ?? (lines > 1 ? TextInputType.multiline : TextInputType.text),
        decoration: upcyclingInput(hint).copyWith(counterText: ''),
        style: upcyclingFieldText,
        validator: validator,
        onChanged: (value) => _draft.update(field, value),
      ),
    ],
  );

  Widget _dropdown(
    String field,
    String label,
    String hint,
    Map<String, String> options, {
    bool optional = false,
    String? missingMessage,
    Key? key,
  }) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Text(label, style: upcyclingFieldLabel),
      const SizedBox(height: 7),
      DropdownButtonFormField<String>(
        key: key,
        initialValue: _draft.value(field),
        isExpanded: true,
        decoration: upcyclingInput(hint),
        style: upcyclingFieldText,
        items: [
          if (optional) DropdownMenuItem(value: '', child: Text(hint)),
          for (final option in options.entries)
            DropdownMenuItem(value: option.key, child: Text(option.value)),
        ],
        validator: options.isEmpty || missingMessage == null
            ? null
            : _required(missingMessage),
        onChanged: options.isEmpty
            ? null
            : (value) => setState(() => _draft.update(field, value)),
      ),
    ],
  );
}

class _StepProgress extends StatelessWidget {
  const _StepProgress({required this.step, required this.isEditing});

  final _FormStep step;
  final bool isEditing;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      color: AppColors.creamLight,
      borderRadius: BorderRadius.circular(14),
    ),
    child: Padding(
      padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            isEditing ? 'Edit Permintaan' : 'Upcycling Request',
            style: const TextStyle(
              fontFamily: AppFonts.plusJakartaSans,
              fontWeight: FontWeight.bold,
              fontSize: 19,
              color: AppColors.brownDark,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'Langkah ${step.number} dari ${_FormStep.values.length}',
            style: const TextStyle(
              fontFamily: AppFonts.plusJakartaSans,
              fontWeight: FontWeight.w600,
              color: AppColors.brownMuted,
            ),
          ),
          const SizedBox(height: 8),
          Row(
            spacing: 6,
            children: [
              for (final item in _FormStep.values)
                Expanded(
                  child: Container(
                    height: 4,
                    decoration: BoxDecoration(
                      color: item.index <= step.index
                          ? AppColors.button
                          : AppColors.border,
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    ),
  );
}

class _StepHeading extends StatelessWidget {
  const _StepHeading({required this.step});

  final _FormStep step;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Container(
        width: 40,
        height: 40,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: AppColors.brownDark,
          shape: BoxShape.circle,
          border: Border.all(color: AppColors.actionAccent),
        ),
        child: Text(
          '${step.number}',
          style: upcyclingFieldLabel.copyWith(color: AppColors.creamLight),
        ),
      ),
      const SizedBox(width: 12),
      Expanded(
        child: Text(
          step.title,
          style: upcyclingFieldLabel.copyWith(fontSize: 28, height: 1.1),
        ),
      ),
    ],
  );
}

class _FormPanel extends StatelessWidget {
  const _FormPanel({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => Material(
    color: AppColors.upcyclingPanel,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(24),
      side: const BorderSide(color: AppColors.upcyclingCardBorder),
    ),
    child: Padding(padding: const EdgeInsets.all(20), child: child),
  );
}

class _RequestPreview extends StatelessWidget {
  const _RequestPreview({required this.draft});

  final UpcyclingDraft draft;

  @override
  Widget build(BuildContext context) {
    final category = draft.value('category');
    final product = draft.value('product');
    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppColors.creamLight,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.upcyclingCardBorder),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 8,
          children: [
            const Text('Ringkasan Permintaan', style: upcyclingFieldLabel),
            Text(
              [
                upcyclingItemForms[draft.value('current_item_form')],
                upcyclingFabrics[draft.value('fabric')],
                upcyclingPatterns[draft.value('has_batik_pattern')],
              ].nonNulls.join(' · '),
              style: upcyclingFieldText,
            ),
            Text(
              [
                upcyclingCategories[category],
                product == 'LAINNYA'
                    ? draft.value('custom_product')
                    : upcyclingProducts[category]?[product],
                if (draft.wantsBatikAccent) 'Tambahan batik',
              ].nonNulls.join(' · '),
              style: upcyclingFieldText,
            ),
            const Text(
              'Setelah bahan diperiksa, artisan akan mengirim penawaran harga. Status permintaan bisa dipantau di Permintaan Saya.',
              style: upcyclingFieldText,
            ),
          ],
        ),
      ),
    );
  }
}
