import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../models/custom_models.dart';
import '../utils/pattern_painter.dart';

/// Pratinjau pola batik: memuat gambar motif, menerapkan warna pilihan, lalu
/// menggambarnya dengan [PatternPainter]. Dipakai di studio dan detail desain.
class PatternPreview extends StatefulWidget {
  const PatternPreview({
    required this.imageUrl,
    required this.settings,
    super.key,
  });

  final String imageUrl;
  final PatternSettings settings;

  @override
  State<PatternPreview> createState() => _PatternPreviewState();
}

class _PatternPreviewState extends State<PatternPreview> {
  ui.Image? _original;
  ui.Image? _tinted;
  String? _tintedHex;
  bool _loading = true;
  String? _error;
  int _generation = 0;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void didUpdateWidget(PatternPreview old) {
    super.didUpdateWidget(old);
    if (old.imageUrl != widget.imageUrl) {
      _load();
    } else if (old.settings.colorApplied != widget.settings.colorApplied ||
        old.settings.color != widget.settings.color) {
      _applyTint();
    }
  }

  @override
  void dispose() {
    _generation++;
    super.dispose();
  }

  Future<void> _load() async {
    final generation = ++_generation;
    setState(() {
      _loading = true;
      _error = null;
    });
    if (widget.imageUrl.isEmpty) {
      setState(() {
        _loading = false;
        _error = 'Motif ini belum punya gambar.';
      });
      return;
    }
    try {
      final image = await loadUiImage(widget.imageUrl);
      if (!mounted || generation != _generation) return;
      _tinted = null;
      _tintedHex = null;
      setState(() {
        _original = image;
        _loading = false;
      });
      await _applyTint();
    } catch (_) {
      if (!mounted || generation != _generation) return;
      setState(() {
        _loading = false;
        _error = 'Gambar motif gagal dimuat.';
      });
    }
  }

  Future<void> _applyTint() async {
    final original = _original;
    if (original == null) return;
    if (!widget.settings.colorApplied) {
      if (_tinted != null) {
        setState(() {
          _tinted = null;
          _tintedHex = null;
        });
      }
      return;
    }
    final hex = widget.settings.color;
    if (_tintedHex == hex && _tinted != null) return;
    final generation = _generation;
    try {
      final result = await tintMotif(original, hex);
      if (!mounted || generation != _generation) {
        result.dispose();
        return;
      }
      if (!widget.settings.colorApplied || widget.settings.color != hex) {
        result.dispose();
        return;
      }
      setState(() {
        _tinted = result;
        _tintedHex = hex;
      });
    } catch (_) {
      // Warna gagal diterapkan: tetap tampilkan warna asli motif.
    }
  }

  @override
  Widget build(BuildContext context) {
    final image = widget.settings.colorApplied && _tinted != null
        ? _tinted
        : _original;

    return ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: AspectRatio(
        aspectRatio: kPatternWidth / kPatternHeight,
        child: Stack(
          fit: StackFit.expand,
          children: [
            CustomPaint(
              painter: PatternPainter(image: image, settings: widget.settings),
            ),
            if (_loading)
              const Center(
                child: CircularProgressIndicator(color: AppColors.button),
              ),
            if (_error != null)
              Center(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Text(
                    _error!,
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: AppColors.brownDark),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}


/// [PatternPreview] dengan tombol perbesar di pojok kanan bawah yang membuka
/// pratinjau layar penuh (bisa di-zoom).
class PatternPreviewFrame extends StatelessWidget {
  const PatternPreviewFrame({
    required this.imageUrl,
    required this.settings,
    super.key,
  });

  final String imageUrl;
  final PatternSettings settings;

  void _expand(BuildContext context) {
    showDialog<void>(
      context: context,
      builder: (dialogContext) => Dialog(
        backgroundColor: Colors.black87,
        insetPadding: const EdgeInsets.all(12),
        child: Stack(
          children: [
            Padding(
              padding: const EdgeInsets.all(8),
              child: InteractiveViewer(
                maxScale: 4,
                child: Center(
                  child: PatternPreview(imageUrl: imageUrl, settings: settings),
                ),
              ),
            ),
            Positioned(
              top: 0,
              right: 0,
              child: IconButton(
                tooltip: 'Tutup',
                icon: const Icon(Icons.close, color: Colors.white),
                onPressed: () => Navigator.of(dialogContext).pop(),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        PatternPreview(imageUrl: imageUrl, settings: settings),
        Positioned(
          right: 10,
          bottom: 10,
          child: Material(
            color: Colors.black54,
            borderRadius: BorderRadius.circular(10),
            child: InkWell(
              borderRadius: BorderRadius.circular(10),
              onTap: () => _expand(context),
              child: const Padding(
                padding: EdgeInsets.all(8),
                child: Icon(Icons.open_in_full, size: 18, color: Colors.white),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
