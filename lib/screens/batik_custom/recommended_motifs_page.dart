import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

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

  static const _favoritesKey = 'custom_favorite_motifs';
  Set<int> _favorites = {};

  @override
  void initState() {
    super.initState();
    _loadFavorites();
  }

  Future<void> _loadFavorites() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final ids = prefs.getStringList(_favoritesKey) ?? const <String>[];
      if (!mounted) return;
      setState(() => _favorites = ids.map(int.tryParse).whereType<int>().toSet());
    } catch (_) {
      // Favorit hanya kenyamanan; tanpa penyimpanan halaman tetap berfungsi.
    }
  }

  Future<void> _toggleFavorite(int id) async {
    setState(() {
      _favorites = {..._favorites};
      if (!_favorites.add(id)) _favorites.remove(id);
    });
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setStringList(_favoritesKey, [
        for (final f in _favorites) '$f',
      ]);
    } catch (_) {}
  }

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
                width: 260,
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
      useGradientBackground: false,
      backgroundColor: AppColors.homeCreamLight,
      body: Stack(
        children: [
          FutureBuilder<List<RecommendedMotif>>(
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
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 28),
                children: [
                  const Padding(
                    padding: EdgeInsets.only(right: 70),
                    child: Text(
                      'YOUR PERSONAL BATIK GUIDE',
                      style: TextStyle(
                        color: AppColors.brownMuted,
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 1.3,
                      ),
                    ),
                  ),
                  const SizedBox(height: 6),
                  const Padding(
                    padding: EdgeInsets.only(right: 60),
                    child: Text(
                      'Recommended Batik Motifs',
                      style: TextStyle(
                        color: AppColors.homeBrownDark,
                        fontFamily: AppFonts.garamond,
                        fontSize: 36,
                        fontWeight: FontWeight.bold,
                        height: 1.05,
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  const Text(
                    'Temukan motif batik yang sesuai dengan gaya dan warna favoritmu.',
                    style: TextStyle(
                      color: AppColors.brownDark,
                      fontSize: 15,
                      height: 1.4,
                    ),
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
                    _MotifCard(
                      motif: motif,
                      favorite: _favorites.contains(motif.id),
                      onFavorite: () => _toggleFavorite(motif.id),
                      onChoose: () => _choose(motif),
                    ),
                    const SizedBox(height: 18),
                  ],
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}

/// Kartu motif: gambar lebar, lalu panel krem yang menimpa tepi bawah gambar.
class _MotifCard extends StatelessWidget {
  const _MotifCard({
    required this.motif,
    required this.favorite,
    required this.onFavorite,
    required this.onChoose,
  });

  final RecommendedMotif motif;
  final bool favorite;
  final VoidCallback onFavorite;
  final VoidCallback onChoose;

  static const double _imageHeight = 190;
  static const double _overlap = 34;

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Positioned(
          top: 0,
          left: 0,
          right: 0,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(18),
            child: NetImage(
              url: motif.imageUrl,
              height: _imageHeight,
              radius: 0,
              icon: Icons.texture,
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.only(top: _imageHeight - _overlap),
          child: Container(
            padding: const EdgeInsets.fromLTRB(14, 12, 14, 14),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [AppColors.homeCreamLight, Color(0xFFFCEBD3)],
              ),
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: AppColors.border),
              boxShadow: const [
                BoxShadow(
                  color: AppColors.cardShadow,
                  blurRadius: 10,
                  offset: Offset(0, 4),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Wrap(
                        spacing: 6,
                        runSpacing: 4,
                        children: [
                          for (final p in motif.preferences) GoldTag(p),
                        ],
                      ),
                    ),
                    InkResponse(
                      onTap: onFavorite,
                      radius: 20,
                      child: Semantics(
                        button: true,
                        label: favorite
                            ? 'Hapus dari favorit'
                            : 'Tambah ke favorit',
                        child: Icon(
                          favorite ? Icons.favorite : Icons.favorite_border,
                          color: favorite
                              ? AppColors.danger
                              : AppColors.homeBrownDark,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  motif.name,
                  style: const TextStyle(
                    color: AppColors.homeBrownDark,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    height: 1.2,
                  ),
                ),
                if (motif.description.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Text(
                    motif.description,
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: AppColors.brownDark,
                      fontSize: 13.5,
                      height: 1.35,
                    ),
                  ),
                ],
                const SizedBox(height: 12),
                Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 210),
                    child: PrimaryActionButton(
                      label: 'Pilih Motif',
                      trailingIcon: Icons.arrow_forward,
                      expand: true,
                      onPressed: onChoose,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}