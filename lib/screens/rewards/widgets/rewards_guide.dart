import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import 'rewards_widgets.dart';

class RewardsGuide extends StatefulWidget {
  const RewardsGuide({super.key});

  @override
  State<RewardsGuide> createState() => _RewardsGuideState();
}

class _RewardsGuideState extends State<RewardsGuide> {
  var _expanded = true;

  static const _steps = [
    ('01', 'Donasikan kain', 'Ajukan donasi, lalu pilih drop-off atau kurir.'),
    (
      '02',
      'Verifikasi tim',
      'Tim ReBatik menimbang dan memeriksa kondisi kain.',
    ),
    (
      '03',
      'Poin masuk',
      'Poin dihitung dari berat kain dan masuk setelah verifikasi.',
    ),
  ];

  static const _bonuses = [
    ('Bonus donasi pertama bulan ini', '+25'),
    ('Upcycling selesai', '+150'),
  ];

  static const _weightBands = [
    ('Kurang dari 0,5 kg', '+50'),
    ('0,5–2 kg', '+100'),
    ('Lebih dari 2 hingga 5 kg', '+200'),
    ('Lebih dari 5 kg', '+300'),
  ];

  @override
  Widget build(BuildContext context) => RewardsCard(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 8,
      children: [
        Semantics(
          button: true,
          expanded: _expanded,
          child: InkWell(
            onTap: () => setState(() => _expanded = !_expanded),
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 44),
              child: Row(
                spacing: 8,
                children: [
                  const Expanded(
                    child: Text(
                      'Cara Mendapatkan Poin',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  ExcludeSemantics(
                    child: Text(
                      _expanded ? '−' : '+',
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        if (_expanded) ...[
          const Text(
            'Poin masuk ke akun setelah donasi diverifikasi.',
            style: TextStyle(fontSize: 16),
          ),
          for (final (number, title, body) in _steps)
            _GuidePanel(
              child: Row(
                spacing: 8,
                children: [
                  Text(
                    number,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      spacing: 2,
                      children: [
                        Text(
                          title,
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(body, style: const TextStyle(fontSize: 16)),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          _GuidePanel(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 8,
              children: [
                const Text(
                  'Aturan Perolehan Poin',
                  style: TextStyle(fontSize: 19, fontWeight: FontWeight.bold),
                ),
                for (final (label, points) in _bonuses) _RuleRow(label, points),
                const Text(
                  'Poin donasi sesuai berat',
                  style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
                ),
                for (final (label, points) in _weightBands)
                  _RuleRow(label, points),
                const Text(
                  'Poin donasi dihitung dari berat akhir setelah ditimbang dan diverifikasi. '
                  'Bonus 25 poin berlaku untuk donasi pertama yang diverifikasi setiap bulan.',
                  style: TextStyle(color: AppColors.brownMuted, fontSize: 14),
                ),
              ],
            ),
          ),
        ],
      ],
    ),
  );
}

class _GuidePanel extends StatelessWidget {
  const _GuidePanel({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
    decoration: BoxDecoration(
      color: AppColors.homeCreamLight,
      border: Border.all(color: AppColors.upcyclingCardBorder),
      borderRadius: BorderRadius.circular(10),
    ),
    child: child,
  );
}

class _RuleRow extends StatelessWidget {
  const _RuleRow(this.label, this.points);

  final String label;
  final String points;

  @override
  Widget build(BuildContext context) => DefaultTextStyle.merge(
    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
    child: Row(
      spacing: 8,
      children: [
        Expanded(child: Text(label)),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
          decoration: BoxDecoration(
            color: AppColors.upcyclingSoft,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Text(points),
        ),
      ],
    ),
  );
}
