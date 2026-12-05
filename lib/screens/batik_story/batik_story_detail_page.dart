import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_fonts.dart';
import '../../core/widgets/rebatik_app_bar.dart';
import '../auth/services/auth_service.dart';
import 'models/story_motif.dart';
import 'services/batik_story_service.dart';
import 'widgets/story_card.dart';
import 'widgets/story_dialogs.dart';

/// Detail cerita satu motif, setara modal "Baca Cerita" di web: foto, daerah,
/// nama, tag, lalu bagian Sejarah, Filosofi, dan Makna.
class BatikStoryDetailPage extends StatefulWidget {
  const BatikStoryDetailPage({
    super.key,
    required this.motif,
    this.service,
    this.onChanged,
  });

  /// Data awal dari daftar, ditampilkan langsung sebelum data terbaru dimuat.
  final StoryMotif motif;
  final BatikStoryService? service;

  /// Dipanggil saat data motif berubah (favorit atau hasil muat ulang) agar
  /// daftar di belakang ikut diperbarui.
  final ValueChanged<StoryMotif>? onChanged;

  @override
  State<BatikStoryDetailPage> createState() => _BatikStoryDetailPageState();
}

class _BatikStoryDetailPageState extends State<BatikStoryDetailPage> {
  late final BatikStoryService _service = widget.service ?? BatikStoryService();
  late StoryMotif _motif = widget.motif;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _refresh();
  }

  /// Memuat data terbaru secara diam-diam; bila gagal, data awal tetap tampil.
  Future<void> _refresh() async {
    try {
      final fresh = await _service.fetchMotif(widget.motif.id);
      if (!mounted) return;
      setState(() => _motif = fresh);
      widget.onChanged?.call(fresh);
    } on BatikStoryException {
      // Data dari daftar sudah cukup untuk ditampilkan.
    }
  }

  Future<void> _toggleFavorite() async {
    if (!AuthSession.isLoggedIn) {
      showLoginRequired(context, 'Masuk dulu untuk menyukai motif batik.');
      return;
    }
    if (_busy) return;
    setState(() => _busy = true);
    try {
      final updated = await _service.toggleFavorite(_motif.id);
      if (!mounted) return;
      setState(() => _motif = updated);
      widget.onChanged?.call(updated);
    } on BatikStoryException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(e.message)));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final motif = _motif;

    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: rebatikAppBar('Cerita Batik'),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Container(
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(
            color: AppColors.card,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: AppColors.border),
            boxShadow: const [
              BoxShadow(
                color: AppColors.cardShadow,
                blurRadius: 12,
                offset: Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AspectRatio(
                aspectRatio: 4 / 3,
                child: StoryImage(url: motif.imageUrl),
              ),
              Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '✥ ${motif.locationLabel}',
                      style: const TextStyle(
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.8,
                        color: AppColors.button,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      motif.name,
                      style: const TextStyle(
                        fontFamily: AppFonts.garamond,
                        fontSize: 34,
                        fontWeight: FontWeight.bold,
                        color: AppColors.brown,
                        height: 1.1,
                      ),
                    ),
                    const SizedBox(height: 12),
                    const Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        _Tag('Filosofi'),
                        _Tag('Warisan'),
                        _Tag('Nusantara'),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Wrap(
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        StoryFavoriteButton(
                          isFavorited: motif.isFavorited,
                          count: motif.favoriteCount,
                          busy: _busy,
                          motifName: motif.name,
                          onPressed: _toggleFavorite,
                        ),
                        const Text(
                          'orang menyukai motif ini',
                          style: TextStyle(
                            fontSize: 12,
                            color: AppColors.brownMuted,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    _Section(title: 'Sejarah', body: motif.description),
                    // Web menampilkan field filosofi di bagian Filosofi dan
                    // Makna karena API hanya punya satu field untuk keduanya.
                    _Section(title: 'Filosofi', body: motif.philosophy),
                    _Section(title: 'Makna', body: motif.philosophy),
                    const SizedBox(height: 8),
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton.icon(
                        style: FilledButton.styleFrom(
                          backgroundColor: AppColors.brownDark,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                        ),
                        onPressed: () => Navigator.of(context).maybePop(),
                        icon: const Icon(Icons.arrow_back),
                        label: const Text('Kembali ke daftar motif'),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Tag extends StatelessWidget {
  const _Tag(this.label);

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
      decoration: BoxDecoration(
        color: AppColors.cream,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        label,
        style: const TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: AppColors.brownDark,
        ),
      ),
    );
  }
}

class _Section extends StatelessWidget {
  const _Section({required this.title, required this.body});

  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontFamily: AppFonts.garamond,
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: AppColors.brownDark,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            body.trim().isEmpty ? 'Belum ada keterangan.' : body,
            style: const TextStyle(
              fontSize: 15,
              height: 1.65,
              color: AppColors.brownMuted,
            ),
          ),
        ],
      ),
    );
  }
}
