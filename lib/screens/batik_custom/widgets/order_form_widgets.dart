import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_fonts.dart';
import '../../marketplace/models/dropoff_point.dart';

// Warna penanda validasi form pesanan.
const Color kAlertRed = Color(0xFFD33A2C);
const Color kAlertRedSoft = Color(0xFFFDEEEC);
const Color kOkGreen = Color(0xFF3F7D4E);
const Color kOkGreenSoft = Color(0xFFE9F4EC);

// Label field dengan tanda bintang merah bila wajib diisi.
Widget requiredLabel(String text, {bool required = true}) => Text.rich(
  TextSpan(
    text: text,
    children: [
      if (required)
        const TextSpan(
          text: ' *',
          style: TextStyle(color: kAlertRed, fontWeight: FontWeight.bold),
        ),
    ],
  ),
);

// Dekorasi input form pesanan: bingkai merah + pesan merah saat tidak valid.
InputDecoration orderInputDecoration(
  String label, {
  bool required = false,
  String? hint,
  IconData? icon,
}) {
  OutlineInputBorder border(Color color, [double width = 1]) =>
      OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: color, width: width),
      );
  return InputDecoration(
    label: requiredLabel(label, required: required),
    hintText: hint,
    hintStyle: TextStyle(
      color: AppColors.brownMuted.withValues(alpha: 0.6),
      fontSize: 14,
    ),
    hintMaxLines: 3,
    prefixIcon: icon == null
        ? null
        : Icon(icon, size: 20, color: AppColors.brownMuted),
    filled: true,
    fillColor: Colors.white,
    labelStyle: const TextStyle(color: AppColors.brownMuted),
    errorStyle: const TextStyle(
      color: kAlertRed,
      fontWeight: FontWeight.w600,
      fontSize: 12.5,
    ),
    errorMaxLines: 3,
    counterText: '',
    border: border(AppColors.border),
    enabledBorder: border(AppColors.border),
    focusedBorder: border(AppColors.button, 1.8),
    errorBorder: border(kAlertRed, 1.6),
    focusedErrorBorder: border(kAlertRed, 2),
  );
}

// Pesan galat merah dengan ikon, untuk pilihan non-teks (model, drop-off, bayar).
class FieldErrorText extends StatelessWidget {
  const FieldErrorText(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.only(top: 1),
            child: Icon(Icons.error_outline, size: 15, color: kAlertRed),
          ),
          const SizedBox(width: 5),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(
                color: kAlertRed,
                fontSize: 12.5,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

enum SectionStatus { idle, complete, incomplete }

// Kartu satu bagian form. Berbingkai merah + lencana "Belum lengkap" bila
// ada jawaban yang kurang, dan hijau "Lengkap" bila sudah terisi semua.
class FormSectionCard extends StatelessWidget {
  const FormSectionCard({
    required this.number,
    required this.title,
    required this.status,
    required this.child,
    this.subtitle,
    super.key,
  });

  final String number;
  final String title;
  final String? subtitle;
  final SectionStatus status;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final bad = status == SectionStatus.incomplete;
    final ok = status == SectionStatus.complete;
    final accent = bad
        ? kAlertRed
        : ok
        ? kOkGreen
        : AppColors.button;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 220),
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: bad ? kAlertRedSoft : AppColors.card,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: bad
              ? kAlertRed
              : ok
              ? kOkGreen.withValues(alpha: 0.45)
              : AppColors.border,
          width: bad ? 1.8 : 1,
        ),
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
          Row(
            children: [
              CircleAvatar(
                radius: 15,
                backgroundColor: accent,
                child: ok
                    ? const Icon(Icons.check, size: 18, color: Colors.white)
                    : Text(
                        number,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 13,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    color: AppColors.brownDark,
                    fontFamily: AppFonts.garamond,
                    fontSize: 21,
                    fontWeight: FontWeight.bold,
                    height: 1.1,
                  ),
                ),
              ),
              if (bad || ok)
                _StatusBadge(
                  label: bad ? 'Belum lengkap' : 'Lengkap',
                  icon: bad ? Icons.error_outline : Icons.check_circle_outline,
                  color: accent,
                ),
            ],
          ),
          if (subtitle != null) ...[
            const SizedBox(height: 6),
            Text(
              subtitle!,
              style: const TextStyle(
                color: AppColors.brownMuted,
                fontSize: 13,
                height: 1.35,
              ),
            ),
          ],
          const SizedBox(height: 14),
          child,
        ],
      ),
    );
  }
}

class _StatusBadge extends StatelessWidget {
  const _StatusBadge({
    required this.label,
    required this.icon,
    required this.color,
  });

  final String label;
  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: color),
          const SizedBox(width: 4),
          Text(
            label,
            style: TextStyle(
              color: color,
              fontSize: 11.5,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}

// Satu bagian yang belum lengkap beserta aksi lompat ke bagian itu.
class IncompleteItem {
  const IncompleteItem(this.label, this.onTap);

  final String label;
  final VoidCallback onTap;
}

// Banner merah di atas form setelah user menekan "Lanjut" saat masih ada
// jawaban yang kurang.
class FormIncompleteBanner extends StatelessWidget {
  const FormIncompleteBanner({required this.items, super.key});

  final List<IncompleteItem> items;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: kAlertRedSoft,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: kAlertRed, width: 1.6),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.error_outline, color: kAlertRed),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  items.length == 1
                      ? '1 bagian belum lengkap'
                      : '${items.length} bagian belum lengkap',
                  style: const TextStyle(
                    color: kAlertRed,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          const Text(
            'Lengkapi jawaban bertanda merah berikut sebelum melanjutkan. '
            'Ketuk untuk langsung menuju bagiannya.',
            style: TextStyle(
              color: AppColors.brownDark,
              fontSize: 13,
              height: 1.35,
            ),
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final item in items)
                ActionChip(
                  onPressed: item.onTap,
                  avatar: const Icon(
                    Icons.arrow_downward,
                    size: 15,
                    color: kAlertRed,
                  ),
                  label: Text(item.label),
                  labelStyle: const TextStyle(
                    color: kAlertRed,
                    fontWeight: FontWeight.w600,
                    fontSize: 13,
                  ),
                  backgroundColor: Colors.white,
                  side: const BorderSide(color: kAlertRed),
                  shape: const StadiumBorder(),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

// Pilihan cara menerima pesanan (kurir / drop-off).
class DeliveryMethodTile extends StatelessWidget {
  const DeliveryMethodTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.selected,
    required this.onTap,
    super.key,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: selected,
      label: title,
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 160),
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: selected ? const Color(0xFFFBE9C8) : Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: selected ? AppColors.button : AppColors.border,
              width: selected ? 2 : 1,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 34,
                    height: 34,
                    decoration: BoxDecoration(
                      color: selected
                          ? AppColors.button
                          : AppColors.upcyclingSummary,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      icon,
                      size: 18,
                      color: selected ? Colors.white : AppColors.homeBrown,
                    ),
                  ),
                  const Spacer(),
                  Icon(
                    selected
                        ? Icons.radio_button_checked
                        : Icons.radio_button_unchecked,
                    size: 20,
                    color: selected ? AppColors.button : AppColors.border,
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                title,
                style: const TextStyle(
                  color: AppColors.homeBrownDark,
                  fontFamily: AppFonts.garamond,
                  fontSize: 17,
                  height: 1.1,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                subtitle,
                style: const TextStyle(
                  color: AppColors.brownMuted,
                  fontSize: 12.5,
                  height: 1.3,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// Kolom pilih titik drop-off. Menampilkan detail titik yang dipilih
// (data dari API Marketplace) dan tombol untuk membuka daftar lokasi.
class DropOffPointField extends StatelessWidget {
  const DropOffPointField({
    required this.point,
    required this.hasError,
    required this.onTap,
    super.key,
  });

  final DropOffPoint? point;
  final bool hasError;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final point = this.point;
    final borderColor = hasError ? kAlertRed : AppColors.border;

    return Material(
      color: hasError ? kAlertRedSoft : Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(color: borderColor, width: hasError ? 1.8 : 1.2),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(
                point == null ? Icons.add_location_alt_outlined : Icons.place,
                color: hasError ? kAlertRed : AppColors.button,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: point == null
                    ? Padding(
                        padding: const EdgeInsets.symmetric(vertical: 2),
                        child: Text(
                          'Pilih titik Drop-off Point',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                            color: hasError ? kAlertRed : AppColors.brownMuted,
                          ),
                        ),
                      )
                    : Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            point.name,
                            style: const TextStyle(
                              color: AppColors.homeBrownDark,
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          if (point.address.isNotEmpty)
                            _pointLine(Icons.map_outlined, point.address),
                          _pointLine(
                            Icons.location_city_outlined,
                            [
                              point.city,
                              point.province,
                            ].where((t) => t.isNotEmpty).join(', '),
                          ),
                          if (point.operatingHours.isNotEmpty)
                            _pointLine(
                              Icons.schedule_outlined,
                              point.operatingHours,
                            ),
                          if (point.phone.isNotEmpty)
                            _pointLine(Icons.phone_outlined, point.phone),
                        ],
                      ),
              ),
              const SizedBox(width: 6),
              Text(
                point == null ? 'Pilih' : 'Ganti',
                style: TextStyle(
                  color: hasError ? kAlertRed : AppColors.button,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Icon(
                Icons.chevron_right,
                color: hasError ? kAlertRed : AppColors.button,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _pointLine(IconData icon, String text) {
    if (text.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(top: 3),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 1),
            child: Icon(icon, size: 14, color: AppColors.brownMuted),
          ),
          const SizedBox(width: 6),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(
                color: AppColors.brownMuted,
                fontSize: 12.5,
                height: 1.3,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// Satu baris ringkasan form. Nilai null = belum diisi (ditandai merah).
class SummaryEntry {
  const SummaryEntry(this.label, this.value);

  final String label;
  final String? value;
}

// Satu langkah di daftar kelengkapan.
class ChecklistEntry {
  const ChecklistEntry(this.label, this.done);

  final String label;
  final bool done;
}

// Ringkasan pemesanan langsung di dalam form: isi pilihan sejauh ini,
// kelengkapan tiap bagian, dan estimasi total.
class OrderLiveSummary extends StatelessWidget {
  const OrderLiveSummary({
    required this.entries,
    required this.checklist,
    required this.totalText,
    this.discountText,
    super.key,
  });

  final List<SummaryEntry> entries;
  final List<ChecklistEntry> checklist;
  final String totalText;
  final String? discountText;

  @override
  Widget build(BuildContext context) {
    final done = checklist.where((c) => c.done).length;
    final complete = done == checklist.length;
    final accent = complete ? kOkGreen : AppColors.button;

    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFFFBE9C8), AppColors.creamLight],
        ),
        borderRadius: BorderRadius.circular(18),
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
          const Row(
            children: [
              Icon(Icons.receipt_long_outlined, color: AppColors.homeBrown),
              SizedBox(width: 10),
              Expanded(
                child: Text(
                  'Ringkasan Pemesanan',
                  style: TextStyle(
                    color: AppColors.brownDark,
                    fontFamily: AppFonts.garamond,
                    fontSize: 21,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              value: checklist.isEmpty ? 0 : done / checklist.length,
              minHeight: 8,
              backgroundColor: Colors.white,
              valueColor: AlwaysStoppedAnimation<Color>(accent),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            complete
                ? 'Semua bagian sudah lengkap. Siap dilanjutkan!'
                : '$done dari ${checklist.length} bagian lengkap',
            style: TextStyle(
              color: accent,
              fontSize: 12.5,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 14,
            runSpacing: 4,
            children: [
              for (final step in checklist)
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      step.done ? Icons.check_circle : Icons.cancel_outlined,
                      size: 16,
                      color: step.done ? kOkGreen : kAlertRed,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      step.label,
                      style: TextStyle(
                        fontSize: 12.5,
                        color: step.done ? kOkGreen : kAlertRed,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
            ],
          ),
          const Divider(height: 24),
          for (final entry in entries)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 3),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(
                    width: 104,
                    child: Text(
                      entry.label,
                      style: const TextStyle(color: AppColors.brownMuted),
                    ),
                  ),
                  Expanded(
                    child: entry.value == null
                        ? const Text(
                            'Belum diisi',
                            style: TextStyle(
                              color: kAlertRed,
                              fontWeight: FontWeight.w600,
                            ),
                          )
                        : Text(
                            entry.value!,
                            style: const TextStyle(
                              color: AppColors.brownDark,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                  ),
                ],
              ),
            ),
          const Divider(height: 24),
          if (discountText != null)
            Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child: Text(
                discountText!,
                style: const TextStyle(
                  color: AppColors.statusCompletedText,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Estimasi total',
                style: TextStyle(color: AppColors.brownDark),
              ),
              Text(
                totalText,
                style: const TextStyle(
                  color: AppColors.brownDark,
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
