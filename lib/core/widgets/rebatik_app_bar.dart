import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../constants/app_assets.dart';
import '../theme/app_colors.dart';
import '../theme/app_fonts.dart';
import 'rebatik_logo_badge.dart';
import 'story_ornament.dart';

const double kRebatikActionIconSize = 32;

/// Membuat AppBar bergaya Batik Story untuk halaman konten ReBatik.
AppBar rebatikAppBar(
  String title, {
  List<Widget>? actions,
  Widget? titleWidget,
  Widget? leading,
  double titleSpacing = 0,
  bool brandTitle = false,
  bool automaticallyImplyLeading = true,
  bool showMenu = false,
  // Menampilkan logo ReBatik bulat berbingkai emas sebelum judul.
  bool showLogo = true,
}) {
  final heading = Text(title, maxLines: 1, overflow: TextOverflow.ellipsis);
  return AppBar(
    title: titleWidget ??
        (showLogo
            ? Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const RebatikLogoBadge(),
                  const SizedBox(width: 10),
                  Flexible(child: heading),
                ],
              )
            : heading),
    titleTextStyle: TextStyle(
      fontFamily: AppFonts.garamond,
      fontSize: 26,
      fontStyle: brandTitle ? FontStyle.italic : FontStyle.normal,
      fontWeight: FontWeight.w600,
      color: AppColors.navbarCream,
    ),
    centerTitle: false,
    titleSpacing: titleSpacing,
    leadingWidth: kToolbarHeight,
    toolbarHeight: kRebatikToolbarHeight,
    automaticallyImplyLeading: automaticallyImplyLeading,
    leading: showMenu ? const ReBatikDrawerButton() : leading,
    backgroundColor: AppColors.storyMahogany,
    foregroundColor: AppColors.navbarCream,
    elevation: 0,
    scrolledUnderElevation: 0,
    systemOverlayStyle: SystemUiOverlayStyle.light,
    flexibleSpace: const Align(
      alignment: Alignment.topRight,
      child: StoryOrnament(
        alignment: Alignment.topRight,
        width: 150,
        height: 70,
        opacity: 0.75,
      ),
    ),
    actionsIconTheme: const IconThemeData(
      size: kRebatikActionIconSize,
      color: AppColors.navbarCream,
    ),
    actionsPadding: const EdgeInsetsDirectional.only(end: 4),
    actions: actions,
  );
}

class ReBatikDrawerButton extends StatelessWidget {
  const ReBatikDrawerButton({super.key});

  @override
  Widget build(BuildContext context) {
    return IconButton(
      tooltip: MaterialLocalizations.of(context).openAppDrawerTooltip,
      padding: EdgeInsets.zero,
      icon: SvgPicture.asset(AppAssets.hamburger, excludeFromSemantics: true),
      onPressed: Scaffold.of(context).openDrawer,
    );
  }
}
