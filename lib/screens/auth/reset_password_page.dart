import 'package:flutter/material.dart';

import '../../core/constants/app_assets.dart';
import 'services/auth_service.dart';
import 'widgets/auth_scaffold.dart';
import 'widgets/auth_style.dart';
import 'widgets/auth_widgets.dart';

/// Layar "Atur Ulang Password": pengguna menempel kode dari email lalu
/// membuat password baru.
class ResetPasswordPage extends StatefulWidget {
  const ResetPasswordPage({this.auth, super.key});

  /// Layanan auth (bisa diganti saat pengujian).
  final AuthService? auth;

  @override
  State<ResetPasswordPage> createState() => _ResetPasswordPageState();
}

class _ResetPasswordPageState extends State<ResetPasswordPage> {
  final _formKey = GlobalKey<FormState>();
  final _code = TextEditingController();
  final _password = TextEditingController();
  final _confirm = TextEditingController();
  late final AuthService _auth = widget.auth ?? AuthService();
  bool _loading = false;

  @override
  void dispose() {
    _code.dispose();
    _password.dispose();
    _confirm.dispose();
    super.dispose();
  }

  String? _validateCode(String? v) {
    if ((v ?? '').trim().isEmpty) return 'Kode dari email wajib diisi';
    return AuthService.parseResetCode(v) == null
        ? 'Kode dari email tidak valid'
        : null;
  }

  String? _validateNewPassword(String? v) {
    if ((v ?? '').isEmpty) return 'Password baru wajib diisi';
    if (v!.length < 8) return 'Password minimal 8 karakter';
    return null;
  }

  String? _validateConfirm(String? v) {
    if ((v ?? '').isEmpty) return 'Konfirmasi password wajib diisi';
    if (v != _password.text) return 'Konfirmasi password tidak sama';
    return null;
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;
    setState(() => _loading = true);
    try {
      await _auth.confirmPasswordReset(
        code: _code.text.trim(),
        newPassword: _password.text,
      );
      if (!mounted) return;
      showAuthSnack(context, 'Password berhasil diperbarui. Silakan Sign In.');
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
            const SizedBox(height: 22),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: textPad),
              child: Text(
                'Atur Ulang Password',
                style: AuthStyle.title.copyWith(fontSize: 38),
              ),
            ),
            const SizedBox(height: 10),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: textPad),
              child: const Text(
                'Tempel kode yang dikirim ke emailmu, lalu buat password baru.',
                style: AuthStyle.subtitle,
              ),
            ),
            const SizedBox(height: 22),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: sidePad),
              child: Column(
                children: [
                  AuthTextField(
                    controller: _code,
                    hint: 'Kode dari email',
                    icon: Icons.vpn_key,
                    keyboardType: TextInputType.text,
                    validator: _validateCode,
                    enabled: !_loading,
                  ),
                  const SizedBox(height: 10),
                  AuthTextField(
                    controller: _password,
                    hint: 'Password baru',
                    icon: Icons.lock,
                    obscure: true,
                    autofillHints: const [AutofillHints.newPassword],
                    validator: _validateNewPassword,
                    enabled: !_loading,
                  ),
                  const SizedBox(height: 10),
                  AuthTextField(
                    controller: _confirm,
                    hint: 'Konfirmasi password baru',
                    icon: Icons.lock,
                    obscure: true,
                    textInputAction: TextInputAction.done,
                    autofillHints: const [AutofillHints.newPassword],
                    validator: _validateConfirm,
                    onSubmitted: (_) => _submit(),
                    enabled: !_loading,
                  ),
                  const SizedBox(height: 22),
                  AuthButton(
                    label: 'Simpan Password',
                    gradient: AuthStyle.darkButton,
                    loading: _loading,
                    onPressed: _submit,
                  ),
                ],
              ),
            ),
            const Spacer(),
            SizedBox(height: keyboardOpen ? 16 : height * 0.18),
          ],
        ),
      ),
    );
  }
}
