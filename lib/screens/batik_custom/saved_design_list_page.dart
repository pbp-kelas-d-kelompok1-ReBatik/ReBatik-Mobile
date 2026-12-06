import 'package:flutter/material.dart';

import '../../core/constants/app_assets.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_fonts.dart';
import '../../core/widgets/rebatik_scaffold.dart';
import '../marketplace/widgets/async_states.dart';
import 'models/custom_models.dart';
import 'saved_design_detail_page.dart';
import 'services/batik_custom_service.dart';
import 'widgets/custom_decor.dart';
import 'widgets/custom_widgets.dart';

// Galeri desain user + cari & filter.
class SavedDesignListPage extends StatefulWidget {
  const SavedDesignListPage({this.service, super.key});

  final BatikCustomService? service;

  @override
  State<SavedDesignListPage> createState() => _SavedDesignListPageState();
}

class _SavedDesignListPageState extends State<SavedDesignListPage> {
  late final BatikCustomService _service =
      widget.service ?? BatikCustomService();
  final _search = TextEditingController();
  String _layout = '';
  late Future<List<SavedDesign>> _future = _load();

  // Semua desain diambil sekali, cari & filter di app.
  Future<List<SavedDesign>> _load() => _service.fetchDesigns();

  void _reload() => setState(() => _future = _load());

  bool get _filtering => _search.text.trim().isNotEmpty || _layout.isNotEmpty;

  List<SavedDesign> _filter(List<SavedDesign> all) {
    final q = _search.text.trim().toLowerCase();
    return [
      for (final d in all)
        if ((_layout.isEmpty || d.layout == _layout) &&
            (q.isEmpty ||
                [
                  d.title,
                  d.motifName,
                  d.paletteName,
                  d.layoutLabel,
                ].any((field) => field.toLowerCase().contains(q))))
          d,
    ];
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  Future<void> _open(SavedDesign design) async {
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) =>
            SavedDesignDetailPage(design: design, service: widget.service),
      ),
    );
    if (mounted) _reload();
  }

  @override
  Widget build(BuildContext context) {
    return ReBatikScaffold(
      title: 'Desain Tersimpan',
      useGradientBackground: false,
      backgroundColor: AppColors.homeCreamLight,
      body: OrnamentBackdrop(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
              child: Column(
                children: [
                  _PillBox(
                    child: TextField(
                      controller: _search,
                      onChanged: (_) => setState(() {}),
                      textInputAction: TextInputAction.search,
                      style: const TextStyle(color: AppColors.brownDark),
                      decoration: const InputDecoration(
                        hintText: 'Cari desain...',
                        hintStyle: TextStyle(color: AppColors.brownMuted),
                        prefixIcon: Icon(
                          Icons.search,
                          color: AppColors.homeBrownDark,
                        ),
                        border: InputBorder.none,
                        contentPadding: EdgeInsets.symmetric(vertical: 14),
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  _PillBox(
                    child: DropdownButtonHideUnderline(
                      child: DropdownButton<String>(
                        value: _layout,
                        isExpanded: true,
                        borderRadius: BorderRadius.circular(16),
                        dropdownColor: AppColors.creamLight,
                        icon: const Icon(
                          Icons.keyboard_arrow_down,
                          color: AppColors.homeBrownDark,
                        ),
                        padding: const EdgeInsets.symmetric(horizontal: 14),
                        selectedItemBuilder: (context) => [
                          for (final label in ['Semua', ...kLayouts.values])
                            Row(
                              children: [
                                const Icon(
                                  Icons.filter_alt_outlined,
                                  color: AppColors.homeBrownDark,
                                ),
                                const SizedBox(width: 12),
                                Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Text(
                                      'Susunan',
                                      style: TextStyle(
                                        color: AppColors.brownMuted,
                                        fontSize: 11,
                                      ),
                                    ),
                                    Text(
                                      label,
                                      style: const TextStyle(
                                        color: AppColors.homeBrownDark,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                        ],
                        items: [
                          const DropdownMenuItem(
                            value: '',
                            child: Text('Semua'),
                          ),
                          for (final e in kLayouts.entries)
                            DropdownMenuItem(
                              value: e.key,
                              child: Text(e.value),
                            ),
                        ],
                        onChanged: (v) => setState(() => _layout = v ?? ''),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: FutureBuilder<List<SavedDesign>>(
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
                      onRetry: _reload,
                    );
                  }
                  final all = snapshot.data ?? const <SavedDesign>[];
                  final designs = _filter(all);
                  if (designs.isEmpty && all.isNotEmpty && _filtering) {
                    return const _NoResults();
                  }
                  if (designs.isEmpty) {
                    return const EmptyState(
                      icon: Icons.collections_bookmark_outlined,
                      message: 'Belum ada desain tersimpan.\nBuka Custom Studio lalu pilih Save to Gallery.',
                    );
                  }
                  return RefreshIndicator(
                    onRefresh: () async {
                      _reload();
                      await _future;
                    },
                    child: ListView.separated(
                      padding: const EdgeInsets.fromLTRB(
                        16,
                        8,
                        16,
                        OrnamentBackdrop.bottomPadding,
                      ),
                      itemCount: designs.length,
                      separatorBuilder: (context, index) =>
                          const SizedBox(height: 12),
                      itemBuilder: (context, index) {
                        final design = designs[index];
                        return _DesignTile(
                          design: design,
                          onTap: () => _open(design),
                        );
                      },
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// Tampilan kalau hasil cari kosong.
class _NoResults extends StatelessWidget {
  const _NoResults();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Image.asset(
              AppAssets.cryingMascot,
              height: 150,
              errorBuilder: (context, error, stackTrace) =>
                  const Icon(Icons.search_off, size: 64),
            ),
            const SizedBox(height: 12),
            const Text(
              'Desain tidak ditemukan',
              style: TextStyle(
                color: AppColors.homeBrownDark,
                fontFamily: AppFonts.garamond,
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 4),
            const Text(
              'Coba kata kunci atau susunan lain.',
              textAlign: TextAlign.center,
              style: TextStyle(color: AppColors.brownMuted),
            ),
          ],
        ),
      ),
    );
  }
}

class _PillBox extends StatelessWidget {
  const _PillBox({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: AppColors.border),
        boxShadow: const [
          BoxShadow(
            color: AppColors.cardShadow,
            blurRadius: 6,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: child,
    );
  }
}

class _DesignTile extends StatelessWidget {
  const _DesignTile({required this.design, required this.onTap});

  final SavedDesign design;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return OptionCard(
      selected: false,
      onTap: onTap,
      child: Row(
        children: [
          NetImage(
            url: design.motifImageUrl,
            width: 76,
            height: 76,
            radius: 10,
            icon: Icons.texture,
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  design.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: AppColors.homeBrownDark,
                    fontFamily: AppFonts.garamond,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  [
                    design.motifName,
                    if (design.paletteName.isNotEmpty) design.paletteName,
                  ].join(' · '),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: AppColors.brownMuted,
                    fontSize: 13,
                  ),
                ),
                const SizedBox(height: 6),
                Wrap(
                  spacing: 6,
                  runSpacing: 4,
                  children: [
                    Pill(design.layoutLabel),
                    Pill(design.isPublic ? 'Publik' : 'Privat'),
                  ],
                ),
              ],
            ),
          ),
          const Icon(Icons.chevron_right, color: AppColors.homeBrownDark),
        ],
      ),
    );
  }
}
