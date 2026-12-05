import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_fonts.dart';
import '../models/story_motif.dart';
import '../utils/story_text.dart';

/// Tombol hati dengan jumlah favorit, setara tombol `.love` di web.
class StoryFavoriteButton extends StatelessWidget {
  const StoryFavoriteButton({
    super.key,
    required this.isFavorited,
    required this.count,
    required this.busy,
    required this.onPressed,
    this.motifName = '',
  });

  final bool isFavorited;
  final int count;
  final bool busy;
  final VoidCallback onPressed;
  final String motifName;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      toggled: isFavorited,
      label: 'Sukai $motifName',
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: busy ? null : onPressed,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 44, minWidth: 44),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  isFavorited ? Icons.favorite : Icons.favorite_border,
                  size: 22,
                  color: isFavorited ? AppColors.danger : AppColors.brownMuted,
                ),
                const SizedBox(width: 4),
                Text(
                  '$count',
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    color: AppColors.brownMuted,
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

/// Gambar motif dengan placeholder "ReBatik Heritage" bila belum ada foto.
class StoryImage extends StatelessWidget {
  const StoryImage({super.key, required this.url});

  final String? url;

  @override
  Widget build(BuildContext context) {
    const placeholder = ColoredBox(
      color: AppColors.cream,
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('✥', style: TextStyle(fontSize: 34, color: AppColors.button)),
            SizedBox(height: 4),
            Text(
              'ReBatik Heritage',
              style: TextStyle(fontSize: 12, color: AppColors.brownMuted),
            ),
          ],
        ),
      ),
    );
    if (url == null) return placeholder;
    return Image.network(
      url!,
      fit: BoxFit.cover,
      width: double.infinity,
      errorBuilder: (context, error, stackTrace) => placeholder,
      loadingBuilder: (context, child, progress) =>
          progress == null ? child : placeholder,
    );
  }
}

/// Kartu satu motif pada daftar Batik Story.
class StoryCard extends StatelessWidget {
  const StoryCard({
    super.key,
    required this.motif,
    required this.number,
    required this.isStaff,
    required this.favoriteBusy,
    required this.onOpen,
    required this.onToggleFavorite,
    required this.onEdit,
    required this.onDelete,
  });

  final StoryMotif motif;

  /// Nomor urut tampilan (1, 2, ...), ditulis dua digit seperti di web.
  final int number;
  final bool isStaff;
  final bool favoriteBusy;
  final VoidCallback onOpen;
  final VoidCallback onToggleFavorite;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final description = motif.description.trim().isEmpty
        ? 'Mengenal keindahan motif batik Nusantara.'
        : truncateWords(motif.description, 22);

    return Card(
      color: AppColors.card,
      elevation: 2,
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: const BorderSide(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AspectRatio(
            aspectRatio: 16 / 10,
            child: Stack(
              fit: StackFit.expand,
              children: [
                StoryImage(url: motif.imageUrl),
                const DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [Color(0x00000000), Color(0x55000000)],
                    ),
                  ),
                ),
                Positioned(
                  top: 10,
                  left: 10,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.navbarStart.withValues(alpha: 0.85),
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      number.toString().padLeft(2, '0'),
                      style: const TextStyle(
                        color: AppColors.navbarGold,
                        fontWeight: FontWeight.bold,
                        fontSize: 12,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(
                      Icons.place_outlined,
                      size: 16,
                      color: AppColors.button,
                    ),
                    const SizedBox(width: 4),
                    Expanded(
                      child: Text(
                        motif.locationLabel.toUpperCase(),
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 11,
                          letterSpacing: 1.2,
                          fontWeight: FontWeight.w700,
                          color: AppColors.brownMuted,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Text(
                        motif.name,
                        style: const TextStyle(
                          fontFamily: AppFonts.garamond,
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: AppColors.brown,
                          height: 1.15,
                        ),
                      ),
                    ),
                    StoryFavoriteButton(
                      isFavorited: motif.isFavorited,
                      count: motif.favoriteCount,
                      busy: favoriteBusy,
                      motifName: motif.name,
                      onPressed: onToggleFavorite,
                    ),
                  ],
                ),
                if (isStaff) ...[
                  const SizedBox(height: 4),
                  Wrap(
                    spacing: 8,
                    children: [
                      OutlinedButton.icon(
                        onPressed: onEdit,
                        icon: const Icon(Icons.edit_outlined, size: 16),
                        label: const Text('Edit'),
                      ),
                      OutlinedButton.icon(
                        style: OutlinedButton.styleFrom(
                          foregroundColor: AppColors.danger,
                        ),
                        onPressed: onDelete,
                        icon: const Icon(Icons.delete_outline, size: 16),
                        label: const Text('Hapus'),
                      ),
                    ],
                  ),
                ],
                const SizedBox(height: 8),
                Text(
                  description,
                  style: const TextStyle(
                    color: AppColors.brownMuted,
                    height: 1.55,
                  ),
                ),
                const SizedBox(height: 14),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    style: FilledButton.styleFrom(
                      backgroundColor: AppColors.brownDark,
                      padding: const EdgeInsets.symmetric(vertical: 13),
                    ),
                    onPressed: onOpen,
                    child: const Text(
                      'Baca Cerita →',
                      style: TextStyle(fontWeight: FontWeight.w700),
                    ),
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
