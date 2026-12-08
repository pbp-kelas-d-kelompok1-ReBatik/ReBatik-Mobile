import 'dart:async';
import 'dart:ui' show ImageFilter, PointerDeviceKind;

import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../core/api_config.dart';
import '../core/constants/app_assets.dart';
import '../core/theme/app_colors.dart';
import '../core/theme/app_fonts.dart';
import '../core/theme/app_gradients.dart';
import '../core/widgets/rebatik_app_bar.dart';
import '../core/widgets/rebatik_backdrop.dart';
import '../widgets/left_drawer.dart';
import '../widgets/rebatik_bottom_nav.dart';
import 'auth/services/auth_service.dart';
import 'batik_custom/batik_custom_page.dart';
import 'batik_story/batik_story_page.dart';
import 'donasi/donasi_page.dart';
import 'marketplace/marketplace_style.dart' show formatRupiah;
import 'marketplace/models/product.dart';
import 'marketplace/screens/dropoff_list_page.dart';
import 'marketplace/screens/product_detail_page.dart';
import 'marketplace/screens/product_list_page.dart';
import 'marketplace/services/cart_store.dart';
import 'marketplace/services/marketplace_service.dart';
import 'marketplace/widgets/async_states.dart';
import 'marketplace/widgets/product_card.dart' show ProductImage;
import 'notifications/notifications_page.dart';
import 'rewards/rewards_page.dart';
import 'upcycling/upcycling_page.dart';

part 'home/guest_home.dart';
part 'home/member_home.dart';

const _asset = AppAssets.homeDirectory;

class ReBatikPage extends StatefulWidget {
  const ReBatikPage({
    super.key,
    this.memberName,
    this.points,
    this.onSignIn,
    this.onSignUp,
    this.onProfile,
    this.onNotifications,
  });

  /// The signed-in member's name. Pass null to show the guest home.
  final String? memberName;
  final int? points;
  final VoidCallback? onSignIn;
  final VoidCallback? onSignUp;
  final VoidCallback? onProfile;
  final VoidCallback? onNotifications;

  @override
  State<ReBatikPage> createState() => _ReBatikPageState();
}

class _ReBatikPageState extends State<ReBatikPage> {
  final _scroll = ScrollController();

  @override
  void initState() {
    super.initState();
    // Beranda dibuka saat app mulai dan setelah login, jadi di sini badge
    // keranjang disesuaikan dengan akun yang sedang masuk.
    CartStore.ensureLoaded();
  }

  VoidCallback _homeAction(VoidCallback? action, String feature) =>
      action ??
      () => ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('$feature sedang dikembangkan.')));

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final username = widget.memberName ?? AuthSession.current?.username;
    final signIn =
        widget.onSignIn ?? () => Navigator.of(context).pushNamed('/login');
    final signUp =
        widget.onSignUp ?? () => Navigator.of(context).pushNamed('/register');
    return Scaffold(
      drawer: const LeftDrawer(active: DrawerDestination.beranda),
      backgroundColor: Colors.transparent,
      appBar: rebatikAppBar(
        'ReBatik',
        toolbarHeight: 64,
        showMenu: true,
        titleWidget: Row(
          children: [
            Stack(
              alignment: Alignment.center,
              children: [
                _art('logo-frame', width: 50, height: 50),
                Image.asset('$_asset/logo.png', width: 38, height: 38),
              ],
            ),
            const SizedBox(width: 12),
            const Flexible(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  'ReBatik',
                  style: TextStyle(
                    fontSize: 29,
                    fontStyle: FontStyle.italic,
                    fontWeight: FontWeight.normal,
                  ),
                ),
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Notifikasi',
            padding: EdgeInsets.zero,
            onPressed:
                widget.onNotifications ??
                (username == null
                    ? signIn
                    : () => _openPage(context, const NotificationsPage())),
            icon: _art('notifications', width: 44, height: 44),
          ),
          const SizedBox(width: 12),
        ],
      ),
      body: SafeArea(
        top: false,
        bottom: false,
        child: LayoutBuilder(
          builder: (context, viewport) => ScrollConfiguration(
            behavior: ScrollConfiguration.of(context).copyWith(
              dragDevices: {
                ...ScrollConfiguration.of(context).dragDevices,
                PointerDeviceKind.mouse,
              },
            ),
            child: SingleChildScrollView(
              key: ValueKey(username),
              controller: _scroll,
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: viewport.maxHeight),
                child: ReBatikBackdrop(
                  expand: false,
                  child: Align(
                    alignment: Alignment.topCenter,
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 540),
                      child: username == null
                          ? _GuestHome(onSignIn: signIn, onSignUp: signUp)
                          : _MemberHome(
                              username: username,
                              points: widget.points,
                            ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
      bottomNavigationBar: ReBatikBottomNav(
        selected: ReBatikTab.home,
        isTabRoot: true,
        onReselect: () {
          if (_scroll.hasClients) {
            _scroll.animateTo(
              0,
              duration: const Duration(milliseconds: 250),
              curve: Curves.easeOut,
            );
          }
        },
        onProfile: _homeAction(
          username == null ? signIn : widget.onProfile,
          'Profil',
        ),
      ),
    );
  }
}

void _openPage(BuildContext context, Widget page) {
  Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => page));
}

Widget _art(
  String name, {
  required double width,
  required double height,
  Color? color,
}) => SvgPicture.asset(
  '$_asset/$name.svg',
  width: width,
  height: height,
  colorFilter: color == null ? null : ColorFilter.mode(color, BlendMode.srcIn),
);
