import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:gal/gal.dart';
import 'package:share_plus/share_plus.dart';

import '../../../core/constants/app_assets.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_fonts.dart';
import '../models/custom_models.dart';
import 'pattern_preview.dart';

/// Membuka dialog "Bagikan Karya Batikmu" berisi pratinjau kartu desain yang
/// bisa diunduh ke galeri atau dibagikan sebagai gambar.
Future<void> showDesignShareDialog(
  BuildContext context, {
  required String motifName,
  required String imageUrl,
  required PatternSettings settings,
  String paletteName = '',
  String styleName = '',
  List<String> swatches = const [],
}) {
  return showDialog<void>(
    context: context,
    builder: (_) => _DesignShareDialog(
      card: DesignCard(
        motifName: motifName,
        imageUrl: imageUrl,
        settings: settings,
        paletteName: paletteName,
        styleName: styleName,
        swatches: swatches,
      ),
    ),
  );
}

/// Kartu desain personal yang dirender lalu diunduh/dibagikan.
class DesignCard extends StatelessWidget {
  const DesignCard({
    required this.motifName,
    required this.imageUrl,
    required this.settings,
    this.paletteName = '',
    this.styleName = '',
    this.swatches = const [],
    super.key,
  });

  final String motifName;
  final String imageUrl;
  final PatternSettings settings;
  final String paletteName;
  final String styleName;
  final List<String> swatches;

  static const _serif = TextStyle(
    fontFamily: AppFonts.garamond,
    color: AppColors.homeBrownDark,
  );

  @override
  Widget build(BuildContext context) {
    const bold = TextStyle(fontWeight: FontWeight.bold);
    final colors = swatches.isEmpty ? kDefaultSwatches : swatches;

    return Container(
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 10),
      decoration: BoxDecoration(
        color: AppColors.homeCreamLight,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.gold.withValues(alpha: 0.7)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Align(
            alignment: Alignment.centerRight,
            child: Text(
              'CREATIVE STUDIO',
              style: _serif.copyWith(
                fontSize: 9,
                letterSpacing: 1.2,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Karya Batikmu, Cerita Gayamu',
            textAlign: TextAlign.center,
            style: _serif.copyWith(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          Text(
            'Dipersonalisasi khusus untukmu',
            style: _serif.copyWith(fontSize: 12, color: AppColors.brownMuted),
          ),
          const SizedBox(height: 10),
          Stack(
            children: [
              PatternPreview(imageUrl: imageUrl, settings: settings),
              const Positioned(
                right: 10,
                bottom: 6,
                child: Text(
                  'ReBatik',
                  style: TextStyle(
                    color: Colors.white,
                    fontStyle: FontStyle.italic,
                    fontWeight: FontWeight.bold,
                    fontFamily: AppFonts.garamond,
                    fontSize: 14,
                    shadows: [Shadow(blurRadius: 4, color: Colors.black54)],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: const Color(0xFFF8EAD4),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Text.rich(
              TextSpan(
                style: _serif.copyWith(fontSize: 13, height: 1.35),
                children: [
                  TextSpan(text: motifName, style: bold),
                  if (styleName.isNotEmpty) ...[
                    const TextSpan(text: ', style '),
                    TextSpan(text: styleName, style: bold),
                  ],
                  if (paletteName.isNotEmpty) ...[
                    const TextSpan(text: ' dan color palette '),
                    TextSpan(text: paletteName, style: bold),
                  ],
                  const TextSpan(text: '\nkamu cocok dengan motif '),
                  TextSpan(text: '$motifName!', style: bold),
                  TextSpan(
                    text: '\nYour style. Your colors. Your batik.',
                    style: TextStyle(
                      fontStyle: FontStyle.italic,
                      color: AppColors.brownMuted,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 8),
          Wrap(
            alignment: WrapAlignment.center,
            spacing: 6,
            runSpacing: 6,
            children: [
              if (styleName.isNotEmpty) _chip(Text(styleName.toUpperCase())),
              _chip(
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    for (final hex in colors.take(5))
                      Container(
                        width: 12,
                        height: 12,
                        margin: const EdgeInsets.only(right: 3),
                        decoration: BoxDecoration(
                          color: parseHexColor(hex),
                          shape: BoxShape.circle,
                        ),
                      ),
                    if (paletteName.isNotEmpty) ...[
                      const SizedBox(width: 4),
                      Text(paletteName.toUpperCase()),
                    ],
                  ],
                ),
              ),
              _chip(Text(motifName.toUpperCase())),
            ],
          ),
          const SizedBox(height: 8),
          Align(
            alignment: Alignment.centerLeft,
            child: Text(
              'Made with ReBatik',
              style: _serif.copyWith(fontSize: 10, color: AppColors.brownMuted),
            ),
          ),
          const SizedBox(height: 2),
          Text(
            'Celebrating the beauty of Indonesian batik',
            style: _serif.copyWith(
              fontSize: 10,
              fontStyle: FontStyle.italic,
              color: AppColors.brownMuted,
            ),
          ),
        ],
      ),
    );
  }

  Widget _chip(Widget child) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(20),
      border: Border.all(color: AppColors.border),
    ),
    child: DefaultTextStyle(
      style: _serif.copyWith(fontSize: 10, fontWeight: FontWeight.bold),
      child: child,
    ),
  );
}

/// Kartu mungil bermiring untuk ajakan "Buat Kartu Desain" di Custom Studio.
class DesignCardTeaser extends StatelessWidget {
  const DesignCardTeaser({
    required this.imageUrl,
    required this.settings,
    this.swatches = const [],
    super.key,
  });

  final String imageUrl;
  final PatternSettings settings;
  final List<String> swatches;

  @override
  Widget build(BuildContext context) {
    final colors = swatches.isEmpty ? kDefaultSwatches : swatches;
    return Transform.rotate(
      angle: -0.07,
      child: Container(
        width: 112,
        padding: const EdgeInsets.all(6),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: AppColors.gold),
          boxShadow: const [
            BoxShadow(
              color: AppColors.cardShadow,
              blurRadius: 6,
              offset: Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: PatternPreview(imageUrl: imageUrl, settings: settings),
            ),
            const SizedBox(height: 4),
            const Text(
              'Motif Batik Saya',
              style: TextStyle(
                fontFamily: AppFonts.garamond,
                fontSize: 10,
                fontWeight: FontWeight.bold,
                color: AppColors.homeBrownDark,
              ),
            ),
            const SizedBox(height: 3),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                for (final hex in colors.take(4))
                  Container(
                    width: 8,
                    height: 8,
                    margin: const EdgeInsets.symmetric(horizontal: 1.5),
                    decoration: BoxDecoration(
                      color: parseHexColor(hex),
                      shape: BoxShape.circle,
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _DesignShareDialog extends StatefulWidget {
  const _DesignShareDialog({required this.card});

  final DesignCard card;

  @override
  State<_DesignShareDialog> createState() => _DesignShareDialogState();
}

class _DesignShareDialogState extends State<_DesignShareDialog> {
  final _cardKey = GlobalKey();
  bool _working = false;
  String? _error;

  String _explain(Object error, {required String action}) {
    if (error is MissingPluginException) {
      return 'Plugin belum terpasang di aplikasi yang sedang berjalan. '
          'Jalankan ulang dengan "flutter run" (bukan hot reload).';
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

  Future<Uint8List> _render() async {
    await WidgetsBinding.instance.endOfFrame;
    if (!mounted) throw StateError('Kartu sudah ditutup.');
    final boundary =
        _cardKey.currentContext?.findRenderObject() as RenderRepaintBoundary?;
    if (boundary == null) throw StateError('Kartu belum tampil di layar.');
    final image = await boundary.toImage(pixelRatio: 3);
    final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
    if (bytes == null) throw StateError('Gagal membuat gambar kartu.');
    return bytes.buffer.asUint8List();
  }

  Future<void> _run(Future<void> Function() action, String verb) async {
    if (_working) return;
    setState(() {
      _working = true;
      _error = null;
    });
    try {
      await action();
    } catch (e) {
      if (mounted) setState(() => _error = _explain(e, action: verb));
    } finally {
      if (mounted) setState(() => _working = false);
    }
  }

  Future<void> _share() => _run(() async {
    final bytes = await _render();
    await Share.shareXFiles(
      [XFile.fromData(bytes, mimeType: 'image/png')],
      fileNameOverrides: ['kartu-desain-batik.png'],
      text: 'Karya batikku dari ReBatik!',
    );
  }, 'dibagikan');

  Future<void> _download() => _run(() async {
    final bytes = await _render();
    if (!await Gal.hasAccess() && !await Gal.requestAccess()) {
      if (mounted) {
        setState(
          () => _error =
              'Akses galeri ditolak. Izinkan di Pengaturan > Aplikasi > ReBatik.',
        );
      }
      return;
    }
    await Gal.putImageBytes(bytes, album: 'ReBatik');
    if (!mounted) return;
    final messenger = ScaffoldMessenger.of(context);
    Navigator.of(context).pop();
    messenger.showSnackBar(
      const SnackBar(content: Text('Kartu disimpan ke galeri.')),
    );
  }, 'disimpan');

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: AppColors.homeCreamLight,
      insetPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 24),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: [
          SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const SizedBox(height: 6),
                Row(
                  children: [
                    const Expanded(child: Divider(color: AppColors.gold)),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                      child: Text(
                        '✿  CREATIVE STUDIO  ✿',
                        style: TextStyle(
                          fontFamily: AppFonts.garamond,
                          fontSize: 11,
                          letterSpacing: 2,
                          color: AppColors.homeBrown,
                        ),
                      ),
                    ),
                    const Expanded(child: Divider(color: AppColors.gold)),
                  ],
                ),
                const SizedBox(height: 6),
                const Text(
                  'Bagikan Karya Batikmu',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontFamily: AppFonts.garamond,
                    fontSize: 28,
                    height: 1.1,
                    color: AppColors.homeBrownDark,
                  ),
                ),
                const SizedBox(height: 4),
                const Text(
                  'Preview kartu personal desainmu.',
                  style: TextStyle(
                    fontFamily: AppFonts.garamond,
                    fontSize: 15,
                    color: AppColors.brownMuted,
                  ),
                ),
                const SizedBox(height: 10),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(color: AppColors.homeBrown),
                      ),
                      child: const Text(
                        'Ini dia\nkarya batikmu! ♡',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontFamily: AppFonts.garamond,
                          fontSize: 15,
                          fontStyle: FontStyle.italic,
                          color: AppColors.homeBrownDark,
                        ),
                      ),
                    ),
                    const SizedBox(width: 6),
                    Image.asset(
                      AppAssets.happyMascot,
                      height: 84,
                      errorBuilder: (context, error, stackTrace) =>
                          const SizedBox(height: 84),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                RepaintBoundary(key: _cardKey, child: widget.card),
                const SizedBox(height: 12),
                const Text(
                  'Kartu desain siap dibagikan.',
                  style: TextStyle(
                    fontFamily: AppFonts.garamond,
                    fontSize: 14,
                    color: AppColors.brownMuted,
                  ),
                ),
                if (_error != null) ...[
                  const SizedBox(height: 8),
                  Text(
                    _error!,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: AppColors.danger,
                      fontSize: 12,
                    ),
                  ),
                ],
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: _pill(
                        icon: Icons.download_outlined,
                        label: 'Download Kartu',
                        filled: true,
                        onTap: _working ? null : _download,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _pill(
                        icon: Icons.ios_share,
                        label: 'Share Kartu',
                        filled: true,
                        onTap: _working ? null : _share,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                SizedBox(
                  width: double.infinity,
                  child: _pill(
                    label: 'Kembali',
                    filled: false,
                    onTap: () => Navigator.of(context).pop(),
                  ),
                ),
              ],
            ),
          ),
          Positioned(
            top: 4,
            right: 4,
            child: IconButton(
              tooltip: 'Tutup',
              icon: const Icon(Icons.close, color: AppColors.homeBrownDark),
              onPressed: () => Navigator.of(context).pop(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _pill({
    required String label,
    required bool filled,
    required VoidCallback? onTap,
    IconData? icon,
  }) {
    final fg = filled ? Colors.white : AppColors.homeBrownDark;
    return Material(
      color: filled ? AppColors.button : Colors.transparent,
      shape: StadiumBorder(
        side: BorderSide(color: filled ? AppColors.button : AppColors.homeBrown),
      ),
      child: InkWell(
        customBorder: const StadiumBorder(),
        onTap: onTap,
        child: Opacity(
          opacity: onTap == null ? 0.55 : 1,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 13),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (icon != null) ...[
                  Icon(icon, size: 18, color: fg),
                  const SizedBox(width: 6),
                ],
                Flexible(
                  child: Text(
                    label,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontFamily: AppFonts.garamond,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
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