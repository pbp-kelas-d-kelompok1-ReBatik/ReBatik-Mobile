import 'package:flutter/material.dart';

import '../../core/constants/app_assets.dart';
import 'register_success_page.dart';
import 'services/auth_service.dart';
import 'widgets/auth_scaffold.dart';
import 'widgets/auth_style.dart';
import 'widgets/auth_widgets.dart';
import 'widgets/google_sign_in_flow.dart';

class RegisterPage extends StatefulWidget {
  const RegisterPage({this.auth, super.key});

  /// Layanan auth (bisa diganti saat pengujian).
  final AuthService? auth;

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final _formKey = GlobalKey<FormState>();
  final _username = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _confirm = TextEditingController();
  late final AuthService _auth = widget.auth ?? AuthService();
  bool _loading = false;

  @override
  void dispose() {
    _username.dispose();
    _email.dispose();
    _password.dispose();
    _confirm.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;
    setState(() => _loading = true);
    try {
      await _auth.register(
        username: _username.text.trim(),
        email: _email.text.trim(),
        password: _password.text,
        passwordConfirm: _confirm.text,
      );
      if (!mounted) return;
      // Akun berhasil dibuat -> tampilkan layar sukses.
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => const RegisterSuccessPage()),
      );
    } on AuthException catch (e) {
      if (mounted) showAuthSnack(context, e.message);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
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

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final height = MediaQuery.sizeOf(context).height;
    final sidePad = (width * 0.08).clamp(20.0, 40.0);
    final textPad = (width * 0.15).clamp(40.0, 80.0);
    final keyboardOpen = MediaQuery.viewInsetsOf(context).bottom > 0;
    final mascotSize = (height * 0.17).clamp(105.0, 170.0);

    return AuthScaffold(
      showBack: true,
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SizedBox(height: 22),
            const Center(child: AuthLogo()),
            const SizedBox(height: 14),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: textPad),
              child: const Text('Sign Up', style: AuthStyle.title),
            ),
            const SizedBox(height: 8),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: textPad),
              child: const Text(
                'Ayo bergabung dengan ReBatik\ndan mulai kreasimu!',
                style: AuthStyle.subtitle,
              ),
            ),
            const SizedBox(height: 18),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: sidePad),
              child: Column(
                children: [
                  AuthTextField(
                    controller: _username,
                    hint: 'Username',
                    icon: Icons.person,
                    keyboardType: TextInputType.text,
                    autofillHints: const [AutofillHints.newUsername],
                    validator: AuthValidators.username,
                    enabled: !_loading,
                  ),
                  const SizedBox(height: 10),
                  AuthTextField(
                    controller: _email,
                    hint: 'Email',
                    icon: Icons.mail,
                    keyboardType: TextInputType.emailAddress,
                    autofillHints: const [AutofillHints.email],
                    validator: AuthValidators.email,
                    enabled: !_loading,
                  ),
                  const SizedBox(height: 10),
                  AuthTextField(
                    controller: _password,
                    hint: 'Password',
                    icon: Icons.lock,
                    obscure: true,
                    autofillHints: const [AutofillHints.newPassword],
                    validator: AuthValidators.password,
                    enabled: !_loading,
                  ),
                  const SizedBox(height: 10),
                  AuthTextField(
                    controller: _confirm,
                    hint: 'Konfirmasi Password',
                    icon: Icons.lock,
                    obscure: true,
                    textInputAction: TextInputAction.done,
                    validator: (v) {
                      if ((v ?? '').isEmpty) return 'Konfirmasi password wajib diisi';
                      if (v != _password.text) return 'Password tidak sama';
                      return null;
                    },
                    onSubmitted: (_) => _submit(),
                    enabled: !_loading,
                  ),
                  const SizedBox(height: 16),
                  AuthButton(
                    label: 'Sign Up',
                    gradient: AuthStyle.orangeButton,
                    loading: _loading,
                    onPressed: _submit,
                  ),
                  const SizedBox(height: 14),
                  const AuthDivider('atau daftar dengan'),
                  const SizedBox(height: 12),
                  GoogleButton(
                    onPressed: _loading ? null : _google,
                  ),
                  const SizedBox(height: 14),
                  Wrap(
                    alignment: WrapAlignment.center,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    spacing: 14,
                    children: [
                      Text(
                        'Sudah punya akun?',
                        style: AuthStyle.body.copyWith(fontSize: 15.5),
                      ),
                      GestureDetector(
                        onTap: _loading ? null : () => Navigator.maybePop(context),
                        child: const Text('Sign In', style: AuthStyle.link),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const Spacer(),
            if (!keyboardOpen)
              Padding(
                padding: EdgeInsets.only(bottom: height * 0.06, top: 8),
                child: SizedBox(
                  height: mascotSize,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Image.asset(AppAssets.pointingMascot, height: mascotSize),
                      const SizedBox(width: 6),
                      Image.asset(AppAssets.thinkingMascot, height: mascotSize),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
