import 'package:flutter/material.dart';

import '../../core/constants/app_assets.dart';
import 'services/auth_service.dart';
import 'widgets/auth_scaffold.dart';
import 'widgets/auth_style.dart';
import 'widgets/auth_widgets.dart';

/// Layar "Lupa Password?": pengguna memasukkan email untuk menerima link reset.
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
        'Jika email terdaftar, link reset password sudah dikirim. Cek kotak masuk atau folder spam.',
      );
      Navigator.of(context).maybePop();
    } on AuthException catch (e) {
      if (mounted) showAuthSnack(context, e.message);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final height = MediaQuery.sizeOf(context).height;
    final sidePad = (width * 0.08).clamp(20.0, 40.0);
    final textPad = (width * 0.15).clamp(40.0, 80.0);
    final keyboardOpen = MediaQuery.viewInsetsOf(context).bottom > 0;
    final mascotSize = (height * 0.2).clamp(120.0, 200.0);

    return AuthScaffold(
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
                'Tidak perlu khawatir! Masukkan email akunmu dan kami akan mengirimkan link untuk mengatur ulang password.',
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
                    label: 'Kirim Link Reset',
                    gradient: AuthStyle.darkButton,
                    loading: _loading,
                    onPressed: _submit,
                  ),
                ],
              ),
            ),
            const Spacer(),
            if (!keyboardOpen)
              Padding(
                padding: EdgeInsets.only(bottom: height * 0.07, top: 8),
                child: Center(
                  child: SizedBox(
                    height: mascotSize,
                    child: Stack(
                      clipBehavior: Clip.none,
                      children: [
                        Image.asset(AppAssets.thinkingMascot, height: mascotSize),
                        Positioned(
                          right: -40,
                          top: 4,
                          child: Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: const Color(0xFFFFF4E6),
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: AuthStyle.accent,
                                width: 1.5,
                              ),
                            ),
                            child: const Icon(
                              Icons.lock_reset,
                              size: 22,
                              color: AuthStyle.accent,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
