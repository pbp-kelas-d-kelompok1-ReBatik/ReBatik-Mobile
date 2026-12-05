import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_fonts.dart';
import '../auth/services/auth_service.dart';
import 'models/story_motif.dart';
import 'services/batik_story_service.dart';
import 'utils/story_text.dart';
import 'widgets/story_app_bar.dart';
import 'widgets/story_card.dart';
import 'widgets/story_dialogs.dart';
import 'widgets/story_ornaments.dart';

/// Detail cerita satu motif, setara modal "Baca Cerita" di web: foto, daerah,
/// nama, tag, kutipan filosofi, lalu tab Sejarah, Filosofi, dan Makna.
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
  int _tab = 0;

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
      _showMessage(e.message);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  /// Menyalin ringkasan cerita ke clipboard agar mudah dibagikan.
  Future<void> _share() async {
    final motif = _motif;
    final buffer = StringBuffer('Batik ${motif.name} · ${motif.locationLabel}');
    if (motif.description.trim().isNotEmpty) {
      buffer.write('\n\n${motif.description.trim()}');
    }
    await Clipboard.setData(ClipboardData(text: buffer.toString()));
    if (!mounted) return;
    _showMessage('Cerita disalin. Tempel untuk membagikannya.');
  }

  @override
  Widget build(BuildContext context) {
    final motif = _motif;
    final quote = firstSentence(motif.philosophy);
    final wordCount = motif.description
        .trim()
        .split(RegExp(r'\s+'))
        .where((word) => word.isNotEmpty)
        .length;
    // Ringkasan hanya tampil bila ada bagian yang dipotong, supaya teks yang
    // sama tidak muncul dua kali berturut-turut.
    final intro = wordCount > 30 ? truncateWords(motif.description, 30) : '';

    return Scaffold(
      backgroundColor: AppColors.storyMahogany,
      appBar: storyAppBar(
        title: 'Cerita Batik',
        actions: [
          IconButton(
            tooltip: motif.isFavorited
                ? 'Batal sukai (${motif.favoriteCount} suka)'
                : 'Sukai (${motif.favoriteCount} suka)',
            onPressed: _busy ? null : _toggleFavorite,
            icon: Icon(
              motif.isFavorited ? Icons.favorite : Icons.favorite_border,
              color: AppColors.storyGold,
              size: 26,
            ),
          ),
          IconButton(
            tooltip: 'Bagikan',
            onPressed: _share,
            icon: const Icon(Icons.share_outlined, size: 24),
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: ClipRRect(
        borderRadius: const BorderRadius.vertical(top: Radius.circular(30)),
        child: DecoratedBox(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [AppColors.storySheetTop, AppColors.storySheetBottom],
            ),
          ),
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                ClipPath(
                  clipper: _WaveClipper(),
                  child: SizedBox(
                    height: 190,
                    child: StoryImage(url: motif.imageUrl),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _TitleBlock(motif: motif),
                      if (quote.isNotEmpty) ...[
                        const SizedBox(height: 16),
                        _QuoteBox(text: quote),
                      ],
                      if (intro.isNotEmpty) ...[
                        const SizedBox(height: 14),
                        Text(
                          intro,
                          style: const TextStyle(
                            fontSize: 16,
                            height: 1.4,
                            color: AppColors.storyBody,
                          ),
                        ),
                      ],
                      const SizedBox(height: 16),
                      _TabBar(
                        selected: _tab,
                        onSelected: (index) => setState(() => _tab = index),
                      ),
                      const SizedBox(height: 16),
                      _TabContent(motif: motif, tab: _tab),
                      const SizedBox(height: 16),
                      const Center(child: StoryDivider(lineWidth: 80)),
                      const SizedBox(height: 14),
                      _BackButton(
                        onPressed: () => Navigator.of(context).maybePop(),
                      ),
                      const SizedBox(height: 16),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Tepi bawah bergelombang pada foto header.
class _WaveClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    final w = size.width;
    final h = size.height;
    return Path()
      ..moveTo(0, 0)
      ..lineTo(0, h - 26)
      ..quadraticBezierTo(w * 0.24, h + 6, w * 0.5, h - 20)
      ..quadraticBezierTo(w * 0.78, h - 48, w, h - 22)
      ..lineTo(w, 0)
      ..close();
  }

  @override
  bool shouldReclip(covariant CustomClipper<Path> oldClipper) => false;
}

class _TitleBlock extends StatelessWidget {
  const _TitleBlock({required this.motif});

  final StoryMotif motif;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          // Siluet candi digambar lebih dulu agar teks tetap di atasnya.
          const Positioned(
            right: -12,
            top: -4,
            child: TempleSilhouette(width: 180),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.location_on,
                    size: 18,
                    color: AppColors.storyGoldDeep,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    motif.locationLabel,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: AppColors.storyGoldDeep,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Text(
                motif.name,
                style: const TextStyle(
                  fontFamily: AppFonts.garamond,
                  fontSize: 38,
                  fontWeight: FontWeight.bold,
                  color: AppColors.storyInk,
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
            ],
          ),
        ],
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
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
      decoration: BoxDecoration(
        color: const Color(0xFFFBDDA8),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        label,
        style: const TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w600,
          color: AppColors.storyMahogany,
        ),
      ),
    );
  }
}

class _QuoteBox extends StatelessWidget {
  const _QuoteBox({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFFFFF6E8),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.storyGold, width: 1.2),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(19),
        child: Stack(
          children: [
            const Positioned(
              right: 0,
              bottom: 0,
              child: StoryOrnament(
                alignment: Alignment.bottomRight,
                width: 64,
                height: 40,
                opacity: 0.6,
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(
                    Icons.format_quote,
                    size: 36,
                    color: AppColors.storyGoldDeep,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.only(top: 4),
                      child: Text(
                        text,
                        style: const TextStyle(
                          fontSize: 18,
                          height: 1.3,
                          fontWeight: FontWeight.bold,
                          color: AppColors.storyInk,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

const _tabs = [
  (Icons.menu_book_outlined, 'Sejarah'),
  (Icons.eco_outlined, 'Filosofi'),
  (Icons.auto_awesome_outlined, 'Makna'),
];

class _TabBar extends StatelessWidget {
  const _TabBar({required this.selected, required this.onSelected});

  final int selected;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(5),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF6E8),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: AppColors.storyCardBorder),
        boxShadow: const [
          BoxShadow(
            color: Color(0x1F6B2B14),
            blurRadius: 8,
            offset: Offset(0, 3),
          ),
        ],
      ),
      child: Row(
        children: [
          for (var i = 0; i < _tabs.length; i++)
            Expanded(
              child: _TabButton(
                icon: _tabs[i].$1,
                label: _tabs[i].$2,
                selected: i == selected,
                onTap: () => onSelected(i),
              ),
            ),
        ],
      ),
    );
  }
}

class _TabButton extends StatelessWidget {
  const _TabButton({
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = selected ? const Color(0xFFFFF4E2) : AppColors.storyMahogany;
    return Semantics(
      button: true,
      selected: selected,
      child: Material(
        color: selected ? AppColors.storyMahogany : Colors.transparent,
        borderRadius: BorderRadius.circular(999),
        child: InkWell(
          borderRadius: BorderRadius.circular(999),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 12),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(icon, size: 19, color: color),
                const SizedBox(width: 6),
                Flexible(
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: color,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _TabContent extends StatelessWidget {
  const _TabContent({required this.motif, required this.tab});

  final StoryMotif motif;
  final int tab;

  @override
  Widget build(BuildContext context) {
    final title = _tabs[tab].$2;
    // API hanya punya dua field: deskripsi untuk Sejarah, filosofi untuk
    // Filosofi dan Makna (sama seperti di web).
    final body = tab == 0 ? motif.description : motif.philosophy;
    final reduceMotion = MediaQuery.disableAnimationsOf(context);

    return AnimatedSwitcher(
      duration: reduceMotion ? Duration.zero : const Duration(milliseconds: 220),
      child: Row(
        key: ValueKey(tab),
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: 9,
            child: AspectRatio(
              aspectRatio: 1,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(22),
                  border: Border.all(
                    color: AppColors.storyGoldLight,
                    width: 1.5,
                  ),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(20.5),
                  child: StoryImage(url: motif.imageUrl),
                ),
              ),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            flex: 13,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontFamily: AppFonts.garamond,
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    color: AppColors.storyInk,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  body.trim().isEmpty ? 'Belum ada keterangan.' : body,
                  style: const TextStyle(
                    fontSize: 16,
                    height: 1.4,
                    color: AppColors.storyBody,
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

class _BackButton extends StatelessWidget {
  const _BackButton({required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: Ink(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(999),
          gradient: const LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              AppColors.storyMahoganyLight,
              AppColors.storyMahoganyDark,
            ],
          ),
          boxShadow: const [
            BoxShadow(
              color: Color(0x4D000000),
              blurRadius: 10,
              offset: Offset(0, 5),
            ),
          ],
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(999),
          onTap: onPressed,
          child: const Padding(
            padding: EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 16,
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.arrow_back,
                  size: 20,
                  color: Color(0xFFFFF4E2),
                ),
                SizedBox(width: 12),
                Flexible(
                  child: Text(
                    'Kembali ke daftar motif',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFFFFF4E2),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
