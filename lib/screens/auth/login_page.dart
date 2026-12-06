import 'package:flutter/material.dart';

import '../../core/constants/app_assets.dart';
import '../menu.dart';
import 'forgot_password_page.dart';
import 'register_page.dart';
import 'services/auth_service.dart';
import 'widgets/auth_scaffold.dart';
import 'widgets/auth_style.dart';
import 'widgets/auth_widgets.dart';
import 'widgets/google_sign_in_flow.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({this.auth, super.key});

  /// Layanan auth (bisa diganti saat pengujian).
  final AuthService? auth;

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _formKey = GlobalKey<FormState>();
  final _username = TextEditingController();
  final _password = TextEditingController();
  late final AuthService _auth = widget.auth ?? AuthService();
  bool _loading = false;

  @override
  void dispose() {
    _username.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;
    setState(() => _loading = true);
    try {
      await _auth.login(
        username: _username.text.trim(),
        password: _password.text,
      );
      if (!mounted) return;
      if (AuthSession.saveError != null) {
        showAuthSnack(context, AuthSession.saveFailedMessage);
      }
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (_) => const ReBatikPage()),
        (_) => false,
      );
    } on AuthException catch (e) {
      if (mounted) showAuthSnack(context, e.message);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  /// Masuk ke beranda tanpa akun. Sesi dikosongkan supaya drawer dan fitur
  /// yang butuh login memperlakukan pengguna sebagai tamu.
  void _continueAsGuest() {
    FocusScope.of(context).unfocus();
    AuthSession.clear();
    AuthSession.rememberGuest();
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const ReBatikPage()),
      (_) => false,
    );
  }

  Future<void> _google() async {
    FocusScope.of(context).unfocus();
    setState(() => _loading = true);
    try {
      await signInWithGoogleFlow(context, _auth);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  /// Batas bawah area konten (fraksi tinggi layar). Maskot di gambar latar
  /// mulai sekitar 64% tinggi layar, jadi konten harus selesai sebelum itu.
  static const double _contentMaxFraction = 0.62;

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    final width = size.width;
    final height = size.height;
    final topInset = MediaQuery.paddingOf(context).top;
    final sidePad = (width * 0.08).clamp(20.0, 40.0);
    final textPad = (width * 0.15).clamp(40.0, 80.0);
    final keyboardOpen = MediaQuery.viewInsetsOf(context).bottom > 0;

    final form = Form(
      key: _formKey,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SizedBox(height: 8),
          const Center(child: AuthLogo(iconSize: 48, fontSize: 28)),
          const SizedBox(height: 10),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: textPad),
            child: Text(
              'Sign In',
              style: AuthStyle.title.copyWith(fontSize: 40),
            ),
          ),
          const SizedBox(height: 6),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: textPad),
            child: const Text(
              'Selamat datang kembali!\nLanjutkan eksplorasi batik\nbersama ReBatik.',
              style: AuthStyle.subtitle,
            ),
          ),
          const SizedBox(height: 14),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: sidePad),
            child: Column(
              children: [
                AuthTextField(
                  controller: _username,
                  hint: 'Username atau Email',
                  icon: Icons.person,
                  keyboardType: TextInputType.text,
                  autofillHints: const [AutofillHints.username],
                  validator: AuthValidators.identifier,
                  enabled: !_loading,
                ),
                const SizedBox(height: 10),
                AuthTextField(
                  controller: _password,
                  hint: 'Password',
                  icon: Icons.lock,
                  obscure: true,
                  textInputAction: TextInputAction.done,
                  autofillHints: const [AutofillHints.password],
                  validator: AuthValidators.password,
                  onSubmitted: (_) => _submit(),
                  enabled: !_loading,
                ),
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton(
                    onPressed: _loading
                        ? null
                        : () => Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) =>
                                  ForgotPasswordPage(auth: widget.auth),
                            ),
                          ),
                    style: TextButton.styleFrom(
                      foregroundColor: AuthStyle.accent,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      minimumSize: const Size(0, 32),
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    ),
                    child: Text(
                      'Lupa password?',
                      style: AuthStyle.body.copyWith(
                        color: AuthStyle.accent,
                        fontSize: 15,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 4),
                AuthButton(
                  label: 'Sign In',
                  gradient: AuthStyle.darkButton,
                  loading: _loading,
                  onPressed: _submit,
                ),
                const SizedBox(height: 12),
                const AuthDivider('atau masuk dengan'),
                const SizedBox(height: 12),
                GoogleButton(
                  onPressed: _loading ? null : _google,
                ),
                const SizedBox(height: 12),
                Wrap(
                  alignment: WrapAlignment.center,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: 14,
                  children: [
                    Text(
                      'Belum punya akun?',
                      style: AuthStyle.body.copyWith(fontSize: 15.5),
                    ),
                    GestureDetector(
                      onTap: _loading
                          ? null
                          : () => Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (_) => const RegisterPage(),
                              ),
                            ),
                      child: const Text('Sign Up', style: AuthStyle.link),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Center(
                  child: TextButton(
                    onPressed: _loading ? null : _continueAsGuest,
                    style: TextButton.styleFrom(
                      foregroundColor: AuthStyle.accent,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      minimumSize: const Size(0, 36),
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    ),
                    child: Text(
                      'Lanjut sebagai Tamu',
                      style: AuthStyle.body.copyWith(
                        color: AuthStyle.accent,
                        fontSize: 15.5,
                        fontWeight: FontWeight.w700,
                        decoration: TextDecoration.underline,
                        decorationColor: AuthStyle.accent,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );

    // Keyboard terbuka: maskot tertutup keyboard, biarkan konten scroll biasa.
    if (keyboardOpen) {
      return AuthScaffold(
        background: AppAssets.bgSignIn,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [form, const SizedBox(height: 16)],
        ),
      );
    }

    // Keyboard tertutup: konten dibatasi di atas maskot. Kalau layar terlalu
    // pendek, konten otomatis diperkecil sedikit supaya tidak menabrak maskot.
    final maxContentHeight = height * _contentMaxFraction - topInset;
    return AuthScaffold(
      background: AppAssets.bgSignIn,
      child: Align(
        alignment: Alignment.topCenter,
        child: SizedBox(
          height: maxContentHeight,
          child: FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.topCenter,
            child: SizedBox(width: width, child: form),
          ),
        ),
      ),
    );
  }
}