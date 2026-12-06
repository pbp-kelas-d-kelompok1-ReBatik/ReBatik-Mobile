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
import '../widgets/left_drawer.dart';
import 'auth/services/auth_service.dart';
import 'batik_custom/batik_custom_page.dart';
import 'batik_story/batik_story_page.dart';
import 'donasi/donasi_page.dart';
import 'marketplace/marketplace_style.dart' show formatRupiah;
import 'marketplace/models/product.dart';
import 'marketplace/screens/dropoff_list_page.dart';
import 'marketplace/screens/product_detail_page.dart';
import 'marketplace/screens/product_list_page.dart';
import 'marketplace/services/marketplace_service.dart';
import 'marketplace/widgets/async_states.dart';
import 'marketplace/widgets/product_card.dart' show ProductImage;
import 'rewards/rewards_page.dart';
import 'upcycling/upcycling_page.dart';

part 'home/guest_home.dart';
part 'home/member_home.dart';

const _asset = 'assets/images/home';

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
        automaticallyImplyLeading: false,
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
            onPressed: _homeAction(
              widget.onNotifications ?? (username == null ? signIn : null),
              'Notifikasi',
            ),
            icon: _art('notifications', width: 44, height: 44),
          ),
          Builder(
            builder: (context) => IconButton(
              tooltip: 'Open navigation menu',
              padding: EdgeInsets.zero,
              onPressed: Scaffold.of(context).openDrawer,
              icon: _art('hamburger', width: 44, height: 44),
            ),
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
                child: _HomeBackdrop(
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
      bottomNavigationBar: _HomeNavigation(
        onHome: () {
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

class _HomeBackdrop extends StatelessWidget {
  const _HomeBackdrop({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        const Positioned.fill(
          child: DecoratedBox(
            decoration: BoxDecoration(gradient: AppGradients.hero),
          ),
        ),
        const Positioned.fill(
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: RadialGradient(
                center: Alignment(-0.58, -0.42),
                radius: 0.66,
                colors: [AppColors.creamLight, Color(0x00FFF3DF)],
              ),
            ),
          ),
        ),
        const Positioned.fill(
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: RadialGradient(
                center: Alignment(0.73, 0.13),
                radius: 0.50,
                colors: [Color(0xCCFFF5DC), Color(0x00FFF3DF)],
              ),
            ),
          ),
        ),
        Positioned.fill(
          child: FittedBox(
            fit: BoxFit.cover,
            alignment: Alignment.topCenter,
            child: _art('dots', width: 390, height: 1030),
          ),
        ),
        const Positioned(
          top: -100,
          left: -92,
          child: _CornerFlower(angle: -0.35),
        ),
        const Positioned(
          bottom: -112,
          right: -90,
          child: _CornerFlower(angle: 0.44),
        ),
        child,
      ],
    );
  }
}

class _CornerFlower extends StatelessWidget {
  const _CornerFlower({required this.angle});

  final double angle;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: Transform.rotate(
      angle: angle,
      child: Opacity(
        opacity: 0.16,
        child: _art('corner-flower', width: 190.26, height: 210),
      ),
    ),
  );
}

class _HomeNavigation extends StatelessWidget {
  const _HomeNavigation({required this.onHome, required this.onProfile});

  final VoidCallback onHome;
  final VoidCallback onProfile;

  @override
  Widget build(BuildContext context) {
    final entries = [
      ('Home', 'nav-home', onHome),
      (
        'Batik Story',
        'nav-story',
        () => _openPage(context, const BatikStoryPage()),
      ),
      (
        'Marketplace',
        'nav-market',
        () => _openPage(context, const ProductListPage()),
      ),
      ('Reward', 'nav-reward', () => _openPage(context, const RewardsPage())),
      ('Profil', 'nav-profile', onProfile),
    ];
    return DecoratedBox(
      decoration: const BoxDecoration(
        gradient: AppGradients.navbar,
        border: Border(top: BorderSide(color: AppColors.navbarGold)),
      ),
      child: SafeArea(
        top: false,
        minimum: const EdgeInsets.fromLTRB(4, 0, 4, 8),
        child: LayoutBuilder(
          builder: (context, constraints) => Row(
            children: [
              for (final (label, icon, onTap) in entries)
                Expanded(
                  child: Semantics(
                    selected: label == 'Home',
                    child: Material(
                      color: Colors.transparent,
                      child: InkWell(
                        onTap: onTap,
                        child: Padding(
                          padding: const EdgeInsets.symmetric(vertical: 7),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Container(
                                width: 54,
                                height: 30,
                                alignment: Alignment.center,
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(16),
                                  color: label == 'Home'
                                      ? AppColors.navbarCopper
                                      : Colors.transparent,
                                ),
                                child: _art(icon, width: 24, height: 24),
                              ),
                              const SizedBox(height: 3),
                              Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 2,
                                ),
                                child: FittedBox(
                                  fit: BoxFit.scaleDown,
                                  child: Text(
                                    label,
                                    style: TextStyle(
                                      fontFamily: AppFonts.plusJakartaSans,
                                      fontSize: constraints.maxWidth < 360
                                          ? 10
                                          : 12,
                                      color: label == 'Home'
                                          ? AppColors.creamLight
                                          : AppColors.navbarText,
                                      fontWeight: label == 'Home'
                                          ? FontWeight.bold
                                          : FontWeight.normal,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
