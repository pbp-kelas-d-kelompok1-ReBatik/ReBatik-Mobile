import 'package:flutter/material.dart';

import '../../../core/constants/app_assets.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_fonts.dart';
import '../models/story_motif.dart';

/// Dialog konfirmasi hapus, setara modal "Hapus Motif Batik?" di web.
Future<bool> confirmDeleteMotif(BuildContext context, String name) async {
  final result = await showDialog<bool>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      backgroundColor: AppColors.creamLight,
      title: const Text(
        'Hapus Motif Batik?',
        style: TextStyle(
          fontFamily: AppFonts.garamond,
          fontWeight: FontWeight.bold,
          color: AppColors.brown,
        ),
      ),
      content: Text.rich(
        TextSpan(
          children: [
            const TextSpan(text: 'Apakah Anda yakin ingin menghapus '),
            TextSpan(
              text: name,
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            const TextSpan(text: '? Tindakan ini tidak bisa dibatalkan.'),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(dialogContext).pop(false),
          child: const Text('Batal'),
        ),
        FilledButton(
          style: FilledButton.styleFrom(backgroundColor: AppColors.danger),
          onPressed: () => Navigator.of(dialogContext).pop(true),
          child: const Text('Ya, Hapus'),
        ),
      ],
    ),
  );
  return result ?? false;
}

/// Dialog "Yakin Ingin Membatalkan?" dengan maskot menangis, setara modal
/// pembatalan pada form tambah/edit motif di web. True bila isian dibuang.
Future<bool> confirmDiscardForm(BuildContext context) async {
  final result = await showDialog<bool>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      backgroundColor: AppColors.creamLight,
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Image.asset(AppAssets.cryingMascot, height: 110),
            const SizedBox(height: 12),
            const Text(
              'REBATIK · BATIK STORY',
              style: TextStyle(
                fontSize: 11,
                letterSpacing: 1.4,
                fontWeight: FontWeight.w700,
                color: AppColors.brownMuted,
              ),
            ),
            const SizedBox(height: 6),
            const Text(
              'Yakin Ingin Membatalkan?',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: AppFonts.garamond,
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: AppColors.brown,
              ),
            ),
            const SizedBox(height: 10),
            const Text(
              'Data motif batik yang sedang Anda isi belum disimpan. Jika '
              'Anda membatalkan, seluruh isian yang sudah dimasukkan akan '
              'hilang dan tidak dapat dikembalikan.',
              textAlign: TextAlign.center,
              style: TextStyle(color: AppColors.brownMuted, height: 1.5),
            ),
          ],
        ),
      ),
      actionsAlignment: MainAxisAlignment.spaceBetween,
      actions: [
        TextButton(
          onPressed: () => Navigator.of(dialogContext).pop(false),
          child: const Text('Lanjut Mengisi'),
        ),
        FilledButton(
          style: FilledButton.styleFrom(backgroundColor: AppColors.danger),
          onPressed: () => Navigator.of(dialogContext).pop(true),
          child: const Text('Ya, Batalkan'),
        ),
      ],
    ),
  );
  return result ?? false;
}

/// Pengganti redirect ke halaman login di web saat tamu menekan favorit.
void showLoginRequired(BuildContext context, String message) {
  final messenger = ScaffoldMessenger.of(context);
  final navigator = Navigator.of(context);
  messenger
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        content: Text(message),
        action: SnackBarAction(
          label: 'Masuk',
          onPressed: () => navigator.pushNamed('/login'),
        ),
      ),
    );
}

/// Bottom sheet pemilih asal daerah dengan kolom cari.
///
/// Mengembalikan kode daerah, string kosong untuk "Semua daerah" (hanya bila
/// [includeAll]), atau null bila sheet ditutup tanpa memilih.
Future<String?> showOriginPicker(
  BuildContext context, {
  required List<StoryOrigin> origins,
  String? selected,
  bool includeAll = false,
}) {
  return showModalBottomSheet<String>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    backgroundColor: AppColors.creamLight,
    builder: (sheetContext) => _OriginSheet(
      origins: origins,
      selected: selected,
      includeAll: includeAll,
    ),
  );
}

class _OriginSheet extends StatefulWidget {
  const _OriginSheet({
    required this.origins,
    required this.selected,
    required this.includeAll,
  });

  final List<StoryOrigin> origins;
  final String? selected;
  final bool includeAll;

  @override
  State<_OriginSheet> createState() => _OriginSheetState();
}

class _OriginSheetState extends State<_OriginSheet> {
  String _filter = '';

  @override
  Widget build(BuildContext context) {
    final needle = _filter.trim().toLowerCase();
    final visible = widget.origins
        .where((origin) => origin.label.toLowerCase().contains(needle))
        .toList();
    final showAll = widget.includeAll && needle.isEmpty;

    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SizedBox(
        height: MediaQuery.sizeOf(context).height * 0.7,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
              child: TextField(
                autofocus: false,
                decoration: InputDecoration(
                  hintText: 'Cari daerah',
                  prefixIcon: const Icon(Icons.search),
                  filled: true,
                  fillColor: Colors.white,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                onChanged: (value) => setState(() => _filter = value),
              ),
            ),
            Expanded(
              child: ListView(
                children: [
                  if (showAll)
                    ListTile(
                      title: const Text('Semua daerah'),
                      trailing: (widget.selected ?? '').isEmpty
                          ? const Icon(Icons.check, color: AppColors.button)
                          : null,
                      onTap: () => Navigator.of(context).pop(''),
                    ),
                  for (final origin in visible)
                    ListTile(
                      title: Text(origin.label),
                      trailing: origin.value == widget.selected
                          ? const Icon(Icons.check, color: AppColors.button)
                          : null,
                      onTap: () => Navigator.of(context).pop(origin.value),
                    ),
                  if (visible.isEmpty && !showAll)
                    const Padding(
                      padding: EdgeInsets.all(24),
                      child: Center(child: Text('Daerah tidak ditemukan.')),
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
