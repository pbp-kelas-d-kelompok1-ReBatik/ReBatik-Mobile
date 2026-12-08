import 'package:flutter/material.dart';
import 'package:rebatik_mobile/widgets/rebatik_bottom_nav.dart';

import '../../core/widgets/rebatik_app_bar.dart';
import '../../core/widgets/rebatik_page_background.dart';
import '../../widgets/left_drawer.dart';
import '../auth/login_page.dart';
import '../auth/services/auth_service.dart';
import 'rewards_history_view.dart';
import 'rewards_overview.dart';
import 'rewards_service.dart';
import 'rewards_summary.dart';
import 'rewards_widgets.dart';

class RewardsPage extends StatefulWidget {
  const RewardsPage({this.openHistory = false, super.key});

  final bool openHistory;

  @override
  State<RewardsPage> createState() => _RewardsPageState();
}

class _RewardsPageState extends State<RewardsPage> {
  final _service = const RewardsService();
  Future<RewardsOverview>? _overview;
  late RewardsSection _section;

  @override
  void initState() {
    super.initState();
    _section = widget.openHistory
        ? RewardsSection.history
        : RewardsSection.summary;
    if (AuthSession.isLoggedIn) _overview = _service.fetchOverview();
  }

  void _signIn() =>
      Navigator.of(context)
          .push(MaterialPageRoute<void>(builder: (_) => const LoginPage()));

  Widget? _overviewStatus(AsyncSnapshot<RewardsOverview> snapshot) {
    if (snapshot.hasData) return null;
    if (_overview == null) {
      return TextButton(
        onPressed: _signIn,
        child: const Text('Masuk untuk melihat saldo dan level'),
      );
    }
    if (snapshot.connectionState != ConnectionState.done) {
      return const Text('Memuat saldo dan level…');
    }
    final error = snapshot.error;
    final message = error is RewardsException
        ? error.message
        : 'Saldo dan level tidak dapat dimuat.';
    final requiresLogin = error is RewardsException && error.requiresLogin;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(message),
        TextButton(
          onPressed: requiresLogin
              ? _signIn
              : () {
                  final request = _service.fetchOverview();
                  setState(() {
                    _overview = request;
                  });
                },
          child: Text(requiresLogin ? 'Masuk kembali' : 'Coba lagi'),
        ),
      ],
    );
  }

  void _openSection(RewardsSection section) {
    if (_section == section) return;
    setState(() {
      _section = section;
    });
  }

  Widget _summary() => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: 14,
    children: [
      const RewardsHeading(
        title: 'Points & Rewards',
        description:
            'Tukar poin dari donasi dan upcycling dengan voucher Marketplace.',
      ),
      RewardsTabs(section: _section, onChanged: _openSection),
      FutureBuilder<RewardsOverview>(
        future: _overview,
        builder: (context, snapshot) => RewardsSummary(
          overview: snapshot.data,
          status: _overviewStatus(snapshot),
        ),
      ),
    ],
  );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      bottomNavigationBar: const ReBatikBottomNav(
        selected: ReBatikTab.rewards,
        isTabRoot: true,
      ),
      backgroundColor: Colors.transparent,
      appBar: rebatikAppBar('Points & Rewards', showMenu: true),
      drawer: const LeftDrawer(active: DrawerDestination.rewards),
      body: ReBatikPageBackground(
        child: SizedBox.expand(
          child: SingleChildScrollView(
            key: ValueKey(_section),
            padding: EdgeInsets.fromLTRB(
              20,
              _section == RewardsSection.history ? 20 : 2,
              20,
              24,
            ),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1000),
                child: switch (_section) {
                  RewardsSection.summary => _summary(),
                  RewardsSection.history => RewardsHistoryView(
                    overview: _overview,
                    onSectionChanged: _openSection,
                    onSignIn: _signIn,
                  ),
                },
              ),
            ),
          ),
        ),
      ),
    );
  }
}
