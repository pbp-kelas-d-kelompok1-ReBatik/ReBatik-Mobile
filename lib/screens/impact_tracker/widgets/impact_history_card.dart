import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';

class ImpactHistoryCard extends StatelessWidget {
  final List<dynamic> activities;

  const ImpactHistoryCard({super.key, required this.activities});

  @override
  Widget build(BuildContext context) {
    if (activities.isEmpty) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: AppColors.card,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: AppColors.border),
        ),
        child: const Column(
          children: [
            Icon(Icons.history_rounded, size: 35, color: AppColors.brownMuted),
            SizedBox(height: 10),
            Text(
              'Belum Ada Aktivitas',
              style: TextStyle(
                color: AppColors.brown,
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(height: 5),
            Text(
              'Aktivitas terbaru akan muncul di sini.',
              textAlign: TextAlign.center,
              style: TextStyle(color: AppColors.brownMuted, fontSize: 12),
            ),
          ],
        ),
      );
    }

    return Column(
      children: activities.map((activity) {
        final item = Map<String, dynamic>.from(activity as Map);

        final isDonation = item['kind'] == 'donasi';
        final isDone = item['done'] == true;

        return Container(
          margin: const EdgeInsets.only(bottom: 12),
          padding: const EdgeInsets.all(15),
          decoration: BoxDecoration(
            color: AppColors.card,
            borderRadius: BorderRadius.circular(17),
            border: Border.all(color: AppColors.border),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.all(11),
                decoration: BoxDecoration(
                  color: AppColors.cream,
                  borderRadius: BorderRadius.circular(13),
                ),
                child: Icon(
                  isDonation
                      ? Icons.volunteer_activism_rounded
                      : Icons.recycling_rounded,
                  color: AppColors.button,
                  size: 23,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${item['title'] ?? 'Aktivitas ReBatik'}',
                      style: const TextStyle(
                        color: AppColors.brown,
                        fontWeight: FontWeight.bold,
                        fontSize: 13,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      '${item['kind_label'] ?? ''} • '
                      '${item['quantity'] ?? 0} barang',
                      style: const TextStyle(
                        color: AppColors.brownMuted,
                        fontSize: 11,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${item['date_text'] ?? '-'}',
                      style: const TextStyle(
                        color: AppColors.brownMuted,
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Flexible(
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 9,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: isDone
                        ? Colors.green.withValues(alpha: 0.10)
                        : AppColors.cream,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    '${item['status_label'] ?? '-'}',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: isDone ? Colors.green.shade800 : AppColors.brown,
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      }).toList(),
    );
  }
}
