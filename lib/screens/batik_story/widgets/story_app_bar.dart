import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_fonts.dart';
import 'story_ornaments.dart';

/// App bar cokelat mahoni dengan ornamen emas di kanan atas, dipakai oleh
/// halaman daftar dan detail Batik Story.
///
/// Tombol menu (drawer) atau kembali ditentukan otomatis oleh [Scaffold].
AppBar storyAppBar({
  required String title,
  bool showFlowerMark = false,
  List<Widget>? actions,
}) {
  return AppBar(
    backgroundColor: AppColors.storyMahogany,
    foregroundColor: AppColors.navbarCream,
    elevation: 0,
    scrolledUnderElevation: 0,
    systemOverlayStyle: SystemUiOverlayStyle.light,
    titleSpacing: showFlowerMark ? 4 : 0,
    flexibleSpace: const Align(
      alignment: Alignment.topRight,
      child: StoryOrnament(
        alignment: Alignment.topRight,
        width: 150,
        height: 70,
        opacity: 0.75,
      ),
    ),
    title: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (showFlowerMark) ...[
          const StoryFlowerMark(size: 36),
          const SizedBox(width: 10),
        ],
        Flexible(
          child: Text(
            title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontFamily: AppFonts.garamond,
              fontSize: 26,
              fontWeight: FontWeight.w600,
              color: Color(0xFFFFF4E2),
            ),
          ),
        ),
      ],
    ),
    actions: actions,
  );
}

/// Lonceng notifikasi dengan lencana jumlah, sesuai mockup.
class StoryBellButton extends StatelessWidget {
  const StoryBellButton({super.key, required this.count, required this.onPressed});

  final int count;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      tooltip: count > 0 ? 'Notifikasi ($count baru)' : 'Notifikasi',
      onPressed: onPressed,
      icon: Badge(
        isLabelVisible: count > 0,
        label: Text('$count'),
        backgroundColor: AppColors.storyBadge,
        textColor: Colors.white,
        child: const Icon(Icons.notifications_none, size: 30),
      ),
    );
  }
}
