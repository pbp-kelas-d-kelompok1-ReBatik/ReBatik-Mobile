import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../constants/app_assets.dart';
import 'rebatik_logo_badge.dart';
import '../theme/app_gradients.dart';

/// Membuat AppBar bersama dengan identitas navbar ReBatik.
AppBar rebatikAppBar(
  String title, {
  List<Widget>? actions,
  Widget? titleWidget,
  double? toolbarHeight,
  bool showMenu = false,
  // Menampilkan logo ReBatik bulat berbingkai emas sebelum judul.
  bool showLogo = true,
}) {
  return AppBar(
    title:
        titleWidget ??
        (showLogo
            ? Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const RebatikLogoBadge(),
                  const SizedBox(width: 10),
                  Flexible(
                    child: Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              )
            : Text(title)),
    toolbarHeight: toolbarHeight ?? kRebatikToolbarHeight,
    leading: showMenu ? const ReBatikDrawerButton() : null,
    flexibleSpace: const DecoratedBox(
      decoration: BoxDecoration(gradient: AppGradients.navbar),
    ),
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
