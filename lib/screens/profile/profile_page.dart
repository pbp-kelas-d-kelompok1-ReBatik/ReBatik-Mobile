import 'package:flutter/material.dart';
import 'package:rebatik_mobile/widgets/rebatik_bottom_nav.dart';

import '../../core/theme/app_colors.dart';
import '../../core/widgets/rebatik_app_bar.dart';
import '../../core/widgets/rebatik_page_background.dart';
import '../../widgets/left_drawer.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      drawer: const LeftDrawer(active: DrawerDestination.none),
      backgroundColor: Colors.transparent,
      appBar: rebatikAppBar('Profil', showMenu: true),
      bottomNavigationBar: const ReBatikBottomNav(
        selected: ReBatikTab.profile,
        isTabRoot: true,
      ),
      body: ReBatikPageBackground(
        child: const Center(child: Text('Halaman Profil')),
      ),
    );
  }
}
