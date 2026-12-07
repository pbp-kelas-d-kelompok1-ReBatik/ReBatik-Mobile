import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/constants/app_assets.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_fonts.dart';
import '../../../core/widgets/rebatik_backdrop.dart';
import 'auth_style.dart';

// Kerangka halaman autentikasi dengan latar ReBatik dan konten scroll.
class AuthScaffold extends StatelessWidget {
  const AuthScaffold({
    required this.child,
    this.showBack = false,
    this.scrollable = true,
    this.background,
    this.backgroundFit = BoxFit.fitHeight,
    this.backgroundAlignment = Alignment.center,
    this.mascot,
    super.key,
  });

  final Widget child;
  final bool showBack;
  final bool scrollable;

  final String? background;
  final BoxFit backgroundFit;
  final AlignmentGeometry backgroundAlignment;
  final String? mascot;

  @override
  Widget build(BuildContext context) {
    final background = this.background;
    final keyboardInset = MediaQuery.viewInsetsOf(context).bottom;
    final content = scrollable
        ? LayoutBuilder(
            builder: (context, constraints) => SingleChildScrollView(
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: constraints.maxHeight),
                child: IntrinsicHeight(child: child),
              ),
            ),
          )
        : child;

    final foreground = Stack(
      children: [
        if (background != null)
          Positioned.fill(
            child: Image.asset(
              background,
              fit: backgroundFit,
              alignment: backgroundAlignment,
              excludeFromSemantics: true,
            ),
          ),
        if (keyboardInset == 0)
          if (mascot case final asset?)
            Positioned.fill(
              child: IgnorePointer(
                child: Align(
                  alignment: Alignment.bottomCenter,
                  child: FractionallySizedBox(
                    widthFactor: 0.9,
                    heightFactor: 0.32,
                    child: Image.asset(
                      asset,
                      fit: BoxFit.contain,
                      excludeFromSemantics: true,
                    ),
                  ),
                ),
              ),
            ),
        Padding(
          padding: EdgeInsets.only(bottom: keyboardInset),
          child: SafeArea(bottom: false, child: content),
        ),
        if (showBack)
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.only(left: 18, top: 34),
              child: IconButton(
                tooltip: 'Kembali',
                icon: const Icon(Icons.arrow_back, size: 28),
                color: AuthStyle.ink,
                onPressed: () => Navigator.maybePop(context),
              ),
            ),
          ),
      ],
    );

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: background == null
          ? SystemUiOverlayStyle.dark
          : SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: background == null
            ? null
            : AppColors.authLegacyBackground,
        // Latar tidak ikut mengecil saat keyboard muncul.
        resizeToAvoidBottomInset: false,
        body: background == null
            ? ReBatikBackdrop(child: foreground)
            : foreground,
      ),
    );
  }
}

// Membatasi konten agar selalu selesai di atas maskot.
// Skala hanya bergantung pada tinggi layar penuh (bukan keyboard), sehingga
// konten tidak "zoom" saat keyboard muncul. Konten diperkecil hanya jika
// tidak muat, dan tetap bisa di-scroll.
class AuthFitContent extends StatelessWidget {
  const AuthFitContent({
    required this.child,
    required this.maxFraction,
    super.key,
  });

  final Widget child;

  // Batas bawah konten sebagai fraksi tinggi layar (sebelum kepala maskot).
  final double maxFraction;

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    final topInset = MediaQuery.paddingOf(context).top;
    return Align(
      alignment: Alignment.topCenter,
      child: SizedBox(
        height: size.height * maxFraction - topInset,
        child: FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.topCenter,
          child: SizedBox(width: size.width, child: child),
        ),
      ),
    );
  }
}

// Logo + tulisan "ReBatik" dengan garis hias di bawahnya.
class AuthLogo extends StatelessWidget {
  const AuthLogo({this.iconSize = 56, this.fontSize = 32, super.key});

  final double iconSize;
  final double fontSize;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Image.asset(AppAssets.logo, height: iconSize),
        const SizedBox(height: 2),
        Text(
          'ReBatik',
          style: TextStyle(
            fontFamily: AppFonts.garamond,
            fontSize: fontSize,
            fontWeight: FontWeight.w800,
            color: AuthStyle.ink,
            height: 1.1,
          ),
        ),
        const SizedBox(height: 2),
        const _Underline(),
      ],
    );
  }
}

class _Underline extends StatelessWidget {
  const _Underline();

  @override
  Widget build(BuildContext context) {
    Widget dot() => Container(
      width: 4,
      height: 4,
      decoration: const BoxDecoration(
        color: AuthStyle.accent,
        shape: BoxShape.circle,
      ),
    );
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        dot(),
        const SizedBox(width: 6),
        Container(
          width: 58,
          height: 2,
          decoration: BoxDecoration(
            color: AuthStyle.accent,
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        const SizedBox(width: 6),
        dot(),
      ],
    );
  }
}
