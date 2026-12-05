import 'dart:async';

import 'package:flutter/material.dart';
import 'package:rebatik_mobile/core/constants/app_assets.dart';
import 'package:rebatik_mobile/core/theme/app_colors.dart';
import 'package:rebatik_mobile/core/theme/app_fonts.dart';
import 'package:rebatik_mobile/core/widgets/rebatik_app_bar.dart';
import 'package:rebatik_mobile/screens/auth/services/auth_service.dart';
import 'package:rebatik_mobile/screens/batik_custom/batik_custom_page.dart';
import 'package:rebatik_mobile/screens/batik_story/batik_story_detail_page.dart';
import 'package:rebatik_mobile/screens/batik_story/batik_story_form_page.dart';
import 'package:rebatik_mobile/screens/batik_story/models/story_motif.dart';
import 'package:rebatik_mobile/screens/batik_story/services/batik_story_service.dart';
import 'package:rebatik_mobile/screens/batik_story/widgets/story_card.dart';
import 'package:rebatik_mobile/screens/batik_story/widgets/story_dialogs.dart';
import 'package:rebatik_mobile/screens/batik_story/widgets/story_feature_cards.dart';
import 'package:rebatik_mobile/screens/batik_story/widgets/story_filter_bar.dart';
import 'package:rebatik_mobile/screens/batik_story/widgets/story_hero.dart';
import 'package:rebatik_mobile/screens/marketplace/screens/product_list_page.dart';
import 'package:rebatik_mobile/screens/marketplace/widgets/async_states.dart';
import 'package:rebatik_mobile/widgets/left_drawer.dart';

/// Halaman Batik Story, mengikuti `batik_story.html` di web: hero, pintasan,
/// pencarian + filter daerah + urutan (semuanya lewat API), kartu cerita,
/// favorit, dan pengelolaan motif untuk staff.
class BatikStoryPage extends StatefulWidget {
  const BatikStoryPage({super.key, this.service, this.animateHero = true});

  /// Bisa diganti saat testing.
  final BatikStoryService? service;

  /// Mematikan animasi mengetik pada hero (dipakai oleh test).
  final bool animateHero;

  @override
  State<BatikStoryPage> createState() => _BatikStoryPageState();
}

class _BatikStoryPageState extends State<BatikStoryPage> {
  late final BatikStoryService _service = widget.service ?? BatikStoryService();
  final _searchController = TextEditingController();
  final _collectionKey = GlobalKey();

  Timer? _debounce;
  int _requestId = 0;

  List<StoryMotif> _motifs = const [];
  List<StoryOrigin> _origins = const [];
  bool _loading = true;
  String? _error;
  String _origin = '';
  String _sort = 'nama_asc';
  String _appliedQuery = '';
  final Set<String> _busyFavorites = {};

  @override
  void initState() {
    super.initState();
    _load();
    _loadOrigins();
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    final requestId = ++_requestId;
    setState(() {
      _loading = true;
      _error = null;
    });
    final query = _searchController.text.trim();
    try {
      final motifs = await _service.fetchMotifs(
        query: query,
        origin: _origin,
        sort: _sort,
      );
      // Abaikan jawaban lama bila pengguna sudah mengetik lagi.
      if (!mounted || requestId != _requestId) return;
      setState(() {
        _motifs = motifs;
        _appliedQuery = query;
        _loading = false;
      });
    } on BatikStoryException catch (e) {
      if (!mounted || requestId != _requestId) return;
      setState(() {
        _error = e.message;
        _loading = false;
      });
    }
  }

  Future<void> _loadOrigins() async {
    try {
      final origins = await _service.fetchOrigins();
      if (mounted) setState(() => _origins = origins);
    } on BatikStoryException {
      // Filter daerah disembunyikan sampai daftar daerah berhasil dimuat.
    }
  }

  Future<void> _refresh() async {
    await Future.wait([_load(), if (_origins.isEmpty) _loadOrigins()]);
  }

  void _onQueryChanged(String _) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 300), _load);
  }

  Future<void> _pickOrigin() async {
    final picked = await showOriginPicker(
      context,
      origins: _origins,
      selected: _origin,
      includeAll: true,
    );
    if (picked == null || picked == _origin) return;
    _origin = picked;
    _load();
  }

  void _onSortChanged(String sort) {
    if (sort == _sort) return;
    _sort = sort;
    _load();
  }

  void _reset() {
    _debounce?.cancel();
    _searchController.clear();
    _origin = '';
    _sort = 'nama_asc';
    _load();
  }

  bool get _hasActiveFilter =>
      _appliedQuery.isNotEmpty || _origin.isNotEmpty;

  void _replace(StoryMotif updated) {
    if (!mounted) return;
    setState(() {
      _motifs = [
        for (final motif in _motifs) motif.id == updated.id ? updated : motif,
      ];
    });
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  void _scrollToCollection() {
    final target = _collectionKey.currentContext;
    if (target == null) return;
    Scrollable.ensureVisible(
      target,
      duration: MediaQuery.disableAnimationsOf(context)
          ? Duration.zero
          : const Duration(milliseconds: 400),
      curve: Curves.easeInOut,
    );
  }

  Future<void> _toggleFavorite(StoryMotif motif) async {
    if (!AuthSession.isLoggedIn) {
      showLoginRequired(context, 'Masuk dulu untuk menyukai motif batik.');
      return;
    }
    if (_busyFavorites.contains(motif.id)) return;
    setState(() => _busyFavorites.add(motif.id));
    try {
      final updated = await _service.toggleFavorite(motif.id);
      _replace(updated);
    } on BatikStoryException catch (e) {
      if (mounted) _showMessage(e.message);
    } finally {
      if (mounted) setState(() => _busyFavorites.remove(motif.id));
    }
  }

  void _openDetail(StoryMotif motif) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => BatikStoryDetailPage(
          motif: motif,
          service: _service,
          onChanged: _replace,
        ),
      ),
    );
  }

  Future<void> _openForm({StoryMotif? motif}) async {
    final saved = await Navigator.of(context).push<bool>(
      MaterialPageRoute<bool>(
        builder: (_) => BatikStoryFormPage(
          motif: motif,
          origins: _origins,
          service: _service,
        ),
      ),
    );
    if (saved != true || !mounted) return;
    _showMessage(
      motif == null
          ? 'Motif batik berhasil ditambahkan!'
          : 'Cerita batik berhasil diperbarui!',
    );
    _load();
  }

  Future<void> _delete(StoryMotif motif) async {
    final confirmed = await confirmDeleteMotif(context, motif.name);
    if (!confirmed || !mounted) return;
    try {
      await _service.deleteMotif(motif.id);
      if (!mounted) return;
      setState(() {
        _motifs = _motifs.where((item) => item.id != motif.id).toList();
      });
      _showMessage('Cerita batik berhasil dihapus!');
    } on BatikStoryException catch (e) {
      if (mounted) _showMessage(e.message);
    }
  }

  String get _originLabel {
    if (_origin.isEmpty) return 'Semua daerah';
    return StoryOrigin.labelOf(_origins, _origin) ?? _origin;
  }

  String get _statusText {
    final buffer = StringBuffer('Menampilkan ${_motifs.length} cerita');
    if (_appliedQuery.isNotEmpty) {
      buffer.write(' untuk kata kunci “$_appliedQuery”');
    }
    if (_origin.isNotEmpty) buffer.write(' dari $_originLabel');
    buffer.write('.');
    return buffer.toString();
  }

  @override
  Widget build(BuildContext context) {
    final isStaff = AuthSession.current?.isStaff ?? false;

    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: rebatikAppBar('Batik Story'),
      drawer: const LeftDrawer(),
      body: RefreshIndicator(
        onRefresh: _refresh,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
          children: [
            StoryHero(
              animate: widget.animateHero,
              onExplore: _scrollToCollection,
            ),
            const SizedBox(height: 16),
            StoryFeatureCards(
              onExplore: _scrollToCollection,
              onCustom: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => const BatikCustomPage(),
                ),
              ),
              onMarketplace: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => const ProductListPage(),
                ),
              ),
            ),
            const SizedBox(height: 28),
            const _SectionHeading(),
            const SizedBox(height: 20),
            Row(
              key: _collectionKey,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'KOLEKSI CERITA',
                        style: TextStyle(
                          fontSize: 11,
                          letterSpacing: 1.6,
                          fontWeight: FontWeight.w700,
                          color: AppColors.brownMuted,
                        ),
                      ),
                      SizedBox(height: 2),
                      Text(
                        'Temukan keindahan di setiap motif.',
                        style: TextStyle(color: AppColors.brownMuted),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.cream,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    '${_motifs.length} Cerita',
                    style: const TextStyle(
                      fontWeight: FontWeight.w700,
                      color: AppColors.brownDark,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            StoryFilterBar(
              controller: _searchController,
              originLabel: _originLabel,
              sort: _sort,
              hasOrigins: _origins.isNotEmpty,
              onQueryChanged: _onQueryChanged,
              onPickOrigin: _pickOrigin,
              onSortChanged: _onSortChanged,
              onReset: _reset,
            ),
            const SizedBox(height: 12),
            if (_loading && _motifs.isNotEmpty)
              const Padding(
                padding: EdgeInsets.only(bottom: 8),
                child: LinearProgressIndicator(minHeight: 3),
              ),
            if (!_loading && _error == null)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Text(
                  _statusText,
                  style: const TextStyle(
                    fontSize: 13,
                    color: AppColors.brownMuted,
                  ),
                ),
              ),
            ..._buildStories(isStaff),
            if (isStaff) ...[
              const SizedBox(height: 16),
              _AddMotifCard(onAdd: () => _openForm()),
            ],
          ],
        ),
      ),
    );
  }

  List<Widget> _buildStories(bool isStaff) {
    if (_loading && _motifs.isEmpty) {
      return const [
        Padding(
          padding: EdgeInsets.symmetric(vertical: 48),
          child: Center(child: CircularProgressIndicator()),
        ),
      ];
    }
    if (_error != null && _motifs.isEmpty) {
      return [ErrorRetry(message: _error!, onRetry: _load)];
    }
    if (_error != null) {
      // Daftar lama tetap tampil; beri tahu pembaruan gagal.
      return [
        Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: Text(
            'Gagal memperbarui: $_error',
            style: const TextStyle(color: AppColors.danger),
          ),
        ),
        ..._cards(isStaff),
      ];
    }
    if (_motifs.isEmpty) {
      return [
        _EmptyStories(
          searching: _hasActiveFilter,
          onReset: _reset,
        ),
      ];
    }
    return _cards(isStaff);
  }

  List<Widget> _cards(bool isStaff) {
    return [
      for (var index = 0; index < _motifs.length; index++)
        Padding(
          padding: const EdgeInsets.only(bottom: 16),
          child: StoryCard(
            motif: _motifs[index],
            number: index + 1,
            isStaff: isStaff,
            favoriteBusy: _busyFavorites.contains(_motifs[index].id),
            onOpen: () => _openDetail(_motifs[index]),
            onToggleFavorite: () => _toggleFavorite(_motifs[index]),
            onEdit: () => _openForm(motif: _motifs[index]),
            onDelete: () => _delete(_motifs[index]),
          ),
        ),
    ];
  }
}

class _SectionHeading extends StatelessWidget {
  const _SectionHeading();

  @override
  Widget build(BuildContext context) {
    return const Column(
      children: [
        Text(
          'JEJAK BUDAYA NUSANTARA',
          style: TextStyle(
            fontSize: 11,
            letterSpacing: 1.8,
            fontWeight: FontWeight.w700,
            color: AppColors.brownMuted,
          ),
        ),
        SizedBox(height: 6),
        Text.rich(
          TextSpan(
            children: [
              TextSpan(text: 'Discover Batik '),
              TextSpan(
                text: 'Stories',
                style: TextStyle(color: AppColors.button),
              ),
            ],
          ),
          textAlign: TextAlign.center,
          style: TextStyle(
            fontFamily: AppFonts.garamond,
            fontSize: 32,
            fontWeight: FontWeight.bold,
            color: AppColors.brown,
          ),
        ),
        SizedBox(height: 6),
        Text(
          '✥',
          style: TextStyle(fontSize: 20, color: AppColors.gold),
        ),
        SizedBox(height: 6),
        Text(
          'Setiap goresan memiliki makna, setiap motif menyimpan warisan. '
          'Kenali cerita yang menjadikan batik lebih dari sekadar kain.',
          textAlign: TextAlign.center,
          style: TextStyle(color: AppColors.brownMuted, height: 1.55),
        ),
      ],
    );
  }
}

class _EmptyStories extends StatelessWidget {
  const _EmptyStories({required this.searching, required this.onReset});

  final bool searching;
  final VoidCallback onReset;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 24),
      child: Column(
        children: [
          Image.asset(AppAssets.cryingMascot, height: 120),
          const SizedBox(height: 12),
          Text(
            searching ? 'Motif tidak ditemukan' : 'Cerita Batik Segera Hadir',
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontFamily: AppFonts.garamond,
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: AppColors.brown,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            searching
                ? 'Coba kata kunci lain atau reset filter.'
                : 'Koleksi cerita batik Nusantara sedang dipersiapkan.',
            textAlign: TextAlign.center,
            style: const TextStyle(color: AppColors.brownMuted),
          ),
          if (searching) ...[
            const SizedBox(height: 12),
            OutlinedButton(onPressed: onReset, child: const Text('Reset')),
          ],
        ],
      ),
    );
  }
}

/// Kartu "Tambahkan Motif Batik" yang hanya muncul untuk staff.
class _AddMotifCard extends StatelessWidget {
  const _AddMotifCard({required this.onAdd});

  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          Image.asset(AppAssets.happyMascot, width: 72),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Tambahkan Motif Batik',
                  style: TextStyle(
                    fontFamily: AppFonts.garamond,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: AppColors.brown,
                  ),
                ),
                const SizedBox(height: 4),
                const Text(
                  'Punya motif batik baru? Bagikan cerita dan filosofi batik '
                  'Nusantara.',
                  style: TextStyle(
                    fontSize: 13,
                    height: 1.45,
                    color: AppColors.brownMuted,
                  ),
                ),
                const SizedBox(height: 10),
                FilledButton(
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.button,
                  ),
                  onPressed: onAdd,
                  child: const Text('Tambah →'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
