import 'package:flutter/material.dart';
import 'package:rebatik_mobile/widgets/rebatik_bottom_nav.dart';

import '../../core/constants/app_assets.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_fonts.dart';
import '../../core/widgets/rebatik_page_background.dart';
import '../../core/widgets/rebatik_home_app_bar.dart';
import '../auth/services/auth_service.dart';
import '../batik_custom/services/batik_custom_service.dart';
import '../orders/my_orders_page.dart';
import 'notification_store.dart';

const Color _cream = AppColors.navbarCream;
const Color _card = AppColors.warmSurface;
const Color _ink = AppColors.warmInk;
const Color _redDot = AppColors.unreadBadge;

enum _Tab { all, order, points, info }

// Daftar notifikasi per tab, dikelompokkan per hari.
class NotificationsPage extends StatefulWidget {
  const NotificationsPage({super.key});

  @override
  State<NotificationsPage> createState() => _NotificationsPageState();
}

class _NotificationsPageState extends State<NotificationsPage> {
  _Tab _tab = _Tab.all;

  @override
  void initState() {
    super.initState();
    _syncOrders();
  }

  // Ambil pesanan terbaru biar status ikut jadi notifikasi.
  Future<void> _syncOrders() async {
    if (!AuthSession.isLoggedIn) return;
    try {
      final orders = await BatikCustomService().fetchOrders();
      NotificationStore.syncOrders(orders);
    } catch (_) {
      // Gagal sinkron gak ngaruh ke notifikasi yang ada.
    }
  }

  bool _inTab(AppNotification n) => switch (_tab) {
    _Tab.all => true,
    _Tab.order => n.kind == NotificationKind.order,
    _Tab.points => n.kind == NotificationKind.points,
    _Tab.info =>
      n.kind == NotificationKind.info || n.kind == NotificationKind.promo,
  };

  int _count(List<AppNotification> all, _Tab tab) => switch (tab) {
    _Tab.all => all.length,
    _Tab.order => all.where((n) => n.kind == NotificationKind.order).length,
    _Tab.points => all.where((n) => n.kind == NotificationKind.points).length,
    _Tab.info =>
      all
          .where(
            (n) =>
                n.kind == NotificationKind.info ||
                n.kind == NotificationKind.promo,
          )
          .length,
  };

  void _open(AppNotification n) {
    NotificationStore.markRead(n.key);
    if (n.kind == NotificationKind.order) {
      Navigator.of(context)
          .push(MaterialPageRoute<void>(builder: (_) => const MyOrdersPage()));
    }
  }

  String _group(DateTime t) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final gap = today.difference(DateTime(t.year, t.month, t.day)).inDays;
    if (gap <= 0) return 'Hari Ini';
    if (gap == 1) return 'Kemarin';
    return 'Sebelumnya';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      bottomNavigationBar: const ReBatikBottomNav(),
      // Sudah di halaman ini, lonceng gak pindah.
      appBar: RebatikHomeAppBar(subtitle: 'Notifikasi', onBellTap: () {}),
      body: ReBatikPageBackground(
        child: ValueListenableBuilder<List<AppNotification>>(
          valueListenable: NotificationStore.items,
          builder: (context, all, _) {
            final shown = all.where(_inTab).toList();
            final unread = all.where((n) => !n.read).length;

            final children = <Widget>[];
            String? lastGroup;
            for (final n in shown) {
              final g = _group(n.createdAt);
              if (g != lastGroup) {
                children.add(_GroupHeader(label: g));
                lastGroup = g;
              }
              children.add(_NotificationTile(item: n, onTap: () => _open(n)));
            }

            return Column(
              children: [
                _TabBar(
                  tab: _tab,
                  count: (t) => _count(all, t),
                  onChanged: (t) => setState(() => _tab = t),
                ),
                if (unread > 0)
                  Align(
                    alignment: Alignment.centerRight,
                    child: Padding(
                      padding: const EdgeInsets.only(right: 12),
                      child: TextButton(
                        onPressed: NotificationStore.markAllRead,
                        child: Text(
                          'Tandai semua dibaca ($unread)',
                          style: const TextStyle(
                            fontFamily: AppFonts.garamond,
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            color: AppColors.button,
                          ),
                        ),
                      ),
                    ),
                  ),
                Expanded(
                  child: shown.isEmpty
                      ? const _EmptyNotifications()
                      : RefreshIndicator(
                          onRefresh: _syncOrders,
                          child: ListView(
                            padding: const EdgeInsets.fromLTRB(16, 4, 16, 28),
                            children: children,
                          ),
                        ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _TabBar extends StatelessWidget {
  const _TabBar({
    required this.tab,
    required this.count,
    required this.onChanged,
  });

  final _Tab tab;
  final int Function(_Tab) count;
  final ValueChanged<_Tab> onChanged;

  @override
  Widget build(BuildContext context) {
    const tabs = [
      (_Tab.all, 'Semua', Icons.local_florist_outlined),
      (_Tab.order, 'Pesanan', Icons.inventory_2_outlined),
      (_Tab.points, 'Poin', Icons.star_border_rounded),
      (_Tab.info, 'Info', Icons.info_outline_rounded),
    ];
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 8),
      child: Row(
        children: [
          for (final (t, label, icon) in tabs) ...[
            _TabChip(
              selected: tab == t,
              icon: icon,
              label: t == _Tab.all ? '$label (${count(t)})' : label,
              onTap: () => onChanged(t),
            ),
            const SizedBox(width: 10),
          ],
        ],
      ),
    );
  }
}

class _TabChip extends StatelessWidget {
  const _TabChip({
    required this.selected,
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final bool selected;
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final fg = selected ? _cream : _ink;
    return Material(
      color: selected ? AppColors.storyMahogany : _card,
      shape: StadiumBorder(
        side: BorderSide(
          color: selected ? AppColors.storyMahogany : AppColors.border,
        ),
      ),
      elevation: selected ? 2 : 0,
      shadowColor: AppColors.warmActiveShadow,
      child: InkWell(
        customBorder: const StadiumBorder(),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 20, color: fg),
              const SizedBox(width: 8),
              Text(
                label,
                style: TextStyle(
                  fontFamily: AppFonts.garamond,
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: fg,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _GroupHeader extends StatelessWidget {
  const _GroupHeader({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 14, bottom: 10),
      child: Row(
        children: [
          Icon(
            label == 'Hari Ini'
                ? Icons.calendar_today_outlined
                : Icons.event_note_outlined,
            size: 22,
            color: AppColors.storyMahogany,
          ),
          const SizedBox(width: 8),
          Text(
            label,
            style: const TextStyle(
              fontFamily: AppFonts.garamond,
              fontSize: 22,
              fontWeight: FontWeight.w800,
              color: _ink,
            ),
          ),
          const SizedBox(width: 10),
          const Expanded(
            child: Divider(color: AppColors.storyGoldDeep, height: 1),
          ),
        ],
      ),
    );
  }
}

class _NotificationTile extends StatelessWidget {
  const _NotificationTile({required this.item, required this.onTap});

  final AppNotification item;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Material(
        color: item.read ? AppColors.notificationReadSurface : _card,
        borderRadius: BorderRadius.circular(18),
        elevation: item.read ? 0 : 2,
        shadowColor: AppColors.warmCardShadow,
        child: InkWell(
          borderRadius: BorderRadius.circular(18),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(12, 12, 8, 12),
            child: Row(
              children: [
                Container(
                  width: 62,
                  height: 62,
                  decoration: BoxDecoration(
                    color: AppColors.orderIconSurface,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Icon(
                    item.icon,
                    size: 34,
                    color: AppColors.storyMahogany,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        item.title,
                        style: const TextStyle(
                          fontFamily: AppFonts.garamond,
                          fontSize: 19,
                          fontWeight: FontWeight.w800,
                          color: _ink,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        item.message,
                        style: const TextStyle(
                          fontFamily: AppFonts.garamond,
                          fontSize: 16,
                          height: 1.2,
                          color: _ink,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.orderIconSurface,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.schedule_rounded,
                              size: 14,
                              color: _ink,
                            ),
                            const SizedBox(width: 5),
                            Text(
                              NotificationStore.timeLabel(item.createdAt),
                              style: const TextStyle(
                                fontFamily: AppFonts.garamond,
                                fontSize: 13.5,
                                color: _ink,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (!item.read)
                      Container(
                        width: 11,
                        height: 11,
                        decoration: const BoxDecoration(
                          color: _redDot,
                          shape: BoxShape.circle,
                        ),
                      )
                    else
                      const SizedBox(height: 11),
                    const SizedBox(height: 14),
                    const Icon(Icons.chevron_right_rounded, color: _ink),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _EmptyNotifications extends StatelessWidget {
  const _EmptyNotifications();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Image.asset(
              AppAssets.thinkingMascot,
              height: 160,
              errorBuilder: (context, error, stackTrace) => const Icon(
                Icons.notifications_none_rounded,
                size: 72,
                color: AppColors.brownMuted,
              ),
            ),
            const SizedBox(height: 12),
            const Text(
              'Belum ada notifikasi',
              style: TextStyle(
                fontFamily: AppFonts.garamond,
                fontSize: 26,
                fontWeight: FontWeight.w800,
                color: _ink,
              ),
            ),
            const SizedBox(height: 6),
            const Text(
              'Kabar pesanan, poin, dan info terbaru akan muncul di sini.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: AppFonts.garamond,
                fontSize: 17,
                color: AppColors.brownMuted,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
