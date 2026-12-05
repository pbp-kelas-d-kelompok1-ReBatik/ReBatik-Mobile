import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/widgets/rebatik_scaffold.dart';
import 'models/custom_models.dart';
import 'saved_design_form_page.dart';
import 'services/batik_custom_service.dart';
import 'widgets/custom_widgets.dart';
import 'widgets/pattern_preview.dart';

/// Detail desain tersimpan: pratinjau pola, pengaturan, edit, dan hapus.
class SavedDesignDetailPage extends StatefulWidget {
  const SavedDesignDetailPage({required this.design, this.service, super.key});

  final SavedDesign design;
  final BatikCustomService? service;

  @override
  State<SavedDesignDetailPage> createState() => _SavedDesignDetailPageState();
}

class _SavedDesignDetailPageState extends State<SavedDesignDetailPage> {
  late final BatikCustomService _service =
      widget.service ?? BatikCustomService();
  late SavedDesign _design = widget.design;
  bool _busy = false;

  Future<void> _edit() async {
    final updated = await Navigator.of(context).push<SavedDesign>(
      MaterialPageRoute(
        builder: (_) =>
            SavedDesignFormPage(design: _design, service: widget.service),
      ),
    );
    if (updated != null && mounted) setState(() => _design = updated);
  }

  Future<void> _delete() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.creamLight,
        title: const Text('Hapus desain?'),
        content: Text('"${_design.title}" akan dihapus dari galerimu.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Batal'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: AppColors.danger),
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;

    setState(() => _busy = true);
    try {
      await _service.deleteDesign(_design.id);
      if (!mounted) return;
      showCustomSnack(context, 'Desain dihapus.');
      Navigator.of(context).pop();
    } on BatikCustomException catch (e) {
      if (mounted) {
        setState(() => _busy = false);
        showCustomSnack(context, e.message);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final d = _design;
    return ReBatikScaffold(
      title: 'Detail Desain',
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          PatternPreview(
            imageUrl: d.motifImageUrl,
            settings: PatternSettings.fromSaved(d),
          ),
          const SizedBox(height: 16),
          const Text(
            'REBatik',
            style: TextStyle(
              color: AppColors.brownMuted,
              fontSize: 12,
              fontWeight: FontWeight.bold,
              letterSpacing: 1.4,
            ),
          ),
          Text(
            d.title,
            style: const TextStyle(
              color: AppColors.brownDark,
              fontSize: 26,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 12),
          SectionCard(
            child: Column(
              children: [
                InfoRow('Motif', d.motifName),
                InfoRow('Palet warna', d.paletteName.isEmpty ? 'Tidak dipilih' : d.paletteName),
                InfoRow('Susunan', d.layoutLabel),
                InfoRow('Ukuran motif', '${d.scale}%'),
                InfoRow('Rotasi', '${d.rotation}°'),
                InfoRow('Jarak', '${d.gap} px'),
                InfoRow('Warna', d.color),
                InfoRow('Intensitas', '${d.tint}%'),
                InfoRow('Publik', d.isPublic ? 'Ya' : 'Tidak'),
              ],
            ),
          ),
          Row(
            children: [
              Expanded(
                child: FilledButton.icon(
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.button,
                  ),
                  onPressed: _busy ? null : _edit,
                  icon: const Icon(Icons.edit_outlined),
                  label: const Text('Edit'),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.danger,
                  ),
                  onPressed: _busy ? null : _delete,
                  icon: const Icon(Icons.delete_outline),
                  label: const Text('Hapus'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
