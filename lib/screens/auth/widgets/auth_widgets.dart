import 'package:flutter/material.dart';

import 'package:rebatik_mobile/core/theme/app_colors.dart';

import 'auth_style.dart';

// Kolom input berbentuk kapsul dengan ikon di kiri (dan tombol lihat password).
class AuthTextField extends StatefulWidget {
  const AuthTextField({
    required this.controller,
    required this.hint,
    required this.icon,
    this.obscure = false,
    this.keyboardType,
    this.textInputAction = TextInputAction.next,
    this.validator,
    this.onSubmitted,
    this.autofillHints,
    this.enabled = true,
    this.dense = false,
    super.key,
  });

  final TextEditingController controller;
  final String hint;
  final IconData icon;
  final bool obscure;
  final TextInputType? keyboardType;
  final TextInputAction textInputAction;
  final String? Function(String?)? validator;
  final ValueChanged<String>? onSubmitted;
  final Iterable<String>? autofillHints;
  final bool enabled;

  // Versi lebih pendek untuk form yang panjang (mis. Sign Up).
  final bool dense;

  @override
  State<AuthTextField> createState() => _AuthTextFieldState();
}

class _AuthTextFieldState extends State<AuthTextField> {
  late bool _hidden = widget.obscure;

  OutlineInputBorder _border(Color color, [double width = 1.2]) =>
      OutlineInputBorder(
        borderRadius: BorderRadius.circular(999),
        borderSide: BorderSide(color: color, width: width),
      );

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: widget.controller,
      enabled: widget.enabled,
      obscureText: _hidden,
      keyboardType: widget.keyboardType,
      textInputAction: widget.textInputAction,
      autofillHints: widget.autofillHints,
      validator: widget.validator,
      onFieldSubmitted: widget.onSubmitted,
      cursorColor: AuthStyle.accent,
      style: AuthStyle.body.copyWith(fontSize: 15),
      decoration: InputDecoration(
        hintText: widget.hint,
        hintStyle: AuthStyle.body.copyWith(
          fontSize: 15,
          color: AuthStyle.ink.withValues(alpha: 0.75),
        ),
        filled: true,
        fillColor: AuthStyle.fieldFill,
        isDense: true,
        contentPadding: EdgeInsets.symmetric(vertical: widget.dense ? 11 : 15),
        prefixIcon: Icon(widget.icon, color: AuthStyle.accent, size: 26),
        prefixIconConstraints: const BoxConstraints(minWidth: 62),
        suffixIconConstraints: widget.dense
            ? const BoxConstraints(minWidth: 44, minHeight: 40)
            : null,
        suffixIcon: widget.obscure
            ? IconButton(
                tooltip: _hidden
                    ? 'Tampilkan password'
                    : 'Sembunyikan password',
                icon: Icon(
                  _hidden ? Icons.visibility_off : Icons.visibility,
                  color: AuthStyle.accent,
                  size: 24,
                ),
                onPressed: () => setState(() => _hidden = !_hidden),
              )
            : null,
        border: _border(AuthStyle.border),
        enabledBorder: _border(AuthStyle.border),
        disabledBorder: _border(AuthStyle.border),
        focusedBorder: _border(AuthStyle.accent, 1.8),
        errorBorder: _border(AuthStyle.error),
        focusedErrorBorder: _border(AuthStyle.error, 1.8),
        errorStyle: AuthStyle.body.copyWith(
          fontSize: 11.5,
          color: AuthStyle.error,
          height: 1.1,
        ),
      ),
    );
  }
}

// Tombol utama kapsul dengan gradient, teks, dan panah (atau loading).
class AuthButton extends StatelessWidget {
  const AuthButton({
    required this.label,
    required this.onPressed,
    required this.gradient,
    this.loading = false,
    this.showArrow = true,
    super.key,
  });

  final String label;
  final VoidCallback? onPressed;
  final Gradient gradient;
  final bool loading;
  final bool showArrow;

  @override
  Widget build(BuildContext context) {
    final enabled = onPressed != null && !loading;
    return Opacity(
      opacity: onPressed == null && !loading ? 0.55 : 1,
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: gradient,
          borderRadius: BorderRadius.circular(999),
          boxShadow: const [
            BoxShadow(
              color: AppColors.authButtonShadow,
              blurRadius: 10,
              offset: Offset(0, 5),
            ),
          ],
        ),
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            borderRadius: BorderRadius.circular(999),
            onTap: enabled ? onPressed : null,
            child: SizedBox(
              height: 54,
              width: double.infinity,
              child: Center(
                child: loading
                    ? const SizedBox(
                        width: 24,
                        height: 24,
                        child: CircularProgressIndicator(
                          strokeWidth: 2.6,
                          color: AppColors.navbarCream,
                        ),
                      )
                    : Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            label,
                            style: const TextStyle(
                              fontFamily: 'ReBatikGaramond',
                              fontSize: 25,
                              fontWeight: FontWeight.w700,
                              color: AppColors.navbarCream,
                            ),
                          ),
                          if (showArrow) ...[
                            const SizedBox(width: 18),
                            const Icon(
                              Icons.arrow_right_alt_rounded,
                              color: AppColors.navbarCream,
                              size: 34,
                            ),
                          ],
                        ],
                      ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// Garis pemisah dengan teks di tengah, mis. "atau masuk dengan".
class AuthDivider extends StatelessWidget {
  const AuthDivider(this.text, {super.key});
  final String text;

  @override
  Widget build(BuildContext context) {
    final line = Expanded(child: Container(height: 1, color: AuthStyle.border));
    return Row(
      children: [
        line,
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14),
          child: Text(text, style: AuthStyle.body),
        ),
        line,
      ],
    );
  }
}

// Tombol "Google" berbentuk kapsul.
class GoogleButton extends StatelessWidget {
  const GoogleButton({required this.onPressed, super.key});
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AuthStyle.fieldFill,
      shape: const StadiumBorder(
        side: BorderSide(color: AuthStyle.border, width: 1.2),
      ),
      child: InkWell(
        customBorder: const StadiumBorder(),
        onTap: onPressed,
        child: SizedBox(
          height: 52,
          width: double.infinity,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              ShaderMask(
                blendMode: BlendMode.srcIn,
                shaderCallback: (rect) => const SweepGradient(
                  colors: [
                    AppColors.googleBlue,
                    AppColors.googleGreen,
                    AppColors.googleYellow,
                    AppColors.googleRed,
                    AppColors.googleBlue,
                  ],
                  stops: [0.0, 0.3, 0.5, 0.75, 1.0],
                ).createShader(rect),
                child: const Text(
                  'G',
                  style: TextStyle(
                    fontFamily: 'PlusJakartaSans',
                    fontSize: 30,
                    fontWeight: FontWeight.w800,
                    color: Colors.white,
                  ),
                ),
              ),
              const SizedBox(width: 14),
              Text(
                'Google',
                style: AuthStyle.body.copyWith(
                  fontSize: 19,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// Menampilkan pesan error / info singkat.
void showAuthSnack(BuildContext context, String message) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        backgroundColor: AuthStyle.ink,
        content: Text(
          message,
          style: const TextStyle(
            fontFamily: 'PlusJakartaSans',
            color: AppColors.navbarCream,
          ),
        ),
      ),
    );
}

// Validator yang dipakai bersama oleh Sign In dan Sign Up.
class AuthValidators {
  AuthValidators._();

  static final _email = RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$');

  static final _username = RegExp(r'^[\w.@+-]+$');

  static String? username(String? v) {
    final value = (v ?? '').trim();
    if (value.isEmpty) return 'Username wajib diisi';
    if (value.length > 150) return 'Username maksimal 150 karakter';
    if (!_username.hasMatch(value)) {
      return 'Hanya huruf, angka, dan @ . + - _';
    }
    return null;
  }

  // Kolom Sign In: boleh username atau email.
  static String? identifier(String? v) {
    final value = (v ?? '').trim();
    if (value.isEmpty) return 'Username atau email wajib diisi';
    if (value.length > 254) return 'Terlalu panjang';
    return null;
  }

  static String? name(String? v) {
    if ((v ?? '').trim().length < 2) return 'Nama lengkap wajib diisi';
    return null;
  }

  static String? email(String? v) {
    final value = (v ?? '').trim();
    if (value.isEmpty) return 'Email wajib diisi';
    if (!_email.hasMatch(value)) return 'Format email tidak valid';
    return null;
  }

  static String? password(String? v) {
    if ((v ?? '').isEmpty) return 'Password wajib diisi';
    if (v!.length < 6) return 'Password minimal 6 karakter';
    return null;
  }
}
