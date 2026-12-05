import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import 'story_ornaments.dart';

/// Panel cokelat berisi pencarian, filter asal daerah, dan urutan A–Z / Z–A,
/// setara form `.story-search` di web.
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

  /// Dipanggil tombol filter emas untuk mengosongkan semua pencarian.
  final VoidCallback onReset;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(26),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            AppColors.storyMahoganyLight,
            AppColors.storyMahogany,
            AppColors.storyMahoganyDark,
          ],
          stops: [0, 0.45, 1],
        ),
        boxShadow: const [
          BoxShadow(
            color: Color(0x4D3F1A0D),
            blurRadius: 14,
            offset: Offset(0, 8),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(26),
        child: Stack(
          children: [
            const Positioned(
              left: 0,
              top: 0,
              child: StoryOrnament(
                alignment: Alignment.topLeft,
                width: 84,
                height: 56,
                opacity: 0.85,
              ),
            ),
            const Positioned(
              right: 0,
              bottom: 0,
              child: StoryOrnament(
                alignment: Alignment.bottomRight,
                width: 84,
                height: 64,
                opacity: 0.85,
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 18, 16, 14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(child: _SearchField(
                        controller: controller,
                        onChanged: onQueryChanged,
                      )),
                      const SizedBox(width: 10),
                      _FilterButton(onPressed: onReset),
                    ],
                  ),
                  const SizedBox(height: 12),
                  _Options(
                    originLabel: originLabel,
                    sort: sort,
                    hasOrigins: hasOrigins,
                    onPickOrigin: onPickOrigin,
                    onSortChanged: onSortChanged,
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

class _SearchField extends StatelessWidget {
  const _SearchField({required this.controller, required this.onChanged});

  final TextEditingController controller;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    const none = InputBorder.none;
    return Container(
      height: 48,
      decoration: BoxDecoration(
        color: const Color(0xFFFFF3E3),
        borderRadius: BorderRadius.circular(999),
        boxShadow: const [
          BoxShadow(
            color: Color(0x33000000),
            blurRadius: 6,
            offset: Offset(0, 3),
          ),
        ],
      ),
      child: ValueListenableBuilder<TextEditingValue>(
        valueListenable: controller,
        builder: (context, value, _) => TextField(
          controller: controller,
          textInputAction: TextInputAction.search,
          onChanged: onChanged,
          onSubmitted: onChanged,
          cursorColor: AppColors.storyMahogany,
          style: const TextStyle(fontSize: 15, color: AppColors.storyInk),
          decoration: InputDecoration(
            hintText: 'Cari motif, daerah, atau filosofi batik...',
            hintStyle: const TextStyle(
              fontSize: 14,
              color: AppColors.storyBody,
            ),
            prefixIcon: const Icon(
              Icons.search,
              size: 26,
              color: AppColors.storyMahogany,
            ),
            suffixIcon: value.text.isEmpty
                ? null
                : IconButton(
                    tooltip: 'Hapus pencarian',
                    icon: const Icon(
                      Icons.clear,
                      size: 20,
                      color: AppColors.storyMahogany,
                    ),
                    onPressed: () {
                      controller.clear();
                      onChanged('');
                    },
                  ),
            filled: false,
            isDense: true,
            contentPadding: const EdgeInsets.symmetric(vertical: 14),
            border: none,
            enabledBorder: none,
            focusedBorder: none,
            disabledBorder: none,
            errorBorder: none,
            focusedErrorBorder: none,
          ),
        ),
      ),
    );
  }
}

class _FilterButton extends StatelessWidget {
  const _FilterButton({required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: 'Reset pencarian',
      child: Material(
        color: Colors.transparent,
        child: Ink(
          width: 50,
          height: 50,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            gradient: const LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Color(0xFFFFD27A), Color(0xFFF0A93A)],
            ),
            boxShadow: const [
              BoxShadow(
                color: Color(0x4D000000),
                blurRadius: 6,
                offset: Offset(0, 3),
              ),
            ],
          ),
          child: InkWell(
            borderRadius: BorderRadius.circular(16),
            onTap: onPressed,
            child: const Icon(
              Icons.tune,
              size: 26,
              color: AppColors.storyMahoganyDark,
            ),
          ),
        ),
      ),
    );
  }
}

class _Options extends StatelessWidget {
  const _Options({
    required this.originLabel,
    required this.sort,
    required this.hasOrigins,
    required this.onPickOrigin,
    required this.onSortChanged,
  });

  final String originLabel;
  final String sort;
  final bool hasOrigins;
  final VoidCallback onPickOrigin;
  final ValueChanged<String> onSortChanged;

  static const _label = TextStyle(
    fontSize: 12.5,
    color: Color(0xFFFFE9CC),
    fontWeight: FontWeight.w500,
  );

  @override
  Widget build(BuildContext context) {
    // Satu baris seperti mockup. FittedBox mengecilkan baris pada layar
    // sempit sehingga tidak ada teks yang terpotong.
    return FittedBox(
      fit: BoxFit.scaleDown,
      alignment: Alignment.centerLeft,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (hasOrigins) ...[
            const Text('Asal Daerah:', style: _label),
            const SizedBox(width: 6),
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 150),
              child: _OriginPill(label: originLabel, onTap: onPickOrigin),
            ),
            const SizedBox(width: 8),
            Container(
              width: 1,
              height: 30,
              color: AppColors.storyGold.withValues(alpha: 0.7),
            ),
            const SizedBox(width: 8),
          ],
          const Text('Urutkan:', style: _label),
          const SizedBox(width: 6),
          _SortToggle(sort: sort, onChanged: onSortChanged),
        ],
      ),
    );
  }
}

class _OriginPill extends StatelessWidget {
  const _OriginPill({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: 'Asal daerah: $label',
      child: Material(
        color: AppColors.storyGold,
        borderRadius: BorderRadius.circular(999),
        child: InkWell(
          borderRadius: BorderRadius.circular(999),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(9, 7, 6, 7),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.location_on,
                  size: 16,
                  color: AppColors.storyMahogany,
                ),
                const SizedBox(width: 3),
                Flexible(
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: AppColors.storyInk,
                    ),
                  ),
                ),
                const Icon(
                  Icons.keyboard_arrow_down,
                  size: 18,
                  color: AppColors.storyInk,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _SortToggle extends StatelessWidget {
  const _SortToggle({required this.sort, required this.onChanged});

  final String sort;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: AppColors.storyGold.withValues(alpha: 0.8)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _Segment(
            label: 'A–Z',
            selected: sort == 'nama_asc',
            onTap: () => onChanged('nama_asc'),
          ),
          _Segment(
            label: 'Z–A',
            selected: sort == 'nama_desc',
            onTap: () => onChanged('nama_desc'),
          ),
        ],
      ),
    );
  }
}

class _Segment extends StatelessWidget {
  const _Segment({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: selected,
      child: Material(
        color: selected ? AppColors.storyGold : Colors.transparent,
        borderRadius: BorderRadius.circular(999),
        child: InkWell(
          borderRadius: BorderRadius.circular(999),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 7),
            child: Text(
              label,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: selected
                    ? AppColors.storyInk
                    : const Color(0xFFFFE9CC),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
