import 'package:flutter/material.dart';

import '../../core/constants/app_assets.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_fonts.dart';
import '../../core/widgets/primary_action_button.dart';
import '../../core/widgets/rebatik_app_bar.dart';
import '../../widgets/left_drawer.dart';
import 'fashion_preference_page.dart';
import 'order_history_page.dart';
import 'saved_design_list_page.dart';
import 'widgets/custom_widgets.dart';

/// Halaman awal Batik Custom ("Discover Your Style in Every Story"), setara
/// dengan home_custom.html di web.
class BatikCustomPage extends StatefulWidget {
  const BatikCustomPage({super.key});

  @override
  State<BatikCustomPage> createState() => _BatikCustomPageState();
}

class _BatikCustomPageState extends State<BatikCustomPage> {
  static const _moods = {
    'klasik': 'Klasik',
    'modern': 'Modern',
    'santai': 'Santai',
    'elegan': 'Elegan',
  };

  static const _lines = {
    'klasik':
        'Wah, kamu tipe yang suka yang abadi, ya? Aku kasih tahu satu rahasia: parang dan kawung itu nggak pernah ketinggalan zaman. Tampil rapi, tapi tetap ada ceritanya.',
    'modern':
        'Suka yang simpel tapi nggak membosankan? Aku juga! Coba potongan bersih dengan satu motif yang berani. Batik jadi terasa segar, dan enak dipakai tiap hari.',
    'santai':
        'Santai itu bukan berarti asal, lho. Pilih motif yang ceria dan bahan yang adem, jadi kamu tetap nyaman dan tetap punya karakter. Aku bantu cariin, yuk!',
    'elegan':
        'Kamu memperhatikan detail, ya. Warna sogan yang hangat dan mega mendung yang tenang itu pas banget buat kesan berkelas yang nggak berlebihan.',
  };

  static const _intro =
      'Hai! Aku Kapy. Temanmu untuk menemukan gaya batik yang paling cocok dengan kamu!';

  String? _mood;

  void _push(Widget page) {
    Navigator.of(context).push(MaterialPageRoute(builder: (_) => page));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: rebatikAppBar('Batik Custom'),
      drawer: const LeftDrawer(),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const CustomHeader(
            eyebrow: 'ReBatik · Style Discovery',
            title: 'Discover Your Style in Every Story',
            subtitle:
                'Temukan gaya yang merefleksikan kepribadianmu melalui keindahan batik Nusantara.',
          ),
          const SizedBox(height: 20),
          PrimaryActionButton(
            label: 'Mulai Custom',
            trailingIcon: Icons.arrow_forward,
            expand: true,
            onPressed: () => _push(const FashionPreferencePage()),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => _push(const SavedDesignListPage()),
                  icon: const Icon(Icons.collections_bookmark_outlined),
                  label: const Text('Desain Tersimpan'),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => _push(const OrderHistoryPage()),
                  icon: const Icon(Icons.receipt_long_outlined),
                  label: const Text('Riwayat Pesanan'),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          SectionCard(
            child: Column(
              children: [
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: AppColors.creamLight,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Text(
                    '✦ ${_mood == null ? _intro : _lines[_mood]!}',
                    style: const TextStyle(
                      color: AppColors.brownDark,
                      height: 1.45,
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Image.asset(AppAssets.shirtMascot, height: 170),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  alignment: WrapAlignment.center,
                  children: [
                    for (final entry in _moods.entries)
                      ChoiceChip(
                        label: Text(entry.value),
                        selected: _mood == entry.key,
                        selectedColor: AppColors.cream,
                        backgroundColor: Colors.white,
                        side: BorderSide(
                          color: _mood == entry.key
                              ? AppColors.button
                              : AppColors.border,
                        ),
                        onSelected: (_) => setState(() => _mood = entry.key),
                      ),
                  ],
                ),
                const SizedBox(height: 8),
                const Text(
                  'Coba pilih suasana gayamu',
                  style: TextStyle(color: AppColors.brownMuted, fontSize: 12),
                ),
              ],
            ),
          ),
          const _Feature(
            icon: Icons.local_florist_outlined,
            title: 'Personalisasi Gaya',
            text: 'Temukan style yang sesuai denganmu.',
          ),
          const _Feature(
            icon: Icons.grid_view_outlined,
            title: 'Koleksi Batik',
            text: 'Jelajahi motif Nusantara.',
          ),
          const _Feature(
            icon: Icons.spa_outlined,
            title: 'Inspirasi Budaya',
            text: 'Kenali cerita di balik motif.',
          ),
        ],
      ),
    );
  }
}

class _Feature extends StatelessWidget {
  const _Feature({required this.icon, required this.title, required this.text});

  final IconData icon;
  final String title;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        children: [
          CircleAvatar(
            backgroundColor: AppColors.card,
            child: Icon(icon, color: AppColors.button),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: AppColors.brownDark,
                    fontFamily: AppFonts.garamond,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  text,
                  style: const TextStyle(color: AppColors.brownMuted),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
