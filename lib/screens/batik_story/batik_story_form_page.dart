import 'package:flutter/material.dart';
import 'package:rebatik_mobile/widgets/rebatik_bottom_nav.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_fonts.dart';
import '../../core/widgets/primary_action_button.dart';
import '../../core/widgets/rebatik_home_app_bar.dart';
import '../../core/widgets/rebatik_page_background.dart';
import 'models/story_motif.dart';
import 'services/batik_story_service.dart';
import 'widgets/story_card.dart';
import 'widgets/story_dialogs.dart';

// Form tambah/edit motif, khusus staff. Foto masih dikelola dari website.
class BatikStoryFormPage extends StatefulWidget {
  const BatikStoryFormPage({
    super.key,
    this.motif,
    this.origins = const [],
    this.service,
  });

  final StoryMotif? motif;
  final List<StoryOrigin> origins;
  final BatikStoryService? service;

  @override
  State<BatikStoryFormPage> createState() => _BatikStoryFormPageState();
}

class _BatikStoryFormPageState extends State<BatikStoryFormPage> {
  late final BatikStoryService _service = widget.service ?? BatikStoryService();
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _name;
  late final TextEditingController _description;
  late final TextEditingController _philosophy;

  late List<StoryOrigin> _origins = widget.origins;
  String? _origin;
  bool _saving = false;
  bool _allowPop = false;
  Map<String, String> _serverErrors = const {};

  bool get _isEdit => widget.motif != null;

  bool get _dirty {
    final motif = widget.motif;
    return _name.text != (motif?.name ?? '') ||
        _description.text != (motif?.description ?? '') ||
        _philosophy.text != (motif?.philosophy ?? '') ||
        _origin != (motif?.origin);
  }

  @override
  void initState() {
    super.initState();
    final motif = widget.motif;
    _name = TextEditingController(text: motif?.name ?? '');
    _description = TextEditingController(text: motif?.description ?? '');
    _philosophy = TextEditingController(text: motif?.philosophy ?? '');
    _origin = motif?.origin;
    if (_origins.isEmpty) _loadOrigins();
  }

  @override
  void dispose() {
    _name.dispose();
    _description.dispose();
    _philosophy.dispose();
    super.dispose();
  }

  Future<void> _loadOrigins() async {
    try {
      final origins = await _service.fetchOrigins();
      if (mounted) setState(() => _origins = origins);
    } on BatikStoryException catch (e) {
      if (mounted) _showMessage(e.message);
    }
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  InputDecoration _decoration(String label, {String? hint, String? errorText}) {
    return InputDecoration(
      labelText: label,
      hintText: hint,
      errorText: errorText,
      alignLabelWithHint: true,
      filled: true,
      fillColor: Colors.white,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: AppColors.border),
      ),
    );
  }

  String? _validateText(
    String? value,
    String key,
    String label, {
    int? maxLength,
  }) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) return '$label wajib diisi.';
    if (maxLength != null && text.length > maxLength) {
      return '$label maksimal $maxLength karakter.';
    }
    return _serverErrors[key];
  }

  Future<void> _submit() async {
    setState(() => _serverErrors = const {});
    if (!(_formKey.currentState?.validate() ?? false)) return;

    final draft = StoryMotifDraft(
      name: _name.text.trim(),
      origin: _origin!,
      description: _description.text.trim(),
      philosophy: _philosophy.text.trim(),
    );

    setState(() => _saving = true);
    try {
      if (_isEdit) {
        await _service.updateMotif(widget.motif!.id, draft);
      } else {
        await _service.createMotif(draft);
      }
      if (!mounted) return;
      setState(() {
        _saving = false;
        _allowPop = true;
      });
      // Pop setelah canPop = true.
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) Navigator.of(context).pop(true);
      });
    } on BatikStoryException catch (e) {
      if (!mounted) return;
      setState(() {
        _saving = false;
        _serverErrors = e.fieldErrors;
      });
      if (e.fieldErrors.isEmpty) {
        _showMessage(e.message);
      } else {
        _formKey.currentState?.validate();
      }
    }
  }

  Future<void> _pickOrigin(FormFieldState<String> field) async {
    if (_origins.isEmpty) {
      await _loadOrigins();
      if (_origins.isEmpty || !mounted) return;
    }
    final picked = await showOriginPicker(
      context,
      origins: _origins,
      selected: _origin,
    );
    if (picked == null || picked.isEmpty) return;
    field.didChange(picked);
    setState(() => _origin = picked);
  }

  @override
  Widget build(BuildContext context) {
    final motif = widget.motif;

    return PopScope<Object?>(
      canPop: _allowPop || !_dirty,
      onPopInvokedWithResult: (didPop, result) async {
        if (didPop) return;
        final discard = await confirmDiscardForm(context);
        if (discard && mounted) {
          setState(() => _allowPop = true);
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (mounted) Navigator.of(context).pop();
          });
        }
      },
      child: Scaffold(
        bottomNavigationBar: const ReBatikBottomNav(selected: ReBatikTab.story),
        backgroundColor: Colors.transparent,
        appBar: RebatikHomeAppBar(
          subtitle: _isEdit ? 'Edit Batik Story' : 'Tambah Motif Batik',
        ),
        body: ReBatikPageBackground(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(24),
                boxShadow: const [
                  BoxShadow(
                    color: AppColors.cardShadow,
                    blurRadius: 12,
                    offset: Offset(0, 4),
                  ),
                ],
              ),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'REBATIK · BATIK STORY',
                      style: TextStyle(
                        fontSize: 12,
                        letterSpacing: 1.6,
                        fontWeight: FontWeight.w700,
                        color: AppColors.brownMuted,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      _isEdit ? 'Edit Batik Story' : 'Tambah Motif Batik',
                      style: const TextStyle(
                        fontFamily: AppFonts.garamond,
                        fontSize: 30,
                        fontWeight: FontWeight.bold,
                        color: AppColors.brown,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      _isEdit
                          ? 'Perbarui informasi, deskripsi, dan filosofi motif batik Nusantara.'
                          : 'Abadikan keindahan, sejarah, dan filosofi motif batik Nusantara.',
                      style: const TextStyle(
                        color: AppColors.brownMuted,
                        height: 1.5,
                      ),
                    ),
                    const SizedBox(height: 20),
                    TextFormField(
                      controller: _name,
                      enabled: !_saving,
                      textInputAction: TextInputAction.next,
                      onChanged: (_) => setState(() {}),
                      decoration: _decoration(
                        'Nama Motif Batik',
                        hint: 'Contoh: Batik Kawung',
                      ),
                      validator: (value) => _validateText(
                        value,
                        'nama',
                        'Nama motif',
                        maxLength: 255,
                      ),
                    ),
                    const SizedBox(height: 16),
                    FormField<String>(
                      initialValue: _origin,
                      validator: (value) => (value == null || value.isEmpty)
                          ? 'Asal daerah wajib dipilih.'
                          : _serverErrors['asal'],
                      builder: (field) => InkWell(
                        borderRadius: BorderRadius.circular(12),
                        onTap: _saving ? null : () => _pickOrigin(field),
                        child: InputDecorator(
                          decoration: _decoration(
                            'Asal Daerah',
                            errorText: field.errorText,
                          ),
                          child: Row(
                            children: [
                              Expanded(
                                child: Text(
                                  (_origin == null
                                          ? null
                                          : StoryOrigin.labelOf(
                                              _origins,
                                              _origin!,
                                            )) ??
                                      _origin ??
                                      'Pilih asal daerah',
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                              const Icon(Icons.arrow_drop_down),
                            ],
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    const Text(
                      'Foto Motif Batik',
                      style: TextStyle(
                        fontWeight: FontWeight.w700,
                        color: AppColors.brown,
                      ),
                    ),
                    const SizedBox(height: 8),
                    if (motif?.imageUrl != null)
                      ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: SizedBox(
                          height: 160,
                          width: double.infinity,
                          child: StoryImage(url: motif!.imageUrl),
                        ),
                      ),
                    const SizedBox(height: 6),
                    const Text(
                      'Foto motif dikelola dari website ReBatik. Aplikasi belum '
                      'mendukung unggah foto.',
                      style: TextStyle(
                        fontSize: 12,
                        color: AppColors.brownMuted,
                        height: 1.4,
                      ),
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _description,
                      enabled: !_saving,
                      minLines: 3,
                      maxLines: 6,
                      keyboardType: TextInputType.multiline,
                      onChanged: (_) => setState(() {}),
                      decoration: _decoration(
                        'Deskripsi Singkat',
                        hint: 'Ceritakan deskripsi motif batik...',
                      ),
                      validator: (value) =>
                          _validateText(value, 'deskripsi', 'Deskripsi'),
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _philosophy,
                      enabled: !_saving,
                      minLines: 5,
                      maxLines: 10,
                      keyboardType: TextInputType.multiline,
                      onChanged: (_) => setState(() {}),
                      decoration: _decoration(
                        'Filosofi dan Makna',
                        hint: 'Jelaskan filosofi dan makna motif...',
                      ),
                      validator: (value) =>
                          _validateText(value, 'filosofi', 'Filosofi'),
                    ),
                    const SizedBox(height: 24),
                    PrimaryActionButton(
                      label: _saving
                          ? 'Menyimpan...'
                          : (_isEdit ? 'Simpan Perubahan' : 'Simpan Motif Batik'),
                      trailingIcon: Icons.arrow_forward,
                      expand: true,
                      onPressed: _saving ? null : _submit,
                    ),
                    const SizedBox(height: 10),
                    SizedBox(
                      width: double.infinity,
                      child: OutlinedButton(
                        onPressed: _saving
                            ? null
                            : () => Navigator.of(context).maybePop(),
                        child: const Text('Batal'),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
