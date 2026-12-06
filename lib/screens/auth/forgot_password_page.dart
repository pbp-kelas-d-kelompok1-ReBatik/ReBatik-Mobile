import 'package:flutter/material.dart';

import '../../core/constants/app_assets.dart';
import 'reset_password_page.dart';
import 'services/auth_service.dart';
import 'widgets/auth_scaffold.dart';
import 'widgets/auth_style.dart';
import 'widgets/auth_widgets.dart';

/// Layar "Lupa Password?": pengguna memasukkan email untuk menerima kode reset.
class ForgotPasswordPage extends StatefulWidget {
  const ForgotPasswordPage({this.auth, super.key});

  /// Layanan auth (bisa diganti saat pengujian).
  final AuthService? auth;

  @override
  State<ForgotPasswordPage> createState() => _ForgotPasswordPageState();
}

class _ForgotPasswordPageState extends State<ForgotPasswordPage> {
  final _formKey = GlobalKey<FormState>();
  final _email = TextEditingController();
  late final AuthService _auth = widget.auth ?? AuthService();
  bool _loading = false;

  @override
  void dispose() {
    _email.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;
    setState(() => _loading = true);
    try {
      await _auth.forgotPassword(email: _email.text.trim());
      if (!mounted) return;
      showAuthSnack(
        context,
        'Jika email terdaftar, kode reset password sudah dikirim. Cek kotak masuk atau folder spam.',
      );
      _openReset();
    } on AuthException catch (e) {
      if (mounted) showAuthSnack(context, e.message);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  /// Halaman diganti (bukan ditumpuk) supaya tombol kembali di halaman reset
  /// langsung menuju Sign In.
  void _openReset() {
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(builder: (_) => ResetPasswordPage(auth: widget.auth)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final height = MediaQuery.sizeOf(context).height;
    final sidePad = (width * 0.08).clamp(20.0, 40.0);
    final textPad = (width * 0.15).clamp(40.0, 80.0);
    final keyboardOpen = MediaQuery.viewInsetsOf(context).bottom > 0;

    return AuthScaffold(
      background: AppAssets.bgForgot,
      showBack: true,
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SizedBox(height: 22),
            const Center(child: AuthLogo()),
            const SizedBox(height: 26),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: textPad),
              child: const Text(
                'Lupa Password?',
                style: AuthStyle.title,
              ),
            ),
            const SizedBox(height: 10),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: textPad),
              child: const Text(
                'Tidak perlu khawatir! Masukkan email akunmu dan kami akan mengirimkan kode untuk mengatur ulang password.',
                style: AuthStyle.subtitle,
              ),
            ),
            const SizedBox(height: 26),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: sidePad),
              child: Column(
                children: [
                  AuthTextField(
                    controller: _email,
                    hint: 'Email',
                    icon: Icons.mail,
                    keyboardType: TextInputType.emailAddress,
                    textInputAction: TextInputAction.done,
                    autofillHints: const [AutofillHints.email],
                    validator: AuthValidators.email,
                    onSubmitted: (_) => _submit(),
                    enabled: !_loading,
                  ),
                  const SizedBox(height: 22),
                  AuthButton(
                    label: 'Kirim Kode Reset',
                    gradient: AuthStyle.darkButton,
                    loading: _loading,
                    onPressed: _submit,
                  ),
                  const SizedBox(height: 10),
                  TextButton(
                    onPressed: _loading ? null : _openReset,
                    style: TextButton.styleFrom(
                      foregroundColor: AuthStyle.accent,
                    ),
                    child: Text(
                      'Sudah punya kode?',
                      style: AuthStyle.body.copyWith(
                        color: AuthStyle.accent,
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const Spacer(),
            // Maskot sudah menyatu dengan gambar latar, sisakan ruang di bawah.
            SizedBox(height: keyboardOpen ? 16 : height * 0.22),
          ],
        ),
      ),
    );
  }
}
