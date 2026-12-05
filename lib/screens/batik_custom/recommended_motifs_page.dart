import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_fonts.dart';
import '../../core/widgets/primary_action_button.dart';
import '../../core/widgets/rebatik_scaffold.dart';
import '../marketplace/widgets/async_states.dart';
import 'custom_studio_page.dart';
import 'models/custom_models.dart';
import 'services/batik_custom_service.dart';
import 'widgets/custom_widgets.dart';

/// Daftar motif yang cocok dengan kategori, gaya, dan palet pilihan.
class RecommendedMotifsPage extends StatefulWidget {
  const RecommendedMotifsPage({required this.flow, this.service, super.key});

  final CustomFlow flow;
  final BatikCustomService? service;

  @override
  State<RecommendedMotifsPage> createState() => _RecommendedMotifsPageState();
}

class _RecommendedMotifsPageState extends State<RecommendedMotifsPage> {
  late final BatikCustomService _service =
      widget.service ?? BatikCustomService();
  late Future<List<RecommendedMotif>> _future = _load();

  Future<List<RecommendedMotif>> _load() => _service.fetchMotifs(
    styleId: widget.flow.style?.id,
    paletteId: widget.flow.palette?.id,
    preference: widget.flow.preference,
  );

  void _retry() => setState(() => _future = _load());

  Future<void> _choose(RecommendedMotif motif) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.creamLight,
        title: const Text(
          'Apakah Anda yakin untuk memilih desain ini?',
          style: TextStyle(
            color: AppColors.brownDark,
            fontFamily: AppFonts.garamond,
            fontWeight: FontWeight.bold,
          ),
        ),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              NetImage(
                url: motif.imageUrl,
                height: 160,
                width: double.infinity,
                icon: Icons.texture,
              ),
              const SizedBox(height: 12),
              Text(
                motif.name,
                style: const TextStyle(
                  color: AppColors.brownDark,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              if (motif.description.isNotEmpty) ...[
                const SizedBox(height: 4),
                Text(
                  motif.description,
                  style: const TextStyle(color: AppColors.brownMuted),
                ),
              ],
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Batal'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: AppColors.button),
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Ya, Pilih Motif →'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => CustomStudioPage(
          flow: widget.flow,
          motif: motif,
          service: widget.service,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ReBatikScaffold(
      title: 'Batik Custom',
      body: FutureBuilder<List<RecommendedMotif>>(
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
          final motifs = snapshot.data ?? const <RecommendedMotif>[];
          return ListView(
            padding: const EdgeInsets.all(20),
            children: [
              const CustomHeader(
                eyebrow: 'YOUR PERSONAL BATIK GUIDE',
                title: 'Recommended Batik Motifs',
                subtitle:
                    'Temukan motif batik yang sesuai dengan gaya dan warna favoritmu.',
              ),
              const SizedBox(height: 20),
              if (motifs.isEmpty)
                const SectionCard(
                  title: 'Belum ada rekomendasi motif',
                  child: Text(
                    'Coba pilih gaya dan warna lainnya untuk melihat motif yang tersedia.',
                  ),
                ),
              for (final motif in motifs) ...[
                _MotifCard(motif: motif, onChoose: () => _choose(motif)),
                const SizedBox(height: 14),
              ],
            ],
          );
        },
      ),
    );
  }
}

class _MotifCard extends StatelessWidget {
  const _MotifCard({required this.motif, required this.onChoose});

  final RecommendedMotif motif;
  final VoidCallback onChoose;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
        boxShadow: const [
          BoxShadow(
            color: AppColors.cardShadow,
            blurRadius: 8,
            offset: Offset(0, 3),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          NetImage(
            url: motif.imageUrl,
            height: 190,
            radius: 0,
            icon: Icons.texture,
          ),
          Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (motif.preferences.isNotEmpty)
                  Wrap(
                    spacing: 6,
                    children: [for (final p in motif.preferences) Pill(p)],
                  ),
                const SizedBox(height: 8),
                Text(
                  motif.name,
                  style: const TextStyle(
                    color: AppColors.brownDark,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                if (motif.description.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Text(
                    motif.description,
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: AppColors.brownMuted,
                      height: 1.4,
                    ),
                  ),
                ],
                const SizedBox(height: 12),
                PrimaryActionButton(
                  label: 'Pilih Motif',
                  trailingIcon: Icons.arrow_forward,
                  expand: true,
                  onPressed: onChoose,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
