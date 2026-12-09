import 'package:flutter/material.dart';
import 'package:rebatik_mobile/widgets/rebatik_bottom_nav.dart';

import '../../core/theme/app_colors.dart';
import '../../core/widgets/rebatik_app_bar.dart';
import '../../core/widgets/rebatik_page_background.dart';
import '../../widgets/left_drawer.dart';

import '../auth/services/auth_service.dart';
import 'profile_overview.dart';
import 'services/profile_service.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  final _service = const ProfileService();
  Future<ProfileOverview>? _overview;

  @override
  void initState() {
    super.initState();
    if (AuthSession.isLoggedIn) _loadOverview();
  }

  void _loadOverview() {
    _overview = _service.fetchOverview();
  }

  Future<void> _refresh() async {
    if (!AuthSession.isLoggedIn) return;

    final future = _service.fetchOverview();
    setState(() => _overview = future);

    try {
      await future;
    } on ProfileException {
      // FutureBuilder menampilkan error.
    }
  }

  Widget _content() {
    if (!AuthSession.isLoggedIn) {
      return const Center(child: Text('Masuk untuk melihat profil.'));
    }

    if (_overview == null) {
      return const Center(child: CircularProgressIndicator());
    }

    return FutureBuilder<ProfileOverview>(
      future: _overview,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        if (snapshot.hasError) {
          return Text('Profil tidak dapat dimuat: ${snapshot.error}');
        }

        if (!snapshot.hasData) {
          return const Text('Data profil tidak tersedia.');
        }

        return Text('Halo, ${snapshot.requireData.displayName}');
      },
    );
  }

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
        child: RefreshIndicator(
          color: AppColors.homeBrown,
          onRefresh: _refresh,
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.all(20),
            children: [_content()],
          ),
        ),
      ),
    );
  }
}
