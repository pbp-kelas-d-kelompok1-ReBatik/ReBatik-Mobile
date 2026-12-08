import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_fonts.dart';
import '../models/payment_methods.dart';
import 'order_form_widgets.dart';

// Bagian "05. Metode Pembayaran": pilihan bergaya radio + petunjuk.
class PaymentMethodSelector extends StatelessWidget {
  const PaymentMethodSelector({
    required this.selected,
    required this.onChanged,
    this.errorText,
    super.key,
  });

  final String? selected;
  final ValueChanged<String> onChanged;
  final String? errorText;

  @override
  Widget build(BuildContext context) {
    PaymentMethodInfo? current;
    for (final m in kPaymentMethods) {
      if (m.key == selected) current = m;
    }

    final hasError = errorText != null;

    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: hasError ? kAlertRedSoft : AppColors.card,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: hasError ? kAlertRed : AppColors.border,
          width: hasError ? 1.8 : 1,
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
              const Icon(
                Icons.account_balance_wallet_outlined,
                color: AppColors.homeBrown,
                size: 30,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      '05. Metode Pembayaran',
                      style: TextStyle(
                        color: AppColors.brownDark,
                        fontFamily: AppFonts.garamond,
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      'Pilih metode pembayaran yang kamu inginkan.',
                      style: TextStyle(
                        color: AppColors.brownMuted,
                        fontSize: 12.5,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          for (final method in kPaymentMethods)
            _MethodTile(
              method: method,
              selected: method.key == selected,
              onTap: () => onChanged(method.key),
            ),
          if (errorText != null)
            Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: FieldErrorText(errorText!),
            ),
          if (current != null) _HintPanel(method: current),
        ],
      ),
    );
  }
}

class _MethodTile extends StatelessWidget {
  const _MethodTile({
    required this.method,
    required this.selected,
    required this.onTap,
  });

  final PaymentMethodInfo method;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Semantics(
        button: true,
        selected: selected,
        label: method.label,
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: onTap,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 160),
            padding: const EdgeInsets.fromLTRB(10, 10, 12, 10),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: selected ? AppColors.homeBrown : AppColors.border,
                width: selected ? 1.8 : 1,
              ),
            ),
            child: Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: const Color(0xFFFBE9C8),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(method.icon, color: AppColors.homeBrown),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        method.label,
                        style: const TextStyle(
                          color: AppColors.homeBrownDark,
                          fontFamily: AppFonts.garamond,
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        method.subtitle,
                        style: const TextStyle(
                          color: AppColors.brownMuted,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
                Icon(
                  selected
                      ? Icons.radio_button_checked
                      : Icons.radio_button_unchecked,
                  color: selected ? AppColors.homeBrown : AppColors.border,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _HintPanel extends StatelessWidget {
  const _HintPanel({required this.method});

  final PaymentMethodInfo method;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFFFBE9C8),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(method.icon, color: AppColors.homeBrown, size: 30),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Petunjuk Pembayaran',
                  style: TextStyle(
                    color: AppColors.homeBrownDark,
                    fontFamily: AppFonts.garamond,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  method.hint,
                  style: const TextStyle(
                    color: AppColors.homeText,
                    fontSize: 13,
                    height: 1.35,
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
