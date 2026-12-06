import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_fonts.dart';
import '../../core/widgets/rebatik_scaffold.dart';
import 'models/custom_models.dart';
import 'saved_design_form_page.dart';
import 'services/batik_custom_service.dart';
import 'widgets/custom_decor.dart';
import 'widgets/custom_widgets.dart';
import 'widgets/design_share_card.dart';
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

  void _share() {
    final d = _design;
    showDesignShareDialog(
      context,
      motifName: d.motifName,
      imageUrl: d.motifImageUrl,
      settings: PatternSettings.fromSaved(d),
      paletteName: d.paletteName,
      swatches: [d.color],
    );
  }

  @override
  Widget build(BuildContext context) {
    final d = _design;
    return ReBatikScaffold(
      title: 'Detail Desain',
      useGradientBackground: false,
      backgroundColor: AppColors.homeCreamLight,
      body: OrnamentBackdrop(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(
            16,
            16,
            16,
            OrnamentBackdrop.bottomPadding,
          ),
          children: [
            PatternPreviewFrame(
              imageUrl: d.motifImageUrl,
              settings: PatternSettings.fromSaved(d),
            ),
            const SizedBox(height: 14),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        d.title,
                        style: const TextStyle(
                          color: AppColors.homeBrownDark,
                          fontFamily: AppFonts.garamond,
                          fontSize: 28,
                          fontWeight: FontWeight.bold,
                          height: 1.1,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        runSpacing: 6,
                        children: [
                          Pill(d.layoutLabel),
                          Pill(d.isPublic ? 'Publik' : 'Privat'),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 10),
                _RoundIconButton(
                  icon: Icons.share_outlined,
                  tooltip: 'Bagikan kartu desain',
                  onTap: _share,
                ),
              ],
            ),
            const SizedBox(height: 14),
            SectionCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Row(
                    children: [
                      Icon(
                        Icons.inventory_2_outlined,
                        color: AppColors.homeBrownDark,
                      ),
                      SizedBox(width: 8),
                      Text(
                        'Detail Desain',
                        style: TextStyle(
                          color: AppColors.homeBrownDark,
                          fontFamily: AppFonts.garamond,
                          fontSize: 19,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  InfoRow('Motif', d.motifName, colon: true),
                  InfoRow(
                    'Palet Warna',
                    d.paletteName.isEmpty ? 'Tidak dipilih' : d.paletteName,
                    colon: true,
                  ),
                  InfoRow('Susunan', d.layoutLabel, colon: true),
                  InfoRow('Ukuran Motif', '${d.scale}%', colon: true),
                  InfoRow('Rotasi', '${d.rotation}°', colon: true),
                  InfoRow('Jarak', '${d.gap} px', colon: true),
                  InfoRow(
                    'Warna',
                    d.color,
                    colon: true,
                    trailing: Container(
                      width: 14,
                      height: 14,
                      decoration: BoxDecoration(
                        color: parseHexColor(d.color),
                        shape: BoxShape.circle,
                      ),
                    ),
                  ),
                  InfoRow('Intensitas', '${d.tint}%', colon: true),
                ],
              ),
            ),
            Row(
              children: [
                Expanded(
                  child: FilledButton.icon(
                    style: FilledButton.styleFrom(
                      backgroundColor: AppColors.homeBrownDark,
                      shape: const StadiumBorder(),
                      padding: const EdgeInsets.symmetric(vertical: 14),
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
                      backgroundColor: const Color(0xFFFCEDEA),
                      side: const BorderSide(color: AppColors.danger),
                      shape: const StadiumBorder(),
                      padding: const EdgeInsets.symmetric(vertical: 14),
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
      ),
    );
  }
}

class _RoundIconButton extends StatelessWidget {
  const _RoundIconButton({
    required this.icon,
    required this.tooltip,
    required this.onTap,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: Material(
        color: Colors.white,
        shape: const CircleBorder(side: BorderSide(color: AppColors.border)),
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(10),
            child: Icon(icon, size: 20, color: AppColors.homeBrownDark),
          ),
        ),
      ),
    );
  }
}
