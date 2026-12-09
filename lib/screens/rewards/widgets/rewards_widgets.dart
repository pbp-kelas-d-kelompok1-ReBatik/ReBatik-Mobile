import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_fonts.dart';

class RewardsHeading extends StatelessWidget {
  const RewardsHeading({
    required this.title,
    required this.description,
    super.key,
  });

  final String title;
  final String description;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    spacing: 8,
    children: [
      Text(
        title,
        style: const TextStyle(
          fontFamily: AppFonts.garamond,
          fontSize: 34,
          height: 1.29,
          letterSpacing: 0,
          fontWeight: FontWeight.bold,
          fontStyle: FontStyle.italic,
          color: AppColors.navbarInk,
        ),
      ),
      Text(
        description,
        style: const TextStyle(
          fontSize: 17,
          height: 1.29,
          letterSpacing: 0,
          color: AppColors.brownMuted,
        ),
      ),
    ],
  );
}

enum RewardsSection { summary, catalog, vouchers, history }

class RewardsTabs extends StatelessWidget {
  const RewardsTabs({
    required this.section,
    required this.onChanged,
    super.key,
  });

  final RewardsSection section;
  final ValueChanged<RewardsSection> onChanged;

  @override
  Widget build(BuildContext context) => Row(
    spacing: 4,
    children: [
      Expanded(
        child: _RewardsTab(
          label: 'Ringkasan',
          selected: section == RewardsSection.summary,
          onTap: () => onChanged(RewardsSection.summary),
        ),
      ),
      Expanded(
        child: _RewardsTab(
          label: 'Katalog',
          selected: section == RewardsSection.catalog,
          onTap: () => onChanged(RewardsSection.catalog),
        ),
      ),
      Expanded(
        child: _RewardsTab(
          label: 'Voucher Saya',
          selected: section == RewardsSection.vouchers,
          onTap: () => onChanged(RewardsSection.vouchers),
        ),
      ),
      Expanded(
        child: _RewardsTab(
          label: 'Riwayat',
          selected: section == RewardsSection.history,
          onTap: () => onChanged(RewardsSection.history),
        ),
      ),
    ],
  );
}

class RewardsSectionTitle extends StatelessWidget {
  const RewardsSectionTitle(this.label, {super.key});

  final String label;

  @override
  Widget build(BuildContext context) => Text(
    label,
    style: const TextStyle(
      color: AppColors.navbarInk,
      fontSize: 24,
      fontWeight: FontWeight.bold,
    ),
  );
}

class RewardsSectionButton extends StatelessWidget {
  const RewardsSectionButton({
    required this.label,
    required this.onPressed,
    super.key,
  });

  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: double.infinity,
    child: OutlinedButton(
      style: OutlinedButton.styleFrom(
        backgroundColor: AppColors.homeCream,
        foregroundColor: AppColors.navbarInk,
        side: const BorderSide(color: AppColors.homeBrown),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        minimumSize: const Size(0, 44),
        textStyle: const TextStyle(
          fontFamily: AppFonts.plusJakartaSans,
          fontSize: 14,
          fontWeight: FontWeight.bold,
        ),
      ),
      onPressed: onPressed,
      child: Text('$label →'),
    ),
  );
}

class _RewardsTab extends StatelessWidget {
  const _RewardsTab({required this.label, this.onTap, this.selected = false});

  final String label;
  final VoidCallback? onTap;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    final borderRadius = BorderRadius.circular(10);
    return Semantics(
      selected: selected,
      button: true,
      enabled: onTap != null || selected,
      child: Material(
        color: selected ? AppColors.homeBrown : AppColors.homeCream,
        borderRadius: borderRadius,
        child: InkWell(
          borderRadius: borderRadius,
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 44),
            child: Center(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 6),
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    label,
                    maxLines: 1,
                    style: TextStyle(
                      fontFamily: AppFonts.plusJakartaSans,
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: selected
                          ? AppColors.homeCream
                          : AppColors.navbarInk,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class RewardsCard extends StatelessWidget {
  const RewardsCard({
    required this.child,
    this.padding = const EdgeInsets.all(12),
    super.key,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) => Container(
    padding: padding,
    decoration: BoxDecoration(
      color: AppColors.homeCream,
      border: Border.all(color: AppColors.upcyclingCardBorder),
      borderRadius: BorderRadius.circular(16),
    ),
    child: DefaultTextStyle.merge(
      style: const TextStyle(
        color: AppColors.navbarInk,
        height: 1.3,
        letterSpacing: 0,
      ),
      child: child,
    ),
  );
}
