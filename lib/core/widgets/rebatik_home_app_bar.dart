import 'package:flutter/material.dart';

import '../../screens/auth/services/auth_service.dart';
import '../../widgets/left_drawer.dart';
import '../theme/app_colors.dart';
import '../theme/app_fonts.dart';
import '../../screens/batik_story/widgets/story_dialogs.dart'
    show showLoginRequired;
import '../../screens/marketplace/screens/cart_page.dart';
import '../../screens/notifications/notifications_page.dart';
import 'rebatik_app_bar.dart';
import 'rebatik_logo_badge.dart';

const Color _cream = AppColors.navbarCream;
const Color _badgeRed = AppColors.unreadBadge;

// App bar utama ReBatik: hamburger (atau panah kembali bila halaman tidak
// punya drawer), logo bulat berbingkai emas, tulisan "ReBatik" italic dengan
// [subtitle] nama halaman, lalu ikon keranjang dan lonceng berbadge.
//
// Tamu tetap melihat kedua ikon; menekannya memunculkan ajakan masuk.
class RebatikHomeAppBar extends StatelessWidget implements PreferredSizeWidget {
  const RebatikHomeAppBar({
    this.subtitle,
    this.showBrand = true,
    this.actions = const [],
    this.onCartTap,
    this.onBellTap,
    this.onGuestBellTap,
    super.key,
  });

  // Nama halaman, tampil kecil di bawah tulisan "ReBatik".
  final String? subtitle;

  // false: tulisan "ReBatik" disembunyikan, hanya [subtitle] yang tampil
  // sebagai judul halaman.
  final bool showBrand;

  // Aksi tambahan khusus halaman, ditaruh sebelum keranjang dan lonceng.
  final List<Widget> actions;

  // Menimpa aksi bawaan keranjang / lonceng (mis. membuka pengaturan notifikasi).
  final VoidCallback? onCartTap;
  final VoidCallback? onBellTap;

  // Aksi khusus lonceng sebelum pengguna masuk, jika halaman menyediakannya.
  final VoidCallback? onGuestBellTap;

  @override
  Size get preferredSize => const Size.fromHeight(kRebatikToolbarHeight);

  void _open(
    BuildContext context,
    String title,
    VoidCallback? override,
    String guestMessage, {
    VoidCallback? onGuestTap,
  }) {
    if (!AuthSession.isLoggedIn) {
      if (onGuestTap != null) {
        onGuestTap();
      } else {
        showLoginRequired(context, guestMessage);
      }
      return;
    }
    if (override != null) {
      override();
      return;
    }
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => title == 'Notifikasi'
            ? const NotificationsPage()
            : const CartPage(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return rebatikAppBar(
      'ReBatik',
      automaticallyImplyLeading: false,
      titleSpacing: 0,
      leading: Builder(
        builder: (context) {
          final hasDrawer = Scaffold.maybeOf(context)?.hasDrawer ?? false;
          return hasDrawer ? const ReBatikDrawerButton() : const BackButton();
        },
      ),
      titleWidget: Row(
        children: [
          const RebatikLogoBadge(),
          const SizedBox(width: 10),
          Flexible(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (showBrand || subtitle == null)
                  const Text(
                    'ReBatik',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontFamily: AppFonts.garamond,
                      fontSize: 28,
                      height: 1.05,
                      fontStyle: FontStyle.italic,
                      fontWeight: FontWeight.w600,
                      color: _cream,
                    ),
                  ),
                if (subtitle != null)
                  Text(
                    subtitle!,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: showBrand
                        ? const TextStyle(
                            fontFamily: AppFonts.garamond,
                            fontSize: 15,
                            height: 1.1,
                            color: AppColors.storyGold,
                          )
                        : const TextStyle(
                            fontFamily: AppFonts.garamond,
                            fontSize: 26,
                            fontWeight: FontWeight.w600,
                            color: _cream,
                          ),
                  ),
              ],
            ),
          ),
        ],
      ),
      actions: [
        ...actions,
        _BadgeIcon(
          tooltip: 'Keranjang',
          icon: Icons.shopping_cart_outlined,
          counter: DrawerCounters.cart,
          onPressed: () => _open(
            context,
            'Keranjang',
            onCartTap,
            'Masuk dulu untuk melihat keranjang.',
          ),
        ),
        _BadgeIcon(
          tooltip: 'Notifikasi',
          icon: Icons.notifications_none_rounded,
          counter: DrawerCounters.notifications,
          onPressed: () => _open(
            context,
            'Notifikasi',
            onBellTap,
            'Masuk dulu untuk melihat notifikasi.',
            onGuestTap: onGuestBellTap,
          ),
        ),
        const SizedBox(width: 4),
      ],
    );
  }
}

class _BadgeIcon extends StatelessWidget {
  const _BadgeIcon({
    required this.tooltip,
    required this.icon,
    required this.counter,
    required this.onPressed,
  });

  final String tooltip;
  final IconData icon;
  final ValueNotifier<int> counter;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<int>(
      valueListenable: counter,
      builder: (context, count, _) => Stack(
        clipBehavior: Clip.none,
        alignment: Alignment.center,
        children: [
          IconButton(
            tooltip: tooltip,
            icon: Icon(icon, size: 32),
            color: _cream,
            onPressed: onPressed,
          ),
          if (count > 0 && AuthSession.isLoggedIn)
            Positioned(
              right: 2,
              top: 4,
              child: IgnorePointer(
                child: Container(
                  constraints: const BoxConstraints(
                    minWidth: 22,
                    minHeight: 22,
                  ),
                  padding: const EdgeInsets.symmetric(horizontal: 5),
                  alignment: Alignment.center,
                  decoration: const BoxDecoration(
                    color: _badgeRed,
                    shape: BoxShape.rectangle,
                    borderRadius: BorderRadius.all(Radius.circular(11)),
                  ),
                  child: Text(
                    count > 99 ? '99+' : '$count',
                    style: const TextStyle(
                      fontFamily: AppFonts.plusJakartaSans,
                      fontSize: 12,
                      height: 1,
                      fontWeight: FontWeight.w800,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
