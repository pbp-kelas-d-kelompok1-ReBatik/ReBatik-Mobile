import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';

class ImpactMilestoneCard extends StatelessWidget {
  final int current;
  final int target;
  final String title;
  final String description;

  const ImpactMilestoneCard({
    super.key,
    required this.current,
    required this.target,
    required this.title,
    required this.description,
  });

  @override
  Widget build(BuildContext context) {
    final safeTarget = target <= 0 ? 1 : target;
    final progress = (current / safeTarget).clamp(0.0, 1.0);
    final remaining = (target - current).clamp(0, target);

    final reached = current >= target;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [AppColors.homeBrownLight, AppColors.homeBrownDark],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(21),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(11),
                decoration: BoxDecoration(
                  color: AppColors.homeGoldLight.withValues(alpha: 0.18),
                  borderRadius: BorderRadius.circular(13),
                ),
                child: const Icon(
                  Icons.emoji_events_rounded,
                  color: AppColors.homeGoldLight,
                  size: 27,
                ),
              ),
              const SizedBox(width: 12),
              const Expanded(
                child: Text(
                  'DONATION MILESTONE',
                  style: TextStyle(
                    color: AppColors.homeGoldLight,
                    fontSize: 11,
                    letterSpacing: 1.5,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              if (reached)
                const Icon(
                  Icons.verified_rounded,
                  color: AppColors.homeGoldLight,
                ),
            ],
          ),
          const SizedBox(height: 20),
          Text(
            title,
            style: const TextStyle(
              color: AppColors.creamLight,
              fontSize: 23,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            description,
            style: const TextStyle(
              color: AppColors.navbarText,
              fontSize: 12,
              height: 1.6,
            ),
          ),
          const SizedBox(height: 22),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '$current barang',
                style: const TextStyle(
                  color: AppColors.creamLight,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(
                'Target $target barang',
                style: const TextStyle(
                  color: AppColors.navbarText,
                  fontSize: 11,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 10,
              backgroundColor: Colors.white.withValues(alpha: 0.20),
              valueColor: const AlwaysStoppedAnimation<Color>(
                AppColors.homeGoldLight,
              ),
            ),
          ),
          const SizedBox(height: 12),
          Text(
            reached
                ? 'Selamat! Target kontribusi telah tercapai!'
                : 'Tinggal $remaining barang lagi menuju target!',
            style: const TextStyle(
              color: AppColors.homeGoldLight,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
