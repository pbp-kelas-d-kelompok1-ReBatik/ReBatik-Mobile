import 'package:flutter/material.dart';
import 'package:rebatik_mobile/widgets/rebatik_bottom_nav.dart';
import 'package:rebatik_mobile/core/widgets/rebatik_home_app_bar.dart';
import 'package:rebatik_mobile/core/theme/app_colors.dart';
import 'package:rebatik_mobile/core/theme/app_fonts.dart';
import 'package:rebatik_mobile/screens/auth/login_page.dart';
import 'package:rebatik_mobile/screens/auth/services/auth_service.dart';
import 'package:rebatik_mobile/screens/settings/notification_settings_page.dart';
import 'package:rebatik_mobile/screens/settings/privacy_policy_page.dart';
import 'package:rebatik_mobile/screens/settings/widgets/delete_account_dialog.dart';
import 'package:rebatik_mobile/screens/settings/widgets/settings_widgets.dart';

// Halaman Atur Akun (email, sandi, 2FA, notifikasi, hapus akun).
class AccountSettingsPage extends StatefulWidget {
  const AccountSettingsPage({super.key});

  @override
  State<AccountSettingsPage> createState() => _AccountSettingsPageState();
}

class _AccountSettingsPageState extends State<AccountSettingsPage> {
  bool _twoFactor = true;

  void _message(String text) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(text)));
  }

  void _openNotificationSettings() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => const NotificationSettingsPage()),
    );
  }

  void _openPrivacyPolicy() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => const PrivacyPolicyPage()),
    );
  }

  Future<void> _changeEmail() async {
    final controller = TextEditingController();
    final formKey = GlobalKey<FormState>();
    final email = await showDialog<String>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: AppColors.storyCard,
        title: const Text(
          'Ubah Email',
          style: TextStyle(
            fontFamily: AppFonts.garamond,
            fontWeight: FontWeight.bold,
            color: AppColors.storyInk,
          ),
        ),
        content: Form(
          key: formKey,
          child: TextFormField(
            controller: controller,
            keyboardType: TextInputType.emailAddress,
            decoration: const InputDecoration(hintText: 'Email baru'),
            validator: (value) {
              final v = (value ?? '').trim();
              if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(v)) {
                return 'Masukkan alamat email yang valid.';
              }
              return null;
            },
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('Batal'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.storyMahogany,
            ),
            onPressed: () {
              if (formKey.currentState!.validate()) {
                Navigator.of(dialogContext).pop(controller.text.trim());
              }
            },
            child: const Text('Simpan'),
          ),
        ],
      ),
    );
    // Tunggu animasi dialog selesai.
    Future<void>.delayed(const Duration(milliseconds: 400), controller.dispose);
    if (email != null && mounted) {
      _message('Permintaan ubah email ke $email dicatat.');
    }
  }

  bool _deleting = false;

  Future<void> _deleteAccount() async {
    if (_deleting) return;
    final confirmed = await showDeleteAccountDialog(context);
    if (!confirmed || !mounted) return;
    // Kasih waktu animasi tutup dialog.
    await Future<void>.delayed(const Duration(milliseconds: 400));
    if (!mounted) return;

    setState(() => _deleting = true);
    try {
      await AuthService().deleteAccount();
    } on AuthException catch (e) {
      if (!mounted) return;
      setState(() => _deleting = false);
      _message(e.message);
      return;
    }
    if (!mounted) return;
    AuthSession.clear();
    final messenger = ScaffoldMessenger.of(context);
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute<void>(builder: (_) => const LoginPage()),
      (_) => false,
    );
    messenger.showSnackBar(
      const SnackBar(content: Text('Akunmu sudah dihapus permanen.')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      bottomNavigationBar: const ReBatikBottomNav(),
      backgroundColor: AppColors.storyMahogany,
      appBar: RebatikHomeAppBar(
        subtitle: 'Atur Akun',
        onBellTap: _openNotificationSettings,
      ),
      body: SettingsSheet(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(18, 0, 18, 24),
          children: [
            const SettingsHeading(
              icon: Icons.manage_accounts_outlined,
              title: 'Atur Akun',
              subtitle: 'Kelola keamanan dan akses akun ReBatik kamu.',
            ),
            SettingsTile(
              icon: Icons.mail_outline,
              title: 'Ubah Email',
              subtitle: 'Ganti alamat email yang terhubung dengan akunmu.',
              onTap: _changeEmail,
            ),
            const SizedBox(height: 12),
            SettingsTile(
              icon: Icons.lock_outline,
              title: 'Ubah Kata Sandi',
              subtitle: 'Perbarui kata sandi untuk menjaga keamanan akun.',
              onTap: () => Navigator.of(context).pushNamed('/forgot-password'),
            ),
            const SizedBox(height: 12),
            SettingsTile(
              icon: Icons.verified_user_outlined,
              title: 'Verifikasi Dua Langkah (2FA)',
              subtitle: 'Tambahkan lapisan keamanan ekstra untuk akunmu.',
              trailing: SettingsSwitch(
                value: _twoFactor,
                semanticLabel: 'Verifikasi dua langkah',
                onChanged: (v) {
                  setState(() => _twoFactor = v);
                  _message(
                    v
                        ? 'Verifikasi dua langkah diaktifkan.'
                        : 'Verifikasi dua langkah dimatikan.',
                  );
                },
              ),
            ),
            const SizedBox(height: 12),
            SettingsTile(
              icon: Icons.notifications_none,
              title: 'Pengaturan Notifikasi',
              subtitle: 'Atur informasi yang ingin kamu terima dari ReBatik.',
              onTap: _openNotificationSettings,
            ),
            const SizedBox(height: 12),
            SettingsTile(
              icon: Icons.privacy_tip_outlined,
              title: 'Kebijakan dan Privasi',
              subtitle: 'Pelajari data apa yang kami simpan dan cara kami menjaganya.',
              onTap: _openPrivacyPolicy,
            ),
            const SizedBox(height: 12),
            SettingsTile(
              icon: Icons.delete_outline,
              title: 'Hapus Akun',
              subtitle: 'Tutup akun ReBatik secara permanen.',
              danger: true,
              onTap: _deleting ? null : _deleteAccount,
            ),
            const SizedBox(height: 20),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: BoxDecoration(
                color: AppColors.settingsNoteSurface,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: AppColors.settingsOutline),
              ),
              child: const Row(
                children: [
                  Icon(Icons.info_outline, size: 30, color: AppColors.storyInk),
                  SizedBox(width: 12),
                  Expanded(
                    child: Text.rich(
                      TextSpan(
                        children: [
                          TextSpan(
                            text: 'Catatan: ',
                            style: TextStyle(fontWeight: FontWeight.w800),
                          ),
                          TextSpan(
                            text:
                                'Penghapusan akun akan menghapus semua data, '
                                'termasuk riwayat pesanan, donasi, dan '
                                'preferensi kamu.',
                          ),
                        ],
                      ),
                      style: TextStyle(
                        fontFamily: AppFonts.garamond,
                        fontSize: 16.5,
                        height: 1.25,
                        color: AppColors.storyInk,
                      ),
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
