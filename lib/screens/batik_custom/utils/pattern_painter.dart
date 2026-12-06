import 'dart:async';
import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';

import '../models/custom_models.dart';

/// Memuat gambar jaringan menjadi [ui.Image] agar bisa digambar di kanvas.
Future<ui.Image> loadUiImage(String url) {
  final completer = Completer<ui.Image>();
  // Perkecil saat decode (maks. 1024 px lebar) supaya cepat dan hemat memori,
  // terutama saat motif diberi warna piksel demi piksel.
  final provider = ResizeImage(NetworkImage(url), width: 1024);
  final stream = provider.resolve(ImageConfiguration.empty);
  late final ImageStreamListener listener;
  listener = ImageStreamListener(
    (info, _) {
      // clone(): salinan milik kita, tidak ikut dibuang saat listener dilepas.
      if (!completer.isCompleted) completer.complete(info.image.clone());
      stream.removeListener(listener);
    },
    onError: (error, stackTrace) {
      if (!completer.isCompleted) completer.completeError(error, stackTrace);
      stream.removeListener(listener);
    },
  );
  stream.addListener(listener);
  return completer.future;
}

/// Mewarnai piksel gelap motif dengan [hex], sama dengan `getTintedMotif`
/// di custom_studio.js: piksel transparan dan hampir putih dibiarkan, sisanya
/// diberi warna pilihan dengan kecerahan mengikuti luminansi aslinya.
Future<ui.Image> tintMotif(ui.Image source, String hex) async {
  final color = parseHexColor(hex);
  final red = (color.r * 255).round();
  final green = (color.g * 255).round();
  final blue = (color.b * 255).round();

  final byteData = await source.toByteData(format: ui.ImageByteFormat.rawRgba);
  if (byteData == null) return source;
  final data = Uint8List.fromList(byteData.buffer.asUint8List());

  for (var i = 0; i < data.length; i += 4) {
    final alpha = data[i + 3];
    if (alpha == 0) continue;
    // rawRgba berisi alpha premultiplied; hitung luminansi dari warna asli.
    final factor = 255 / alpha;
    final r = math.min(255.0, data[i] * factor);
    final g = math.min(255.0, data[i + 1] * factor);
    final b = math.min(255.0, data[i + 2] * factor);
    final luminance = 0.299 * r + 0.587 * g + 0.114 * b;
    if (luminance > 242) continue;
    final shade = math.max(0.22, math.min(1.0, luminance / 255));
    final premul = alpha / 255;
    data[i] = (red * shade * premul).round();
    data[i + 1] = (green * shade * premul).round();
    data[i + 2] = (blue * shade * premul).round();
  }

  final completer = Completer<ui.Image>();
  ui.decodeImageFromPixels(
    data,
    source.width,
    source.height,
    ui.PixelFormat.rgba8888,
    completer.complete,
  );
  return completer.future;
}

/// Ukuran kanvas logis yang sama dengan `<canvas width=1200 height=780>` di web.
const double kPatternWidth = 1200;
const double kPatternHeight = 780;

/// Menggambar pola batik dengan algoritma yang sama dengan `draw()` di
/// custom_studio.js (single, grid, brick, half drop, mirror).
class PatternPainter extends CustomPainter {
  PatternPainter({required this.image, required this.settings});

  final ui.Image? image;
  final PatternSettings settings;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.clipRect(Offset.zero & size);
    canvas.save();
    canvas.scale(size.width / kPatternWidth, size.height / kPatternHeight);

    const w = kPatternWidth;
    const h = kPatternHeight;

    canvas.drawRect(
      const Rect.fromLTWH(0, 0, w, h),
      Paint()
        ..color =
            kBackgroundColors[settings.background] ??
            kBackgroundColors['plain']!,
    );

    final img = image;
    if (img != null && !img.debugDisposed) {
      final iw = img.width.toDouble();
      final ih = img.height.toDouble();
      final s = settings.scale / 100;
      final angle = settings.rotation * math.pi / 180;
      final ratio = ih / iw;
      final src = Rect.fromLTWH(0, 0, iw, ih);
      final paint = Paint()..filterQuality = FilterQuality.medium;

      if (settings.layout == 'single') {
        final fit = math.min(w * 0.82 / iw, h * 0.82 / ih) * s;
        final tw = iw * fit;
        final th = ih * fit;
        canvas.save();
        canvas.translate(w / 2, h / 2);
        canvas.rotate(angle);
        canvas.drawImageRect(
          img,
          src,
          Rect.fromLTWH(-tw / 2, -th / 2, tw, th),
          paint,
        );
        canvas.restore();
      } else {
        final tw = math.max(70.0, 230 * s);
        final th = tw * ratio;
        final density = settings.gap.toDouble();
        final stepX = math.max(20.0, tw * (2.1 - density / 100 * 0.85));
        final stepY = math.max(20.0, th * (2.1 - density / 100 * 0.85));
        final staggerLayout =
            settings.layout == 'brick' || settings.layout == 'half_drop';

        var row = 0;
        for (var y = -stepY; y < h + stepY; y += stepY) {
          final odd = row.isOdd;
          final offset = staggerLayout && odd ? stepX / 2 : 0.0;
          final rowY =
              y + (settings.layout == 'half_drop' && odd ? stepY / 2 : 0.0);

          for (var x = -stepX; x < w + stepX; x += stepX) {
            canvas.save();
            canvas.translate(x + offset + tw / 2, rowY + th / 2);
            canvas.rotate(angle);
            if (settings.layout == 'mirror' && odd) canvas.scale(-1, 1);
            canvas.drawImageRect(
              img,
              src,
              Rect.fromLTWH(-tw / 2, -th / 2, tw, th),
              paint,
            );
            canvas.restore();
          }
          row++;
        }
      }
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(PatternPainter old) =>
      old.image != image || old.settings != settings;
}