import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';

class ImpactChart extends StatelessWidget {
  final Map<String, dynamic> chart;
  final String period;
  final ValueChanged<String> onPeriodChanged;

  const ImpactChart({
    super.key,
    required this.chart,
    required this.period,
    required this.onPeriodChanged,
  });

  int _number(dynamic value) {
    if (value is num) return value.toInt();
    return int.tryParse('$value') ?? 0;
  }

  @override
  Widget build(BuildContext context) {
    final bars = (chart['bars'] as List? ?? [])
        .whereType<Map>()
        .map((item) => Map<String, dynamic>.from(item))
        .toList();

    final peak = _number(chart['peak']);

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Expanded(
                child: Text(
                  'Barang Donasi per Bulan',
                  style: TextStyle(
                    color: AppColors.brown,
                    fontWeight: FontWeight.bold,
                    fontSize: 15,
                  ),
                ),
              ),
              DropdownButton<String>(
                value: period,
                underline: const SizedBox(),
                items: const [
                  DropdownMenuItem(value: '6', child: Text('6 bulan')),
                  DropdownMenuItem(value: '12', child: Text('12 bulan')),
                  DropdownMenuItem(value: 'all', child: Text('Semua')),
                ],
                onChanged: (value) {
                  if (value != null) {
                    onPeriodChanged(value);
                  }
                },
              ),
            ],
          ),
          const SizedBox(height: 14),
          const Wrap(
            spacing: 14,
            children: [
              _ChartLegend(color: AppColors.button, label: 'Selesai'),
              _ChartLegend(
                color: AppColors.homeGoldLight,
                label: 'Belum selesai',
              ),
            ],
          ),
          const SizedBox(height: 22),
          if (bars.isEmpty || chart['has_data'] != true)
            const SizedBox(
              height: 140,
              child: Center(
                child: Text(
                  'Belum ada data donasi pada periode ini.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: AppColors.brownMuted),
                ),
              ),
            )
          else
            SizedBox(
              height: 190,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: bars.length,
                separatorBuilder: (_, _) => const SizedBox(width: 13),
                itemBuilder: (context, index) {
                  final item = bars[index];

                  final total = _number(item['total']);
                  final completed = _number(item['completed']);

                  final inProgress = _number(item['in_progress']);

                  final height = peak == 0 ? 0.0 : 130 * total / peak;

                  final completedHeight = total == 0
                      ? 0.0
                      : height * completed / total;

                  final pendingHeight = total == 0
                      ? 0.0
                      : height * inProgress / total;

                  return SizedBox(
                    width: 42,
                    child: Column(
                      children: [
                        Text(
                          '$total',
                          style: const TextStyle(
                            fontSize: 11,
                            color: AppColors.brown,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Expanded(
                          child: Align(
                            alignment: Alignment.bottomCenter,
                            child: SizedBox(
                              height: height,
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.end,
                                children: [
                                  if (pendingHeight > 0)
                                    Container(
                                      height: pendingHeight,
                                      decoration: const BoxDecoration(
                                        color: AppColors.homeGoldLight,
                                        borderRadius: BorderRadius.vertical(
                                          top: Radius.circular(5),
                                        ),
                                      ),
                                    ),
                                  if (completedHeight > 0)
                                    Container(
                                      height: completedHeight,
                                      color: AppColors.button,
                                    ),
                                ],
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 7),
                        Text(
                          '${item['label'] ?? ''}',
                          style: const TextStyle(
                            fontSize: 11,
                            color: AppColors.brownMuted,
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
        ],
      ),
    );
  }
}

class _ChartLegend extends StatelessWidget {
  final Color color;
  final String label;

  const _ChartLegend({required this.color, required this.label});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 9,
          height: 9,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 5),
        Text(
          label,
          style: const TextStyle(fontSize: 11, color: AppColors.brownMuted),
        ),
      ],
    );
  }
}
