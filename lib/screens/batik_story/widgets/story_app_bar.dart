import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/rebatik_app_bar.dart';

// App bar cokelat buat halaman daftar & detail.
AppBar storyAppBar({
  required String title,
  bool showFlowerMark = false,
  bool showMenu = false,
  List<Widget>? actions,
}) {
  return rebatikAppBar(
    title,
    showMenu: showMenu,
    showLogo: showFlowerMark,
    titleSpacing: showFlowerMark ? 8 : 0,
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
