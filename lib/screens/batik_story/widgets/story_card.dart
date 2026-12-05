import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_fonts.dart';
import '../models/story_motif.dart';
import '../utils/story_text.dart';
import 'story_ornaments.dart';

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
            padding: const EdgeInsets.symmetric(horizontal: 6),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  isFavorited ? Icons.favorite : Icons.favorite_border,
                  size: 24,
                  color: isFavorited
                      ? AppColors.danger
                      : AppColors.storyMahoganyDark,
                ),
                const SizedBox(width: 4),
                Text(
                  '$count',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: AppColors.storyInk,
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

/// Gambar motif. Bila belum ada foto (atau gagal dimuat), yang tampil adalah
/// pola Kawung bergaya batik.
class StoryImage extends StatelessWidget {
  const StoryImage({super.key, required this.url});

  final String? url;

  @override
  Widget build(BuildContext context) {
    const placeholder = KawungPattern();
    if (url == null) return placeholder;
    return Image.network(
      url!,
      fit: BoxFit.cover,
      width: double.infinity,
      height: double.infinity,
      errorBuilder: (context, error, stackTrace) => placeholder,
      loadingBuilder: (context, child, progress) =>
          progress == null ? child : placeholder,
    );
  }
}

/// Kartu satu motif pada daftar Batik Story: foto di kiri, teks di kanan.
class StoryCard extends StatelessWidget {
  const StoryCard({
    super.key,
    required this.motif,
    required this.isStaff,
    required this.favoriteBusy,
    required this.onOpen,
    required this.onToggleFavorite,
    required this.onEdit,
    required this.onDelete,
  });

  final StoryMotif motif;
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

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.storyCard,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColors.storyCardBorder),
        boxShadow: const [
          BoxShadow(
            color: Color(0x246B2B14),
            blurRadius: 14,
            offset: Offset(0, 6),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: 10,
            child: AspectRatio(
              aspectRatio: 1,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: AppColors.storyGoldLight,
                    width: 1.5,
                  ),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(14.5),
                  child: StoryImage(url: motif.imageUrl),
                ),
              ),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            flex: 12,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(
                      Icons.location_on,
                      size: 16,
                      color: AppColors.storyGoldDeep,
                    ),
                    const SizedBox(width: 3),
                    Expanded(
                      child: Text(
                        motif.locationLabel,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w600,
                          color: AppColors.storyGoldDeep,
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
                Text(
                  motif.name,
                  style: const TextStyle(
                    fontFamily: AppFonts.garamond,
                    fontSize: 23,
                    fontWeight: FontWeight.bold,
                    color: AppColors.storyInk,
                    height: 1.15,
                  ),
                ),
                if (isStaff) ...[
                  const SizedBox(height: 6),
                  Wrap(
                    spacing: 6,
                    runSpacing: 4,
                    children: [
                      _StaffButton(
                        icon: Icons.edit_outlined,
                        label: 'Edit',
                        onPressed: onEdit,
                      ),
                      _StaffButton(
                        icon: Icons.delete_outline,
                        label: 'Hapus',
                        color: AppColors.danger,
                        onPressed: onDelete,
                      ),
                    ],
                  ),
                ],
                const SizedBox(height: 6),
                Text(
                  description,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 14.5,
                    height: 1.3,
                    color: AppColors.storyBody,
                  ),
                ),
                const SizedBox(height: 12),
                _ReadButton(onPressed: onOpen),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _StaffButton extends StatelessWidget {
  const _StaffButton({
    required this.icon,
    required this.label,
    required this.onPressed,
    this.color = AppColors.storyMahogany,
  });

  final IconData icon;
  final String label;
  final VoidCallback onPressed;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return OutlinedButton.icon(
      style: OutlinedButton.styleFrom(
        foregroundColor: color,
        side: BorderSide(color: color.withValues(alpha: 0.5)),
        visualDensity: VisualDensity.compact,
        padding: const EdgeInsets.symmetric(horizontal: 10),
        minimumSize: const Size(0, 32),
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
      ),
      onPressed: onPressed,
      icon: Icon(icon, size: 15),
      label: Text(label, style: const TextStyle(fontSize: 12.5)),
    );
  }
}

class _ReadButton extends StatelessWidget {
  const _ReadButton({required this.onPressed});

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
            colors: [AppColors.storyMahoganyLight, AppColors.storyMahoganyDark],
          ),
          boxShadow: const [
            BoxShadow(
              color: Color(0x44000000),
              blurRadius: 6,
              offset: Offset(0, 3),
            ),
          ],
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(999),
          onTap: onPressed,
          child: const Padding(
            padding: EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Flexible(
                  child: Text(
                    'Baca Cerita',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 15.5,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFFFFF4E2),
                    ),
                  ),
                ),
                SizedBox(width: 8),
                Icon(Icons.arrow_forward, size: 17, color: Color(0xFFFFF4E2)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
