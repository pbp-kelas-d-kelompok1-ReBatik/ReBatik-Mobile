import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../notifications/notification_store.dart';
import '../models/custom_models.dart';
import '../services/batik_custom_service.dart';
import 'custom_widgets.dart';

/// Meminta konfirmasi lalu membatalkan [order]. Mengembalikan `true` bila
/// server menerima pembatalan; kegagalan ditampilkan sebagai snackbar.
Future<bool> confirmCancelOrder(
  BuildContext context,
  BatikCustomService service,
  BatikOrder order,
) async {
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      backgroundColor: AppColors.creamLight,
      title: const Text('Batalkan pesanan?'),
      content: Text(
        'Pesanan ${order.code} (${order.motifName}) akan dibatalkan dan '
        'tidak bisa dipulihkan.',
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(dialogContext).pop(false),
          child: const Text('Tidak'),
        ),
        FilledButton(
          style: FilledButton.styleFrom(backgroundColor: AppColors.danger),
          onPressed: () => Navigator.of(dialogContext).pop(true),
          child: const Text('Ya, batalkan'),
        ),
      ],
    ),
  );
  if (confirmed != true || !context.mounted) return false;

  try {
    await service.cancelOrder(order.id);
    NotificationStore.recordOrder(order.asCancelled(), fresh: true);
    if (context.mounted) {
      showCustomSnack(context, 'Pesanan ${order.code} dibatalkan.');
    }
    return true;
  } on BatikCustomException catch (e) {
    if (context.mounted) showCustomSnack(context, e.message);
  } catch (e) {
    if (context.mounted) {
      showCustomSnack(context, 'Pesanan belum bisa dibatalkan: $e');
    }
  }
  return false;
}