import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:rebatik_mobile/core/constants/app_assets.dart';
import 'package:rebatik_mobile/core/theme/app_colors.dart';
import 'package:rebatik_mobile/core/theme/app_fonts.dart';
import 'package:rebatik_mobile/screens/batik_story/widgets/story_ornaments.dart';

const Color _switchOn = Color(0xFFB4560C);
const Color _switchOff = Color(0xFFE2D3CA);
const Color _tileBorder = Color(0xFFF0DCC4);
const Color _tileIconBg = Color(0xFFFCE6C9);

/// App bar mahoni: logo + "ReBatik / Batik Story", ornamen emas kanan atas.
AppBar settingsAppBar({
  required Widget leading,
  Widget? action,
}) {
  return AppBar(
    automaticallyImplyLeading: false,
    backgroundColor: AppColors.storyMahogany,
    foregroundColor: AppColors.navbarCream,
    elevation: 0,
    scrolledUnderElevation: 0,
    toolbarHeight: 72,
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
        Image.asset(AppAssets.logo, width: 44, height: 44),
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
                color: Color(0xFFFFF4E2),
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
    // ignore: use_null_aware_elements
    actions: [if (action != null) action, const SizedBox(width: 8)],
  );
}

/// Lembar krem melengkung di atas latar mahoni, lengkap dengan ornamen awan,
/// candi, dan bunga emas di sudut.
class SettingsSheet extends StatelessWidget {
  const SettingsSheet({super.key, required this.child, this.bottom});

  final Widget child;

  /// Widget yang menempel di bawah (mis. tombol Simpan Perubahan).
  final Widget? bottom;

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: AppColors.storyMahogany,
      child: ClipRRect(
        borderRadius: const BorderRadius.vertical(top: Radius.circular(40)),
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
              Positioned(
                top: 8,
                left: -10,
                child: Opacity(
                  opacity: 0.9,
                  child: Image.asset(
                    AppAssets.cloudLeft,
                    width: 120,
                    errorBuilder: (_, _, _) => const SizedBox.shrink(),
                  ),
                ),
              ),
              const Positioned(
                top: 0,
                right: 0,
                child: TempleSilhouette(width: 150),
              ),
              const Positioned(
                bottom: 0,
                left: 0,
                child: StoryOrnament(
                  alignment: Alignment.bottomLeft,
                  width: 120,
                  height: 120,
                ),
              ),
              const Positioned(
                bottom: 0,
                right: 0,
                child: StoryOrnament(
                  alignment: Alignment.bottomRight,
                  width: 120,
                  height: 120,
                ),
              ),
              Column(
                children: [
                  Expanded(child: child),
                  // ignore: use_null_aware_elements
                  if (bottom != null) bottom!,
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Judul halaman (Garamond besar) + pemisah emas + subjudul.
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

/// Switch bergaya mockup: trek oranye-cokelat, jempol putih.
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

/// Kartu menu: kotak ikon di kiri, judul + keterangan, aksi di kanan.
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

  /// Bila null dan [onTap] ada, ditampilkan panah ">".
  final Widget? trailing;
  final VoidCallback? onTap;
  final bool danger;
  final bool dimmed;

  @override
  Widget build(BuildContext context) {
    final titleColor = danger ? const Color(0xFFC4161C) : AppColors.storyInk;
    final iconColor = danger ? const Color(0xFFB3261E) : AppColors.storyInk;
    final end =
        trailing ??
        (onTap != null
            ? Icon(Icons.chevron_right_rounded, size: 34, color: iconColor)
            : null);

    return Opacity(
      opacity: dimmed ? 0.5 : 1,
      child: Material(
        color: danger ? const Color(0xFFFCE6E4) : const Color(0xFFFFF8EE),
        borderRadius: BorderRadius.circular(24),
        child: InkWell(
          borderRadius: BorderRadius.circular(24),
          onTap: onTap,
          child: Ink(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(24),
              border: Border.all(
                color: danger ? const Color(0xFFF1CFCB) : _tileBorder,
              ),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x1A5A2512),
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
                    color: danger ? const Color(0xFFFAD3CF) : _tileIconBg,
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
