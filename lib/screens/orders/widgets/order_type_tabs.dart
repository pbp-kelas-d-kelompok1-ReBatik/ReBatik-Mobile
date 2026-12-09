import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';

enum OrderType { marketplace, batikCustom }

// Latar jalur tab. Ditulis di sini agar widget ini tidak bergantung pada salah
// satu salinan marketplace_style.dart.
const Color _tabTrack = Color(0xFFF3E6D3);

// Tab "Marketplace | Batik Custom" di atas halaman Pesanan Saya. Dipakai
// kedua halaman pesanan supaya pengguna bisa pindah bolak-balik.
class OrderTypeTabs extends StatelessWidget {
  const OrderTypeTabs({
    required this.selected,
    required this.onSelected,
    super.key,
  });

  final OrderType selected;
  final ValueChanged<OrderType> onSelected;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 14, 16, 0),
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: _tabTrack,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          Expanded(
            child: _Tab(
              icon: Icons.storefront_outlined,
              label: 'Marketplace',
              active: selected == OrderType.marketplace,
              onTap: () => onSelected(OrderType.marketplace),
            ),
          ),
          Expanded(
            child: _Tab(
              icon: Icons.brush_outlined,
              label: 'Batik Custom',
              active: selected == OrderType.batikCustom,
              onTap: () => onSelected(OrderType.batikCustom),
            ),
          ),
        ],
      ),
    );
  }
}

class _Tab extends StatelessWidget {
  const _Tab({
    required this.icon,
    required this.label,
    required this.active,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = active ? AppColors.navbarCream : AppColors.warmInk;
    return Semantics(
      selected: active,
      button: true,
      child: InkWell(
        onTap: active ? null : onTap,
        borderRadius: BorderRadius.circular(999),
        child: Container(
          height: 44,
          decoration: active
              ? BoxDecoration(
                  color: AppColors.storyMahogany,
                  borderRadius: BorderRadius.circular(999),
                  boxShadow: const [
                    BoxShadow(
                      color: AppColors.warmActiveShadow,
                      blurRadius: 6,
                      offset: Offset(0, 2),
                    ),
                  ],
                )
              : null,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 18, color: color),
              const SizedBox(width: 8),
              Flexible(
                child: Text(
                  label,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: color,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
