import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/widgets/primary_action_button.dart';
import '../../core/widgets/rebatik_scaffold.dart';
import '../marketplace/widgets/async_states.dart';
import 'models/custom_models.dart';
import 'recommended_motifs_page.dart';
import 'services/batik_custom_service.dart';
import 'widgets/custom_widgets.dart';

/// Langkah 3 dari 3: "Explore My Colors" memilih palet warna.
class ExploreColorsPage extends StatefulWidget {
  const ExploreColorsPage({required this.flow, this.service, super.key});

  final CustomFlow flow;
  final BatikCustomService? service;

  @override
  State<ExploreColorsPage> createState() => _ExploreColorsPageState();
}

class _ExploreColorsPageState extends State<ExploreColorsPage> {
  late final BatikCustomService _service =
      widget.service ?? BatikCustomService();
  late Future<List<ColorPaletteOption>> _future = _service.fetchPalettes();
  ColorPaletteOption? _selected;

  void _retry() => setState(() => _future = _service.fetchPalettes());

  void _next() {
    final palette = _selected;
    if (palette == null) return;
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => RecommendedMotifsPage(
          flow: widget.flow.copyWith(palette: palette),
          service: widget.service,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ReBatikScaffold(
      title: 'Batik Custom',
      body: FutureBuilder<List<ColorPaletteOption>>(
        future: _future,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const Center(
              child: CircularProgressIndicator(color: AppColors.button),
            );
          }
          if (snapshot.hasError) {
            return ErrorRetry(
              message: snapshot.error.toString(),
              onRetry: _retry,
            );
          }
          final palettes = snapshot.data ?? const <ColorPaletteOption>[];
          return ListView(
            padding: const EdgeInsets.all(20),
            children: [
              const CustomHeader(
                eyebrow: 'LANGKAH 3 DARI 3',
                title: 'Explore My Colors',
                subtitle: 'Pilih palet warna yang paling kamu sukai.',
              ),
              const SizedBox(height: 20),
              if (palettes.isEmpty)
                const SectionCard(
                  child: Text('Belum ada palet warna yang tersedia.'),
                ),
              for (final palette in palettes) ...[
                OptionCard(
                  selected: _selected?.id == palette.id,
                  onTap: () => setState(() => _selected = palette),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      NetImage(
                        url: palette.imageUrl,
                        width: 84,
                        height: 84,
                        icon: Icons.palette_outlined,
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.only(right: 22),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                palette.name,
                                style: const TextStyle(
                                  color: AppColors.brownDark,
                                  fontSize: 19,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              if (palette.description.isNotEmpty) ...[
                                const SizedBox(height: 4),
                                Text(
                                  palette.description,
                                  style: const TextStyle(
                                    color: AppColors.brownMuted,
                                    fontSize: 13,
                                    height: 1.4,
                                  ),
                                ),
                              ],
                              const SizedBox(height: 8),
                              SwatchStrip(colors: palette.colors),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
              ],
              const SizedBox(height: 8),
              PrimaryActionButton(
                label: 'Lanjutkan',
                trailingIcon: Icons.arrow_forward,
                expand: true,
                onPressed: _selected == null ? null : _next,
              ),
              const SizedBox(height: 8),
              TextButton.icon(
                onPressed: () => Navigator.of(context).maybePop(),
                icon: const Icon(Icons.arrow_back, size: 18),
                label: const Text('Kembali'),
              ),
            ],
          );
        },
      ),
    );
  }
}
