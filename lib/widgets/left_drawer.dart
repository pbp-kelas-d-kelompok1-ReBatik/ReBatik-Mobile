import 'package:flutter/material.dart';

import '../core/constants/app_assets.dart';
import '../core/theme/app_colors.dart';
import '../core/theme/app_fonts.dart';
import '../screens/auth/login_page.dart';
import '../screens/auth/register_page.dart';
import '../screens/auth/services/auth_service.dart';
import '../screens/batik_custom/batik_custom_page.dart';
import '../screens/batik_story/batik_story_page.dart';
import '../screens/batik_story/widgets/story_ornaments.dart';
import '../screens/donasi/donasi_page.dart';
import '../screens/marketplace/screens/cart_page.dart';
import '../screens/marketplace/screens/dropoff_list_page.dart';
import '../screens/marketplace/screens/product_list_page.dart';
import '../screens/menu.dart';
import '../screens/notifications/notification_store.dart';
import '../screens/notifications/notifications_page.dart';
import '../screens/marketplace/screens/marketplace_orders_page.dart';
import '../screens/profile/profile_page.dart';
import '../screens/rewards/rewards_page.dart';
import '../screens/settings/account_settings_page.dart';
import '../screens/upcycling/upcycling_page.dart';
import '../screens/impact_tracker/impact_tracker_page.dart';
import '../screens/landing_page/landing_page.dart';

// Halaman yang sedang aktif, supaya itemnya disorot di drawer.
enum DrawerDestination {
  beranda,
  batikStory,
  batikCustom,
  donasi,
  upcycling,
  rewards,
  marketplace,
  dropOff,
  myOrders,
  impactTracker,
  landingPage,
  none,
}

// Penghitung badge drawer. Isi dari API saat fitur keranjang dan notifikasi
// tersambung; nilai 0 menyembunyikan badge.
class DrawerCounters {
  DrawerCounters._();

  // Badge ditampilkan setelah jumlahnya tersedia dari sumber data masing-masing.
  static final ValueNotifier<int> cart = ValueNotifier<int>(0);
  static final ValueNotifier<int> notifications = ValueNotifier<int>(0);
}

const Color _ink = AppColors.warmInk;
const Color _paper = AppColors.drawerSurface;
const Color _gold = AppColors.storyGold;
const Color _badgeRed = AppColors.drawerBadgeRed;

// Drawer ReBatik: versi tamu (Sign In / Sign Up) dan versi sudah masuk
// (profil, keranjang, pesanan, Atur Akun, Keluar).
class LeftDrawer extends StatelessWidget {
  const LeftDrawer({this.active = DrawerDestination.beranda, super.key});

  final DrawerDestination active;

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final loggedIn = AuthSession.isLoggedIn;

    return Drawer(
      width: (width * 0.88).clamp(280.0, 380.0),
      backgroundColor: _paper,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.only(
          topRight: Radius.circular(28),
          bottomRight: Radius.circular(28),
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: [
          const Positioned(
            left: 0,
            bottom: 0,
            child: StoryOrnament(
              alignment: Alignment.bottomLeft,
              width: 110,
              height: 120,
            ),
          ),
          const Positioned(
            right: 0,
            bottom: 0,
            child: StoryOrnament(
              alignment: Alignment.bottomRight,
              width: 110,
              height: 120,
            ),
          ),
          CustomScrollView(
            slivers: [
              SliverFillRemaining(
                hasScrollBody: false,
                child: Padding(
                  padding: EdgeInsets.only(
                    bottom: MediaQuery.viewInsetsOf(context).bottom,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _DrawerHeader(loggedIn: loggedIn),
                      if (loggedIn)
                        ..._loggedInItems(context)
                      else
                        ..._guestItems(context),
                      const Spacer(),
                      _DrawerFooter(loggedIn: loggedIn),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Daftar menu
  // ---------------------------------------------------------------------------

  List<Widget> _guestItems(BuildContext context) => [
    _item(
      context,
      'Beranda',
      Icons.home_rounded,
      DrawerDestination.beranda,
      (_) => const ReBatikPage(),
    ),
    _item(
      context,
      'Batik Story',
      Icons.menu_book_outlined,
      DrawerDestination.batikStory,
      (_) => const BatikStoryPage(),
    ),
    _item(
      context,
      'Batik Custom',
      Icons.palette_outlined,
      DrawerDestination.batikCustom,
      (_) => const BatikCustomPage(),
    ),
    _item(
      context,
      'Donasi',
      Icons.volunteer_activism_outlined,
      DrawerDestination.donasi,
      (_) => const DonasiPage(),
    ),
    _item(
      context,
      'Upcycling',
      Icons.autorenew_rounded,
      DrawerDestination.upcycling,
      (_) => const UpcyclingPage(),
    ),
    _item(
      context,
      'Points & Rewards',
      Icons.card_giftcard_outlined,
      DrawerDestination.rewards,
      (_) => const RewardsPage(),
    ),
    _item(
      context,
      'Marketplace',
      Icons.storefront_outlined,
      DrawerDestination.marketplace,
      (_) => const ProductListPage(showDrawer: true),
    ),
    _item(
      context,
      'Drop-Off Point',
      Icons.location_on_rounded,
      DrawerDestination.dropOff,
      (_) => const DropOffListPage(showDrawer: true),
    ),
    _item(
      context,
      'Impact Tracker',
      Icons.bar_chart_rounded,
      DrawerDestination.impactTracker,
      (_) => const ImpactTrackerPage(),
    ),
    _item(
      context,
      'Tentang ReBatik',
      Icons.info_outline_rounded,
      DrawerDestination.landingPage,
      (_) => const LandingPage(),
    ),
  ];

  List<Widget> _loggedInItems(BuildContext context) => [
    const _ProfileCard(),
    _item(
      context,
      'Beranda',
      Icons.home_rounded,
      DrawerDestination.beranda,
      (_) => const ReBatikPage(),
    ),
    _item(
      context,
      'Keranjang',
      Icons.shopping_cart_rounded,
      DrawerDestination.none,
      (_) => const CartPage(),
      counter: DrawerCounters.cart,
    ),
    _item(
      context,
      'Pesanan Saya',
      Icons.inventory_2_outlined,
      DrawerDestination.myOrders,
      (_) => const MarketplaceOrdersPage(showDrawer: true),
    ),
    _item(
      context,
      'Riwayat Poin',
      Icons.card_giftcard_outlined,
      DrawerDestination.rewards,
      (_) => const RewardsPage(openHistory: true),
    ),
    _item(
      context,
      'Batik Story',
      Icons.menu_book_outlined,
      DrawerDestination.batikStory,
      (_) => const BatikStoryPage(),
    ),
    _item(
      context,
      'Batik Custom',
      Icons.palette_outlined,
      DrawerDestination.batikCustom,
      (_) => const BatikCustomPage(),
    ),
    _item(
      context,
      'Donasi Saya',
      Icons.volunteer_activism_outlined,
      DrawerDestination.donasi,
      (_) => const DonasiPage(),
    ),
    _item(
      context,
      'Upcycling Request',
      Icons.autorenew_rounded,
      DrawerDestination.upcycling,
      (_) => const UpcyclingPage(),
    ),
    _item(
      context,
      'Marketplace',
      Icons.storefront_outlined,
      DrawerDestination.marketplace,
      (_) => const ProductListPage(showDrawer: true),
    ),
    _item(
      context,
      'Drop-Off Point',
      Icons.location_on_rounded,
      DrawerDestination.dropOff,
      (_) => const DropOffListPage(showDrawer: true),
    ),
    _item(
      context,
      'Impact Tracker',
      Icons.bar_chart_rounded,
      DrawerDestination.impactTracker,
      (_) => const ImpactTrackerPage(),
    ),
    _item(
      context,
      'Tentang ReBatik',
      Icons.info_outline_rounded,
      DrawerDestination.landingPage,
      (_) => const LandingPage(),
    ),
  ];

  Widget _item(
    BuildContext context,
    String label,
    IconData icon,
    DrawerDestination destination,
    WidgetBuilder page, {
    ValueNotifier<int>? counter,
  }) {
    final isActive =
        destination != DrawerDestination.none && destination == active;
    return _DrawerTile(
      label: label,
      icon: icon,
      active: isActive,
      counter: counter,
      onTap: () {
        if (isActive) {
          Scaffold.of(context).closeDrawer();
        } else if (destination == DrawerDestination.none) {
          _pushFromDrawer(context, page);
        } else {
          _open(context, page);
        }
      },
    );
  }
}

// Menutup drawer lalu mengganti halaman aktif, sama seperti perilaku lama.
void _open(BuildContext context, WidgetBuilder page) {
  final navigator = Navigator.of(context);
  navigator.pushReplacement(MaterialPageRoute<void>(builder: page));
}

void _pushFromDrawer(BuildContext context, WidgetBuilder page) {
  final navigator = Navigator.of(context);
  Scaffold.of(context).closeDrawer();
  navigator.push(MaterialPageRoute<void>(builder: page));
}

// -----------------------------------------------------------------------------
// Header
// -----------------------------------------------------------------------------

class _DrawerHeader extends StatelessWidget {
  const _DrawerHeader({required this.loggedIn});

  final bool loggedIn;

  @override
  Widget build(BuildContext context) {
    final top = MediaQuery.paddingOf(context).top;
    final height = top + 206;

    return SizedBox(
      height: height,
      child: Stack(
        children: [
          Positioned.fill(child: CustomPaint(painter: _HeaderWavePainter())),
          Positioned(
            right: 0,
            bottom: 40,
            child: Opacity(
              opacity: 0.85,
              child: const TempleSilhouette(width: 118),
            ),
          ),
          Positioned(
            top: top + 8,
            left: 0,
            right: 0,
            child: Column(
              children: [
                Container(
                  width: 56,
                  height: 56,
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: AppColors.navbarCream,
                    shape: BoxShape.circle,
                    border: Border.all(color: _gold, width: 2),
                  ),
                  child: Image.asset(AppAssets.logo),
                ),
                const SizedBox(height: 2),
                const Text(
                  'ReBatik',
                  style: TextStyle(
                    fontFamily: AppFonts.garamond,
                    fontSize: 40,
                    height: 1.1,
                    fontStyle: FontStyle.italic,
                    fontWeight: FontWeight.w700,
                    color: AppColors.navbarCream,
                  ),
                ),
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 56),
                  child: Text(
                    'Lestarikan batik, beri kain bekas hidup kedua.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontFamily: AppFonts.garamond,
                      fontSize: 14,
                      height: 1.2,
                      color: AppColors.navbarCream,
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                const StoryDivider(lineWidth: 44),
              ],
            ),
          ),
          Positioned(
            top: top + 4,
            right: 6,
            child: Row(
              children: [
                if (loggedIn) const _NotificationBell(),
                IconButton(
                  tooltip: 'Tutup menu',
                  icon: const Icon(Icons.close_rounded, size: 30),
                  color: AppColors.navbarCream,
                  onPressed: Scaffold.of(context).closeDrawer,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// Latar header cokelat dengan tepi bawah bergelombang dan garis emas tipis.
class _HeaderWavePainter extends CustomPainter {
  Path _wave(Size s) {
    final w = s.width;
    final h = s.height;
    return Path()
      ..moveTo(0, 0)
      ..lineTo(0, h - 30)
      ..cubicTo(w * 0.22, h + 2, w * 0.40, h - 48, w * 0.62, h - 26)
      ..cubicTo(w * 0.82, h - 8, w * 0.92, h - 20, w, h - 38)
      ..lineTo(w, 0)
      ..close();
  }

  @override
  void paint(Canvas canvas, Size size) {
    final path = _wave(size);
    canvas.drawShadow(path, AppColors.drawerHeaderShadow, 4, false);
    canvas.drawPath(
      path,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            AppColors.storyMahogany,
            AppColors.storyMahoganyLight,
            AppColors.storyMahoganyDark,
          ],
        ).createShader(Offset.zero & size),
    );
    canvas.drawPath(
      path,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2
        ..color = _gold.withValues(alpha: 0.9),
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _NotificationBell extends StatelessWidget {
  const _NotificationBell();

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<int>(
      valueListenable: DrawerCounters.notifications,
      builder: (context, count, _) => Stack(
        clipBehavior: Clip.none,
        children: [
          IconButton(
            tooltip: 'Notifikasi',
            icon: const Icon(Icons.notifications_none_rounded, size: 30),
            color: AppColors.navbarCream,
            onPressed: () =>
                _pushFromDrawer(context, (_) => const NotificationsPage()),
          ),
          if (count > 0)
            Positioned(
              right: 4,
              top: 4,
              child: _CountBadge(count: count, size: 18),
            ),
        ],
      ),
    );
  }
}

// -----------------------------------------------------------------------------
// Item menu
// -----------------------------------------------------------------------------

class _DrawerTile extends StatelessWidget {
  const _DrawerTile({
    required this.label,
    required this.icon,
    required this.onTap,
    this.active = false,
    this.counter,
  });

  final String label;
  final IconData icon;
  final VoidCallback onTap;
  final bool active;
  final ValueNotifier<int>? counter;

  @override
  Widget build(BuildContext context) {
    final fg = active ? AppColors.navbarCream : _ink;
    return Padding(
      padding: const EdgeInsets.fromLTRB(18, 3, 18, 3),
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: active
              ? const LinearGradient(
                  colors: [
                    AppColors.storyMahoganyDark,
                    AppColors.storyMahogany,
                  ],
                )
              : const LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [AppColors.raisedSurface, AppColors.drawerTileShade],
                ),
          borderRadius: BorderRadius.circular(22),
          boxShadow: const [
            BoxShadow(
              color: AppColors.warmTileShadow,
              blurRadius: 5,
              offset: Offset(0, 2),
            ),
          ],
        ),
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            borderRadius: BorderRadius.circular(22),
            onTap: onTap,
            child: SizedBox(
              height: 44,
              child: Row(
                children: [
                  const SizedBox(width: 14),
                  SizedBox(
                    width: 34,
                    child: Icon(
                      icon,
                      size: 26,
                      color: active ? _gold : AppColors.storyMahogany,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontFamily: AppFonts.garamond,
                        fontSize: 19,
                        fontWeight: FontWeight.w700,
                        color: fg,
                      ),
                    ),
                  ),
                  if (counter != null)
                    ValueListenableBuilder<int>(
                      valueListenable: counter!,
                      builder: (context, count, _) => count > 0
                          ? Padding(
                              padding: const EdgeInsets.only(right: 8),
                              child: _CountBadge(count: count, size: 24),
                            )
                          : const SizedBox.shrink(),
                    ),
                  if (!active)
                    const Padding(
                      padding: EdgeInsets.only(right: 12),
                      child: Icon(
                        Icons.chevron_right_rounded,
                        size: 26,
                        color: _ink,
                      ),
                    )
                  else
                    const SizedBox(width: 14),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _CountBadge extends StatelessWidget {
  const _CountBadge({required this.count, required this.size});

  final int count;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: BoxConstraints(minWidth: size, minHeight: size),
      padding: const EdgeInsets.symmetric(horizontal: 5),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: _badgeRed,
        borderRadius: BorderRadius.circular(size),
      ),
      child: Text(
        count > 99 ? '99+' : '$count',
        style: TextStyle(
          fontFamily: AppFonts.plusJakartaSans,
          fontSize: size * 0.52,
          fontWeight: FontWeight.w800,
          color: Colors.white,
          height: 1,
        ),
      ),
    );
  }
}

class _ProfileCard extends StatelessWidget {
  const _ProfileCard();

  static String _initials(String name) {
    final parts = name
        .trim()
        .split(RegExp(r'[\s._-]+'))
        .where((p) => p.isNotEmpty)
        .toList();
    if (parts.isEmpty) return 'PR';
    if (parts.length == 1) {
      final p = parts.first;
      return (p.length >= 2 ? p.substring(0, 2) : p).toUpperCase();
    }
    return (parts[0][0] + parts[1][0]).toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    final name = AuthSession.current?.username ?? 'Pengguna ReBatik';
    return Padding(
      padding: const EdgeInsets.fromLTRB(18, 0, 18, 6),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: AppColors.raisedSurface,
          borderRadius: BorderRadius.circular(26),
          boxShadow: const [
            BoxShadow(
              color: AppColors.warmCardShadow,
              blurRadius: 8,
              offset: Offset(0, 3),
            ),
          ],
        ),
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            borderRadius: BorderRadius.circular(26),
            onTap: () => _pushFromDrawer(context, (_) => const ProfilePage()),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              child: Row(
                children: [
                  Container(
                    width: 46,
                    height: 46,
                    alignment: Alignment.center,
                    decoration: const BoxDecoration(
                      color: AppColors.drawerAvatar,
                      shape: BoxShape.circle,
                    ),
                    child: Text(
                      _initials(name),
                      style: const TextStyle(
                        fontFamily: AppFonts.garamond,
                        fontSize: 20,
                        fontWeight: FontWeight.w800,
                        color: AppColors.storyMahogany,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontFamily: AppFonts.garamond,
                            fontSize: 19,
                            fontWeight: FontWeight.w800,
                            color: _ink,
                          ),
                        ),
                        const Text(
                          'Lihat profil',
                          style: TextStyle(
                            fontFamily: AppFonts.garamond,
                            fontSize: 14,
                            color: _ink,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Icon(Icons.chevron_right_rounded, color: _ink),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// -----------------------------------------------------------------------------
// Footer: pencarian + Sign In / Sign Up atau Atur Akun / Keluar
// -----------------------------------------------------------------------------

class _DrawerFooter extends StatefulWidget {
  const _DrawerFooter({required this.loggedIn});

  final bool loggedIn;

  @override
  State<_DrawerFooter> createState() => _DrawerFooterState();
}

class _DrawerFooterState extends State<_DrawerFooter> {
  final _search = TextEditingController();

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  void _submitSearch(String value) {
    final query = value.trim();
    if (query.isEmpty) return;
    FocusScope.of(context).unfocus();
    _open(
      context,
      (_) => ProductListPage(showDrawer: true, initialQuery: query),
    );
  }

  void _logout() {
    AuthSession.clear();
    NotificationStore.clear();
    AuthSession.rememberGuest();
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute<void>(builder: (_) => const LoginPage()),
      (_) => false,
    );
  }

  // Sign In / Sign Up dibuka di atas halaman yang sedang tampil, sehingga
  // tombol kembali mengantar tamu ke tempat semula.
  void _openAuth(Widget page) {
    _pushFromDrawer(context, (_) => page);
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(18, 10, 18, 22),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (widget.loggedIn) ...[
            _AccountTile(
              onTap: () =>
                  _pushFromDrawer(context, (_) => const AccountSettingsPage()),
            ),
            const SizedBox(height: 12),
          ] else ...[
            const Center(child: StoryDivider(lineWidth: 90)),
            const SizedBox(height: 12),
          ],
          TextField(
            controller: _search,
            textInputAction: TextInputAction.search,
            onSubmitted: _submitSearch,
            cursorColor: AppColors.storyMahogany,
            style: const TextStyle(
              fontFamily: AppFonts.plusJakartaSans,
              fontSize: 14,
              color: _ink,
            ),
            decoration: InputDecoration(
              hintText: 'Cari di ReBatik...',
              hintStyle: TextStyle(
                fontFamily: AppFonts.plusJakartaSans,
                fontSize: 14,
                color: _ink.withValues(alpha: 0.8),
              ),
              isDense: true,
              filled: true,
              fillColor: AppColors.raisedSurface,
              contentPadding: const EdgeInsets.symmetric(vertical: 12),
              prefixIcon: const Icon(
                Icons.search_rounded,
                color: AppColors.storyMahogany,
              ),
              border: _pill(AppColors.drawerSearchOutline),
              enabledBorder: _pill(AppColors.drawerSearchOutline),
              focusedBorder: _pill(AppColors.storyMahogany, 1.8),
            ),
          ),
          const SizedBox(height: 12),
          if (widget.loggedIn)
            _LogoutButton(onTap: _logout)
          else
            Row(
              children: [
                Expanded(
                  child: _AuthPill(
                    label: 'Sign In',
                    filled: false,
                    onTap: () => _openAuth(const LoginPage()),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _AuthPill(
                    label: 'Sign Up',
                    filled: true,
                    onTap: () => _openAuth(const RegisterPage()),
                  ),
                ),
              ],
            ),
        ],
      ),
    );
  }

  static OutlineInputBorder _pill(Color color, [double width = 1.2]) =>
      OutlineInputBorder(
        borderRadius: BorderRadius.circular(999),
        borderSide: BorderSide(color: color, width: width),
      );
}

class _AuthPill extends StatelessWidget {
  const _AuthPill({
    required this.label,
    required this.filled,
    required this.onTap,
  });

  final String label;
  final bool filled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: filled
            ? const LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  AppColors.drawerButtonStart,
                  AppColors.drawerButtonEnd,
                ],
              )
            : null,
        color: filled ? null : AppColors.raisedSurface,
        borderRadius: BorderRadius.circular(999),
        border: filled ? null : Border.all(color: _ink, width: 1.4),
        boxShadow: filled
            ? const [
                BoxShadow(
                  color: AppColors.drawerButtonShadow,
                  blurRadius: 6,
                  offset: Offset(0, 3),
                ),
              ]
            : null,
      ),
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          borderRadius: BorderRadius.circular(999),
          onTap: onTap,
          child: SizedBox(
            height: 44,
            child: Center(
              child: Text(
                label,
                style: const TextStyle(
                  fontFamily: AppFonts.garamond,
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                  color: _ink,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// "Atur Akun": pil cokelat tua berbingkai emas, menonjol dari menu lain.
class _AccountTile extends StatelessWidget {
  const _AccountTile({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [AppColors.storyMahoganyDark, AppColors.storyMahogany],
        ),
        borderRadius: BorderRadius.circular(26),
        border: Border.all(color: _gold, width: 2),
        boxShadow: const [
          BoxShadow(
            color: AppColors.drawerGoldShadow,
            blurRadius: 8,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          borderRadius: BorderRadius.circular(26),
          onTap: onTap,
          child: const SizedBox(
            height: 48,
            child: Row(
              children: [
                SizedBox(width: 14),
                SizedBox(
                  width: 34,
                  child: Icon(Icons.settings_outlined, color: _gold, size: 26),
                ),
                SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'Atur Akun',
                    style: TextStyle(
                      fontFamily: AppFonts.garamond,
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                      color: AppColors.navbarCream,
                    ),
                  ),
                ),
                Icon(Icons.chevron_right_rounded, color: _gold, size: 28),
                SizedBox(width: 12),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _LogoutButton extends StatelessWidget {
  const _LogoutButton({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppColors.raisedSurface,
        borderRadius: BorderRadius.circular(26),
        boxShadow: const [
          BoxShadow(
            color: AppColors.warmTileShadow,
            blurRadius: 6,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          borderRadius: BorderRadius.circular(26),
          onTap: onTap,
          child: const SizedBox(
            height: 46,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.logout_rounded, color: _ink, size: 26),
                SizedBox(width: 14),
                Text(
                  'Keluar',
                  style: TextStyle(
                    fontFamily: AppFonts.garamond,
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                    color: _ink,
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
