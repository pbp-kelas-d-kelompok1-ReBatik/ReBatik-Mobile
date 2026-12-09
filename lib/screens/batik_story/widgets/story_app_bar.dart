import 'package:flutter/material.dart';
import 'package:rebatik_mobile/core/widgets/rebatik_app_bar.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/rebatik_home_app_bar.dart';

// App bar halaman detail Batik Story: sama dengan navbar halaman lain
// (logo + judul + keranjang & lonceng), aksi tambahan diletakkan sebelum ikon.
PreferredSizeWidget storyAppBar({
  required String title,
  List<Widget>? actions,
}) {
  return RebatikHomeAppBar(subtitle: title, actions: actions ?? const []);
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
        child: const Icon(
          Icons.notifications_none,
          size: kRebatikActionIconSize,
        ),
      ),
    );
  }
}
