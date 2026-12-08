import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_fonts.dart';
import '../../../core/widgets/rebatik_app_bar.dart';
import '../../../core/widgets/rebatik_logo_badge.dart';
import 'story_ornaments.dart';

// App bar cokelat buat halaman daftar & detail.
AppBar storyAppBar({
  required String title,
  bool showFlowerMark = false,
  bool showMenu = false,
  List<Widget>? actions,
}) {
  return AppBar(
    leading: showMenu ? const ReBatikDrawerButton() : null,
    toolbarHeight: kRebatikToolbarHeight,
    backgroundColor: AppColors.storyMahogany,
    foregroundColor: AppColors.navbarCream,
    elevation: 0,
    scrolledUnderElevation: 0,
    systemOverlayStyle: SystemUiOverlayStyle.light,
    titleSpacing: showFlowerMark ? 8 : 0,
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
          const RebatikLogoBadge(),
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
              color: AppColors.navbarCream,
            ),
          ),
        ),
      ],
    ),
    actions: actions,
  );
}

// Lonceng notifikasi + jumlahnya.
class StoryBellButton extends StatelessWidget {
  const StoryBellButton({
    super.key,
    required this.count,
    required this.onPressed,
  });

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
