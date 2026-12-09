import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../core/constants/app_assets.dart';
import '../core/theme/app_colors.dart';
import '../core/theme/app_fonts.dart';
import '../core/theme/app_gradients.dart';
import '../screens/auth/login_page.dart';
import '../screens/auth/services/auth_service.dart';
import '../screens/batik_story/batik_story_page.dart';
import '../screens/marketplace/screens/product_list_page.dart';
import '../screens/menu.dart';
import '../screens/profile/profile_page.dart';
import '../screens/rewards/rewards_page.dart';

enum ReBatikTab {
  home('Home', 'nav-home'),
  story('Batik Story', 'nav-story'),
  marketplace('Marketplace', 'nav-market'),
  rewards('Reward', 'nav-reward'),
  profile('Profil', 'nav-profile');

  const ReBatikTab(this.label, this.icon);

  final String label;
  final String icon;

  String get routeName => '/tabs/$name';
}

class ReBatikBottomNav extends StatelessWidget {
  const ReBatikBottomNav({
    super.key,
    this.selected,
    this.isTabRoot = false,
    this.onReselect,
    this.onProfile,
  });

  final ReBatikTab? selected;
  final bool isTabRoot;
  final VoidCallback? onReselect;
  final VoidCallback? onProfile;

  void _select(BuildContext context, ReBatikTab tab) {
    if (isTabRoot && tab == selected) {
      onReselect?.call();
      return;
    }

    final navigator = Navigator.of(context);
    if (tab == ReBatikTab.profile) {
      if (onProfile case final openProfile?) {
        openProfile();
      } else if (AuthSession.isLoggedIn) {
        navigator.push(
          MaterialPageRoute<void>(
            settings: RouteSettings(name: tab.routeName),
            builder: (_) => const ProfilePage(),
          ),
        );
      } else {
        navigator.push(
          MaterialPageRoute<void>(builder: (_) => const LoginPage()),
        );
      }
      return;
    }

    final settings = ModalRoute.of(context)?.settings;
    // Only replace a tab route opened by this bar. Other pages can hold edits
    // or return values, so leave them in the back stack.
    final replaceTab =
        isTabRoot &&
        selected != ReBatikTab.home &&
        settings?.name == selected?.routeName &&
        selected != null;
    final homeBelow = replaceTab && settings?.arguments == ReBatikTab.home;
    if (tab == ReBatikTab.home && homeBelow) {
      navigator.pop();
      return;
    }

    final page = switch (tab) {
      ReBatikTab.home => const ReBatikPage(),
      ReBatikTab.story => const BatikStoryPage(),
      ReBatikTab.marketplace => const ProductListPage(),
      ReBatikTab.rewards => const RewardsPage(),
      ReBatikTab.profile => throw StateError('Profil ditangani terpisah.'),
    };
    final route = MaterialPageRoute<void>(
      settings: RouteSettings(
        name: tab.routeName,
        arguments: selected == ReBatikTab.home || homeBelow
            ? ReBatikTab.home
            : null,
      ),
      builder: (_) => page,
    );
    if (replaceTab) {
      navigator.pushReplacement(route);
    } else {
      navigator.push(route);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (MediaQuery.viewInsetsOf(context).bottom > 0) {
      return const SizedBox.shrink();
    }

    return DecoratedBox(
      decoration: const BoxDecoration(
        gradient: AppGradients.navbar,
        border: Border(top: BorderSide(color: AppColors.navbarGold)),
      ),
      child: SafeArea(
        top: false,
        minimum: const EdgeInsets.fromLTRB(4, 0, 4, 8),
        child: LayoutBuilder(
          builder: (context, constraints) => Material(
            type: MaterialType.transparency,
            child: Row(
              children: [
                for (final tab in ReBatikTab.values)
                  Expanded(
                    child: _TabButton(
                      tab: tab,
                      selected: tab == selected,
                      labelSize: constraints.maxWidth < 360 ? 10 : 12,
                      onTap: () => _select(context, tab),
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

class _TabButton extends StatelessWidget {
  const _TabButton({
    required this.tab,
    required this.selected,
    required this.labelSize,
    required this.onTap,
  });

  final ReBatikTab tab;
  final bool selected;
  final double labelSize;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    selected: selected,
    child: InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 7),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          spacing: 3,
          children: [
            Container(
              width: 54,
              height: 30,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16),
                color: selected ? AppColors.navbarCopper : Colors.transparent,
              ),
              child: SvgPicture.asset(
                '${AppAssets.homeDirectory}/${tab.icon}.svg',
                width: 24,
                height: 24,
                excludeFromSemantics: true,
                colorFilter: ColorFilter.mode(
                  selected ? AppColors.navbarCream : AppColors.navbarIconMuted,
                  BlendMode.srcIn,
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 2),
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  tab.label,
                  style: TextStyle(
                    fontFamily: AppFonts.plusJakartaSans,
                    fontSize: labelSize,
                    color: selected
                        ? AppColors.creamLight
                        : AppColors.navbarText,
                    fontWeight: selected ? FontWeight.bold : FontWeight.normal,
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
