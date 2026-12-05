import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/widgets/rebatik_scaffold.dart';
import 'models/custom_models.dart';
import 'order_form_page.dart';
import 'saved_design_list_page.dart';
import 'services/batik_custom_service.dart';
import 'widgets/custom_widgets.dart';
import 'widgets/pattern_preview.dart';

/// Custom Studio: mengatur pola dari motif pilihan dengan pratinjau langsung,
/// lalu menyimpan ke galeri atau memesan batiknya.
class CustomStudioPage extends StatefulWidget {
  const CustomStudioPage({
    required this.flow,
    required this.motif,
    this.service,
    super.key,
  });

  final CustomFlow flow;
  final RecommendedMotif motif;
  final BatikCustomService? service;

  @override
  State<CustomStudioPage> createState() => _CustomStudioPageState();
}

class _CustomStudioPageState extends State<CustomStudioPage> {
  late final BatikCustomService _service =
      widget.service ?? BatikCustomService();
  PatternSettings _settings = PatternSettings.initial;
  bool _saving = false;

  List<String> get _swatches {
    final colors = widget.flow.palette?.colors ?? const <String>[];
    return colors.isEmpty ? kDefaultSwatches : colors;
  }

  void _update(PatternSettings next) => setState(() => _settings = next);

  void _reset() {
    _update(PatternSettings.initial);
    showCustomSnack(context, 'Pengaturan berhasil direset.');
  }

  Future<void> _save() async {
    final result = await showDialog<_SaveResult>(
      context: context,
      builder: (_) => _SaveDialog(initialTitle: widget.motif.name),
    );
    if (result == null || !mounted) return;

    setState(() => _saving = true);
    try {
      final design = await _service.createDesign({
        'title': result.title,
        'motif': widget.motif.id,
        'palette': widget.flow.palette?.id,
        'is_public': result.isPublic,
        ..._settings.toSavedFields(),
      });
      if (!mounted) return;
      showCustomSnack(context, 'Desain "${design.title}" tersimpan di galeri.');
    } on BatikCustomException catch (e) {
      if (mounted) showCustomSnack(context, e.message);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  void _order() {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => OrderFormPage(
          motif: widget.motif,
          palette: widget.flow.palette,
          styleName: widget.flow.style?.name ?? '',
          settings: _settings,
          service: widget.service,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final selectedColor = _settings.color.toLowerCase();

    return ReBatikScaffold(
      title: 'Custom Studio',
      actions: [
        IconButton(
          tooltip: 'Desain tersimpan',
          icon: const Icon(Icons.collections_bookmark_outlined),
          onPressed: () => Navigator.of(context).push(
            MaterialPageRoute(builder: (_) => const SavedDesignListPage()),
          ),
        ),
      ],
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: PatternPreview(
              imageUrl: widget.motif.imageUrl,
              settings: _settings,
            ),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
              children: [
                SectionCard(
                  title: 'Design Settings',
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.motif.name,
                        style: const TextStyle(
                          color: AppColors.brownDark,
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      if (widget.motif.description.isNotEmpty)
                        Padding(
                          padding: const EdgeInsets.only(top: 4),
                          child: Text(
                            widget.motif.description,
                            style: const TextStyle(
                              color: AppColors.brownMuted,
                              height: 1.4,
                            ),
                          ),
                        ),
                      const SizedBox(height: 16),
                      _ControlTitle(
                        'Color Palette',
                        trailing: widget.flow.palette?.name ?? 'My Palette',
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 10,
                        runSpacing: 10,
                        children: [
                          for (final hex in _swatches)
                            GestureDetector(
                              onTap: () => _update(
                                _settings.copyWith(
                                  color: hex,
                                  colorApplied: true,
                                ),
                              ),
                              child: Semantics(
                                button: true,
                                label: 'Pilih warna $hex',
                                child: Container(
                                  width: 36,
                                  height: 36,
                                  decoration: BoxDecoration(
                                    color: parseHexColor(hex),
                                    shape: BoxShape.circle,
                                    border: Border.all(
                                      color:
                                          _settings.colorApplied &&
                                              hex.toLowerCase() == selectedColor
                                          ? AppColors.brown
                                          : AppColors.border,
                                      width:
                                          _settings.colorApplied &&
                                              hex.toLowerCase() == selectedColor
                                          ? 3
                                          : 1,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      _ControlTitle(
                        'Pattern Density',
                        trailing: '${_settings.gap}%',
                      ),
                      Slider(
                        value: _settings.gap.toDouble(),
                        min: 0,
                        max: 100,
                        onChanged: (v) =>
                            _update(_settings.copyWith(gap: v.round())),
                      ),
                      const _RangeLabels('Sparse', 'Dense'),
                      const SizedBox(height: 12),
                      _ControlTitle(
                        'Pattern Size',
                        trailing: '${_settings.scale}%',
                      ),
                      Slider(
                        value: _settings.scale.toDouble(),
                        min: 50,
                        max: 150,
                        onChanged: (v) =>
                            _update(_settings.copyWith(scale: v.round())),
                      ),
                      const _RangeLabels('Smaller', 'Larger'),
                      const SizedBox(height: 12),
                      _ControlTitle(
                        'Rotation',
                        trailing: '${_settings.rotation}°',
                      ),
                      Slider(
                        value: _settings.rotation.toDouble(),
                        min: -180,
                        max: 180,
                        onChanged: (v) =>
                            _update(_settings.copyWith(rotation: v.round())),
                      ),
                      const _RangeLabels('-180°', '180°'),
                      const SizedBox(height: 12),
                      DropdownButtonFormField<String>(
                        key: ValueKey('layout-${_settings.layout}'),
                        initialValue: _settings.layout,
                        decoration: customInputDecoration('Pattern Layout'),
                        items: [
                          for (final e in kLayouts.entries)
                            DropdownMenuItem(
                              value: e.key,
                              child: Text(e.value),
                            ),
                        ],
                        onChanged: (v) {
                          if (v != null) _update(_settings.copyWith(layout: v));
                        },
                      ),
                      const SizedBox(height: 12),
                      DropdownButtonFormField<String>(
                        key: ValueKey('bg-${_settings.background}'),
                        initialValue: _settings.background,
                        decoration: customInputDecoration('Background Style'),
                        items: [
                          for (final e in kBackgrounds.entries)
                            DropdownMenuItem(
                              value: e.key,
                              child: Text(e.value),
                            ),
                        ],
                        onChanged: (v) {
                          if (v != null) {
                            _update(_settings.copyWith(background: v));
                          }
                        },
                      ),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton(
                              onPressed: _reset,
                              child: const Text('Reset Settings'),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: FilledButton(
                              style: FilledButton.styleFrom(
                                backgroundColor: AppColors.button,
                              ),
                              onPressed: () => showCustomSnack(
                                context,
                                'Pattern berhasil dibuat.',
                              ),
                              child: const Text('✦ Generate Pattern'),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                SectionCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(
                        width: double.infinity,
                        child: OutlinedButton.icon(
                          onPressed: _saving ? null : _save,
                          icon: _saving
                              ? const SizedBox(
                                  width: 16,
                                  height: 16,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                  ),
                                )
                              : const Icon(Icons.bookmark_add_outlined),
                          label: const Text('Save to Gallery'),
                        ),
                      ),
                      const SizedBox(height: 16),
                      const Text(
                        'Suka dengan desain ini?',
                        style: TextStyle(
                          color: AppColors.brownDark,
                          fontSize: 17,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 4),
                      const Text(
                        'Jadikan motif pilihanmu sebagai kain batik, kemeja, atau outer.',
                        style: TextStyle(color: AppColors.brownMuted),
                      ),
                      const SizedBox(height: 12),
                      SizedBox(
                        width: double.infinity,
                        child: FilledButton.icon(
                          style: FilledButton.styleFrom(
                            backgroundColor: AppColors.button,
                            padding: const EdgeInsets.symmetric(vertical: 14),
                          ),
                          onPressed: _order,
                          icon: const Icon(Icons.shopping_bag_outlined),
                          label: const Text('Pesan Batik Ini →'),
                        ),
                      ),
                    ],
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

class _ControlTitle extends StatelessWidget {
  const _ControlTitle(this.label, {this.trailing});

  final String label;
  final String? trailing;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: const TextStyle(
            color: AppColors.brownDark,
            fontWeight: FontWeight.bold,
          ),
        ),
        if (trailing != null)
          Text(trailing!, style: const TextStyle(color: AppColors.brownMuted)),
      ],
    );
  }
}

class _RangeLabels extends StatelessWidget {
  const _RangeLabels(this.left, this.right);

  final String left;
  final String right;

  @override
  Widget build(BuildContext context) {
    const style = TextStyle(color: AppColors.brownMuted, fontSize: 12);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [Text(left, style: style), Text(right, style: style)],
      ),
    );
  }
}

class _SaveResult {
  const _SaveResult(this.title, this.isPublic);

  final String title;
  final bool isPublic;
}

class _SaveDialog extends StatefulWidget {
  const _SaveDialog({required this.initialTitle});

  final String initialTitle;

  @override
  State<_SaveDialog> createState() => _SaveDialogState();
}

class _SaveDialogState extends State<_SaveDialog> {
  late final TextEditingController _title = TextEditingController(
    text: widget.initialTitle,
  );
  final _formKey = GlobalKey<FormState>();
  bool _isPublic = false;

  @override
  void dispose() {
    _title.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: AppColors.creamLight,
      title: const Text('Simpan ke Galeri'),
      content: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextFormField(
              controller: _title,
              maxLength: 150,
              decoration: customInputDecoration(
                'Judul desain',
                hint: 'Mis. Kawung untuk kemeja',
              ),
              validator: (value) => (value == null || value.trim().isEmpty)
                  ? 'Judul desain tidak boleh kosong.'
                  : null,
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
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Batal'),
        ),
        FilledButton(
          style: FilledButton.styleFrom(backgroundColor: AppColors.button),
          onPressed: () {
            if (!_formKey.currentState!.validate()) return;
            Navigator.of(context).pop(_SaveResult(_title.text.trim(), _isPublic));
          },
          child: const Text('Simpan'),
        ),
      ],
    );
  }
}
