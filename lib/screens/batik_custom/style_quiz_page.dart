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
          return ListView(
            padding: const EdgeInsets.all(20),
            children: [
              const CustomHeader(
                eyebrow: 'LANGKAH 2 DARI 3',
                title: "What's Your Vibe?",
                subtitle: 'Pilih gaya yang paling menggambarkan dirimu.',
              ),
              const SizedBox(height: 20),
              if (styles.isEmpty)
                const SectionCard(
                  child: Text(
                    'Belum ada pilihan gaya yang tersedia untuk kategori ini.',
                  ),
                ),
              for (final style in styles) ...[
                OptionCard(
                  selected: _selected?.id == style.id,
                  onTap: () => setState(() => _selected = style),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      NetImage(
                        url: style.imageUrl,
                        width: 84,
                        height: 104,
                        icon: Icons.checkroom_outlined,
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.only(right: 22),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                style.name,
                                style: const TextStyle(
                                  color: AppColors.brownDark,
                                  fontSize: 19,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                style.description,
                                style: const TextStyle(
                                  color: AppColors.brownDark,
                                ),
                              ),
                              if (style.detail.isNotEmpty) ...[
                                const SizedBox(height: 4),
                                Text(
                                  style.detail,
                                  style: const TextStyle(
                                    color: AppColors.brownMuted,
                                    fontSize: 13,
                                    height: 1.4,
                                  ),
                                ),
                              ],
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
                label: 'Explore my colors',
                trailingIcon: Icons.arrow_forward,
                expand: true,
                onPressed: _selected == null ? null : _next,
              ),
            ],
          );
        },
      ),
    );
  }
}
