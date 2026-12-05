import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';

/// Pencarian, filter asal daerah, urutan nama, dan tombol reset, setara form
/// `.story-search` di web.
class StoryFilterBar extends StatelessWidget {
  const StoryFilterBar({
    super.key,
    required this.controller,
    required this.originLabel,
    required this.sort,
    required this.hasOrigins,
    required this.onQueryChanged,
    required this.onPickOrigin,
    required this.onSortChanged,
    required this.onReset,
  });

  final TextEditingController controller;

  /// Label daerah terpilih, atau 'Semua daerah'.
  final String originLabel;
  final String sort;

  /// Filter daerah disembunyikan bila daftar daerah gagal dimuat.
  final bool hasOrigins;
  final ValueChanged<String> onQueryChanged;
  final VoidCallback onPickOrigin;
  final ValueChanged<String> onSortChanged;
  final VoidCallback onReset;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ValueListenableBuilder<TextEditingValue>(
          valueListenable: controller,
          builder: (context, value, _) => TextField(
            controller: controller,
            textInputAction: TextInputAction.search,
            onChanged: onQueryChanged,
            onSubmitted: onQueryChanged,
            decoration: InputDecoration(
              hintText: 'Cari nama motif, daerah, atau filosofi...',
              prefixIcon: const Icon(Icons.search),
              suffixIcon: value.text.isEmpty
                  ? null
                  : IconButton(
                      tooltip: 'Hapus pencarian',
                      icon: const Icon(Icons.clear),
                      onPressed: () {
                        controller.clear();
                        onQueryChanged('');
                      },
                    ),
              filled: true,
              fillColor: Colors.white,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: const BorderSide(color: AppColors.border),
              ),
            ),
          ),
        ),
        if (hasOrigins) ...[
          const SizedBox(height: 10),
          InkWell(
            borderRadius: BorderRadius.circular(14),
            onTap: onPickOrigin,
            child: InputDecorator(
              decoration: InputDecoration(
                labelText: 'Asal daerah',
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: const BorderSide(color: AppColors.border),
                ),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Text(originLabel, overflow: TextOverflow.ellipsis),
                  ),
                  const Icon(Icons.arrow_drop_down),
                ],
              ),
            ),
          ),
        ],
        const SizedBox(height: 10),
        Wrap(
          spacing: 12,
          runSpacing: 4,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            SegmentedButton<String>(
              showSelectedIcon: false,
              segments: const [
                ButtonSegment(value: 'nama_asc', label: Text('Nama A–Z')),
                ButtonSegment(value: 'nama_desc', label: Text('Nama Z–A')),
              ],
              selected: {sort},
              onSelectionChanged: (selection) => onSortChanged(selection.first),
            ),
            TextButton.icon(
              onPressed: onReset,
              icon: const Icon(Icons.refresh, size: 18),
              label: const Text('Reset'),
            ),
          ],
        ),
      ],
    );
  }
}
