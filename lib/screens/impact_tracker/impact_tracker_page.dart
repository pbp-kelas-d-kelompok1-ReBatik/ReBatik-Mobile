import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/widgets/rebatik_scaffold.dart';
import 'models/impact_summary.dart';
import 'services/impact_tracker_service.dart';

class ImpactTrackerPage extends StatefulWidget {
  const ImpactTrackerPage({super.key});

  @override
  State<ImpactTrackerPage> createState() => _ImpactTrackerPageState();
}

class _ImpactTrackerPageState extends State<ImpactTrackerPage> {
  final _service = ImpactTrackerService();

  late Future<ImpactSummary> _future;

  String _period = '12';

  @override
  void initState() {
    super.initState();
    _load();
  }

  void _load() {
    _future = _service.fetchSummary(period: _period);
  }

  Future<void> _refresh() async {
    setState(_load);

    try {
      await _future;
    } catch (_) {
      // Error ditampilkan oleh FutureBuilder.
    }
  }

  int _number(dynamic value) {
    if (value is num) return value.toInt();
    return int.tryParse(value.toString()) ?? 0;
  }

  Widget _sectionTitle(String title, String subtitle) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 23,
              fontWeight: FontWeight.bold,
              color: AppColors.brown,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            subtitle,
            style: const TextStyle(
              color: AppColors.brownMuted,
              height: 1.5,
              fontSize: 13,
            ),
          ),
        ],
      ),
    );
  }

  Widget _hero() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        gradient: const LinearGradient(
          colors: [AppColors.homeBrownLight, AppColors.homeBrownDark],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(
            Icons.eco_rounded,
            size: 44,
            color: AppColors.homeGoldLight,
          ),
          const SizedBox(height: 16),
          const Text(
            'IMPACT TRACKER',
            style: TextStyle(
              color: AppColors.homeGoldLight,
              fontSize: 11,
              letterSpacing: 2,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 10),
          const Text(
            'Jejak Kebaikanmu, '
            'Dampak untuk Bumi.',
            style: TextStyle(
              color: AppColors.creamLight,
              fontSize: 30,
              fontWeight: FontWeight.bold,
              height: 1.15,
            ),
          ),
          const SizedBox(height: 12),
          const Text(
            'Setiap pakaian dan kain yang kamu '
            'donasikan mendapat kesempatan kedua. '
            'Mari tumbuhkan kontribusi bersama ReBatik.',
            style: TextStyle(
              color: AppColors.navbarText,
              height: 1.7,
              fontSize: 13,
            ),
          ),
        ],
      ),
    );
  }

  static const _cardPadding = 16.0;
  static const _valueStyle = TextStyle(
    color: AppColors.brown,
    fontSize: 27,
    fontWeight: FontWeight.bold,
  );
  static const _titleStyle = TextStyle(
    color: AppColors.brown,
    fontWeight: FontWeight.bold,
    fontSize: 13,
  );
  static const _descStyle = TextStyle(
    color: AppColors.brownMuted,
    fontSize: 11,
    height: 1.4,
  );

  Widget _statCard(_StatSpec spec) {
    return Container(
      padding: const EdgeInsets.all(_cardPadding),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(spec.icon, color: AppColors.button, size: 27),
          const SizedBox(height: 14),
          Text(spec.value, style: _valueStyle),
          const SizedBox(height: 4),
          Text(spec.title, style: _titleStyle),
          const SizedBox(height: 5),
          Text(spec.description, style: _descStyle),
        ],
      ),
    );
  }

  // Tinggi isi kartu diukur langsung dengan TextPainter, sehingga ikut
  // lebar layar dan ukuran font sistem dan tidak pernah overflow.
  double _measureCard(BuildContext context, _StatSpec spec, double innerWidth) {
    final base = DefaultTextStyle.of(context).style;
    final scaler = MediaQuery.textScalerOf(context);

    double textHeight(String text, TextStyle style) {
      final painter = TextPainter(
        text: TextSpan(text: text, style: base.merge(style)),
        textDirection: Directionality.of(context),
        textScaler: scaler,
      )..layout(maxWidth: innerWidth);
      return painter.height;
    }

    return 27 +
        14 +
        textHeight(spec.value, _valueStyle) +
        4 +
        textHeight(spec.title, _titleStyle) +
        5 +
        textHeight(spec.description, _descStyle);
  }

  Widget _community(Map<String, dynamic> data) {
    final donations = data['donations'] as Map<String, dynamic>;
    final upcycling = data['upcycling'] as Map<String, dynamic>;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _sectionTitle(
          'Dampak Komunitas',
          'Lihat kontribusi seluruh komunitas ReBatik.',
        ),
        _statGrid([
          _StatSpec(
            icon: Icons.volunteer_activism_rounded,
            title: 'Pengajuan Donasi',
            value: '${_number(donations['submissions'])}',
            description: 'Total pengajuan tercatat',
          ),
          _StatSpec(
            icon: Icons.checkroom_rounded,
            title: 'Barang Donasi',
            value: '${_number(donations['items_recorded'])}',
            description: 'Seluruh barang yang diajukan',
          ),
          _StatSpec(
            icon: Icons.check_circle_outline,
            title: 'Barang Selesai',
            value: '${_number(donations['items_completed'])}',
            description: 'Barang berstatus selesai',
          ),
          _StatSpec(
            icon: Icons.people_alt_outlined,
            title: 'Donatur Unik',
            value: '${_number(donations['unique_donors'])}',
            description: 'Berdasarkan email berbeda',
          ),
          _StatSpec(
            icon: Icons.autorenew_rounded,
            title: 'Permintaan Upcycling',
            value: '${_number(upcycling['requests'])}',
            description: 'Tidak termasuk dibatalkan',
          ),
          _StatSpec(
            icon: Icons.recycling_rounded,
            title: 'Produk Upcycling',
            value: '${_number(upcycling['items_completed'])}',
            description: 'Produk yang telah selesai',
          ),
        ]),
      ],
    );
  }

  // Menyusun kartu statistik dua per baris. Tinggi tiap baris dihitung dari
  // kartu tertinggi, jadi teks tidak terpotong di layar sempit.
  Widget _statGrid(List<_StatSpec> specs) {
    const gap = 12.0;

    return LayoutBuilder(
      builder: (context, constraints) {
        final cardWidth = (constraints.maxWidth - gap) / 2;
        // Dikurangi padding kartu dan garis tepi (1px kiri dan kanan).
        final innerWidth = cardWidth - (_cardPadding * 2) - 2;
        final rows = <Widget>[];

        for (var i = 0; i < specs.length; i += 2) {
          final hasPair = i + 1 < specs.length;
          var contentHeight = _measureCard(context, specs[i], innerWidth);
          if (hasPair) {
            final other = _measureCard(context, specs[i + 1], innerWidth);
            if (other > contentHeight) contentHeight = other;
          }
          // Padding + garis tepi + cadangan 2px untuk pembulatan font.
          final rowHeight = contentHeight + (_cardPadding * 2) + 2 + 2;

          rows.add(
            Padding(
              padding: EdgeInsets.only(bottom: i + 2 < specs.length ? gap : 0),
              child: SizedBox(
                height: rowHeight,
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Expanded(child: _statCard(specs[i])),
                    const SizedBox(width: gap),
                    Expanded(
                      child: hasPair
                          ? _statCard(specs[i + 1])
                          : const SizedBox(),
                    ),
                  ],
                ),
              ),
            ),
          );
        }

        return Column(children: rows);
      },
    );
  }

  Widget _personal(Map<String, dynamic>? data) {
    if (data == null) {
      return Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: AppColors.cream,
          borderRadius: BorderRadius.circular(18),
        ),
        child: const Row(
          children: [
            Icon(Icons.person_outline, color: AppColors.brown, size: 30),
            SizedBox(width: 12),
            Expanded(
              child: Text(
                'Masuk ke akun ReBatik untuk melihat '
                'kontribusi upcycling pribadimu.',
                style: TextStyle(color: AppColors.brown, height: 1.5),
              ),
            ),
          ],
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Kontribusi Upcycling Kamu',
            style: TextStyle(
              color: AppColors.brown,
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 16),
          _personalRow('Permintaan aktif & selesai', data['requests']),
          _personalRow('Menunggu / diproses', data['processing']),
          _personalRow('Permintaan selesai', data['completed']),
          _personalRow('Produk selesai dibuat', data['items_completed']),
        ],
      ),
    );
  }

  Widget _personalRow(String label, dynamic value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 9),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: const TextStyle(color: AppColors.brownMuted),
            ),
          ),
          Text(
            '${_number(value)}',
            style: const TextStyle(
              color: AppColors.brown,
              fontWeight: FontWeight.bold,
              fontSize: 18,
            ),
          ),
        ],
      ),
    );
  }

  Widget _chart(Map<String, dynamic> chart) {
    final bars = (chart['bars'] as List).cast<Map<String, dynamic>>();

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
                  ),
                ),
              ),
              DropdownButton<String>(
                value: _period,
                underline: const SizedBox(),
                items: const [
                  DropdownMenuItem(value: '6', child: Text('6 bulan')),
                  DropdownMenuItem(value: '12', child: Text('12 bulan')),
                  DropdownMenuItem(value: 'all', child: Text('Semua')),
                ],
                onChanged: (value) {
                  if (value == null) return;
                  setState(() {
                    _period = value;
                    _load();
                  });
                },
              ),
            ],
          ),
          const SizedBox(height: 14),
          const Wrap(
            spacing: 14,
            children: [
              _Legend(color: AppColors.button, label: 'Selesai'),
              _Legend(color: AppColors.homeGoldLight, label: 'Belum selesai'),
            ],
          ),
          const SizedBox(height: 22),
          if (bars.isEmpty || chart['has_data'] != true)
            const Padding(
              padding: EdgeInsets.all(20),
              child: Center(
                child: Text(
                  'Belum ada data donasi pada periode ini.',
                  textAlign: TextAlign.center,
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
                  final bar = bars[index];
                  final peak = _number(chart['peak']);
                  final total = _number(bar['total']);
                  final done = _number(bar['completed']);
                  final progress = _number(bar['in_progress']);

                  final ratio = peak == 0 ? 0.0 : total / peak;

                  return SizedBox(
                    width: 40,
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
                            child: FractionallySizedBox(
                              heightFactor: ratio.clamp(0.02, 1.0),
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(7),
                                child: Column(
                                  children: [
                                    Expanded(
                                      flex: progress,
                                      child: Container(
                                        color: AppColors.homeGoldLight,
                                      ),
                                    ),
                                    Expanded(
                                      flex: done,
                                      child: Container(color: AppColors.button),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 7),
                        Text(
                          '${bar['label']}',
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

  Widget _journeys(List<dynamic> journeys) {
    return Column(
      children: journeys.map((journey) {
        final data = journey as Map<String, dynamic>;
        final stages = data['stages'] as List;

        return Container(
          width: double.infinity,
          margin: const EdgeInsets.only(bottom: 14),
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: AppColors.card,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: AppColors.border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '${data['title']}',
                style: const TextStyle(
                  color: AppColors.brown,
                  fontWeight: FontWeight.bold,
                  fontSize: 18,
                ),
              ),
              const SizedBox(height: 16),
              ...stages.map((stage) {
                final item = stage as Map<String, dynamic>;

                return Padding(
                  padding: const EdgeInsets.only(bottom: 13),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(
                        Icons.check_circle_outline,
                        color: AppColors.button,
                        size: 21,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '${item['label']}',
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                color: AppColors.brown,
                              ),
                            ),
                            const SizedBox(height: 3),
                            Text(
                              '${item['description']}',
                              style: const TextStyle(
                                color: AppColors.brownMuted,
                                fontSize: 12,
                                height: 1.4,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Text(
                        '${_number(item['count'])}',
                        style: const TextStyle(
                          color: AppColors.brown,
                          fontWeight: FontWeight.bold,
                          fontSize: 18,
                        ),
                      ),
                    ],
                  ),
                );
              }),
            ],
          ),
        );
      }).toList(),
    );
  }

  Widget _activity(List<dynamic> activities) {
    if (activities.isEmpty) {
      return const Text('Belum ada aktivitas terbaru.');
    }

    return Column(
      children: activities.map((activity) {
        final item = activity as Map<String, dynamic>;

        return Container(
          margin: const EdgeInsets.only(bottom: 10),
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: AppColors.card,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.border),
          ),
          child: Row(
            children: [
              CircleAvatar(
                backgroundColor: AppColors.cream,
                child: Icon(
                  item['kind'] == 'donasi'
                      ? Icons.volunteer_activism
                      : Icons.recycling,
                  color: AppColors.brown,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${item['title']}',
                      style: const TextStyle(
                        color: AppColors.brown,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${item['quantity']} barang • ${item['date_text']}',
                      style: const TextStyle(
                        color: AppColors.brownMuted,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 5),
              Flexible(
                child: Text(
                  '${item['status_label']}',
                  textAlign: TextAlign.end,
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    color: item['done'] == true
                        ? Colors.green.shade800
                        : AppColors.brownMuted,
                  ),
                ),
              ),
            ],
          ),
        );
      }).toList(),
    );
  }

  Widget _content(ImpactSummary data) {
    final community = data.community;

    return RefreshIndicator(
      color: AppColors.brown,
      onRefresh: _refresh,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(20),
        children: [
          _hero(),
          const SizedBox(height: 28),
          _community(community),
          const SizedBox(height: 28),
          _sectionTitle(
            'Kontribusi Pribadi',
            'Ringkasan aktivitas upcycling akunmu.',
          ),
          _personal(data.personal),
          const SizedBox(height: 28),
          _sectionTitle(
            'Perjalanan Kontribusi',
            'Pantau proses donasi dan upcycling komunitas.',
          ),
          _journeys(data.journeys),
          const SizedBox(height: 18),
          _sectionTitle(
            'Perkembangan Donasi',
            'Barang yang diajukan setiap bulan dan status terkininya.',
          ),
          _chart(data.chart),
          const SizedBox(height: 28),
          _sectionTitle('Aktivitas Terbaru', 'Perkembangan kegiatan ReBatik.'),
          _activity(data.recentActivity),
          const SizedBox(height: 35),
          Container(
            padding: const EdgeInsets.all(22),
            decoration: BoxDecoration(
              color: AppColors.homeBrown,
              borderRadius: BorderRadius.circular(20),
            ),
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Icons.favorite, color: AppColors.homeGoldLight, size: 30),
                SizedBox(height: 12),
                Text(
                  'Your Journey Matters!',
                  style: TextStyle(
                    color: AppColors.creamLight,
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: 8),
                Text(
                  'Setiap kontribusi memiliki arti. '
                  'Terus dukung gerakan pengurangan limbah '
                  'tekstil bersama ReBatik.',
                  style: TextStyle(color: AppColors.navbarText, height: 1.6),
                ),
              ],
            ),
          ),
          const SizedBox(height: 25),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ReBatikScaffold(
      title: 'Impact Tracker',
      body: FutureBuilder<ImpactSummary>(
        future: _future,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(color: AppColors.brown),
            );
          }

          if (snapshot.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(25),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.cloud_off_outlined,
                      size: 55,
                      color: AppColors.brownMuted,
                    ),
                    const SizedBox(height: 15),
                    const Text(
                      'Gagal Memuat Impact Tracker',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 18,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      snapshot.error.toString(),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 18),
                    FilledButton(
                      onPressed: _refresh,
                      child: const Text('Coba Lagi'),
                    ),
                  ],
                ),
              ),
            );
          }

          final data = snapshot.data;

          if (data == null) {
            return const Center(child: Text('Data tidak tersedia.'));
          }

          return _content(data);
        },
      ),
    );
  }
}

class _Legend extends StatelessWidget {
  final Color color;
  final String label;

  const _Legend({required this.color, required this.label});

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

class _StatSpec {
  const _StatSpec({
    required this.icon,
    required this.title,
    required this.value,
    required this.description,
  });

  final IconData icon;
  final String title;
  final String value;
  final String description;
}
