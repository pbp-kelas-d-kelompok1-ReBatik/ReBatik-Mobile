import 'rewards_history.dart';
import 'rewards_voucher.dart';

class RewardsOverview {
  const RewardsOverview({
    required this.availablePoints,
    required this.lifetimePoints,
    required this.currentLevel,
    required this.nextLevel,
    required this.levelProgress,
    required this.levelTarget,
    required this.levelProgressPercent,
    this.donatedCount,
    this.upcyclingCount,
    this.savedWeightKg,
    this.featuredVouchers = const [],
    this.recentTransactions = const [],
  });

  factory RewardsOverview.fromJson(Object? json) {
    if (json is! Map<String, dynamic>) {
      throw const FormatException('Invalid rewards overview');
    }
    if (json case {
      'available_points': final int availablePoints,
      'lifetime_points': final int lifetimePoints,
      'current_level': final String currentLevel,
      'next_level': final String? nextLevel,
      'level_progress': final int levelProgress,
      'level_target': final int levelTarget,
      'level_progress_percent': final int levelProgressPercent,
    }) {
      return RewardsOverview(
        availablePoints: availablePoints,
        lifetimePoints: lifetimePoints,
        currentLevel: currentLevel,
        nextLevel: nextLevel,
        levelProgress: levelProgress,
        levelTarget: levelTarget,
        levelProgressPercent: levelProgressPercent,
        donatedCount: switch (json['donated_count']) {
          final int count => count,
          _ => null,
        },
        upcyclingCount: switch (json['upcycling_count']) {
          final int count => count,
          _ => null,
        },
        savedWeightKg: switch (json['saved_weight_kg']) {
          final num weight => weight,
          final String weight => num.tryParse(weight),
          _ => null,
        },
        featuredVouchers: switch (json['featured_vouchers']) {
          final List<dynamic> vouchers =>
            vouchers.map(RewardsVoucher.fromJson).toList(),
          _ => const [],
        },
        recentTransactions: switch (json['recent_transactions']) {
          final List<dynamic> transactions =>
            transactions.map(RewardPointTransaction.fromJson).toList(),
          _ => const [],
        },
      );
    }
    throw const FormatException('Invalid rewards overview');
  }

  final int availablePoints;
  final int lifetimePoints;
  final String currentLevel;
  final String? nextLevel;
  final int levelProgress;
  final int levelTarget;
  final int levelProgressPercent;
  final int? donatedCount;
  final int? upcyclingCount;
  final num? savedWeightKg;
  final List<RewardsVoucher> featuredVouchers;
  final List<RewardPointTransaction> recentTransactions;
}
