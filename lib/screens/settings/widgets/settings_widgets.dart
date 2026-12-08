import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:rebatik_mobile/core/theme/app_colors.dart';
import 'package:rebatik_mobile/core/theme/app_fonts.dart';
import 'package:rebatik_mobile/core/widgets/rebatik_backdrop.dart';
import 'package:rebatik_mobile/core/widgets/rebatik_logo_badge.dart';
import 'package:rebatik_mobile/screens/batik_story/widgets/story_ornaments.dart';

const Color _switchOn = AppColors.settingsSwitchOn;
const Color _switchOff = AppColors.settingsSwitchOff;
const Color _tileBorder = AppColors.settingsOutline;
const Color _tileIconBg = AppColors.settingsIconSurface;

// App bar mahoni + logo.
AppBar settingsAppBar({required Widget leading, Widget? action}) {
  return AppBar(
    automaticallyImplyLeading: false,
    backgroundColor: AppColors.storyMahogany,
    foregroundColor: AppColors.navbarCream,
    elevation: 0,
    scrolledUnderElevation: 0,
    toolbarHeight: kRebatikToolbarHeight,
    systemOverlayStyle: SystemUiOverlayStyle.light,
    leading: leading,
    flexibleSpace: const Align(
      alignment: Alignment.topRight,
      child: StoryOrnament(
        alignment: Alignment.topRight,
        width: 190,
        height: 80,
        opacity: 0.85,
      ),
    ),
    titleSpacing: 0,
    title: Row(
      children: [
        const RebatikLogoBadge(),
        const SizedBox(width: 8),
        const Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'ReBatik',
              style: TextStyle(
                fontFamily: AppFonts.garamond,
                fontSize: 28,
                height: 1,
                fontWeight: FontWeight.w700,
                color: AppColors.navbarCream,
              ),
            ),
            Text(
              'Batik Story',
              style: TextStyle(
                fontFamily: AppFonts.garamond,
                fontSize: 16,
                height: 1.1,
                color: AppColors.storyGold,
              ),
            ),
          ],
        ),
      ],
    ),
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
    return ColoredBox(
      color: AppColors.storyMahogany,
      child: ReBatikBackdrop(
        child: Column(
          children: [
            Expanded(child: child),
            ?bottom,
          ],
        ),
      ),
    );
  }
}

// Judul halaman + pemisah + subjudul.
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
    return Column(
      children: [
        const SizedBox(height: 16),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (icon != null) ...[
              Icon(icon, size: 40, color: AppColors.storyGoldDeep),
              const SizedBox(width: 10),
            ],
            Flexible(
              child: Text(
                title,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontFamily: AppFonts.garamond,
                  fontSize: 38,
                  fontWeight: FontWeight.w700,
                  color: AppColors.storyMahogany,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        const StoryDivider(lineWidth: 90, color: AppColors.storyGoldDeep),
        const SizedBox(height: 12),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Text(
            subtitle,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontFamily: AppFonts.garamond,
              fontSize: 18,
              color: AppColors.storyInk,
            ),
          ),
        ),
        const SizedBox(height: 18),
      ],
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
            ? Icon(Icons.chevron_right_rounded, size: 34, color: iconColor)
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
