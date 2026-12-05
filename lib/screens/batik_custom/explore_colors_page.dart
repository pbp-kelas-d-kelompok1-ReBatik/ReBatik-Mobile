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
      useGradientBackground: false,
      backgroundColor: AppColors.homeCreamLight,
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
          return WizardLayout(
            bottom: PrimaryActionButton(
              label: 'Lanjutkan',
              trailingIcon: Icons.arrow_forward,
              expand: true,
              onPressed: _selected == null ? null : _next,
            ),
            children: [
              const WizardHeader(
                step: 3,
                italic: true,
                title: 'Explore My Colors',
                subtitle: 'Pilih palet warna yang paling kamu sukai.',
              ),
              const SizedBox(height: 18),
              if (palettes.isEmpty)
                const SectionCard(
                  child: Text('Belum ada palet warna yang tersedia.'),
                ),
              for (final palette in palettes) ...[
                ChoiceTile(
                  selected: _selected?.id == palette.id,
                  onTap: () => setState(() => _selected = palette),
                  title: palette.name,
                  detail: palette.description,
                  imageWidth: 104,
                  extra: SwatchStrip(colors: palette.colors),
                  image: NetImage(
                    url: palette.imageUrl,
                    radius: 0,
                    icon: Icons.palette_outlined,
                  ),
                ),
                const SizedBox(height: 12),
              ],
            ],
          );
        },
      ),
    );
  }
}
