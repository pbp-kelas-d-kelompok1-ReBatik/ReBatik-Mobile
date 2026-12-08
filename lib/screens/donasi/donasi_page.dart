import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_fonts.dart';
import '../../core/widgets/login_guard.dart';
import '../../core/widgets/rebatik_app_bar.dart';
import '../../core/widgets/rebatik_backdrop.dart';
import '../../core/widgets/rebatik_logo_badge.dart';
import '../../widgets/left_drawer.dart';
import '../../widgets/rebatik_bottom_nav.dart';

import 'donasi_form_page.dart';
import 'donasi_history_page.dart';
import 'widgets/donasi_hero.dart';

class DonasiPage extends StatelessWidget {
  const DonasiPage({super.key});

  void _openForm(BuildContext context) {
    if (!requireLogin(context, 'Masuk terlebih dahulu untuk berdonasi.')) {
      return;
    }

    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const DonasiFormPage()),
    );
  }

  void _openHistory(BuildContext context) {
    if (!requireLogin(context, 'Masuk untuk melihat riwayat donasi.')) {
      return;
    }

    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const DonasiHistoryPage()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      drawer: const LeftDrawer(active: DrawerDestination.donasi),
      bottomNavigationBar: const ReBatikBottomNav(),
      appBar: AppBar(
        leading: const ReBatikDrawerButton(),
        toolbarHeight: kRebatikToolbarHeight,
        title: const Row(
          children: [
            RebatikLogoBadge(),
            SizedBox(width: 10),
            Text('Donasi', style: TextStyle(fontWeight: FontWeight.bold)),
          ],
        ),
        backgroundColor: AppColors.homeBrown,
        foregroundColor: AppColors.creamLight,
      ),
      body: ReBatikBackdrop(
        child: SafeArea(
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              DonasiHero(onDonate: () => _openForm(context)),

              const SizedBox(height: 26),

              const Text(
                'Apa yang Bisa Didonasikan?',
                style: TextStyle(
                  fontFamily: AppFonts.garamond,
                  fontSize: 26,
                  fontWeight: FontWeight.bold,
                  color: AppColors.brown,
                ),
              ),

              const SizedBox(height: 8),

              const Text(
                'Pilih pakaian atau kain yang ingin '
                'kamu manfaatkan kembali.',
                style: TextStyle(color: AppColors.brownMuted, height: 1.5),
              ),

              const SizedBox(height: 16),

              GridView.count(
                crossAxisCount: 2,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                childAspectRatio: 1.5,
                physics: const NeverScrollableScrollPhysics(),
                shrinkWrap: true,
                children: const [
                  _CategoryCard(
                    icon: Icons.checkroom_rounded,
                    title: 'Pakaian',
                  ),
                  _CategoryCard(
                    icon: Icons.layers_rounded,
                    title: 'Kain Bekas',
                  ),
                  _CategoryCard(
                    icon: Icons.dry_cleaning_rounded,
                    title: 'Hijab & Aksesori',
                  ),
                  _CategoryCard(
                    icon: Icons.inventory_2_outlined,
                    title: 'Lainnya',
                  ),
                ],
              ),

              const SizedBox(height: 26),

              const Text(
                'Cara Berdonasi',
                style: TextStyle(
                  fontFamily: AppFonts.garamond,
                  fontSize: 26,
                  fontWeight: FontWeight.bold,
                  color: AppColors.brown,
                ),
              ),

              const SizedBox(height: 14),

              const _StepTile(
                number: '01',
                title: 'Siapkan Barang',
                subtitle:
                    'Pilih pakaian dan kain yang akan '
                    'didonasikan.',
              ),
              const _StepTile(
                number: '02',
                title: 'Isi Form Donasi',
                subtitle: 'Lengkapi data diri dan detail barang.',
              ),
              const _StepTile(
                number: '03',
                title: 'Kirim atau Jadwalkan Penjemputan',
                subtitle: 'Pilih metode donasi yang sesuai.',
              ),

              const SizedBox(height: 18),

              Card(
                color: AppColors.creamLight,
                child: ListTile(
                  contentPadding: const EdgeInsets.all(16),
                  leading: const CircleAvatar(
                    backgroundColor: AppColors.cream,
                    foregroundColor: AppColors.brown,
                    child: Icon(Icons.history_rounded),
                  ),
                  title: const Text(
                    'Riwayat Donasi Saya',
                    style: TextStyle(
                      color: AppColors.brown,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  subtitle: const Text('Pantau status pengajuan donasimu.'),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => _openHistory(context),
                ),
              ),

              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }
}

class _CategoryCard extends StatelessWidget {
  final IconData icon;
  final String title;

  const _CategoryCard({required this.icon, required this.title});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, color: AppColors.button, size: 32),
          const SizedBox(height: 8),
          Text(
            title,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: AppColors.brown,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class _StepTile extends StatelessWidget {
  final String number;
  final String title;
  final String subtitle;

  const _StepTile({
    required this.number,
    required this.title,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        contentPadding: const EdgeInsets.all(12),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: AppColors.border),
        ),
        tileColor: AppColors.card,
        leading: CircleAvatar(
          backgroundColor: AppColors.cream,
          child: Text(
            number,
            style: const TextStyle(
              color: AppColors.brown,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        title: Text(
          title,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            color: AppColors.brown,
          ),
        ),
        subtitle: Text(subtitle),
      ),
    );
  }
}
