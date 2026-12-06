import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/widgets/primary_action_button.dart';
import '../../core/widgets/rebatik_scaffold.dart';
import '../marketplace/widgets/async_states.dart';
import 'explore_colors_page.dart';
import 'models/custom_models.dart';
import 'services/batik_custom_service.dart';
import 'widgets/custom_widgets.dart';

/// Langkah 2 dari 3: "What's Your Vibe?" memilih gaya sesuai kategori fashion.
class StyleQuizPage extends StatefulWidget {
  const StyleQuizPage({required this.flow, this.service, super.key});

  final CustomFlow flow;
  final BatikCustomService? service;

  @override
  State<StyleQuizPage> createState() => _StyleQuizPageState();
}

class _StyleQuizPageState extends State<StyleQuizPage> {
  late final BatikCustomService _service =
      widget.service ?? BatikCustomService();
  late Future<List<StyleOption>> _future;
  StyleOption? _selected;

  @override
  void initState() {
    super.initState();
    _future = _load();
  }

  Future<List<StyleOption>> _load() async {
    final styles = await _service.fetchStyles(gender: widget.flow.preference);
    if (widget.flow.preference != 'unisex') return styles;
    // Seperti web: gaya unisex dengan nama sama hanya ditampilkan sekali.
    final seen = <String>{};
    return [
      for (final style in styles)
        if (seen.add(style.name.trim().toLowerCase())) style,
    ];
  }

  void _retry() => setState(() => _future = _load());

  void _next() {
    final style = _selected;
    if (style == null) return;
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => ExploreColorsPage(
          flow: widget.flow.copyWith(style: style),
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
      body: FutureBuilder<List<StyleOption>>(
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
          final styles = snapshot.data ?? const <StyleOption>[];
          return WizardLayout(
            bottom: PrimaryActionButton(
              label: 'Lanjutkan',
              trailingIcon: Icons.arrow_forward,
              expand: true,
              onPressed: _selected == null ? null : _next,
            ),
            children: [
              const WizardHeader(
                step: 2,
                italic: true,
                title: 'What\u2019s Your Vibe?',
                subtitle: 'Pilih gaya yang paling menggambarkan dirimu.',
              ),
              const SizedBox(height: 18),
              if (styles.isEmpty)
                const SectionCard(
                  child: Text(
                    'Belum ada pilihan gaya yang tersedia untuk kategori ini.',
                  ),
                ),
              for (final style in styles) ...[
                ChoiceTile(
                  selected: _selected?.id == style.id,
                  onTap: () => setState(() => _selected = style),
                  title: style.name,
                  detail: style.description,
                  extra: style.detail.isEmpty
                      ? null
                      : Text(
                          style.detail,
                          style: const TextStyle(
                            color: AppColors.brownMuted,
                            fontSize: 12,
                            height: 1.35,
                          ),
                        ),
                  image: NetImage(
                    url: style.imageUrl,
                    radius: 0,
                    icon: Icons.checkroom_outlined,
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
