import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../auth/services/auth_service.dart';
import '../../marketplace/marketplace_style.dart' show formatShortDate;
import '../models/rewards_history.dart';
import '../models/rewards_overview.dart';
import '../services/rewards_service.dart';
import '../utils/rewards_format.dart';
import 'rewards_widgets.dart';

class RewardsHistoryView extends StatefulWidget {
  const RewardsHistoryView({
    required this.overview,
    required this.onSectionChanged,
    required this.onSignIn,
    super.key,
  });

  final Future<RewardsOverview>? overview;
  final ValueChanged<RewardsSection> onSectionChanged;
  final VoidCallback onSignIn;

  @override
  State<RewardsHistoryView> createState() => RewardsHistoryViewState();
}

class RewardsHistoryViewState extends State<RewardsHistoryView> {
  final _service = const RewardsService();
  final _transactions = <RewardPointTransaction>[];
  var _page = 1;
  var _hasNext = false;
  Future<RewardsHistoryPageData>? _pending;
  var _reloadOnRetry = false;
  RewardsException? _error;

  @override
  void initState() {
    super.initState();
    if (AuthSession.isLoggedIn) _load();
  }

  Future<void> refresh() => _load(reload: true);

  Future<void> _load({bool reload = false}) async {
    if (_pending != null && !reload) return;
    final page = reload ? 1 : _page;
    final request = _service.fetchHistory(page: page);
    setState(() {
      _pending = request;
      _error = null;
    });
    try {
      final result = await request;
      if (!mounted || _pending != request) return;
      setState(() {
        if (reload) _transactions.clear();
        _transactions.addAll(result.transactions);
        _hasNext = result.hasNext;
        _page = page + 1;
        _pending = null;
      });
    } on RewardsException catch (error) {
      if (!mounted || _pending != request) return;
      setState(() {
        _error = error;
        _reloadOnRetry = reload;
        _pending = null;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 14,
      children: [
        const RewardsHeading(
          title: 'Riwayat Poin',
          description: 'Lihat poin yang masuk dan keluar.',
        ),
        RewardsTabs(
          section: RewardsSection.history,
          onChanged: widget.onSectionChanged,
        ),
        RewardsCard(
          child: FutureBuilder<RewardsOverview>(
            future: widget.overview,
            builder: (context, snapshot) {
              final points = snapshot.data?.availablePoints;
              final label = points == null
                  ? 'Saldo tersedia · —'
                  : 'Saldo tersedia · ${formatRewardPoints(points)} poin';
              return Text(
                label,
                style: const TextStyle(
                  color: AppColors.navbarInk,
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              );
            },
          ),
        ),
        RewardsTransactionList(transactions: _transactions, footer: _status()),
      ],
    );
  }

  Widget? _status() {
    if (!AuthSession.isLoggedIn) {
      return TextButton(
        onPressed: widget.onSignIn,
        child: const Text('Masuk untuk melihat riwayat poin'),
      );
    }
    if (_pending != null) return const Text('Memuat riwayat poin…');
    if (_error case final error?) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(error.message),
          TextButton(
            onPressed: error.requiresLogin
                ? widget.onSignIn
                : () => _load(reload: _reloadOnRetry),
            child: Text(error.requiresLogin ? 'Masuk kembali' : 'Coba lagi'),
          ),
        ],
      );
    }
    if (_transactions.isEmpty) return const Text('Belum ada transaksi poin.');
    if (_hasNext) {
      return TextButton(onPressed: _load, child: const Text('Muat lagi'));
    }
    return null;
  }
}

class RewardsTransactionList extends StatelessWidget {
  const RewardsTransactionList({
    required this.transactions,
    this.footer,
    super.key,
  });

  final Iterable<RewardPointTransaction> transactions;
  final Widget? footer;

  @override
  Widget build(BuildContext context) => RewardsCard(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 8,
      children: [
        for (final transaction in transactions) _TransactionRow(transaction),
        ?footer,
      ],
    ),
  );
}

class _TransactionRow extends StatelessWidget {
  const _TransactionRow(this.transaction);

  final RewardPointTransaction transaction;

  @override
  Widget build(BuildContext context) {
    final points = transaction.points;
    final description = transaction.description.isNotEmpty
        ? transaction.description
        : switch (transaction.kind) {
            'donation' => 'Donasi kain terverifikasi',
            'monthly_donation_bonus' => 'Bonus donasi bulanan',
            'upcycling_completed' => 'Upcycling selesai',
            'redemption' => 'Tukar voucher',
            'reward_refunded' => 'Pengembalian poin',
            _ => 'Transaksi poin',
          };
    return Row(
      spacing: 8,
      children: [
        Expanded(
          flex: 3,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                description,
                style: const TextStyle(
                  color: AppColors.navbarInk,
                  fontSize: 17,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(
                formatShortDate(transaction.createdAt),
                style: const TextStyle(
                  color: AppColors.brownMuted,
                  fontSize: 14,
                ),
              ),
            ],
          ),
        ),
        Flexible(
          child: Align(
            alignment: AlignmentDirectional.centerEnd,
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                '${points > 0 ? '+' : ''}${formatRewardPoints(points)}',
                style: const TextStyle(
                  color: AppColors.navbarInk,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
