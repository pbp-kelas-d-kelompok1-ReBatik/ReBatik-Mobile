import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_fonts.dart';
import '../models/custom_models.dart';

void showCustomSnack(BuildContext context, String message) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(message)));
}

/// Kepala halaman bergaya web: eyebrow kecil, judul Garamond, subjudul.
class CustomHeader extends StatelessWidget {
  const CustomHeader({
    required this.eyebrow,
    required this.title,
    this.subtitle,
    super.key,
  });

  final String eyebrow;
  final String title;
  final String? subtitle;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          eyebrow,
          style: const TextStyle(
            color: AppColors.brownMuted,
            fontSize: 12,
            fontWeight: FontWeight.bold,
            letterSpacing: 1.4,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          title,
          style: const TextStyle(
            color: AppColors.brownDark,
            fontFamily: AppFonts.garamond,
            fontSize: 32,
            fontWeight: FontWeight.bold,
            height: 1.1,
          ),
        ),
        if (subtitle != null) ...[
          const SizedBox(height: 8),
          Text(
            subtitle!,
            style: const TextStyle(
              color: AppColors.brownMuted,
              fontSize: 15,
              height: 1.45,
            ),
          ),
        ],
      ],
    );
  }
}

/// Kartu pilihan (radio visual) dengan tanda centang saat dipilih.
class OptionCard extends StatelessWidget {
  const OptionCard({
    required this.selected,
    required this.onTap,
    required this.child,
    this.padding = const EdgeInsets.all(14),
    super.key,
  });

  final bool selected;
  final VoidCallback onTap;
  final Widget child;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.card,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Ink(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: selected ? AppColors.button : AppColors.border,
              width: selected ? 2.2 : 1,
            ),
            boxShadow: const [
              BoxShadow(
                color: AppColors.cardShadow,
                blurRadius: 8,
                offset: Offset(0, 3),
              ),
            ],
          ),
          child: Stack(
            children: [
              Padding(padding: padding, child: child),
              if (selected)
                const Positioned(
                  top: 8,
                  right: 8,
                  child: CircleAvatar(
                    radius: 12,
                    backgroundColor: AppColors.button,
                    child: Icon(Icons.check, size: 16, color: Colors.white),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Gambar jaringan dengan placeholder bila URL kosong atau gagal dimuat.
class NetImage extends StatelessWidget {
  const NetImage({
    required this.url,
    this.height,
    this.width,
    this.fit = BoxFit.cover,
    this.icon = Icons.image_outlined,
    this.radius = 12,
    super.key,
  });

  final String url;
  final double? height;
  final double? width;
  final BoxFit fit;
  final IconData icon;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final placeholder = Container(
      height: height,
      width: width,
      color: AppColors.cream,
      alignment: Alignment.center,
      child: Icon(icon, size: 36, color: AppColors.brownMuted),
    );
    return ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: url.isEmpty
          ? placeholder
          : Image.network(
              url,
              height: height,
              width: width,
              fit: fit,
              errorBuilder: (context, error, stackTrace) {
                debugPrint('NetImage gagal memuat $url: $error');
                return placeholder;
              },
              loadingBuilder: (context, child, progress) =>
                  progress == null ? child : placeholder,
            ),
    );
  }
}

/// Deretan lingkaran warna dari kode hex palet.
class SwatchStrip extends StatelessWidget {
  const SwatchStrip({required this.colors, this.size = 22, super.key});

  final List<String> colors;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 6,
      runSpacing: 6,
      children: [
        for (final hex in colors)
          Container(
            width: size,
            height: size,
            decoration: BoxDecoration(
              color: parseHexColor(hex),
              shape: BoxShape.circle,
              border: Border.all(color: AppColors.border),
            ),
          ),
      ],
    );
  }
}

/// Label kecil berbentuk pil (status pesanan, preferensi, dsb).
class Pill extends StatelessWidget {
  const Pill(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: const Color(0xFFF8EAD4),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        text,
        style: const TextStyle(
          color: AppColors.button,
          fontSize: 12,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

/// Kartu putih bergaya `order-card` di web.
class SectionCard extends StatelessWidget {
  const SectionCard({required this.child, this.title, super.key});

  final String? title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
        boxShadow: const [
          BoxShadow(
            color: AppColors.cardShadow,
            blurRadius: 8,
            offset: Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (title != null) ...[
            Text(
              title!,
              style: const TextStyle(
                color: AppColors.brownDark,
                fontSize: 17,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
          ],
          child,
        ],
      ),
    );
  }
}

/// Satu baris "label: nilai" untuk ringkasan. Dengan [colon] label dan nilai
/// dipisah titik dua rata (gaya kartu detail), [trailing] tampil sebelum nilai.
class InfoRow extends StatelessWidget {
  const InfoRow(
    this.label,
    this.value, {
    this.colon = false,
    this.trailing,
    this.labelWidth = 110,
    super.key,
  });

  final String label;
  final String value;
  final bool colon;
  final double labelWidth;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: labelWidth,
            child: Text(
              label,
              style: TextStyle(
                color: colon ? AppColors.brownDark : AppColors.brownMuted,
              ),
            ),
          ),
          if (colon)
            const SizedBox(
              width: 14,
              child: Text(':', style: TextStyle(color: AppColors.brownDark)),
            ),
          Expanded(
            child: Row(
              children: [
                if (trailing != null) ...[trailing!, const SizedBox(width: 8)],
                Flexible(
                  child: Text(
                    value.isEmpty ? '-' : value,
                    style: TextStyle(
                      color: AppColors.brownDark,
                      fontWeight: colon ? FontWeight.w500 : FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Dekorasi input yang seragam untuk seluruh form Batik Custom.
InputDecoration customInputDecoration(String label, {String? hint}) {
  OutlineInputBorder border(Color color, [double width = 1]) =>
      OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: color, width: width),
      );
  return InputDecoration(
    labelText: label,
    hintText: hint,
    filled: true,
    fillColor: Colors.white,
    labelStyle: const TextStyle(color: AppColors.brownMuted),
    border: border(AppColors.border),
    enabledBorder: border(AppColors.border),
    focusedBorder: border(AppColors.button, 1.8),
    errorBorder: border(AppColors.danger),
    focusedErrorBorder: border(AppColors.danger, 1.8),
  );
}

// ---------------------------------------------------------------------------
// Komponen gaya baru (mengikuti desain: stepper, tile pilihan, tag emas).
// ---------------------------------------------------------------------------

/// Garis emas dengan belah ketupat di tengah, pemisah di bawah stepper.
class OrnamentDivider extends StatelessWidget {
  const OrnamentDivider({super.key});

  @override
  Widget build(BuildContext context) {
    const line = Expanded(
      child: Divider(color: AppColors.gold, thickness: 1.2, height: 1),
    );
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const SizedBox(width: 70),
        line,
        const SizedBox(width: 8),
        Transform.rotate(
          angle: 0.785398,
          child: Container(width: 7, height: 7, color: AppColors.gold),
        ),
        const SizedBox(width: 8),
        line,
        const SizedBox(width: 70),
      ],
    );
  }
}

/// Stepper 3 langkah: Kategori Fashion, Gaya (Vibe), Warna (Color).
class CustomStepper extends StatelessWidget {
  const CustomStepper({required this.current, super.key});

  /// 1, 2, atau 3.
  final int current;

  static const _labels = ['Kategori\nFashion', 'Gaya\n(Vibe)', 'Warna\n(Color)'];

  Widget _circle(int step) {
    final done = step < current;
    final active = step == current;
    return Container(
      width: 32,
      height: 32,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: done || active ? AppColors.homeBrownDark : AppColors.creamLight,
        border: Border.all(color: AppColors.gold, width: 2),
      ),
      child: done
          ? const Icon(Icons.check, size: 18, color: AppColors.homeGoldLight)
          : Text(
              '$step',
              style: TextStyle(
                color: active ? AppColors.homeGoldLight : AppColors.brownDark,
                fontWeight: FontWeight.bold,
                fontSize: 16,
              ),
            ),
    );
  }

  Widget _step(int step) => SizedBox(
    width: 76,
    child: Column(
      children: [
        _circle(step),
        const SizedBox(height: 6),
        Text(
          _labels[step - 1],
          textAlign: TextAlign.center,
          style: const TextStyle(
            color: AppColors.brownDark,
            fontSize: 12,
            height: 1.2,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    ),
  );

  Widget _connector(int after) => Expanded(
    child: Padding(
      padding: const EdgeInsets.only(top: 15),
      child: Container(
        height: 2,
        color: after < current ? AppColors.gold : AppColors.border,
      ),
    ),
  );

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _step(1),
        _connector(1),
        _step(2),
        _connector(2),
        _step(3),
      ],
    );
  }
}

/// Kepala langkah wizard: stepper, pemisah emas, judul tengah, subjudul.
class WizardHeader extends StatelessWidget {
  const WizardHeader({
    required this.step,
    required this.title,
    required this.subtitle,
    this.italic = false,
    super.key,
  });

  final int step;
  final String title;
  final String subtitle;
  final bool italic;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        CustomStepper(current: step),
        const SizedBox(height: 14),
        const OrnamentDivider(),
        const SizedBox(height: 14),
        Text(
          title,
          textAlign: TextAlign.center,
          style: TextStyle(
            color: AppColors.homeBrownDark,
            fontFamily: AppFonts.garamond,
            fontSize: 32,
            fontWeight: FontWeight.bold,
            fontStyle: italic ? FontStyle.italic : FontStyle.normal,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          subtitle,
          textAlign: TextAlign.center,
          style: const TextStyle(color: AppColors.brownMuted, height: 1.4),
        ),
      ],
    );
  }
}

/// Tile pilihan dengan gambar di kiri penuh tinggi, teks, dan tombol panah.
class ChoiceTile extends StatelessWidget {
  const ChoiceTile({
    required this.image,
    required this.title,
    required this.selected,
    required this.onTap,
    this.subtitle,
    this.detail,
    this.extra,
    this.imageWidth = 112,
    super.key,
  });

  final Widget image;
  final String title;
  final String? subtitle;
  final String? detail;
  final Widget? extra;
  final bool selected;
  final VoidCallback onTap;
  final double imageWidth;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: onTap,
        child: Ink(
          decoration: BoxDecoration(
            color: AppColors.card,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: selected ? AppColors.gold : AppColors.border,
              width: selected ? 2.4 : 1,
            ),
            boxShadow: const [
              BoxShadow(
                color: AppColors.cardShadow,
                blurRadius: 8,
                offset: Offset(0, 3),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 124),
              child: Stack(
                children: [
                  Positioned(
                    left: 0,
                    top: 0,
                    bottom: 0,
                    width: imageWidth,
                    child: image,
                  ),
                  Padding(
                    padding: EdgeInsets.fromLTRB(imageWidth + 12, 12, 12, 12),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                title,
                                style: const TextStyle(
                                  color: AppColors.homeBrownDark,
                                  fontFamily: AppFonts.garamond,
                                  fontSize: 21,
                                  fontWeight: FontWeight.bold,
                                  height: 1.15,
                                ),
                              ),
                              if (subtitle != null && subtitle!.isNotEmpty) ...[
                                const SizedBox(height: 3),
                                Text(
                                  subtitle!,
                                  style: const TextStyle(
                                    color: AppColors.brownDark,
                                    fontSize: 13,
                                    height: 1.35,
                                  ),
                                ),
                              ],
                              if (detail != null && detail!.isNotEmpty) ...[
                                const SizedBox(height: 3),
                                Text(
                                  detail!,
                                  style: const TextStyle(
                                    color: AppColors.brownMuted,
                                    fontSize: 12,
                                    height: 1.35,
                                  ),
                                ),
                              ],
                              if (extra != null) ...[
                                const SizedBox(height: 8),
                                extra!,
                              ],
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        Container(
                          width: 30,
                          height: 30,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: selected
                                ? AppColors.gold
                                : AppColors.homeBrownDark,
                          ),
                          child: Icon(
                            selected ? Icons.check : Icons.chevron_right,
                            size: 20,
                            color: Colors.white,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Tag kecil berlatar emas, contoh "Unisex" pada kartu motif.
class GoldTag extends StatelessWidget {
  const GoldTag(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) {
    final label = text.isEmpty
        ? text
        : '${text[0].toUpperCase()}${text.substring(1)}';
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
      decoration: BoxDecoration(
        color: AppColors.gold,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        label,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 11,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}

/// Susunan halaman wizard: isi bisa di-scroll, tombol aksi tetap di bawah.
class WizardLayout extends StatelessWidget {
  const WizardLayout({required this.children, this.bottom, super.key});

  final List<Widget> children;
  final Widget? bottom;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 18, 20, 12),
            children: children,
          ),
        ),
        if (bottom != null)
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 18),
            child: bottom,
          ),
      ],
    );
  }
}