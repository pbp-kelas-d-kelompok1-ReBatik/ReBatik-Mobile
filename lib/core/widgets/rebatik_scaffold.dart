import 'package:flutter/material.dart';

import '../../widgets/rebatik_bottom_nav.dart';
import '../constants/app_assets.dart';
import 'rebatik_app_bar.dart';
import 'rebatik_page_background.dart';

// Template halaman bersama yang berperan seperti `base.html` pada web ReBatik.
class ReBatikScaffold extends StatelessWidget {
  const ReBatikScaffold({
    required this.title,
    required this.body,
    this.actions,
    this.floatingActionButton,
    this.bottomNavigationBar,
    this.showBackButton = true,
    this.showLogo = true,
    this.resizeToAvoidBottomInset = true,
    this.topRightOrnament = false,
    super.key,
  });

  // Judul halaman yang ditampilkan pada AppBar.
  final String title;

  // Isi utama yang disediakan oleh masing-masing modul.
  final Widget body;

  // Daftar aksi opsional di sisi kanan AppBar.
  final List<Widget>? actions;

  // Tombol aksi mengambang opsional milik halaman.
  final Widget? floatingActionButton;

  // Slot navigasi bawah yang dapat diisi setelah pola navigasi disepakati.
  final Widget? bottomNavigationBar;

  // Menampilkan tombol kembali yang memanggil `Navigator.maybePop`.
  final bool showBackButton;

  // Menampilkan logo ReBatik sebelum judul halaman.
  final bool showLogo;

  // Mengikuti perilaku Scaffold ketika keyboard muncul.
  final bool resizeToAvoidBottomInset;

  // Menggambar bunga emas di pojok kanan atas layar, menimpa AppBar dan isi
  final bool topRightOrnament;

  @override
  Widget build(BuildContext context) {
    final scaffold = Scaffold(
      resizeToAvoidBottomInset: resizeToAvoidBottomInset,
      appBar: rebatikAppBar(
        title,
        automaticallyImplyLeading: false,
        leading: showBackButton
            ? IconButton(
                onPressed: () => Navigator.of(context).maybePop(),
                tooltip: 'Kembali',
                icon: const Icon(Icons.arrow_back),
              )
            : null,
        titleSpacing: showBackButton ? 0 : 16,
        showLogo: showLogo,
        actions: actions,
      ),
      body: ReBatikPageBackground(
        child: SafeArea(top: false, child: body),
      ),
      floatingActionButton: floatingActionButton,
      bottomNavigationBar: bottomNavigationBar ?? const ReBatikBottomNav(),
    );
    if (!topRightOrnament) return scaffold;

    return Stack(
      children: [
        scaffold,
        Positioned(
          top: 0,
          right: 0,
          child: IgnorePointer(
            child: ExcludeSemantics(
              child: SizedBox(
                width: 170,
                height: 170,
                child: Transform.flip(
                  flipX: true,
                  flipY: true,
                  child: ClipRect(
                    child: Image.asset(
                      AppAssets.storyOrnament,
                      fit: BoxFit.cover,
                      alignment: Alignment.bottomLeft,
                      errorBuilder: (context, error, stackTrace) =>
                          const SizedBox.shrink(),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
