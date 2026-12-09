import 'package:flutter/material.dart';
import 'package:rebatik_mobile/core/theme/app_colors.dart';
import 'package:rebatik_mobile/core/theme/app_fonts.dart';
import 'package:rebatik_mobile/core/widgets/rebatik_app_bar.dart';
import 'package:rebatik_mobile/core/widgets/rebatik_page_background.dart';

const Color _switchOn = AppColors.settingsSwitchOn;
const Color _switchOff = AppColors.settingsSwitchOff;
const Color _tileBorder = AppColors.settingsOutline;
const Color _tileIconBg = AppColors.settingsIconSurface;

// App bar mahoni + logo + judul halaman (sama dengan halaman lain).
AppBar settingsAppBar({
  required Widget leading,
  String title = 'Pengaturan',
  Widget? action,
}) {
  return rebatikAppBar(
    title,
    automaticallyImplyLeading: false,
    leading: leading,
    actions: [?action, const SizedBox(width: 8)],
  );
}

// Lembar konten halaman pengaturan (sudut atas lurus, menempel ke app bar).
class SettingsSheet extends StatelessWidget {
  const SettingsSheet({super.key, required this.child, this.bottom});

  final Widget child;

  // Widget di bawah (mis. tombol Simpan).
  final Widget? bottom;

  @override
  Widget build(BuildContext context) {
    return ReBatikPageBackground(
      child: Column(children: [Expanded(child: child), ?bottom]),
    );
  }
}

// Judul halaman + subjudul, rata kiri sejajar dengan kartu di bawahnya:
// ikon dalam kotak (gaya sama dengan ikon kartu), judul, subjudul, lalu
// garis emas pendek.
class SettingsHeading extends StatelessWidget {
  const SettingsHeading({
    super.key,
    required this.title,
    required this.subtitle,
    this.icon,
  });

  final String title;
  final String subtitle;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 20, 4, 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              if (icon != null) ...[
                Container(
                  width: 56,
                  height: 56,
                  decoration: BoxDecoration(
                    color: _tileIconBg,
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: Icon(icon, size: 32, color: AppColors.storyMahogany),
                ),
                const SizedBox(width: 14),
              ],
              Expanded(
                child: Text(
                  title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontFamily: AppFonts.garamond,
                    fontSize: 32,
                    height: 1.1,
                    fontWeight: FontWeight.w700,
                    color: AppColors.storyMahogany,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            subtitle,
            style: const TextStyle(
              fontFamily: AppFonts.garamond,
              fontSize: 18,
              height: 1.3,
              color: AppColors.storyInk,
            ),
          ),
          const SizedBox(height: 14),
          Container(
            width: 56,
            height: 3,
            decoration: BoxDecoration(
              color: AppColors.storyGoldDeep,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
        ],
      ),
    );
  }
}

// Switch gaya mockup.
class SettingsSwitch extends StatelessWidget {
  const SettingsSwitch({
    super.key,
    required this.value,
    required this.onChanged,
    this.semanticLabel,
  });

  final bool value;
  final ValueChanged<bool>? onChanged;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: semanticLabel,
      child: Switch(
        value: value,
        onChanged: onChanged,
        thumbColor: const WidgetStatePropertyAll(Colors.white),
        trackColor: WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.selected) ? _switchOn : _switchOff,
        ),
        trackOutlineColor: const WidgetStatePropertyAll(Colors.transparent),
      ),
    );
  }
}

// Kartu menu: ikon, judul, keterangan, aksi.
class SettingsTile extends StatelessWidget {
  const SettingsTile({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
    this.trailing,
    this.onTap,
    this.danger = false,
    this.dimmed = false,
  });

  final IconData icon;
  final String title;
  final String subtitle;

  // Kalau null dan ada [onTap], tampil panah.
  final Widget? trailing;
  final VoidCallback? onTap;
  final bool danger;
  final bool dimmed;

  @override
  Widget build(BuildContext context) {
    final titleColor = danger
        ? AppColors.settingsDangerText
        : AppColors.storyInk;
    final iconColor = danger
        ? AppColors.settingsDangerIcon
        : AppColors.storyInk;
    final end =
        trailing ??
        (onTap != null
            ? Icon(Icons.chevron_right_rounded, size: 28, color: iconColor)
            : null);

    return Opacity(
      opacity: dimmed ? 0.5 : 1,
      child: Material(
        color: danger ? AppColors.settingsDangerSurface : AppColors.storyCard,
        borderRadius: BorderRadius.circular(24),
        child: InkWell(
          borderRadius: BorderRadius.circular(24),
          onTap: onTap,
          child: Ink(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(24),
              border: Border.all(
                color: danger ? AppColors.settingsDangerOutline : _tileBorder,
              ),
              boxShadow: const [
                BoxShadow(
                  color: AppColors.settingsTileShadow,
                  blurRadius: 8,
                  offset: Offset(0, 3),
                ),
              ],
            ),
            child: Row(
              children: [
                Container(
                  width: 54,
                  height: 54,
                  decoration: BoxDecoration(
                    color: danger
                        ? AppColors.settingsDangerIconSurface
                        : _tileIconBg,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Icon(icon, size: 30, color: iconColor),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: TextStyle(
                          fontFamily: AppFonts.garamond,
                          fontSize: 21,
                          fontWeight: FontWeight.w700,
                          color: titleColor,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        subtitle,
                        style: const TextStyle(
                          fontFamily: AppFonts.garamond,
                          fontSize: 15.5,
                          height: 1.2,
                          color: AppColors.storyBody,
                        ),
                      ),
                    ],
                  ),
                ),
                if (end != null) ...[const SizedBox(width: 6), end],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
