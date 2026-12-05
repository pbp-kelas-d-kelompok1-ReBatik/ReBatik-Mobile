import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/constants/app_assets.dart';
import '../../core/theme/app_fonts.dart';

/// Splash screen ReBatik: gambar penuh layar + progress bar batik 2 detik,
/// lalu berpindah ke [next] (Sign In).
class SplashPage extends StatefulWidget {
  const SplashPage({
    required this.next,
    this.duration = const Duration(seconds: 2),
    super.key,
  });

  final Widget next;
  final Duration duration;

  @override
  State<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends State<SplashPage>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: widget.duration)
      ..addStatusListener((status) {
        if (status == AnimationStatus.completed && mounted) {
          Navigator.of(context).pushReplacement(
            PageRouteBuilder<void>(
              transitionDuration: const Duration(milliseconds: 400),
              pageBuilder: (_, _, _) => widget.next,
              transitionsBuilder: (_, animation, _, child) =>
                  FadeTransition(opacity: animation, child: child),
            ),
          );
        }
      })
      ..forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark,
      child: Scaffold(
        backgroundColor: const Color(0xFFFDF1E3),
        body: Stack(
          fit: StackFit.expand,
          children: [
            Image.asset(AppAssets.splash, fit: BoxFit.cover),
            Positioned(
              left: size.width * 0.14,
              right: size.width * 0.14,
              // Di ruang kosong antara maskot dan ornamen bawah.
              top: size.height * 0.795,
              child: AnimatedBuilder(
                animation: _controller,
                builder: (context, _) =>
                    _BatikProgressBar(value: _controller.value),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Progress bar bergaya batik: isi bertekstur batik, trek krem, border putih.
class _BatikProgressBar extends StatelessWidget {
  const _BatikProgressBar({required this.value});

  final double value;

  @override
  Widget build(BuildContext context) {
    final percent = (value * 100).round();
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          height: 22,
          padding: const EdgeInsets.all(2.5),
          decoration: BoxDecoration(
            color: const Color(0xFFF0C9A3),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: Colors.white, width: 2.5),
            boxShadow: const [
              BoxShadow(color: Color(0x22000000), blurRadius: 4),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: Align(
              alignment: Alignment.centerLeft,
              child: FractionallySizedBox(
                widthFactor: value.clamp(0.0, 1.0),
                heightFactor: 1,
                child: const DecoratedBox(
                  decoration: BoxDecoration(
                    color: Color(0xFFB4570C),
                    image: DecorationImage(
                      image: AssetImage(AppAssets.progressFill),
                      fit: BoxFit.cover,
                      alignment: Alignment.centerLeft,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 6),
        Text(
          '$percent%',
          style: const TextStyle(
            fontFamily: AppFonts.garamond,
            fontSize: 22,
            fontWeight: FontWeight.w800,
            color: Color(0xFF4A2316),
          ),
        ),
      ],
    );
  }
}
