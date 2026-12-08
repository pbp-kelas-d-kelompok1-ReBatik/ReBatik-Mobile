import 'package:flutter/material.dart';

import 'package:rebatik_mobile/core/theme/app_colors.dart';
import 'package:rebatik_mobile/core/theme/app_fonts.dart';
import 'package:rebatik_mobile/widgets/rebatik_bottom_nav.dart';

import '../marketplace_style.dart';
import '../models/order.dart';
import 'product_card.dart';

// Bar aksi yang menempel di bawah (beli / buat pesanan), ditumpuk di atas
// bottom nav bersama seperti pola form Upcycling.
class MarketplaceBottomBar extends StatelessWidget {
  const MarketplaceBottomBar({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
          decoration: const BoxDecoration(
            color: AppColors.upcyclingSurface,
            border: Border(
              top: BorderSide(color: AppColors.upcyclingCardBorder, width: 1.5),
            ),
            boxShadow: [
              BoxShadow(
                color: Color(0x294A2C1A),
                blurRadius: 24,
                offset: Offset(0, -6),
              ),
            ],
          ),
          child: child,
        ),
        const ReBatikBottomNav(selected: ReBatikTab.marketplace),
      ],
    );
  }
}

// Stepper jumlah produk: tombol kurang, angka, tombol tambah.
class QuantityStepper extends StatelessWidget {
  const QuantityStepper({
    super.key,
    required this.value,
    required this.max,
    required this.onChanged,
  });

  final int value;
  final int max;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.upcyclingCardBorder, width: 1.5),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _StepButton(
            icon: Icons.remove,
            tooltip: 'Kurangi jumlah',
            onTap: value > 1 ? () => onChanged(value - 1) : null,
          ),
          SizedBox(
            width: 38,
            child: Text(
              '$value',
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontFamily: AppFonts.plusJakartaSans,
                fontSize: 17,
                fontWeight: FontWeight.bold,
                color: AppColors.brown,
              ),
            ),
          ),
          _StepButton(
            icon: Icons.add,
            tooltip: 'Tambah jumlah',
            onTap: value < max ? () => onChanged(value + 1) : null,
          ),
        ],
      ),
    );
  }
}

class _StepButton extends StatelessWidget {
  const _StepButton({required this.icon, required this.tooltip, this.onTap});

  final IconData icon;
  final String tooltip;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: Material(
        color: AppColors.upcyclingSoft,
        borderRadius: BorderRadius.circular(11),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(11),
          child: SizedBox(
            width: 44,
            height: 44,
            child: Icon(
              icon,
              size: 20,
              color: onTap == null ? MarketplaceColors.muted : AppColors.brown,
            ),
          ),
        ),
      ),
    );
  }
}

// Tombol pil bergaris (mis. "Belanja Lagi", "Kembali").
class OutlinePillButton extends StatelessWidget {
  const OutlinePillButton({
    super.key,
    required this.label,
    required this.onPressed,
  });

  final String label;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return OutlinedButton(
      onPressed: onPressed,
      style: OutlinedButton.styleFrom(
        minimumSize: const Size.fromHeight(52),
        shape: const StadiumBorder(),
        side: const BorderSide(color: AppColors.brown, width: 1.5),
        backgroundColor: AppColors.upcyclingSurface,
        foregroundColor: AppColors.brown,
        textStyle: const TextStyle(
          fontFamily: AppFonts.plusJakartaSans,
          fontSize: 15,
          fontWeight: FontWeight.bold,
        ),
      ),
      child: Text(label),
    );
  }
}

// Kotak isi dengan sudut membulat, dipakai untuk bagian-bagian halaman.
class MarketplacePanel extends StatelessWidget {
  const MarketplacePanel({
    super.key,
    required this.child,
    this.color = AppColors.upcyclingSurface,
    this.borderColor = AppColors.upcyclingCardBorder,
    this.padding = const EdgeInsets.all(14),
    this.radius = 18,
  });

  final Widget child;
  final Color color;
  final Color borderColor;
  final EdgeInsetsGeometry padding;
  final double radius;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: padding,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(color: borderColor),
        boxShadow: const [
          BoxShadow(
            color: Color(0x144A2C1A),
            blurRadius: 14,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: child,
    );
  }
}

// Foto produk kecil dengan sudut membulat.
class ProductThumb extends StatelessWidget {
  const ProductThumb({super.key, required this.url, this.size = 58});

  final String? url;
  final double size;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(size * 0.2),
      child: SizedBox.square(
        dimension: size,
        child: ProductImage(url: url),
      ),
    );
  }
}

// Baris label di kiri, nilai di kanan (ringkasan harga, rincian pesanan).
class SummaryRow extends StatelessWidget {
  const SummaryRow({
    super.key,
    required this.label,
    required this.value,
    this.color = AppColors.brownDark,
    this.emphasize = false,
  });

  final String label;
  final String value;
  final Color color;
  final bool emphasize;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      // Nilai menempel di kanan dan boleh memakai sampai 60% lebar baris.
      child: LayoutBuilder(
        builder: (context, constraints) => Row(
          crossAxisAlignment: CrossAxisAlignment.baseline,
          textBaseline: TextBaseline.alphabetic,
          children: [
            Expanded(
              child: Text(
                label,
                style: TextStyle(
                  fontSize: emphasize ? 18 : 16,
                  fontWeight: emphasize ? FontWeight.bold : FontWeight.normal,
                  color: emphasize ? AppColors.navbarInk : color,
                ),
              ),
            ),
            const SizedBox(width: 12),
            ConstrainedBox(
              constraints: BoxConstraints(maxWidth: constraints.maxWidth * 0.6),
              child: Text(
                value,
                textAlign: TextAlign.right,
                style: TextStyle(
                  fontSize: emphasize ? 21 : 16,
                  fontWeight: emphasize ? FontWeight.w800 : FontWeight.bold,
                  color: emphasize ? AppColors.navbarInk : color,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// Warna dan ikon tiap status pesanan.
({Color background, Color foreground, IconData icon}) orderStatusStyle(
  String status,
) => switch (status) {
  OrderStatus.pending => (
    background: AppColors.statusPending,
    foreground: AppColors.statusPendingText,
    icon: Icons.schedule,
  ),
  OrderStatus.processing => (
    background: AppColors.statusProcessing,
    foreground: AppColors.statusProcessingText,
    icon: Icons.content_cut,
  ),
  OrderStatus.ready => (
    background: AppColors.orderIconSurface,
    foreground: AppColors.storyMahogany,
    icon: Icons.inventory_2_outlined,
  ),
  OrderStatus.completed => (
    background: AppColors.statusCompleted,
    foreground: AppColors.statusCompletedText,
    icon: Icons.check_circle_outline,
  ),
  _ => (
    background: AppColors.statusCancelled,
    foreground: AppColors.statusCancelledText,
    icon: Icons.cancel_outlined,
  ),
};

// Label status berwarna, mis. "Menunggu Konfirmasi".
class OrderStatusPill extends StatelessWidget {
  const OrderStatusPill({super.key, required this.status, required this.label});

  final String status;
  final String label;

  @override
  Widget build(BuildContext context) {
    final style = orderStatusStyle(status);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
      decoration: BoxDecoration(
        color: style.background,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(style.icon, size: 15, color: style.foreground),
          const SizedBox(width: 4),
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w800,
                color: style.foreground,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

enum OrderStepState { done, current, todo }

// Bulatan satu tahap progres pesanan.
class OrderStepDot extends StatelessWidget {
  const OrderStepDot({super.key, required this.state, required this.icon});

  final OrderStepState state;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final (
      Color? fill,
      Color border,
      double width,
      Color ink,
    ) = switch (state) {
      OrderStepState.done => (
        AppColors.storyMahogany,
        AppColors.storyGoldDeep,
        1.5,
        AppColors.navbarCream,
      ),
      OrderStepState.current => (
        AppColors.orderIconSurface,
        AppColors.storyGoldDeep,
        2.5,
        AppColors.storyMahogany,
      ),
      OrderStepState.todo => (
        null,
        AppColors.border,
        1.5,
        MarketplaceColors.muted,
      ),
    };
    return Container(
      width: 32,
      height: 32,
      decoration: BoxDecoration(
        color: fill,
        shape: BoxShape.circle,
        border: Border.all(color: border, width: width),
      ),
      child: Icon(
        state == OrderStepState.done ? Icons.check : icon,
        size: 17,
        color: ink,
      ),
    );
  }
}

// Tahap progres sesuai status: indeks tahap yang sedang berjalan.
// Pesanan selesai mengembalikan [steps] supaya semua tahap tampil selesai.
int currentOrderStep(String status, {required int steps}) => switch (status) {
  OrderStatus.pending => 0,
  OrderStatus.processing => 1,
  OrderStatus.ready => 2,
  _ => steps,
};

OrderStepState orderStepState(int index, int current) => index < current
    ? OrderStepState.done
    : index == current
    ? OrderStepState.current
    : OrderStepState.todo;
