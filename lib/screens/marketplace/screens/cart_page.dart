import 'package:flutter/material.dart';

import 'package:rebatik_mobile/core/constants/app_assets.dart';
import 'package:rebatik_mobile/core/theme/app_colors.dart';
import 'package:rebatik_mobile/core/theme/app_fonts.dart';
import 'package:rebatik_mobile/core/widgets/primary_action_button.dart';
import 'package:rebatik_mobile/core/widgets/rebatik_home_app_bar.dart';
import 'package:rebatik_mobile/core/widgets/rebatik_page_background.dart';
import 'package:rebatik_mobile/widgets/rebatik_bottom_nav.dart';

import '../marketplace_style.dart';
import '../models/cart_item.dart';
import '../services/cart_store.dart';
import '../services/marketplace_service.dart';
import '../widgets/async_states.dart';
import '../widgets/cart_widgets.dart';
import '../widgets/order_widgets.dart';
import 'checkout_page.dart';
import 'order_success_page.dart';
import 'product_list_page.dart';

// Halaman Keranjang. Isinya dari CartStore (tersimpan di HP), lalu harga dan
// stok diperbarui dari katalog setiap halaman dibuka atau ditarik ke bawah.
class CartPage extends StatefulWidget {
  const CartPage({super.key});

  @override
  State<CartPage> createState() => _CartPageState();
}

class _CartPageState extends State<CartPage> {
  final _service = MarketplaceService();
  bool _loading = true;
  String? _refreshError;

  @override
  void initState() {
    super.initState();
    _start();
  }

  Future<void> _start() async {
    await CartStore.ensureLoaded();
    if (!mounted) return;
    setState(() => _loading = false);
    await _refresh();
  }

  Future<void> _refresh() async {
    try {
      await CartStore.refresh(_service);
      if (mounted) setState(() => _refreshError = null);
    } on MarketplaceException catch (e) {
      if (mounted) setState(() => _refreshError = e.message);
    }
  }

  // Hapus satu karya, dengan tombol "Batal" untuk mengembalikannya.
  Future<void> _removeOne(CartItem item, int index) async {
    await CartStore.remove([item.productId]);
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text('${item.name} dihapus dari keranjang'),
          action: SnackBarAction(
            label: 'Batal',
            onPressed: () => CartStore.restore(item, index),
          ),
        ),
      );
  }

  Future<void> _removeMany(List<CartItem> items) async {
    if (!await showRemoveFromCartSheet(context, items)) return;
    await CartStore.remove(items.map((item) => item.productId));
  }

  Future<void> _checkout(List<CartItem> selected) async {
    final result = await Navigator.push<CartCheckoutResult>(
      context,
      MaterialPageRoute(builder: (_) => CheckoutPage.cart(cartItems: selected)),
    );
    if (result == null || !mounted) return;
    // Yang berhasil dipesan keluar dari keranjang; yang gagal tetap tinggal.
    final failed = {for (final f in result.failures) f.item.productId};
    await CartStore.remove(
      selected
          .where((item) => !failed.contains(item.productId))
          .map((item) => item.productId),
    );
    if (!mounted) return;
    final Widget page = result.orders.length == 1 && result.failures.isEmpty
        ? OrderSuccessPage(order: result.orders.single)
        : MultiOrderSuccessPage(
            orders: result.orders,
            failures: result.failures,
            cartBuilder: (_) => const CartPage(),
          );
    Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => page));
  }

  void _openCatalog() {
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => const ProductListPage()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<List<CartItem>>(
      valueListenable: CartStore.items,
      builder: (context, items, _) {
        final buyable = items.where((item) => item.available).toList();
        final unavailable = items.where((item) => !item.available).toList();
        final selected = buyable.where((item) => item.selected).toList();
        final showList = !_loading && items.isNotEmpty;
        return Scaffold(
          appBar: RebatikHomeAppBar(subtitle: 'Keranjang', onCartTap: () {}),
          bottomNavigationBar: showList
              ? MarketplaceBottomBar(
                  child: _CheckoutBar(
                    buyable: buyable,
                    selected: selected,
                    onCheckout: () => _checkout(selected),
                  ),
                )
              : const ReBatikBottomNav(selected: ReBatikTab.marketplace),
          body: ReBatikPageBackground(
            child: _loading
                ? const Center(child: CircularProgressIndicator())
                : items.isEmpty
                ? EmptyState(
                    icon: Icons.shopping_cart_outlined,
                    imageAsset: AppAssets.thinkingMascot,
                    title: 'Keranjangmu masih kosong',
                    message:
                        'Tekan tombol keranjang di halaman detail karya '
                        'untuk menyimpannya.',
                    actionLabel: 'Jelajahi Katalog',
                    onAction: _openCatalog,
                  )
                : RefreshIndicator(
                    onRefresh: _refresh,
                    child: ListView(
                      padding: const EdgeInsets.fromLTRB(12, 12, 12, 24),
                      children: [
                        const _Heading(),
                        _Toolbar(
                          count: items.length,
                          selectedCount: selected.length,
                          onRemoveSelected: () => _removeMany(selected),
                        ),
                        if (_refreshError != null)
                          _RefreshError(
                            message: _refreshError!,
                            onRetry: _refresh,
                          ),
                        for (final item in buyable)
                          Padding(
                            padding: const EdgeInsets.only(bottom: 10),
                            child: Dismissible(
                              key: ValueKey(item.productId),
                              direction: DismissDirection.endToStart,
                              background: const CartDismissBackground(),
                              onDismissed: (_) =>
                                  _removeOne(item, items.indexOf(item)),
                              child: CartItemTile(
                                item: item,
                                onToggle: () =>
                                    CartStore.toggle(item.productId),
                                onQuantityChanged: (quantity) =>
                                    CartStore.setQuantity(
                                      item.productId,
                                      quantity,
                                    ),
                                onRemove: () =>
                                    _removeOne(item, items.indexOf(item)),
                              ),
                            ),
                          ),
                        if (unavailable.isNotEmpty) ...[
                          _UnavailableHeader(
                            count: unavailable.length,
                            onRemoveAll: () => _removeMany(unavailable),
                          ),
                          for (final item in unavailable)
                            Padding(
                              padding: const EdgeInsets.only(bottom: 10),
                              child: CartUnavailableTile(
                                item: item,
                                onRemove: () =>
                                    _removeOne(item, items.indexOf(item)),
                              ),
                            ),
                        ],
                        const _RefreshHint(),
                      ],
                    ),
                  ),
          ),
        );
      },
    );
  }
}

class _Heading extends StatelessWidget {
  const _Heading();

  @override
  Widget build(BuildContext context) {
    return const Column(
      children: [
        Text(
          'MARKETPLACE · KERANJANG',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 11,
            letterSpacing: 2.4,
            fontWeight: FontWeight.bold,
            color: AppColors.brownMuted,
          ),
        ),
        SizedBox(height: 4),
        Text(
          'Keranjang Belanja',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 34,
            height: 1.1,
            fontStyle: FontStyle.italic,
            fontWeight: FontWeight.bold,
            color: AppColors.navbarInk,
          ),
        ),
        SizedBox(height: 6),
      ],
    );
  }
}

// "3 karya · tersimpan di HP ini" dan tombol hapus karya terpilih.
class _Toolbar extends StatelessWidget {
  const _Toolbar({
    required this.count,
    required this.selectedCount,
    required this.onRemoveSelected,
  });

  final int count;
  final int selectedCount;
  final VoidCallback onRemoveSelected;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: SizedBox(
        height: 44,
        child: Row(
          children: [
            Expanded(
              child: Text.rich(
                TextSpan(
                  children: [
                    TextSpan(
                      text: '$count karya',
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    const TextSpan(text: ' · tersimpan di HP ini'),
                  ],
                ),
                style: const TextStyle(
                  fontSize: 15,
                  color: AppColors.brownDark,
                ),
              ),
            ),
            if (selectedCount > 0)
              OutlinedButton.icon(
                onPressed: onRemoveSelected,
                icon: const Icon(Icons.delete_outline, size: 16),
                label: Text('Hapus ($selectedCount)'),
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size(0, 40),
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  shape: const StadiumBorder(),
                  side: const BorderSide(color: AppColors.danger, width: 1.5),
                  backgroundColor: AppColors.warmSurface,
                  foregroundColor: AppColors.danger,
                  textStyle: const TextStyle(
                    fontFamily: AppFonts.plusJakartaSans,
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

// Muncul bila harga dan stok gagal diperbarui; isi keranjang tetap tampil.
class _RefreshError extends StatelessWidget {
  const _RefreshError({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.fromLTRB(12, 4, 4, 4),
      decoration: BoxDecoration(
        color: AppColors.statusCancelled,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.statusCancelledText),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.cloud_off_outlined,
            size: 18,
            color: AppColors.danger,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              'Harga dan stok belum diperbarui. $message',
              style: const TextStyle(
                fontSize: 14,
                height: 1.3,
                color: AppColors.statusCancelledText,
              ),
            ),
          ),
          TextButton(
            onPressed: onRetry,
            style: TextButton.styleFrom(foregroundColor: AppColors.danger),
            child: const Text('Coba lagi'),
          ),
        ],
      ),
    );
  }
}

class _UnavailableHeader extends StatelessWidget {
  const _UnavailableHeader({required this.count, required this.onRemoveAll});

  final int count;
  final VoidCallback onRemoveAll;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 4, bottom: 6),
      child: Row(
        children: [
          Expanded(
            child: Text(
              'Tidak bisa dibeli ($count)',
              style: const TextStyle(
                fontSize: 19,
                fontWeight: FontWeight.bold,
                color: AppColors.navbarInk,
              ),
            ),
          ),
          TextButton(
            onPressed: onRemoveAll,
            style: TextButton.styleFrom(
              foregroundColor: AppColors.danger,
              minimumSize: const Size(0, 44),
              textStyle: const TextStyle(
                fontFamily: AppFonts.plusJakartaSans,
                fontSize: 13,
                fontWeight: FontWeight.bold,
              ),
            ),
            child: const Text('Hapus semua'),
          ),
        ],
      ),
    );
  }
}

class _RefreshHint extends StatelessWidget {
  const _RefreshHint();

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.only(top: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.refresh, size: 15, color: AppColors.brownDark),
          SizedBox(width: 7),
          Flexible(
            child: Text(
              'Harga & stok diperbarui tiap Keranjang dibuka. Tarik ke bawah '
              'untuk memperbarui.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 14,
                height: 1.35,
                color: AppColors.brownDark,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// Bar bawah: pilih semua, total karya terpilih, dan tombol Checkout.
class _CheckoutBar extends StatelessWidget {
  const _CheckoutBar({
    required this.buyable,
    required this.selected,
    required this.onCheckout,
  });

  final List<CartItem> buyable;
  final List<CartItem> selected;
  final VoidCallback onCheckout;

  @override
  Widget build(BuildContext context) {
    final allSelected = buyable.isNotEmpty && selected.length == buyable.length;
    final total = selected.fold(0, (sum, item) => sum + item.subtotal);
    return Row(
      children: [
        InkWell(
          onTap: buyable.isEmpty
              ? null
              : () => CartStore.selectAll(!allSelected),
          borderRadius: BorderRadius.circular(12),
          child: Padding(
            padding: const EdgeInsets.only(right: 8),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Checkbox(
                  value: allSelected,
                  onChanged: buyable.isEmpty
                      ? null
                      : (value) => CartStore.selectAll(value ?? false),
                  activeColor: AppColors.storyMahogany,
                  side: const BorderSide(
                    color: AppColors.brownMuted,
                    width: 1.5,
                  ),
                  semanticLabel: 'Pilih semua karya',
                ),
                const Text(
                  'Semua',
                  style: TextStyle(
                    fontFamily: AppFonts.plusJakartaSans,
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: AppColors.brown,
                  ),
                ),
              ],
            ),
          ),
        ),
        Expanded(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                'Total (${selected.length} karya)',
                style: const TextStyle(
                  fontSize: 13,
                  color: AppColors.brownMuted,
                ),
              ),
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  formatRupiah(total),
                  style: const TextStyle(
                    fontSize: 21,
                    height: 1.1,
                    fontWeight: FontWeight.w800,
                    color: AppColors.navbarInk,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 10),
        PrimaryActionButton(
          label: selected.isEmpty
              ? 'Checkout'
              : 'Checkout (${selected.length})',
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          fontSize: 15,
          onPressed: selected.isEmpty ? null : onCheckout,
        ),
      ],
    );
  }
}
