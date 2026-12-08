import 'package:flutter/material.dart';

import '../marketplace_style.dart';
import '../models/product.dart';

import 'package:rebatik_mobile/core/theme/app_colors.dart';
import 'package:rebatik_mobile/core/theme/app_fonts.dart';
import 'package:rebatik_mobile/core/theme/app_gradients.dart';

class ProductCard extends StatelessWidget {
  const ProductCard({super.key, required this.product, required this.onTap});

  final Product product;
  final VoidCallback onTap;
  static const _eyebrowStyle = TextStyle(
    fontSize: 10,
    fontWeight: FontWeight.w600,
    letterSpacing: 0.8,
    color: AppColors.brownMuted,
  );

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(14);
    // Badge status dari server
    final badge = product.badgeStatus?.trim() ?? '';

    return Container(
      decoration: BoxDecoration(
        color: AppColors.upcyclingSurface,
        borderRadius: radius,
        boxShadow: const [
          BoxShadow(
            color: Color(0x144A2C1A),
            blurRadius: 8,
            offset: Offset(0, 2), //geser bayangan ke bawah 2px
          ),
        ],
      ),
      foregroundDecoration: BoxDecoration(
        borderRadius: radius,
        border: Border.all(color: MarketplaceColors.surfaceBorder),
      ),
      child: ClipRRect(
        borderRadius: radius,
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            onTap: onTap,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                AspectRatio(
                  aspectRatio: 1,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      ProductImage(url: product.imageUrl),
                      Positioned(
                        left: 8,
                        right: 8,
                        top: 8,
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const _Badge(
                              label: 'Upcycled',
                              icon: Icons.autorenew,
                            ),
                            if (badge.isNotEmpty) ...[
                              const SizedBox(width: 6),
                              Flexible(child: _Badge(label: badge, dark: true)),
                            ],
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                // Info produk. Expanded + Spacer membuat tombol "Beli" selalu di dasar kartu.
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.all(10),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        // Motif di kiri, kategori di kanan.
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                product.motif.toUpperCase(),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: _eyebrowStyle,
                              ),
                            ),
                            const SizedBox(width: 4),
                            Text(
                              product.categoryDisplay.toUpperCase(),
                              style: _eyebrowStyle,
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        // Tinggi tetap 2 baris supaya semua kartu sejajar.
                        SizedBox(
                          height: 40,
                          child: Text(
                            product.name,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 17,
                              height: 1.15,
                              fontWeight: FontWeight.bold,
                              color: AppColors.navbarInk,
                            ),
                          ),
                        ),
                        const SizedBox(height: 4),
                        _InfoRow(
                          icon: Icons.texture,
                          text: product.materialSource,
                        ),
                        const SizedBox(height: 2),
                        _InfoRow(
                          icon: Icons.person_outline,
                          text: product.artisanOrigin,
                        ),
                        const Divider(
                          height: 20,
                          thickness: 1,
                          color: MarketplaceColors.panelBorder,
                        ),
                        Text(
                          formatRupiah(product.price),
                          style: const TextStyle(
                            fontSize: 17,
                            height: 1.1,
                            fontWeight: FontWeight.w800,
                            color: AppColors.brownDark,
                          ),
                        ),
                        Text(
                          product.isInStock
                              ? 'Stok: ${product.stock}'
                              : 'Stok habis',
                          style: TextStyle(
                            fontSize: 12,
                            color: product.isInStock
                                ? AppColors.brownMuted
                                : AppColors.danger,
                          ),
                        ),
                        const Spacer(),
                        _BuyButton(enabled: product.isInStock),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class ProductImage extends StatelessWidget {
  const ProductImage({super.key, required this.url, this.fit = BoxFit.cover});

  final String? url;
  final BoxFit fit;

  @override
  Widget build(BuildContext context) {
    const fallback = ColoredBox(
      color: AppColors.cream,
      child: Center(
        child: Icon(
          Icons.shopping_bag_outlined,
          size: 40,
          color: AppColors.brownMuted,
        ),
      ),
    );
    if (url == null) return fallback;
    return Image.network(
      url!,
      fit: fit,
      errorBuilder: (context, error, stackTrace) => fallback,
      loadingBuilder: (context, child, progress) =>
          progress == null ? child : fallback,
    );
  }
}

class _Badge extends StatelessWidget {
  const _Badge({required this.label, this.icon, this.dark = false});

  final String label;
  final IconData? icon;

  final bool dark;

  @override
  Widget build(BuildContext context) {
    final foreground = dark ? AppColors.creamLight : AppColors.brown;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: dark ? AppColors.navbarInk : const Color(0xF2FFF8ED),
        borderRadius: BorderRadius.circular(999),
        border: dark
            ? null
            : Border.all(color: MarketplaceColors.surfaceBorder),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 11, color: foreground),
            const SizedBox(width: 4),
          ],
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.bold,
                color: foreground,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 13, color: AppColors.brownMuted),
        const SizedBox(width: 5),
        Expanded(
          child: Text(
            text.isEmpty ? '-' : text,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontSize: 13, color: AppColors.brownMuted),
          ),
        ),
      ],
    );
  }
}

class _BuyButton extends StatelessWidget {
  const _BuyButton({required this.enabled});

  final bool enabled;

  @override
  Widget build(BuildContext context) {
    return Opacity(
      opacity: enabled ? 1 : 0.5,
      child: Container(
        height: 40,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          gradient: AppGradients.primaryAction,
          borderRadius: BorderRadius.circular(999),
          border: Border.all(color: AppColors.actionAccent),
        ),
        child: Text(
          enabled ? 'Beli →' : 'Stok Habis',
          style: TextStyle(
            fontFamily: AppFonts.plusJakartaSans,
            fontSize: 13,
            fontWeight: FontWeight.bold,
            color: AppColors.creamLight,
          ),
        ),
      ),
    );
  }
}
