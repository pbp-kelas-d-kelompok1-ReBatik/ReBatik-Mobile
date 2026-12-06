import 'dart:async';

import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/widgets/rebatik_scaffold.dart';
import '../marketplace/widgets/async_states.dart';
import 'models/custom_models.dart';
import 'saved_design_detail_page.dart';
import 'services/batik_custom_service.dart';
import 'widgets/custom_widgets.dart';

/// Galeri desain batik milik pengguna, dengan pencarian dan filter susunan.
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
  Timer? _debounce;
  String _layout = '';
  late Future<List<SavedDesign>> _future = _load();

  Future<List<SavedDesign>> _load() =>
      _service.fetchDesigns(query: _search.text, layout: _layout);

  void _reload() => setState(() => _future = _load());

  void _onSearchChanged(String _) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 400), _reload);
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _search.dispose();
    super.dispose();
  }

  Future<void> _open(SavedDesign design) async {
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => SavedDesignDetailPage(
          design: design,
          service: widget.service,
        ),
      ),
    );
    if (mounted) _reload();
  }

  @override
  Widget build(BuildContext context) {
    return ReBatikScaffold(
      title: 'Desain Tersimpan',
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: Column(
              children: [
                TextField(
                  controller: _search,
                  onChanged: _onSearchChanged,
                  textInputAction: TextInputAction.search,
                  decoration: customInputDecoration(
                    'Cari desain',
                    hint: 'Judul, motif, atau palet',
                  ).copyWith(prefixIcon: const Icon(Icons.search)),
                ),
                const SizedBox(height: 10),
                DropdownButtonFormField<String>(
                  initialValue: _layout,
                  decoration: customInputDecoration('Susunan'),
                  items: [
                    const DropdownMenuItem(value: '', child: Text('Semua')),
                    for (final e in kLayouts.entries)
                      DropdownMenuItem(value: e.key, child: Text(e.value)),
                  ],
                  onChanged: (v) {
                    _layout = v ?? '';
                    _reload();
                  },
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
                final designs = snapshot.data ?? const <SavedDesign>[];
                if (designs.isEmpty) {
                  return const EmptyState(
                    icon: Icons.collections_bookmark_outlined,
                    message:
                        'Belum ada desain tersimpan.\nBuka Custom Studio lalu pilih Save to Gallery.',
                  );
                }
                return RefreshIndicator(
                  onRefresh: () async {
                    _reload();
                    await _future;
                  },
                  child: ListView.separated(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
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
                    color: AppColors.brownDark,
                    fontSize: 17,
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
                  style: const TextStyle(color: AppColors.brownMuted),
                ),
                const SizedBox(height: 6),
                Wrap(
                  spacing: 6,
                  children: [
                    Pill(design.layoutLabel),
                    if (design.isPublic) const Pill('Publik'),
                  ],
                ),
              ],
            ),
          ),
          const Icon(Icons.chevron_right, color: AppColors.brownMuted),
        ],
      ),
    );
  }
}
