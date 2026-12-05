import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/widgets/primary_action_button.dart';
import '../../core/widgets/rebatik_scaffold.dart';
import 'models/custom_models.dart';
import 'services/batik_custom_service.dart';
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

  @override
  Widget build(BuildContext context) {
    return ReBatikScaffold(
      title: 'Edit Design',
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            PatternPreview(
              imageUrl: widget.design.motifImageUrl,
              settings: _preview,
            ),
            const SizedBox(height: 16),
            SectionCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  TextFormField(
                    controller: _title,
                    maxLength: 150,
                    decoration: customInputDecoration(
                      'Judul desain',
                      hint: 'Mis. Kawung untuk kemeja',
                    ),
                    onChanged: (_) => _serverErrors.remove('title'),
                    validator: (v) {
                      if (v == null || v.trim().isEmpty) {
                        return 'Judul desain tidak boleh kosong.';
                      }
                      return _serverErrors['title'];
                    },
                  ),
                  const SizedBox(height: 8),
                  DropdownButtonFormField<String>(
                    initialValue: _layout,
                    decoration: customInputDecoration('Susunan'),
                    items: [
                      for (final e in kLayouts.entries)
                        DropdownMenuItem(value: e.key, child: Text(e.value)),
                    ],
                    onChanged: (v) => setState(() => _layout = v ?? _layout),
                  ),
                  const SizedBox(height: 16),
                  Text('Ukuran motif (${_scale.round()}%)'),
                  Slider(
                    value: _scale,
                    min: 40,
                    max: 220,
                    divisions: 36,
                    onChanged: (v) => setState(() => _scale = v),
                  ),
                  DropdownButtonFormField<int>(
                    initialValue: _rotation,
                    decoration: customInputDecoration('Rotasi'),
                    items: [
                      for (final r in const [0, 90, 180, 270])
                        DropdownMenuItem(value: r, child: Text('$r°')),
                    ],
                    onChanged: (v) => setState(() => _rotation = v ?? _rotation),
                  ),
                  const SizedBox(height: 16),
                  Text('Jarak antar motif (${_gap.round()} px)'),
                  Slider(
                    value: _gap,
                    min: 0,
                    max: 60,
                    divisions: 30,
                    onChanged: (v) => setState(() => _gap = v),
                  ),
                  const SizedBox(height: 8),
                  TextFormField(
                    controller: _color,
                    decoration: customInputDecoration(
                      'Warna',
                      hint: '#874a29',
                    ).copyWith(
                      prefixIcon: Padding(
                        padding: const EdgeInsets.all(12),
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            color: parseHexColor(_color.text),
                            shape: BoxShape.circle,
                            border: Border.all(color: AppColors.border),
                          ),
                        ),
                      ),
                    ),
                    onChanged: (_) => setState(() => _serverErrors.remove('color')),
                    validator: (v) {
                      if (!isValidHexColor(v ?? '')) {
                        return 'Warna harus berformat #RRGGBB.';
                      }
                      return _serverErrors['color'];
                    },
                  ),
                  const SizedBox(height: 16),
                  Text('Intensitas warna (${_tint.round()}%)'),
                  Slider(
                    value: _tint,
                    min: 0,
                    max: 70,
                    divisions: 14,
                    onChanged: (v) => setState(() => _tint = v),
                  ),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Boleh dilihat lewat tautan bagikan'),
                    value: _isPublic,
                    onChanged: (v) => setState(() => _isPublic = v),
                  ),
                ],
              ),
            ),
            PrimaryActionButton(
              label: _saving ? 'Menyimpan...' : 'Simpan Perubahan',
              expand: true,
              onPressed: _saving ? null : _submit,
            ),
            const SizedBox(height: 8),
            TextButton(
              onPressed: _saving ? null : () => Navigator.of(context).maybePop(),
              child: const Text('Batal'),
            ),
          ],
        ),
      ),
    );
  }
}
