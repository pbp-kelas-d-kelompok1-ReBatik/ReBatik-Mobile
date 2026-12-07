import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../constants/app_assets.dart';
import '../theme/app_gradients.dart';

/// Membuat AppBar bersama dengan identitas navbar ReBatik.
AppBar rebatikAppBar(
  String title, {
  List<Widget>? actions,
  Widget? titleWidget,
  double? toolbarHeight,
  bool showMenu = false,
}) {
  return AppBar(
    title: titleWidget ?? Text(title),
    toolbarHeight: toolbarHeight,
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
      icon: SvgPicture.asset(
        AppAssets.hamburger,
        excludeFromSemantics: true,
      ),
      onPressed: Scaffold.of(context).openDrawer,
    );
  }
}
