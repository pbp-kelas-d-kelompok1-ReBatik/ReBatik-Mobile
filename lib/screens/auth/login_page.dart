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
    final sidePad = (width * 0.08).clamp(20.0, 40.0);
    final textPad = (width * 0.15).clamp(40.0, 80.0);
    final height = MediaQuery.sizeOf(context).height;
    final keyboardOpen = MediaQuery.viewInsetsOf(context).bottom > 0;
    final mascotSize = (height * 0.2).clamp(120.0, 200.0);

    return AuthScaffold(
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
              child: const Text('Sign In', style: AuthStyle.title),
            ),
            const SizedBox(height: 8),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: textPad),
              child: const Text(
                'Selamat datang kembali!\nLanjutkan eksplorasi batik\nbersama ReBatik.',
                style: AuthStyle.subtitle,
              ),
            ),
            const SizedBox(height: 22),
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
                  const SizedBox(height: 12),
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
                        padding: const EdgeInsets.symmetric(horizontal: 8),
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
                  const SizedBox(height: 8),
                  AuthButton(
                    label: 'Sign In',
                    gradient: AuthStyle.darkButton,
                    loading: _loading,
                    onPressed: _submit,
                  ),
                  const SizedBox(height: 18),
                  const AuthDivider('atau masuk dengan'),
                  const SizedBox(height: 16),
                  GoogleButton(
                    onPressed: _loading ? null : _google,
                  ),
                  const SizedBox(height: 18),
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
                        Image.asset(AppAssets.smileRedMascot, height: mascotSize),
                        Positioned(
                          right: -34,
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
                              Icons.favorite_border,
                              size: 18,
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
