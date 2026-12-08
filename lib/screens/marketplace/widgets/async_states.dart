import 'package:flutter/material.dart';

import 'package:rebatik_mobile/core/constants/app_assets.dart';
import 'package:rebatik_mobile/core/theme/app_colors.dart';
import 'package:rebatik_mobile/core/widgets/primary_action_button.dart';

/// Tampilan error dengan maskot dan tombol "Coba lagi" untuk data dari API.
class ErrorRetry extends StatelessWidget {
  const ErrorRetry({super.key, required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return _StateLayout(
      visual: Image.asset(AppAssets.cryingMascot, height: 120),
      title: 'Gagal memuat data',
      message: message,
      action: PrimaryActionButton(
        label: 'Coba lagi',
        trailingIcon: Icons.refresh,
        onPressed: onRetry,
      ),
    );
  }
}

/// Tampilan saat data kosong. Bisa memakai ikon, atau maskot lewat [imageAsset],
/// dan tombol aksi opsional lewat [actionLabel] + [onAction].
class EmptyState extends StatelessWidget {
  const EmptyState({
    super.key,
    required this.icon,
    required this.message,
    this.title,
    this.imageAsset,
    this.actionLabel,
    this.onAction,
  });

  final IconData icon;
  final String message;
  final String? title;
  final String? imageAsset;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    return _StateLayout(
      visual: imageAsset != null
          ? Image.asset(imageAsset!, height: 120)
          : Icon(icon, size: 48, color: AppColors.brownMuted),
      title: title,
      message: message,
      action: actionLabel != null && onAction != null
          ? PrimaryActionButton(
              label: actionLabel!,
              trailingIcon: Icons.arrow_forward,
              expand: true,
              onPressed: onAction,
            )
          : null,
    );
  }
}

/// Susunan bersama untuk [ErrorRetry] dan [EmptyState].
class _StateLayout extends StatelessWidget {
  const _StateLayout({
    required this.visual,
    required this.message,
    this.title,
    this.action,
  });

  final Widget visual;
  final String? title;
  final String message;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    return Center(
      // Bisa di-scroll bila ruangnya sempit (HP kecil, layar landscape).
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 28),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 320),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              visual,
              if (title != null) ...[
                const SizedBox(height: 12),
                Text(
                  title!,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 23,
                    height: 1.2,
                    fontWeight: FontWeight.bold,
                    color: AppColors.navbarInk,
                  ),
                ),
              ],
              const SizedBox(height: 8),
              Text(
                message,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 16,
                  height: 1.4,
                  color: AppColors.brownDark,
                ),
              ),
              if (action != null) ...[const SizedBox(height: 18), action!],
            ],
          ),
        ),
      ),
    );
  }
}
