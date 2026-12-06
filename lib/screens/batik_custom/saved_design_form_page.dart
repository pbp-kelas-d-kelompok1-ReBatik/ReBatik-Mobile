import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/widgets/primary_action_button.dart';
import '../../core/widgets/rebatik_scaffold.dart';
import 'models/custom_models.dart';
import 'services/batik_custom_service.dart';
import 'widgets/custom_decor.dart';
import 'widgets/custom_widgets.dart';
import 'widgets/pattern_preview.dart';

/// Edit pengaturan desain tersimpan (sama dengan halaman Edit Design di web).
/// Motif tidak bisa diganti. Mengembalikan [SavedDesign] terbaru lewat pop.
class SavedDesignFormPage extends StatefulWidget {
  const SavedDesignFormPage({required this.design, this.service, super.key});

  final SavedDesign design;
  final BatikCustomService? service;

  @override
  State<SavedDesignFormPage> createState() => _SavedDesignFormPageState();
}

class _SavedDesignFormPageState extends State<SavedDesignFormPage> {
  late final BatikCustomService _service =
      widget.service ?? BatikCustomService();
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _title = TextEditingController(
    text: widget.design.title,
  );
  late final TextEditingController _color = TextEditingController(
    text: widget.design.color,
  );

  late String _layout = kLayouts.containsKey(widget.design.layout)
      ? widget.design.layout
      : 'grid';
  late double _scale = widget.design.scale.clamp(40, 220).toDouble();
  late int _rotation = const [0, 90, 180, 270].contains(widget.design.rotation)
      ? widget.design.rotation
      : 0;
  late double _gap = widget.design.gap.clamp(0, 60).toDouble();
  late double _tint = widget.design.tint.clamp(0, 70).toDouble();
  late bool _isPublic = widget.design.isPublic;

  Map<String, String> _serverErrors = {};
  bool _saving = false;

  @override
  void dispose() {
    _title.dispose();
    _color.dispose();
    super.dispose();
  }

  PatternSettings get _preview => PatternSettings(
    layout: _layout,
    scale: _scale.round(),
    gap: (_gap.round() / 0.6).round().clamp(0, 100).toInt(),
    rotation: _rotation,
    background: 'cream',
    color: isValidHexColor(_color.text) ? _color.text : widget.design.color,
    colorApplied: _tint > 0,
  );

  Future<void> _submit() async {
    setState(() => _serverErrors = {});
    if (!_formKey.currentState!.validate()) return;

    setState(() => _saving = true);
    try {
      final updated = await _service.updateDesign(widget.design.id, {
        'title': _title.text.trim(),
        'layout': _layout,
        'scale': _scale.round(),
        'rotation': _rotation,
        'gap': _gap.round(),
        'color': _color.text.trim(),
        'tint': _tint.round(),
        'is_public': _isPublic,
      });
      if (!mounted) return;
      showCustomSnack(context, 'Desain diperbarui.');
      Navigator.of(context).pop(updated);
    } on BatikCustomException catch (e) {
      if (!mounted) return;
      setState(() {
        _saving = false;
        _serverErrors = e.fieldErrors;
      });
      _formKey.currentState!.validate();
      showCustomSnack(context, e.message);
    }
  }

  InputDecoration _decoration({String? hint, Widget? prefix}) {
    OutlineInputBorder border(Color color, [double width = 1]) =>
        OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: color, width: width),
        );
    return InputDecoration(
      hintText: hint,
      prefixIcon: prefix,
      isDense: true,
      filled: true,
      fillColor: Colors.white,
      counterText: '',
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      border: border(AppColors.border),
      enabledBorder: border(AppColors.border),
      focusedBorder: border(AppColors.button, 1.8),
      errorBorder: border(AppColors.danger),
      focusedErrorBorder: border(AppColors.danger, 1.8),
    );
  }

  Widget _label(String text, {String? trailing}) => Padding(
    padding: const EdgeInsets.only(top: 12, bottom: 5),
    child: Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          text,
          style: const TextStyle(
            color: AppColors.homeBrownDark,
            fontWeight: FontWeight.w600,
          ),
        ),
        if (trailing != null)
          Text(
            trailing,
            style: const TextStyle(color: AppColors.brownMuted, fontSize: 12),
          ),
      ],
    ),
  );

  @override
  Widget build(BuildContext context) {
    return ReBatikScaffold(
      title: 'Edit Design',
      useGradientBackground: false,
      backgroundColor: AppColors.homeCreamLight,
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
              PatternPreviewFrame(
                imageUrl: widget.design.motifImageUrl,
                settings: _preview,
              ),
              SliderTheme(
                data: SliderTheme.of(context).copyWith(
                  activeTrackColor: AppColors.homeBrownDark,
                  inactiveTrackColor: AppColors.border,
                  thumbColor: AppColors.homeBrownDark,
                  overlayColor: AppColors.gold.withValues(alpha: 0.2),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    ValueListenableBuilder<TextEditingValue>(
                      valueListenable: _title,
                      builder: (context, value, _) =>
                          _label('Judul Desain', trailing: '${value.text.length}/150'),
                    ),
                    TextFormField(
                      controller: _title,
                      maxLength: 150,
                      decoration: _decoration(hint: 'Mis. Kawung untuk kemeja'),
                      onChanged: (_) => _serverErrors.remove('title'),
                      validator: (v) {
                        if (v == null || v.trim().isEmpty) {
                          return 'Judul desain tidak boleh kosong.';
                        }
                        return _serverErrors['title'];
                      },
                    ),
                    _label('Susunan'),
                    DropdownButtonFormField<String>(
                      initialValue: _layout,
                      isExpanded: true,
                      decoration: _decoration(),
                      items: [
                        for (final e in kLayouts.entries)
                          DropdownMenuItem(value: e.key, child: Text(e.value)),
                      ],
                      onChanged: (v) => setState(() => _layout = v ?? _layout),
                    ),
                    _label('Ukuran Motif (${_scale.round()}%)'),
                    Slider(
                      value: _scale,
                      min: 40,
                      max: 220,
                      divisions: 36,
                      onChanged: (v) => setState(() => _scale = v),
                    ),
                    _label('Rotasi'),
                    DropdownButtonFormField<int>(
                      initialValue: _rotation,
                      isExpanded: true,
                      decoration: _decoration(),
                      items: [
                        for (final r in const [0, 90, 180, 270])
                          DropdownMenuItem(value: r, child: Text('$r°')),
                      ],
                      onChanged: (v) =>
                          setState(() => _rotation = v ?? _rotation),
                    ),
                    _label('Jarak antar Motif (${_gap.round()} px)'),
                    Slider(
                      value: _gap,
                      min: 0,
                      max: 60,
                      divisions: 30,
                      onChanged: (v) => setState(() => _gap = v),
                    ),
                    _label('Warna'),
                    TextFormField(
                      controller: _color,
                      decoration: _decoration(
                        hint: '#874a29',
                        prefix: Padding(
                          padding: const EdgeInsets.all(11),
                          child: DecoratedBox(
                            decoration: BoxDecoration(
                              color: parseHexColor(_color.text),
                              shape: BoxShape.circle,
                              border: Border.all(color: AppColors.border),
                            ),
                          ),
                        ),
                      ),
                      onChanged: (_) =>
                          setState(() => _serverErrors.remove('color')),
                      validator: (v) {
                        if (!isValidHexColor(v ?? '')) {
                          return 'Warna harus berformat #RRGGBB.';
                        }
                        return _serverErrors['color'];
                      },
                    ),
                    _label('Intensitas Warna (${_tint.round()}%)'),
                    Slider(
                      value: _tint,
                      min: 0,
                      max: 70,
                      divisions: 14,
                      onChanged: (v) => setState(() => _tint = v),
                    ),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      activeThumbColor: AppColors.homeBrownDark,
                      title: const Text(
                        'Boleh dilihat lewat tautan bagikan',
                        style: TextStyle(color: AppColors.homeBrownDark),
                      ),
                      value: _isPublic,
                      onChanged: (v) => setState(() => _isPublic = v),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    flex: 2,
                    child: OutlinedButton(
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.homeBrownDark,
                        side: const BorderSide(color: AppColors.homeBrown),
                        shape: const StadiumBorder(),
                        padding: const EdgeInsets.symmetric(vertical: 14),
                      ),
                      onPressed: _saving
                          ? null
                          : () => Navigator.of(context).maybePop(),
                      child: const Text('Batal'),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    flex: 3,
                    child: PrimaryActionButton(
                      label: _saving ? 'Menyimpan...' : 'Simpan Perubahan',
                      trailingIcon: Icons.check,
                      expand: true,
                      onPressed: _saving ? null : _submit,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
