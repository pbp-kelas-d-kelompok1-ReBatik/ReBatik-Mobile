import 'package:flutter/material.dart';
import 'package:rebatik_mobile/widgets/rebatik_bottom_nav.dart';

import '../../core/theme/app_colors.dart';
import '../../core/widgets/rebatik_home_app_bar.dart';
import '../../core/widgets/rebatik_page_background.dart';
import '../../widgets/left_drawer.dart';
import '../auth/login_page.dart';
import '../auth/services/auth_service.dart';
import 'models/rewards_history.dart';
import 'models/rewards_overview.dart';
import 'models/rewards_voucher.dart';
import 'services/rewards_service.dart';
import 'widgets/rewards_history_view.dart';
import 'widgets/rewards_redemption_flow.dart';
import 'widgets/rewards_summary.dart';
import 'widgets/rewards_voucher_grid.dart';
import 'widgets/rewards_vouchers_view.dart';
import 'widgets/rewards_widgets.dart';

class RewardsPage extends StatefulWidget {
  const RewardsPage({this.openHistory = false, super.key});

  final bool openHistory;

  @override
  State<RewardsPage> createState() => _RewardsPageState();
}

class _RewardsPageState extends State<RewardsPage> {
  final _service = const RewardsService();
  final _historyKey = GlobalKey<RewardsHistoryViewState>();
  final _vouchersKey = GlobalKey<RewardsVouchersViewState>();
  Future<RewardsOverview>? _overview;
  Future<List<RewardsVoucher>>? _catalog;
  RewardsVoucher? _selectedVoucher;
  late RewardsSection _section;

  @override
  void initState() {
    super.initState();
    _section = widget.openHistory
        ? RewardsSection.history
        : RewardsSection.summary;
    if (AuthSession.isLoggedIn) _loadOverview();
  }

  void _loadOverview() {
    final request = _service.fetchOverview();
    request.ignore();
    _overview = request;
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
    if (_section == section && _selectedVoucher == null) return;
    setState(() {
      _section = section;
      _selectedVoucher = null;
      if (section == RewardsSection.catalog && AuthSession.isLoggedIn) {
        _catalog ??= _service.fetchCatalog();
      }
    });
  }

  void _openRedemption(RewardsVoucher voucher) {
    setState(() => _selectedVoucher = voucher);
  }

  void _refreshAfterRedemption() => setState(() {
    _loadOverview();
    _catalog = null;
  });

  Future<void> _refresh() async {
    if (!AuthSession.isLoggedIn || _selectedVoucher != null) return;
    if (_section == RewardsSection.vouchers) {
      await _vouchersKey.currentState?.refresh();
      return;
    }

    final overview = _service.fetchOverview();
    final catalog = _section == RewardsSection.catalog
        ? _service.fetchCatalog()
        : null;
    setState(() {
      _overview = overview;
      if (_section != RewardsSection.history) _catalog = catalog;
    });
    try {
      await Future.wait<void>([
        overview,
        ?catalog,
        if (_section == RewardsSection.history)
          ?_historyKey.currentState?.refresh(),
      ]);
    } on RewardsException {
      // The active tab displays request errors and its retry action.
    }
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
        builder: (context, snapshot) {
          final overview = snapshot.data;
          final vouchers =
              overview?.featuredVouchers.take(2).toList() ??
              const <RewardsVoucher>[];
          final transactions =
              overview?.recentTransactions.take(3) ??
              const <RewardPointTransaction>[];
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 14,
            children: [
              RewardsSummary(
                overview: overview,
                status: _overviewStatus(snapshot),
              ),
              const RewardsSectionTitle('Katalog Voucher'),
              if (vouchers.isNotEmpty)
                RewardsVoucherGrid(
                  vouchers: vouchers,
                  availablePoints:
                      snapshot.connectionState == ConnectionState.done
                      ? overview?.availablePoints
                      : null,
                  onRedeem: _openRedemption,
                )
              else
                RewardsCard(child: Text(_previewMessage(snapshot, 'voucher'))),
              RewardsSectionButton(
                label: 'Lihat semua voucher',
                onPressed: () => _openSection(RewardsSection.catalog),
              ),
              const RewardsSectionTitle('Riwayat Poin'),
              if (transactions.isNotEmpty)
                RewardsTransactionList(transactions: transactions)
              else
                RewardsCard(
                  child: Text(_previewMessage(snapshot, 'transaksi poin')),
                ),
              RewardsSectionButton(
                label: 'Lihat riwayat',
                onPressed: () => _openSection(RewardsSection.history),
              ),
            ],
          );
        },
      ),
    ],
  );

  String _previewMessage(AsyncSnapshot<RewardsOverview> snapshot, String data) {
    if (_overview == null) return 'Masuk untuk melihat $data.';
    if (snapshot.connectionState != ConnectionState.done) {
      return 'Memuat $data…';
    }
    if (snapshot.hasError) return 'Gagal memuat $data.';
    return 'Belum ada $data.';
  }

  Widget _catalogContent() => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: 14,
    children: [
      const RewardsHeading(
        title: 'Katalog Voucher',
        description: 'Tukar poin dengan voucher Marketplace.',
      ),
      RewardsTabs(section: _section, onChanged: _openSection),
      FutureBuilder<List<RewardsVoucher>>(
        future: _catalog,
        builder: (context, snapshot) {
          if (_catalog == null) {
            return RewardsCard(
              child: TextButton(
                onPressed: _signIn,
                child: const Text('Masuk untuk melihat katalog voucher'),
              ),
            );
          }
          if (snapshot.connectionState != ConnectionState.done) {
            return const RewardsCard(child: Text('Memuat katalog voucher?'));
          }
          if (snapshot.hasError) {
            final error = snapshot.error;
            final requiresLogin =
                error is RewardsException && error.requiresLogin;
            return RewardsCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    error is RewardsException
                        ? error.message
                        : 'Katalog voucher tidak dapat dimuat.',
                  ),
                  TextButton(
                    onPressed: requiresLogin
                        ? _signIn
                        : () {
                            final request = _service.fetchCatalog();
                            setState(() {
                              _catalog = request;
                            });
                          },
                    child: Text(requiresLogin ? 'Masuk kembali' : 'Coba lagi'),
                  ),
                ],
              ),
            );
          }
          final vouchers = snapshot.data ?? const <RewardsVoucher>[];
          return vouchers.isEmpty
              ? const RewardsCard(
                  child: Text('Belum ada voucher yang dapat ditukar.'),
                )
              : FutureBuilder<RewardsOverview>(
                  future: _overview,
                  builder: (context, overviewSnapshot) {
                    final status = _overviewStatus(overviewSnapshot);
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      spacing: 14,
                      children: [
                        if (status != null) RewardsCard(child: status),
                        RewardsVoucherGrid(
                          vouchers: vouchers,
                          availablePoints:
                              overviewSnapshot.connectionState ==
                                  ConnectionState.done
                              ? overviewSnapshot.data?.availablePoints
                              : null,
                          onRedeem: _openRedemption,
                        ),
                      ],
                    );
                  },
                );
        },
      ),
    ],
  );

  @override
  Widget build(BuildContext context) {
    final voucher = _selectedVoucher;
    final canRefresh = voucher == null && AuthSession.isLoggedIn;
    return Scaffold(
      bottomNavigationBar: const ReBatikBottomNav(
        selected: ReBatikTab.rewards,
        isTabRoot: true,
      ),
      backgroundColor: Colors.transparent,
      appBar: const RebatikHomeAppBar(subtitle: 'Points & Rewards'),
      drawer: const LeftDrawer(active: DrawerDestination.rewards),
      body: ReBatikPageBackground(
        child: RefreshIndicator(
          color: AppColors.homeBrown,
          onRefresh: _refresh,
          notificationPredicate: (notification) =>
              canRefresh && defaultScrollNotificationPredicate(notification),
          child: SingleChildScrollView(
            key: ValueKey(voucher ?? _section),
            physics: canRefresh ? const AlwaysScrollableScrollPhysics() : null,
            padding: EdgeInsets.fromLTRB(
              20,
              voucher != null ||
                      _section == RewardsSection.history ||
                      _section == RewardsSection.vouchers
                  ? 20
                  : 2,
              20,
              24,
            ),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1000),
                child: voucher != null
                    ? RewardsRedemptionFlow(
                        voucher: voucher,
                        overview: _overview,
                        overviewStatus: _overviewStatus,
                        redeem: _service.redeemVoucher,
                        onRefresh: _refreshAfterRedemption,
                        onSectionChanged: _openSection,
                        onSignIn: _signIn,
                      )
                    : switch (_section) {
                        RewardsSection.summary => _summary(),
                        RewardsSection.catalog => _catalogContent(),
                        RewardsSection.vouchers => RewardsVouchersView(
                          key: _vouchersKey,
                          onSectionChanged: _openSection,
                          onSignIn: _signIn,
                        ),
                        RewardsSection.history => RewardsHistoryView(
                          key: _historyKey,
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
