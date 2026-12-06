import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:gal/gal.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/api_config.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_fonts.dart';
import '../models/story_motif.dart';
import '../utils/story_text.dart';
import 'story_ornaments.dart';
import 'story_share_card.dart';

/// Halaman web Batik Story yang dibagikan. Sesuaikan bila web punya tautan
/// khusus per motif.
String storyShareLink() => '${ApiConfig.baseUrl}/batik-story/';

/// Menampilkan lembar "Bagikan Cerita Batik" berisi pratinjau kartu dan
/// pilihan WhatsApp, Instagram, Telegram, Facebook, serta Salin Link.
Future<void> showStoryShareSheet(BuildContext context, StoryMotif motif) {
  final messenger = ScaffoldMessenger.of(context);
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: Colors.transparent,
    builder: (sheetContext) => _ShareSheet(motif: motif, messenger: messenger),
  );
}

class _ShareSheet extends StatefulWidget {
  const _ShareSheet({required this.motif, required this.messenger});

  final StoryMotif motif;
  final ScaffoldMessengerState messenger;

  @override
  State<_ShareSheet> createState() => _ShareSheetState();
}

class _ShareSheetState extends State<_ShareSheet> {
  final _cardKey = GlobalKey();
  bool _working = false;

  /// Pesan gagal ditampilkan di dalam lembar, karena SnackBar halaman di
  /// belakang tertutup oleh lembar ini.
  String? _error;

  StoryMotif get motif => widget.motif;
  ScaffoldMessengerState get messenger => widget.messenger;

  String get _summary {
    final quote = firstSentence(motif.philosophy);
    return quote.isNotEmpty ? quote : truncateWords(motif.description, 14);
  }

  /// Kutipan untuk kartu gambar: lebih pendek agar muat dua baris.
  String get _cardQuote {
    final quote = firstSentence(motif.philosophy, maxChars: 75);
    return quote.isNotEmpty ? quote : truncateWords(motif.description, 10);
  }

  String get _message =>
      '${motif.name} · ${motif.locationLabel}\n$_summary';

  void _toast(String text) {
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(text)));
  }

  Future<void> _copy(String text, String done) async {
    await Clipboard.setData(ClipboardData(text: text));
    _toast(done);
  }

  /// Membuka [uri] di aplikasi tujuan; bila gagal, teks disalin sebagai ganti.
  Future<void> _open(Uri uri) async {
    var opened = false;
    try {
      opened = await launchUrl(uri, mode: LaunchMode.externalApplication);
    } catch (_) {
      opened = false;
    }
    if (!opened) {
      await _copy(
        '$_message\n\n${storyShareLink()}',
        'Aplikasi tidak bisa dibuka. Teks cerita disalin.',
      );
    }
  }

  /// Mengubah galat teknis menjadi pesan yang bisa ditindaklanjuti.
  String _explain(Object error, {required String action}) {
    debugPrint('Batik Story: gagal $action kartu: $error');
    if (error.toString().contains('ClassNotFoundException')) {
      return 'Plugin Android belum masuk ke aplikasi yang terpasang. Hapus '
          'aplikasi dari HP, jalankan "flutter clean" lalu "flutter pub get", '
          'kemudian "flutter run" lagi.';
    }
    if (error is MissingPluginException) {
      return 'Plugin belum terpasang di aplikasi yang sedang berjalan. '
          'Hentikan aplikasi, jalankan "flutter pub get", lalu jalankan '
          'ulang dengan "flutter run" (bukan hot reload).';
    }
    if (error is GalException) {
      return switch (error.type) {
        GalExceptionType.accessDenied =>
          'Akses galeri ditolak. Izinkan di Pengaturan > Aplikasi > ReBatik.',
        GalExceptionType.notEnoughSpace => 'Penyimpanan HP penuh.',
        _ => 'Gagal menyimpan ke galeri (${error.type.name}).',
      };
    }
    return 'Kartu belum bisa $action: $error';
  }

  /// Mengubah kartu di layar menjadi data PNG beresolusi tinggi, tanpa file
  /// sementara sehingga tidak bergantung pada akses folder.
  Future<Uint8List> _renderCard() async {
    await WidgetsBinding.instance.endOfFrame;
    final cardContext = _cardKey.currentContext;
    if (cardContext == null) throw StateError('Kartu belum tampil di layar.');
    // ignore: use_build_context_synchronously
    final boundary = cardContext.findRenderObject() as RenderRepaintBoundary;
    final image = await boundary.toImage(pixelRatio: 3);
    final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
    if (bytes == null) throw StateError('Gagal membuat gambar kartu.');
    return bytes.buffer.asUint8List();
  }

  Future<void> _shareImage() async {
    if (_working) return;
    setState(() {
      _working = true;
      _error = null;
    });
    try {
      final bytes = await _renderCard();
      await Share.shareXFiles(
        [XFile.fromData(bytes, mimeType: 'image/png')],
        fileNameOverrides: ['batik-story-${motif.id}.png'],
        text: '$_message\n\n${storyShareLink()}',
      );
    } catch (e) {
      if (mounted) setState(() => _error = _explain(e, action: 'dibagikan'));
    } finally {
      if (mounted) setState(() => _working = false);
    }
  }

  Future<void> _downloadImage() async {
    if (_working) return;
    setState(() {
      _working = true;
      _error = null;
    });
    try {
      final bytes = await _renderCard();
      if (!await Gal.hasAccess()) {
        if (!await Gal.requestAccess()) {
          if (mounted) {
            setState(() => _error =
                'Akses galeri ditolak. Izinkan di Pengaturan > Aplikasi > ReBatik.');
          }
          return;
        }
      }
      await Gal.putImageBytes(bytes, album: 'ReBatik');
      if (mounted) Navigator.of(context).pop();
      _toast('Kartu disimpan ke galeri.');
    } catch (e) {
      if (mounted) setState(() => _error = _explain(e, action: 'disimpan'));
    } finally {
      if (mounted) setState(() => _working = false);
    }
  }

  void _run(BuildContext context, Future<void> Function() action) {
    Navigator.of(context).pop();
    action();
  }

  @override
  Widget build(BuildContext context) {
    final link = storyShareLink();
    final full = '$_message\n\nBaca selengkapnya: $link';

    final options = <_ShareOption>[
      _ShareOption(
        label: 'WhatsApp',
        badge: const _Badge(
          color: Color(0xFF25D366),
          child: Icon(Icons.phone, color: Colors.white, size: 22),
        ),
        onTap: () => _open(
          Uri.parse('https://wa.me/?text=${Uri.encodeComponent(full)}'),
        ),
      ),
      _ShareOption(
        label: 'Instagram',
        badge: const _Badge(
          gradient: LinearGradient(
            begin: Alignment.bottomLeft,
            end: Alignment.topRight,
            colors: [Color(0xFFFEDA75), Color(0xFFFA7E1E), Color(0xFFD62976), Color(0xFF4F5BD5)],
          ),
          child: Icon(Icons.camera_alt_outlined, color: Colors.white, size: 24),
        ),
        // Instagram tidak menerima teks lewat tautan: salin dulu, lalu buka.
        onTap: () async {
          await _copy(full, 'Teks disalin. Tempel di Instagram.');
          await _open(Uri.parse('https://www.instagram.com/'));
        },
      ),
      _ShareOption(
        label: 'Telegram',
        badge: const _Badge(
          color: Color(0xFF2AABEE),
          child: Icon(Icons.send, color: Colors.white, size: 21),
        ),
        onTap: () => _open(
          Uri.https('t.me', '/share/url', {'url': link, 'text': _message}),
        ),
      ),
      _ShareOption(
        label: 'Facebook',
        badge: const _Badge(
          color: Color(0xFF1877F2),
          child: Text(
            'f',
            style: TextStyle(
              color: Colors.white,
              fontSize: 28,
              fontWeight: FontWeight.w800,
              height: 1,
            ),
          ),
        ),
        onTap: () => _open(
          Uri.https('www.facebook.com', '/sharer/sharer.php', {'u': link}),
        ),
      ),
      _ShareOption(
        label: 'Salin Link',
        badge: const _Badge(
          child: Icon(Icons.link, color: AppColors.storyMahoganyDark, size: 30),
        ),
        onTap: () => _copy(link, 'Tautan disalin.'),
      ),
    ];

    return ClipRRect(
      borderRadius: const BorderRadius.vertical(top: Radius.circular(30)),
      child: DecoratedBox(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [AppColors.storySheetTop, AppColors.storySheetBottom],
          ),
        ),
        child: Stack(
          children: [
            const Positioned(
              left: 0,
              top: 0,
              child: StoryOrnament(
                alignment: Alignment.topLeft,
                width: 110,
                height: 70,
                opacity: 0.85,
              ),
            ),
            const Positioned(
              left: 0,
              bottom: 0,
              child: StoryOrnament(
                alignment: Alignment.bottomLeft,
                width: 130,
                height: 44,
                opacity: 0.8,
              ),
            ),
            const Positioned(
              right: 0,
              bottom: 0,
              child: StoryOrnament(
                alignment: Alignment.bottomRight,
                width: 130,
                height: 44,
                opacity: 0.8,
              ),
            ),
            SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 10, 20, 44),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Stack(
                    alignment: Alignment.topCenter,
                    children: [
                      Container(
                        width: 44,
                        height: 5,
                        margin: const EdgeInsets.only(top: 6),
                        decoration: BoxDecoration(
                          color: const Color(0xFFC9B6A3),
                          borderRadius: BorderRadius.circular(3),
                        ),
                      ),
                      Align(
                        alignment: Alignment.topRight,
                        child: Material(
                          color: const Color(0xFFFFF6E8),
                          shape: const CircleBorder(
                            side: BorderSide(color: AppColors.storyCardBorder),
                          ),
                          child: IconButton(
                            tooltip: 'Tutup',
                            onPressed: () => Navigator.of(context).pop(),
                            icon: const Icon(
                              Icons.close,
                              color: AppColors.storyMahoganyDark,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.send_outlined,
                        size: 30,
                        color: AppColors.storyGoldDeep,
                      ),
                      SizedBox(width: 12),
                      Flexible(
                        child: Text(
                          'Bagikan Cerita Batik',
                          style: TextStyle(
                            fontFamily: AppFonts.garamond,
                            fontSize: 28,
                            fontWeight: FontWeight.bold,
                            color: AppColors.storyInk,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Sebarkan kisah dan makna ${motif.name} ke lebih banyak orang.',
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 16,
                      height: 1.3,
                      color: AppColors.storyBody,
                    ),
                  ),
                  const SizedBox(height: 16),
                  // Kartu yang akan dibagikan/diunduh, diperkecil agar muat.
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    child: RepaintBoundary(
                      key: _cardKey,
                      child: StoryShareCard(motif: motif, quote: _cardQuote),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: _ActionButton(
                          icon: Icons.ios_share,
                          label: 'Bagikan Kartu',
                          filled: true,
                          busy: _working,
                          onPressed: _shareImage,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _ActionButton(
                          icon: Icons.download_outlined,
                          label: 'Unduh Kartu',
                          filled: false,
                          busy: _working,
                          onPressed: _downloadImage,
                        ),
                      ),
                    ],
                  ),
                  if (_error != null) ...[
                    const SizedBox(height: 12),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFFE9E5),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: AppColors.danger),
                      ),
                      child: Text(
                        _error!,
                        style: const TextStyle(
                          fontSize: 14,
                          height: 1.3,
                          color: AppColors.storyInk,
                        ),
                      ),
                    ),
                  ],
                  const SizedBox(height: 16),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      for (var i = 0; i < options.length; i++) ...[
                        if (i > 0) const SizedBox(width: 8),
                        Expanded(
                          child: _OptionTile(
                            option: options[i],
                            onTap: () => _run(context, options[i].onTap),
                          ),
                        ),
                      ],
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ActionButton extends StatelessWidget {
  const _ActionButton({
    required this.icon,
    required this.label,
    required this.filled,
    required this.busy,
    required this.onPressed,
  });

  final IconData icon;
  final String label;
  final bool filled;
  final bool busy;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final fg = filled ? AppColors.storyInk : const Color(0xFFFFF4E2);
    return Material(
      color: Colors.transparent,
      child: Ink(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(999),
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: filled
                ? const [Color(0xFFFFD98F), Color(0xFFF0A93A)]
                : const [
                    AppColors.storyMahoganyLight,
                    AppColors.storyMahoganyDark,
                  ],
          ),
          boxShadow: const [
            BoxShadow(
              color: Color(0x40000000),
              blurRadius: 8,
              offset: Offset(0, 3),
            ),
          ],
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(999),
          onTap: busy ? null : onPressed,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 13),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (busy)
                  SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: fg,
                    ),
                  )
                else
                  Icon(icon, size: 19, color: fg),
                const SizedBox(width: 8),
                Flexible(
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: fg,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ShareOption {
  const _ShareOption({
    required this.label,
    required this.badge,
    required this.onTap,
  });

  final String label;
  final Widget badge;
  final Future<void> Function() onTap;
}

class _OptionTile extends StatelessWidget {
  const _OptionTile({required this.option, required this.onTap});

  final _ShareOption option;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: 'Bagikan lewat ${option.label}',
      child: Material(
        color: const Color(0xFFFFF8EE),
        borderRadius: BorderRadius.circular(20),
        elevation: 2,
        shadowColor: const Color(0x336B2B14),
        child: InkWell(
          borderRadius: BorderRadius.circular(20),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 2),
            child: Column(
              children: [
                option.badge,
                const SizedBox(height: 8),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    option.label,
                    maxLines: 1,
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: AppColors.storyInk,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Lingkaran berwarna sebagai pengganti logo aplikasi. Ganti dengan logo
/// resmi (SVG/PNG) bila sudah tersedia di aset proyek.
class _Badge extends StatelessWidget {
  const _Badge({required this.child, this.color, this.gradient});

  final Widget child;
  final Color? color;
  final Gradient? gradient;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 44,
      height: 44,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: color,
        gradient: gradient,
      ),
      child: child,
    );
  }
}
