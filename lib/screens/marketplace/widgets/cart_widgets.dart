import 'package:flutter/material.dart';

import 'package:rebatik_mobile/core/theme/app_colors.dart';
import 'package:rebatik_mobile/core/theme/app_fonts.dart';

import '../marketplace_style.dart';
import '../models/cart_item.dart';
import 'order_widgets.dart';

// Stok di bawah angka ini diberi label "Sisa n".
const _lowStockAt = 4;

// Satu karya di Keranjang: checkbox, foto, info, stepper, dan tombol hapus.
class CartItemTile extends StatelessWidget {
  const CartItemTile({
    super.key,
    required this.item,
    required this.onToggle,
    required this.onQuantityChanged,
    required this.onRemove,
  });

  final CartItem item;
  final VoidCallback onToggle;
  final ValueChanged<int> onQuantityChanged;
  final VoidCallback onRemove;

  String? get _note {
    if (item.quantityAdjusted) {
      return 'Jumlah disesuaikan dengan stok yang tersisa.';
    }
    if (item.priceChanged) {
      return 'Harga berubah dari ${formatRupiah(item.addedPrice)}';
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final note = _note;
    return MarketplacePanel(
      padding: EdgeInsets.zero,
      child: Stack(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(2, 12, 12, 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Checkbox(
                      value: item.selected,
                      onChanged: (_) => onToggle(),
                      activeColor: AppColors.storyMahogany,
                      side: const BorderSide(
                        color: AppColors.brownMuted,
                        width: 1.5,
                      ),
                      semanticLabel: 'Pilih ${item.name}',
                    ),
                    const SizedBox(width: 4),
                    ProductThumb(url: item.imageUrl, size: 112),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _Eyebrow(text: item.eyebrow),
                          Padding(
                            padding: const EdgeInsets.only(right: 30),
                            child: Text(
                              item.name,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 21,
                                height: 1.15,
                                fontWeight: FontWeight.bold,
                                color: AppColors.navbarInk,
                              ),
                            ),
                          ),
                          const SizedBox(height: 3),
                          Wrap(
                            spacing: 6,
                            runSpacing: 4,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            children: [
                              Text(
                                formatRupiah(item.price),
                                style: const TextStyle(
                                  fontSize: 20,
                                  height: 1.15,
                                  fontWeight: FontWeight.w800,
                                  color: AppColors.brownDark,
                                ),
                              ),
                              if (item.stock < _lowStockAt)
                                _Tag(
                                  label: 'Sisa ${item.stock}',
                                  color: AppColors.statusProcessing,
                                  borderColor: MarketplaceColors.sectionBorder,
                                  textColor: AppColors.statusProcessingText,
                                ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          _CompactStepper(
                            name: item.name,
                            value: item.quantity,
                            max: item.maxQuantity,
                            onChanged: onQuantityChanged,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                if (note != null) ...[
                  const SizedBox(height: 10),
                  Padding(
                    padding: const EdgeInsets.only(left: 10),
                    child: _Note(text: note),
                  ),
                ],
              ],
            ),
          ),
          Positioned(
            top: 4,
            right: 4,
            child: _RemoveButton(name: item.name, onPressed: onRemove),
          ),
        ],
      ),
    );
  }
}

// Karya yang tidak bisa dibeli: stok habis atau sudah dihapus dari katalog.
class CartUnavailableTile extends StatelessWidget {
  const CartUnavailableTile({
    super.key,
    required this.item,
    required this.onRemove,
  });

  final CartItem item;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    return MarketplacePanel(
      color: AppColors.upcyclingPanel,
      borderColor: MarketplaceColors.muted,
      padding: EdgeInsets.zero,
      child: Stack(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(2, 12, 12, 12),
            child: Row(
              children: [
                Checkbox(
                  value: false,
                  onChanged: null,
                  semanticLabel: '${item.name} tidak bisa dipilih',
                ),
                const SizedBox(width: 4),
                Opacity(
                  opacity: 0.6,
                  child: ColorFiltered(
                    colorFilter: const ColorFilter.mode(
                      Colors.grey,
                      BlendMode.saturation,
                    ),
                    child: ProductThumb(url: item.imageUrl, size: 112),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _Eyebrow(text: item.eyebrow),
                      Padding(
                        padding: const EdgeInsets.only(right: 30),
                        child: Text(
                          item.name,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 21,
                            height: 1.15,
                            fontWeight: FontWeight.bold,
                            color: AppColors.brownMuted,
                          ),
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        formatRupiah(item.price),
                        style: const TextStyle(
                          fontSize: 19,
                          height: 1.15,
                          fontWeight: FontWeight.bold,
                          color: MarketplaceColors.strike,
                          decoration: TextDecoration.lineThrough,
                          decorationColor: MarketplaceColors.strike,
                        ),
                      ),
                      const SizedBox(height: 8),
                      _Tag(
                        label: item.inCatalog
                            ? 'Stok habis'
                            : 'Tidak tersedia lagi',
                        color: AppColors.upcyclingSoft,
                        borderColor: MarketplaceColors.muted,
                        textColor: AppColors.brownMuted,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Positioned(
            top: 4,
            right: 4,
            child: _RemoveButton(name: item.name, onPressed: onRemove),
          ),
        ],
      ),
    );
  }
}

// Latar merah yang terlihat saat kartu digeser ke kiri untuk dihapus.
class CartDismissBackground extends StatelessWidget {
  const CartDismissBackground({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      alignment: Alignment.centerRight,
      padding: const EdgeInsets.only(right: 28),
      decoration: BoxDecoration(
        color: AppColors.danger,
        borderRadius: BorderRadius.circular(18),
      ),
      child: const Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.delete_outline, size: 24, color: AppColors.navbarCream),
          SizedBox(height: 4),
          Text(
            'Hapus',
            style: TextStyle(
              fontFamily: AppFonts.plusJakartaSans,
              fontSize: 13,
              fontWeight: FontWeight.bold,
              color: AppColors.navbarCream,
            ),
          ),
        ],
      ),
    );
  }
}

// Bottom sheet "Hapus n karya dari keranjang?". Mengembalikan true bila
// pengguna memilih "Ya, hapus".
Future<bool> showRemoveFromCartSheet(
  BuildContext context,
  List<CartItem> items,
) async {
  final confirmed = await showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (_) => _RemoveSheet(items: items),
  );
  return confirmed ?? false;
}

class _RemoveSheet extends StatelessWidget {
  const _RemoveSheet({required this.items});

  final List<CartItem> items;

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.sizeOf(context).height * 0.85,
      ),
      padding: EdgeInsets.fromLTRB(
        20,
        10,
        20,
        24 + MediaQuery.paddingOf(context).bottom,
      ),
      decoration: const BoxDecoration(
        color: MarketplaceColors.summary,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        border: Border(
          top: BorderSide(color: MarketplaceColors.sheetBorder, width: 2),
        ),
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: AppColors.shareDragHandle,
                borderRadius: BorderRadius.circular(999),
              ),
            ),
            const SizedBox(height: 18),
            Container(
              width: 64,
              height: 64,
              decoration: BoxDecoration(
                color: AppColors.statusCancelled,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: AppColors.statusCancelled.withValues(alpha: 0.45),
                    spreadRadius: 6,
                  ),
                ],
              ),
              child: const Icon(
                Icons.delete_outline,
                size: 30,
                color: AppColors.danger,
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              'HAPUS DARI KERANJANG',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 12,
                letterSpacing: 2,
                fontWeight: FontWeight.w600,
                color: AppColors.danger,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              'Hapus ${items.length} karya dari keranjang?',
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 30,
                height: 1.1,
                fontWeight: FontWeight.bold,
                color: AppColors.navbarInk,
              ),
            ),
            const SizedBox(height: 16),
            MarketplacePanel(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              radius: 16,
              child: Column(
                children: [
                  for (final (i, item) in items.indexed)
                    Container(
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      decoration: BoxDecoration(
                        border: i == items.length - 1
                            ? null
                            : const Border(
                                bottom: BorderSide(color: AppColors.border),
                              ),
                      ),
                      child: Row(
                        children: [
                          ProductThumb(url: item.imageUrl, size: 46),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              item.name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: AppColors.navbarInk,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            '${item.quantity} × ${formatRupiah(item.price)}',
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: AppColors.brownDark,
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            const Text(
              'Karya yang dihapus tidak ikut dipesan. Kamu bisa '
              'menambahkannya lagi dari katalog.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 17,
                height: 1.4,
                color: AppColors.brownDark,
              ),
            ),
            const SizedBox(height: 18),
            Row(
              children: [
                Expanded(
                  flex: 2,
                  child: OutlinePillButton(
                    label: 'Batal',
                    onPressed: () => Navigator.pop(context, false),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  flex: 3,
                  child: FilledButton.icon(
                    onPressed: () => Navigator.pop(context, true),
                    icon: const Icon(Icons.delete_outline, size: 18),
                    label: const Text('Ya, hapus'),
                    style: FilledButton.styleFrom(
                      minimumSize: const Size.fromHeight(52),
                      backgroundColor: AppColors.danger,
                      foregroundColor: AppColors.creamLight,
                      side: const BorderSide(color: AppColors.dangerHover),
                      textStyle: const TextStyle(
                        fontFamily: AppFonts.plusJakartaSans,
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

// Contoh: "Gajah · Pakaian".
class _Eyebrow extends StatelessWidget {
  const _Eyebrow({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    if (text.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(right: 30),
      child: Text(
        text,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: const TextStyle(
          fontSize: 15,
          height: 1.2,
          fontStyle: FontStyle.italic,
          fontWeight: FontWeight.w500,
          color: AppColors.brownMuted,
        ),
      ),
    );
  }
}

// Label kecil berbentuk pil, mis. "Sisa 2" atau "Stok habis".
class _Tag extends StatelessWidget {
  const _Tag({
    required this.label,
    required this.color,
    required this.borderColor,
    required this.textColor,
  });

  final String label;
  final Color color;
  final Color borderColor;
  final Color textColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: borderColor),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontFamily: AppFonts.plusJakartaSans,
          fontSize: 12,
          fontWeight: FontWeight.bold,
          color: textColor,
        ),
      ),
    );
  }
}

// Catatan di bawah kartu, mis. "Harga berubah dari Rp180.000".
class _Note extends StatelessWidget {
  const _Note({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
      decoration: BoxDecoration(
        color: MarketplaceColors.summary,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: MarketplaceColors.sectionBorder),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.info_outline,
            size: 15,
            color: AppColors.statusProcessingText,
          ),
          const SizedBox(width: 7),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(
                fontSize: 14,
                height: 1.3,
                color: AppColors.statusProcessingText,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _RemoveButton extends StatelessWidget {
  const _RemoveButton({required this.name, required this.onPressed});

  final String name;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      onPressed: onPressed,
      tooltip: 'Hapus $name dari keranjang',
      icon: const Icon(Icons.delete_outline, size: 22),
      color: AppColors.danger,
    );
  }
}

// Stepper kecil untuk kartu Keranjang. Tombolnya lebih ringkas dari
// QuantityStepper supaya kartu tidak penuh.
class _CompactStepper extends StatelessWidget {
  const _CompactStepper({
    required this.name,
    required this.value,
    required this.max,
    required this.onChanged,
  });

  final String name;
  final int value;
  final int max;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.upcyclingCardBorder, width: 1.5),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _CompactStepButton(
            icon: Icons.remove,
            tooltip: 'Kurangi jumlah $name',
            onTap: value > 1 ? () => onChanged(value - 1) : null,
          ),
          SizedBox(
            width: 36,
            child: Text(
              '$value',
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontFamily: AppFonts.plusJakartaSans,
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: AppColors.brown,
              ),
            ),
          ),
          _CompactStepButton(
            icon: Icons.add,
            tooltip: 'Tambah jumlah $name',
            onTap: value < max ? () => onChanged(value + 1) : null,
          ),
        ],
      ),
    );
  }
}

class _CompactStepButton extends StatelessWidget {
  const _CompactStepButton({
    required this.icon,
    required this.tooltip,
    this.onTap,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: Material(
        color: AppColors.upcyclingSoft,
        borderRadius: BorderRadius.circular(9),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(9),
          child: SizedBox.square(
            dimension: 34,
            child: Icon(
              icon,
              size: 18,
              color: onTap == null ? MarketplaceColors.muted : AppColors.brown,
            ),
          ),
        ),
      ),
    );
  }
}
