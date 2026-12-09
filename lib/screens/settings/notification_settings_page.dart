import 'package:flutter/material.dart';
import 'package:rebatik_mobile/widgets/rebatik_bottom_nav.dart';
import 'package:rebatik_mobile/core/widgets/rebatik_home_app_bar.dart';
import 'package:rebatik_mobile/core/theme/app_colors.dart';
import 'package:rebatik_mobile/core/theme/app_fonts.dart';
import 'package:rebatik_mobile/screens/settings/services/notification_prefs.dart';
import 'package:rebatik_mobile/screens/settings/widgets/settings_widgets.dart';

// Halaman setting buat mengatur notifikasi sesuai keinginan.
class NotificationSettingsPage extends StatefulWidget {
  const NotificationSettingsPage({super.key});

  @override
  State<NotificationSettingsPage> createState() =>
      _NotificationSettingsPageState();
}

class _NotificationSettingsPageState extends State<NotificationSettingsPage> {
  NotificationPrefs _prefs = NotificationPrefs.current;
  bool _saving = false;

  Future<void> _save() async {
    setState(() => _saving = true);
    await NotificationPrefs.save(_prefs);
    if (!mounted) return;
    setState(() => _saving = false);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        const SnackBar(content: Text('Pengaturan notifikasi disimpan.')),
      );
  }

  Widget _typeTile({
    required IconData icon,
    required String title,
    required String subtitle,
    required bool value,
    required ValueChanged<bool> onChanged,
  }) {
    final on = _prefs.enabled;
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: SettingsTile(
        icon: icon,
        title: title,
        subtitle: subtitle,
        dimmed: !on,
        trailing: SettingsSwitch(
          value: value,
          semanticLabel: title,
          onChanged: on ? onChanged : null,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      bottomNavigationBar: const ReBatikBottomNav(),
      backgroundColor: AppColors.storyMahogany,
      // Sudah di sini, lonceng gak pindah.
      appBar: RebatikHomeAppBar(
        subtitle: 'Pengaturan Notifikasi',
        onBellTap: () {},
      ),
      body: SettingsSheet(
        bottom: SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(56, 8, 56, 16),
            child: DecoratedBox(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(999),
                gradient: const LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [AppColors.settingsSaveStart, AppColors.storyMahogany],
                ),
                boxShadow: const [
                  BoxShadow(
                    color: AppColors.mahoganyShadow,
                    blurRadius: 8,
                    offset: Offset(0, 4),
                  ),
                ],
              ),
              child: TextButton.icon(
                onPressed: _saving ? null : _save,
                style: TextButton.styleFrom(
                  foregroundColor: Colors.white,
                  disabledForegroundColor: Colors.white70,
                  minimumSize: const Size.fromHeight(58),
                  shape: const StadiumBorder(),
                  textStyle: const TextStyle(
                    fontFamily: AppFonts.garamond,
                    fontSize: 24,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                icon: _saving
                    ? const SizedBox(
                        width: 22,
                        height: 22,
                        child: CircularProgressIndicator(
                          strokeWidth: 2.4,
                          color: Colors.white,
                        ),
                      )
                    : const Icon(Icons.save_outlined, size: 28),
                label: const Text('Simpan Perubahan'),
              ),
            ),
          ),
        ),
        child: ListView(
          padding: const EdgeInsets.fromLTRB(18, 0, 18, 16),
          children: [
            const SettingsHeading(
              icon: Icons.notifications_none,
              title: 'Pengaturan Notifikasi',
              subtitle:
                  'Atur jenis notifikasi yang ingin kamu terima dari '
                  'ReBatik.',
            ),
            SettingsTile(
              icon: Icons.notifications_none,
              title: 'Aktifkan Notifikasi',
              subtitle: 'Terima notifikasi dari ReBatik di perangkat ini.',
              trailing: SettingsSwitch(
                value: _prefs.enabled,
                semanticLabel: 'Aktifkan notifikasi',
                onChanged: (v) =>
                    setState(() => _prefs = _prefs.copyWith(enabled: v)),
              ),
            ),
            const SizedBox(height: 16),
            const Padding(
              padding: EdgeInsets.only(left: 2, bottom: 10),
              child: Text(
                'Pilih Jenis Notifikasi',
                style: TextStyle(
                  fontFamily: AppFonts.garamond,
                  fontSize: 22,
                  fontWeight: FontWeight.w700,
                  color: AppColors.storyInk,
                ),
              ),
            ),
            _typeTile(
              icon: Icons.shopping_cart_outlined,
              title: 'Pesanan dan Pembayaran',
              subtitle:
                  'Update status pesanan, konfirmasi pembayaran, dan '
                  'pengiriman.',
              value: _prefs.orders,
              onChanged: (v) =>
                  setState(() => _prefs = _prefs.copyWith(orders: v)),
            ),
            _typeTile(
              icon: Icons.recycling,
              title: 'Donasi & Upcycling',
              subtitle:
                  'Informasi penerimaan donasi, progres upcycling, dan '
                  'dampaknya.',
              value: _prefs.donationUpcycling,
              onChanged: (v) => setState(
                () => _prefs = _prefs.copyWith(donationUpcycling: v),
              ),
            ),
            _typeTile(
              icon: Icons.sell_outlined,
              title: 'Promo dan Informasi ReBatik',
              subtitle:
                  'Promo spesial, event, koleksi baru, dan program '
                  'menarik lainnya.',
              value: _prefs.promo,
              onChanged: (v) =>
                  setState(() => _prefs = _prefs.copyWith(promo: v)),
            ),
            _typeTile(
              icon: Icons.campaign_outlined,
              title: 'Rekomendasi Batik',
              subtitle: 'Saran motif dan koleksi yang sesuai dengan minatmu.',
              value: _prefs.recommendation,
              onChanged: (v) =>
                  setState(() => _prefs = _prefs.copyWith(recommendation: v)),
            ),
            _typeTile(
              icon: Icons.mail_outline,
              title: 'Notifikasi Melalui Email',
              subtitle: 'Kirim juga pemberitahuan penting ke email kamu.',
              value: _prefs.email,
              onChanged: (v) =>
                  setState(() => _prefs = _prefs.copyWith(email: v)),
            ),
          ],
        ),
      ),
    );
  }
}
