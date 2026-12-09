import 'package:flutter/material.dart';
import 'package:rebatik_mobile/widgets/rebatik_bottom_nav.dart';

import '../../core/constants/app_assets.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_fonts.dart';
import '../../core/widgets/login_guard.dart';
import '../../core/widgets/primary_action_button.dart';
import '../../core/widgets/rebatik_home_app_bar.dart';
import '../../core/widgets/rebatik_page_background.dart';
import '../../widgets/left_drawer.dart';
import 'fashion_preference_page.dart';
import '../orders/my_orders_page.dart';
import 'saved_design_list_page.dart';

/// Halaman awal Batik Custom ("Discover Your Style in Every Story"), setara
/// dengan home_custom.html di web.
class BatikCustomPage extends StatefulWidget {
  const BatikCustomPage({super.key});

  @override
  State<BatikCustomPage> createState() => _BatikCustomPageState();
}

class _BatikCustomPageState extends State<BatikCustomPage> {
  static const _moods = <String, (String, IconData)>{
    'klasik': ('Klasik', Icons.local_florist_outlined),
    'modern': ('Modern', Icons.auto_awesome_outlined),
    'santai': ('Santai', Icons.eco_outlined),
    'elegan': ('Elegan', Icons.workspace_premium_outlined),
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
      'Temanmu untuk menemukan gaya batik yang paling cocok dengan kamu!';

  String? _mood;

  void _push(Widget page) {
    Navigator.of(context).push(MaterialPageRoute(builder: (_) => page));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      bottomNavigationBar: const ReBatikBottomNav(),
      appBar: const RebatikHomeAppBar(subtitle: 'Batik Custom'),
      drawer: const LeftDrawer(active: DrawerDestination.batikCustom),
      body: ReBatikPageBackground(
        topPadding: 0,
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            _Hero(
              onStart: () {
                if (!requireLogin(
                  context,
                  'Masuk dulu untuk mulai membuat batik custom.',
                )) {
                  return;
                }
                _push(const FashionPreferencePage());
              },
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
              child: Column(
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: _ShortcutCard(
                          icon: Icons.folder_open_outlined,
                          label: 'Desain\nTersimpan',
                          onTap: () => _push(const SavedDesignListPage()),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _ShortcutCard(
                          icon: Icons.inventory_2_outlined,
                          label: 'Pesanan\nSaya',
                          onTap: () => _push(const MyOrdersPage()),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  _KapyCard(
                    text: _mood == null ? _intro : _lines[_mood]!,
                    greeting: _mood == null,
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    alignment: WrapAlignment.center,
                    children: [
                      for (final entry in _moods.entries)
                        ChoiceChip(
                          avatar: Icon(
                            entry.value.$2,
                            size: 18,
                            color: AppColors.homeBrownDark,
                          ),
                          label: Text(entry.value.$1),
                          selected: _mood == entry.key,
                          showCheckmark: false,
                          selectedColor: AppColors.cream,
                          backgroundColor: AppColors.card,
                          side: BorderSide(
                            color: _mood == entry.key
                                ? AppColors.gold
                                : AppColors.upcyclingCardBorder,
                          ),
                          onSelected: (_) => setState(() => _mood = entry.key),
                        ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  const IntrinsicHeight(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Expanded(
                          child: _Feature(
                            icon: Icons.checkroom_outlined,
                            title: 'Personalisasi\nGaya',
                          ),
                        ),
                        VerticalDivider(color: AppColors.border, width: 1),
                        Expanded(
                          child: _Feature(
                            icon: Icons.grid_view_outlined,
                            title: 'Koleksi\nBatik',
                          ),
                        ),
                        VerticalDivider(color: AppColors.border, width: 1),
                        Expanded(
                          child: _Feature(
                            icon: Icons.spa_outlined,
                            title: 'Inspirasi\nBudaya',
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Hero extends StatelessWidget {
  const _Hero({required this.onStart});

  final VoidCallback onStart;

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Container(
          height: 400,
          width: double.infinity,
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [AppColors.homeBrownDark, AppColors.homeBrown],
            ),
          ),
          child: Stack(
            children: [
              // Foto di kanan, memudar ke warna latar di sisi kiri.
              Positioned(
                right: 0,
                top: 0,
                bottom: 0,
                width: MediaQuery.of(context).size.width * 0.62,
                child: ShaderMask(
                  blendMode: BlendMode.dstIn,
                  shaderCallback: (rect) => const LinearGradient(
                    begin: Alignment.centerLeft,
                    end: Alignment.centerRight,
                    colors: [Colors.transparent, Colors.black],
                    stops: [0, 0.55],
                  ).createShader(rect),
                  child: Image.asset(
                    'assets/images/custom/fashion-women.jpg',
                    fit: BoxFit.cover,
                    alignment: Alignment.topCenter,
                    errorBuilder: (context, error, stackTrace) =>
                        const SizedBox.shrink(),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(22, 26, 22, 56),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'ReBatik · Style Discovery',
                      style: TextStyle(
                        color: AppColors.navbarText,
                        fontSize: 13,
                      ),
                    ),
                    const SizedBox(height: 10),
                    const Text(
                      'Discover\nYour Style',
                      style: TextStyle(
                        color: AppColors.navbarCream,
                        fontFamily: AppFonts.garamond,
                        fontStyle: FontStyle.italic,
                        fontSize: 44,
                        fontWeight: FontWeight.bold,
                        height: 1.0,
                      ),
                    ),
                    const Text(
                      'in Every Story',
                      style: TextStyle(
                        color: AppColors.homeGoldLight,
                        fontFamily: AppFonts.garamond,
                        fontStyle: FontStyle.italic,
                        fontSize: 40,
                        fontWeight: FontWeight.bold,
                        height: 1.1,
                      ),
                    ),
                    const SizedBox(height: 14),
                    SizedBox(
                      width: MediaQuery.of(context).size.width * 0.58,
                      child: const Text(
                        'Temukan gaya yang merefleksikan kepribadianmu melalui keindahan batik Nusantara.',
                        style: TextStyle(
                          color: AppColors.navbarText,
                          fontSize: 14,
                          height: 1.45,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        Positioned(
          left: 40,
          right: 40,
          bottom: 4,
          child: PrimaryActionButton(
            label: 'Mulai Custom',
            trailingIcon: Icons.arrow_forward,
            expand: true,
            onPressed: onStart,
          ),
        ),
        const SizedBox(height: 422),
      ],
    );
  }
}

class _ShortcutCard extends StatelessWidget {
  const _ShortcutCard({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: onTap,
        child: Ink(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 16),
          decoration: BoxDecoration(
            color: AppColors.card,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: AppColors.upcyclingCardBorder),
            boxShadow: const [
              BoxShadow(
                color: AppColors.cardShadow,
                blurRadius: 8,
                offset: Offset(0, 3),
              ),
            ],
          ),
          child: Row(
            children: [
              Icon(icon, size: 34, color: AppColors.homeBrownDark),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  label,
                  style: const TextStyle(
                    color: AppColors.homeBrownDark,
                    fontWeight: FontWeight.w600,
                    height: 1.25,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _KapyCard extends StatelessWidget {
  const _KapyCard({required this.text, required this.greeting});

  final String text;
  final bool greeting;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.upcyclingCardBorder),
        boxShadow: const [
          BoxShadow(
            color: AppColors.cardShadow,
            blurRadius: 8,
            offset: Offset(0, 3),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Image.asset(AppAssets.shirtMascot, width: 88, height: 88),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (greeting)
                  const Text(
                    'Hai! Aku Kapy. ✦',
                    style: TextStyle(
                      color: AppColors.homeBrownDark,
                      fontFamily: AppFonts.garamond,
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                Text(
                  text,
                  style: const TextStyle(
                    color: AppColors.brownDark,
                    fontSize: 13.5,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Feature extends StatelessWidget {
  const _Feature({required this.icon, required this.title});

  final IconData icon;
  final String title;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Icon(icon, size: 34, color: AppColors.button),
        const SizedBox(height: 6),
        Text(
          title,
          textAlign: TextAlign.center,
          style: const TextStyle(
            color: AppColors.homeBrownDark,
            fontWeight: FontWeight.w600,
            height: 1.25,
          ),
        ),
      ],
    );
  }
}
