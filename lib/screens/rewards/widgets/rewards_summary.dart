import 'package:flutter/material.dart';

import '../../../core/constants/app_assets.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_fonts.dart';
import '../utils/rewards_format.dart';
import 'rewards_guide.dart';
import '../models/rewards_overview.dart';
import 'rewards_widgets.dart';

class RewardsSummary extends StatelessWidget {
  const RewardsSummary({
    required this.overview,
    required this.status,
    super.key,
  });

  final RewardsOverview? overview;
  final Widget? status;

  @override
  Widget build(BuildContext context) {
    final data = overview;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 14,
      children: [
        _BalanceCard(overview: data, status: status),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 8,
          children: [
            Expanded(
              child: _Contribution(
                _count(data?.donatedCount),
                'Kain didonasikan',
              ),
            ),
            Expanded(
              child: _Contribution(
                _count(data?.upcyclingCount),
                'Upcycling selesai',
              ),
            ),
            Expanded(
              child: _Contribution(
                _weight(data?.savedWeightKg),
                'Kain terselamatkan',
              ),
            ),
          ],
        ),
        const RewardsGuide(),
      ],
    );
  }

  String _count(int? value) => value == null ? '—' : formatRewardPoints(value);

  String _weight(num? value) {
    if (value == null) return '—';
    final amount = value == value.truncate()
        ? formatRewardPoints(value.toInt())
        : value.toString().replaceFirst('.', ',');
    return '$amount kg';
  }
}

class _BalanceCard extends StatelessWidget {
  const _BalanceCard({required this.overview, required this.status});

  final RewardsOverview? overview;
  final Widget? status;

  @override
  Widget build(BuildContext context) {
    final data = overview;
    final next = data?.nextLevel;
    return RewardsCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 8,
        children: [
          Row(
            spacing: 8,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: 2,
                  children: [
                    const Text(
                      'POIN TERSEDIA',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    FittedBox(
                      alignment: AlignmentDirectional.centerStart,
                      fit: BoxFit.scaleDown,
                      child: Text(
                        data == null
                            ? '—'
                            : '${formatRewardPoints(data.availablePoints)} poin',
                        style: const TextStyle(
                          fontSize: 36,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    if (data != null)
                      Text(
                        data.currentLevel,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                  ],
                ),
              ),
              ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: SizedBox.square(
                  dimension: 76,
                  child: Transform.scale(
                    scale: 1.5,
                    alignment: const Alignment(0, 0.22),
                    child: Image.asset(
                      AppAssets.happyMascot,
                      fit: BoxFit.contain,
                      excludeFromSemantics: true,
                    ),
                  ),
                ),
              ),
            ],
          ),
          ?status,
          if (data != null) ...[
            Text(
              next == null
                  ? 'Kamu sudah mencapai level tertinggi.'
                  : 'Menuju $next · ${formatRewardPoints(data.levelProgress)} / '
                        '${formatRewardPoints(data.levelTarget)} poin',
              style: const TextStyle(color: AppColors.brownMuted, fontSize: 15),
            ),
            LinearProgressIndicator(
              value: (data.levelProgressPercent / 100).clamp(0.0, 1.0),
              semanticsLabel:
                  'Progres level Penenun. Total diperoleh '
                  '${formatRewardPoints(data.lifetimePoints)} poin',
              minHeight: 7,
              color: AppColors.navbarCopperDark,
              backgroundColor: AppColors.upcyclingCardBorder,
              borderRadius: BorderRadius.circular(4),
            ),
          ],
          const Text(
            'Pemula · 0   /   Mahir · 2.000   /   Ahli · 5.000',
            style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }
}

class _Contribution extends StatelessWidget {
  const _Contribution(this.value, this.label);

  final String value;
  final String label;

  @override
  Widget build(BuildContext context) => RewardsCard(
    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
    child: ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 66),
      child: Column(
        spacing: 4,
        children: [
          Text(
            value,
            style: const TextStyle(
              fontFamily: AppFonts.plusJakartaSans,
              fontSize: 22,
              height: 1.18,
              fontWeight: FontWeight.bold,
            ),
            textAlign: TextAlign.center,
          ),
          Text(
            label,
            style: const TextStyle(
              color: AppColors.brownMuted,
              fontSize: 14,
              height: 1.22,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    ),
  );
}
