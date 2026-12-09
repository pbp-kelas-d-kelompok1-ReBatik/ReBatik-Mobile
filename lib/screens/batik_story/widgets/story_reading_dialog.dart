import 'package:flutter/material.dart';

// Gambar pop up (desain final, sudah memuat logo, maskot, dan teks).
const String _popupAsset = 'assets/images/story/reading-popup.webp';

// Rasio lebar : tinggi gambar pop up.
const double _popupRatio = 900 / 1010;

// Pop up terima kasih setelah pengguna membaca cerita batik 2 menit.
Future<void> showStoryReadingDialog(BuildContext context) {
  return showGeneralDialog<void>(
    context: context,
    barrierDismissible: true,
    barrierLabel: 'Tutup',
    barrierColor: Colors.black54,
    transitionDuration: const Duration(milliseconds: 280),
    pageBuilder: (dialogContext, _, _) => const _StoryReadingDialog(),
    transitionBuilder: (context, animation, _, child) {
      final curved = CurvedAnimation(
        parent: animation,
        curve: Curves.easeOutBack,
        reverseCurve: Curves.easeIn,
      );
      return FadeTransition(
        opacity: animation,
        child: ScaleTransition(scale: curved, child: child),
      );
    },
  );
}

class _StoryReadingDialog extends StatelessWidget {
  const _StoryReadingDialog();

  @override
  Widget build(BuildContext context) {
    void close() => Navigator.of(context).pop();

    return SafeArea(
      child: Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: AspectRatio(
              aspectRatio: _popupRatio,
              child: LayoutBuilder(
                builder: (context, box) {
                  final w = box.maxWidth;
                  final h = box.maxHeight;

                  // Area sentuh dihitung dari posisi tombol pada gambar.
                  Widget tapArea({
                    required double left,
                    required double top,
                    required double width,
                    required double height,
                    required String label,
                    BorderRadius? radius,
                    bool circle = false,
                  }) {
                    return Positioned(
                      left: w * left,
                      top: h * top,
                      width: w * width,
                      height: h * height,
                      child: Semantics(
                        button: true,
                        label: label,
                        child: Material(
                          type: MaterialType.transparency,
                          child: InkWell(
                            customBorder: circle
                                ? const CircleBorder()
                                : RoundedRectangleBorder(
                                    borderRadius: radius ?? BorderRadius.zero,
                                  ),
                            onTap: close,
                          ),
                        ),
                      ),
                    );
                  }

                  return Stack(
                    children: [
                      Positioned.fill(
                        child: Image.asset(
                          _popupAsset,
                          fit: BoxFit.contain,
                          excludeFromSemantics: true,
                        ),
                      ),
                      // Tombol X di pojok kanan atas.
                      tapArea(
                        left: 0.885,
                        top: 0.035,
                        width: 0.105,
                        height: 0.095,
                        label: 'Tutup',
                        circle: true,
                      ),
                      // Tombol "Tutup" di bawah.
                      tapArea(
                        left: 0.30,
                        top: 0.895,
                        width: 0.40,
                        height: 0.075,
                        label: 'Tutup',
                        radius: BorderRadius.circular(999),
                      ),
                    ],
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
  }
}
