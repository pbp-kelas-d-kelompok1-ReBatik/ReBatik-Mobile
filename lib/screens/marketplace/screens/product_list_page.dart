import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'package:rebatik_mobile/core/constants/app_assets.dart';
import 'package:rebatik_mobile/core/theme/app_colors.dart';
import 'package:rebatik_mobile/core/theme/app_fonts.dart';
import 'package:rebatik_mobile/core/theme/app_gradients.dart';
import 'package:rebatik_mobile/core/widgets/login_guard.dart';
import 'package:rebatik_mobile/core/widgets/primary_action_button.dart';
import 'package:rebatik_mobile/core/widgets/rebatik_home_app_bar.dart';
import 'package:rebatik_mobile/core/widgets/rebatik_page_background.dart';
import 'package:rebatik_mobile/widgets/left_drawer.dart';
import 'package:rebatik_mobile/widgets/rebatik_bottom_nav.dart';

import '../marketplace_style.dart';
import '../models/product.dart';
import '../services/marketplace_service.dart';
import '../widgets/async_states.dart';
import '../widgets/product_card.dart';
import 'dropoff_list_page.dart';
import 'marketplace_orders_page.dart';
import 'product_detail_page.dart';

/// Pilihan urutan katalog, sama dengan `PRODUCT_SORTS` di API web.
const _sortOptions = [
  (
    value: 'newest',
    label: 'Terbaru',
    hint: 'Karya yang paling baru ditambahkan',
  ),
  (
    value: 'price_asc',
    label: 'Harga Terendah',
    hint: 'Mulai dari yang paling murah',
  ),
  (
    value: 'price_desc',
    label: 'Harga Tertinggi',
    hint: 'Mulai dari yang paling mahal',
  ),
];

String _sortLabel(String value) =>
    _sortOptions.firstWhere((o) => o.value == value).label;

class ProductListPage extends StatefulWidget {
  const ProductListPage({
    super.key,
    this.showDrawer = true,
    this.initialQuery = '',
    this.initialCategory = '',
  });

  final bool showDrawer;

  // Kata kunci awal, mis. dari kolom "Cari di ReBatik" pada drawer.
  final String initialQuery;

  // Kategori awal, mis. dari tombol "Lihat semua karya" di Detail Produk.
  final String initialCategory;

  @override
  State<ProductListPage> createState() => _ProductListPageState();
}

class _ProductListPageState extends State<ProductListPage> {
  final _service = MarketplaceService();
  final _searchController = TextEditingController();
  final _scrollController = ScrollController();
  Timer? _debounce;

  List<ProductCategory> _categories = const [];
  String _category = '';
  String _sort = 'newest';
  bool _showBackToTop = false;
  late Future<List<Product>> _future;

  @override
  void initState() {
    super.initState();
    _searchController.text = widget.initialQuery;
    _category = widget.initialCategory;
    _future = _load();
    _service
        .fetchCategories()
        .then((value) {
          if (mounted) setState(() => _categories = value);
        })
        .catchError((_) {});
    _scrollController.addListener(() {
      final show = _scrollController.offset > 600;
      if (show != _showBackToTop) setState(() => _showBackToTop = show);
    });
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _searchController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  Future<List<Product>> _load() => _service.fetchProducts(
    query: _searchController.text.trim(),
    category: _category,
    sort: _sort,
  );

  // Kurung kurawal wajib: closure setState tidak boleh mengembalikan Future.
  void _reload() {
    setState(() {
      _future = _load();
    });
  }

  /// Pencarian berjalan otomatis 400 ms setelah pengguna berhenti mengetik.
  void _onSearchChanged(String _) {
    setState(() {}); // memperbarui tombol hapus (x)
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 400), _reload);
  }

  void _onSearchSubmitted(String _) {
    _debounce?.cancel();
    _reload();
  }

  void _clearSearch() {
    _debounce?.cancel();
    _searchController.clear();
    _reload();
  }

  void _selectCategory(String value) {
    if (value == _category) return;
    _category = value;
    _reload();
  }

  void _resetFilters() {
    _debounce?.cancel();
    _searchController.clear();
    _category = '';
    _sort = 'newest';
    _reload();
  }

  Future<void> _openSortSheet() async {
    final selected = await showModalBottomSheet<String>(
      context: context,
      backgroundColor: Colors.transparent,
      barrierColor: const Color(0x8524160F),
      builder: (_) => _SortSheet(current: _sort),
    );
    if (selected != null && selected != _sort) {
      _sort = selected;
      _reload();
    }
  }

  void _openDetail(Product product) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ProductDetailPage(productId: product.id),
      ),
    );
  }

  void _openDropOff() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const DropOffListPage()),
    );
  }

  void _openOrders() {
    if (!requireLogin(context, 'Masuk dulu untuk melihat pesananmu.')) return;
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const MarketplaceOrdersPage()),
    );
  }

  void _scrollToTop() {
    _scrollController.animateTo(
      0,
      duration: const Duration(milliseconds: 400),
      curve: Curves.easeOut,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      bottomNavigationBar: const ReBatikBottomNav(
        selected: ReBatikTab.marketplace,
        isTabRoot: true,
      ),
      drawer: widget.showDrawer
          ? const LeftDrawer(active: DrawerDestination.marketplace)
          : null,
      // Navbar bersama (sama dengan Beranda dan Pesanan Saya). Drop-off Point
      // dibuka dari tombol di hero.
      appBar: const RebatikHomeAppBar(subtitle: 'Marketplace'),
      floatingActionButton: _showBackToTop
          ? _BackToTopButton(onPressed: _scrollToTop)
          : null,
      body: ReBatikPageBackground(
        child: RefreshIndicator(
          color: AppColors.brown,
          onRefresh: () async {
            _reload();
            await _future.catchError((_) => <Product>[]);
          },
          child: CustomScrollView(
            controller: _scrollController,
            physics: const AlwaysScrollableScrollPhysics(),
            slivers: [
              SliverToBoxAdapter(
                child: _Hero(onOrders: _openOrders, onDropOff: _openDropOff),
              ),
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(12, 0, 12, 24),
                // Panel krem membulat yang membungkus seluruh katalog.
                sliver: DecoratedSliver(
                  decoration: BoxDecoration(
                    color: MarketplaceColors.panel,
                    borderRadius: BorderRadius.circular(22),
                    border: Border.all(color: MarketplaceColors.panelBorder),
                  ),
                  sliver: SliverMainAxisGroup(
                    slivers: [
                      const SliverToBoxAdapter(
                        child: Padding(
                          padding: EdgeInsets.fromLTRB(16, 18, 16, 0),
                          child: Text(
                            'Katalog Karya Upcycling',
                            style: TextStyle(
                              fontSize: 25,
                              height: 1.15,
                              fontWeight: FontWeight.bold,
                              color: AppColors.navbarInk,
                            ),
                          ),
                        ),
                      ),
                      // Pencarian + kategori menempel di atas saat di-scroll.
                      SliverPersistentHeader(
                        pinned: true,
                        delegate: _FilterHeaderDelegate(
                          searchController: _searchController,
                          categories: _categories,
                          selectedCategory: _category,
                          onSearchChanged: _onSearchChanged,
                          onSearchSubmitted: _onSearchSubmitted,
                          onClearSearch: _clearSearch,
                          onSelectCategory: _selectCategory,
                          onOpenSort: _openSortSheet,
                        ),
                      ),
                      _buildResults(),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildResults() {
    return FutureBuilder<List<Product>>(
      future: _future,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.symmetric(vertical: 64),
              child: Center(
                child: CircularProgressIndicator(color: AppColors.brown),
              ),
            ),
          );
        }
        if (snapshot.hasError) {
          return SliverToBoxAdapter(
            child: ErrorRetry(
              message: snapshot.error.toString(),
              onRetry: _reload,
            ),
          );
        }

        final products = snapshot.data ?? const <Product>[];
        if (products.isEmpty) {
          return SliverToBoxAdapter(
            child: Column(
              children: [
                _ResultInfo(count: 0, sort: _sort, onOpenSort: _openSortSheet),
                EmptyState(
                  icon: Icons.search_off,
                  imageAsset: AppAssets.thinkingMascot,
                  title: 'Tidak ada karya yang cocok dengan filter ini.',
                  message: 'Coba ubah kata kunci pencarian atau pilih kategori lain.',
                  actionLabel: 'Tampilkan Semua Karya',
                  onAction: _resetFilters,
                ),
              ],
            ),
          );
        }

        return SliverMainAxisGroup(
          slivers: [
            SliverToBoxAdapter(
              child: _ResultInfo(
                count: products.length,
                sort: _sort,
                onOpenSort: _openSortSheet,
              ),
            ),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 18),
              sliver: _ProductGrid(products: products, onTap: _openDetail),
            ),
          ],
        );
      },
    );
  }
}

/// Judul halaman, deskripsi, dan dua tombol pintasan.
class _Hero extends StatelessWidget {
  const _Hero({required this.onOrders, required this.onDropOff});

  final VoidCallback onOrders;
  final VoidCallback onDropOff;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 22, 20, 18),
      child: Column(
        children: [
          const Text(
            'KARYA PENGRAJIN · UPCYCLED · NUSANTARA',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 11,
              letterSpacing: 1.3,
              color: AppColors.brown,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Marketplace',
            style: TextStyle(
              fontSize: 38,
              height: 1.05,
              fontStyle: FontStyle.italic,
              fontWeight: FontWeight.bold,
              color: AppColors.navbarInk,
            ),
          ),
          const SizedBox(height: 10),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 340),
            child: const Text(
              'Semua produk dibuat ulang dari kain batik sisa dan pakaian bekas '
              'yang dikumpulkan lewat Drop-off Point kami.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 16,
                height: 1.4,
                color: AppColors.brown,
              ),
            ),
          ),
          const SizedBox(height: 16),
          // Wrap: di layar sempit tombol kedua turun ke baris baru.
          Wrap(
            alignment: WrapAlignment.center,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 10,
            runSpacing: 10,
            children: [
              PrimaryActionButton(label: 'Pesanan Saya', onPressed: onOrders),
              OutlinedButton.icon(
                onPressed: onDropOff,
                icon: const Icon(Icons.place_outlined, size: 18),
                label: const Text('Drop-off Point'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.brown,
                  backgroundColor: AppColors.upcyclingSurface,
                  side: const BorderSide(color: AppColors.brown, width: 1.5),
                  shape: const StadiumBorder(),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 13,
                  ),
                  minimumSize: const Size(0, 48),
                  visualDensity: VisualDensity.standard,
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  textStyle: const TextStyle(
                    fontFamily: AppFonts.plusJakartaSans,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Tombol bulat "kembali ke atas" yang muncul setelah halaman di-scroll jauh.
class _BackToTopButton extends StatelessWidget {
  const _BackToTopButton({required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: 'Kembali ke atas',
      child: DecoratedBox(
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: AppGradients.primaryAction,
          border: Border.all(color: AppColors.actionAccent),
          boxShadow: const [
            BoxShadow(
              color: AppColors.primaryActionShadow,
              blurRadius: 12,
              offset: Offset(0, 4),
            ),
          ],
        ),
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            onTap: onPressed,
            customBorder: const CircleBorder(),
            child: const SizedBox.square(
              dimension: 44,
              child: Icon(Icons.arrow_upward, color: AppColors.creamLight),
            ),
          ),
        ),
      ),
    );
  }
}

/// Header yang menempel: kolom cari, tombol urutkan, dan chip kategori.
class _FilterHeaderDelegate extends SliverPersistentHeaderDelegate {
  _FilterHeaderDelegate({
    required this.searchController,
    required this.categories,
    required this.selectedCategory,
    required this.onSearchChanged,
    required this.onSearchSubmitted,
    required this.onClearSearch,
    required this.onSelectCategory,
    required this.onOpenSort,
  });

  final TextEditingController searchController;
  final List<ProductCategory> categories;
  final String selectedCategory;
  final ValueChanged<String> onSearchChanged;
  final ValueChanged<String> onSearchSubmitted;
  final VoidCallback onClearSearch;
  final ValueChanged<String> onSelectCategory;
  final VoidCallback onOpenSort;

  static const double _height = 124;

  @override
  double get minExtent => _height;

  @override
  double get maxExtent => _height;

  @override
  Widget build(
    BuildContext context,
    double shrinkOffset,
    bool overlapsContent,
  ) {
    final pinned = shrinkOffset > 0 || overlapsContent;
    return Container(
      decoration: BoxDecoration(
        color: MarketplaceColors.panel,
        border: Border(
          left: const BorderSide(color: MarketplaceColors.panelBorder),
          right: const BorderSide(color: MarketplaceColors.panelBorder),
          bottom: BorderSide(
            color: pinned ? MarketplaceColors.panelBorder : Colors.transparent,
          ),
        ),
      ),
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 10),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: _SearchField(
                  controller: searchController,
                  onChanged: onSearchChanged,
                  onSubmitted: onSearchSubmitted,
                  onClear: onClearSearch,
                ),
              ),
              const SizedBox(width: 8),
              _RoundIconButton(
                icon: Icons.swap_vert,
                tooltip: 'Urutkan',
                onPressed: onOpenSort,
              ),
            ],
          ),
          const SizedBox(height: 10),
          SizedBox(
            height: 44,
            child: ListView(
              scrollDirection: Axis.horizontal,
              children: [
                _CategoryChip(
                  label: 'Semua',
                  selected: selectedCategory.isEmpty,
                  onTap: () => onSelectCategory(''),
                ),
                for (final c in categories)
                  Padding(
                    padding: const EdgeInsets.only(left: 8),
                    child: _CategoryChip(
                      label: c.label,
                      selected: selectedCategory == c.value,
                      onTap: () => onSelectCategory(c.value),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // Header dibangun ulang setiap halaman memanggil setState.
  @override
  bool shouldRebuild(covariant _FilterHeaderDelegate oldDelegate) => true;
}

class _SearchField extends StatelessWidget {
  const _SearchField({
    required this.controller,
    required this.onChanged,
    required this.onSubmitted,
    required this.onClear,
  });

  final TextEditingController controller;
  final ValueChanged<String> onChanged;
  final ValueChanged<String> onSubmitted;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    final pill = OutlineInputBorder(
      borderRadius: BorderRadius.circular(999),
      borderSide: const BorderSide(color: MarketplaceColors.surfaceBorder),
    );
    return SizedBox(
      height: 44,
      child: TextField(
        controller: controller,
        onChanged: onChanged,
        onSubmitted: onSubmitted,
        textInputAction: TextInputAction.search,
        style: const TextStyle(fontSize: 15, color: AppColors.brown),
        decoration: InputDecoration(
          hintText: 'Cari produk, motif, atau pengrajin',
          prefixIcon: const Icon(Icons.search, color: AppColors.brownMuted),
          suffixIcon: controller.text.isEmpty
              ? null
              : IconButton(
                  tooltip: 'Hapus pencarian',
                  icon: const Icon(Icons.close, size: 18),
                  onPressed: onClear,
                ),
          filled: true,
          fillColor: AppColors.upcyclingSurface,
          contentPadding: EdgeInsets.zero,
          border: pill,
          enabledBorder: pill,
          focusedBorder: pill.copyWith(
            borderSide: const BorderSide(color: AppColors.brown, width: 1.5),
          ),
        ),
      ),
    );
  }
}

class _RoundIconButton extends StatelessWidget {
  const _RoundIconButton({
    required this.icon,
    required this.tooltip,
    required this.onPressed,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.upcyclingSurface,
      shape: const CircleBorder(
        side: BorderSide(color: MarketplaceColors.surfaceBorder),
      ),
      // Dibuat 44x44 agar sama tinggi dengan kolom cari (bawaan IconButton 48).
      child: IconButton(
        tooltip: tooltip,
        onPressed: onPressed,
        style: IconButton.styleFrom(
          fixedSize: const Size.square(44),
          minimumSize: const Size.square(44),
          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        ),
        icon: Icon(icon, color: AppColors.brown),
      ),
    );
  }
}

class _CategoryChip extends StatelessWidget {
  const _CategoryChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: selected,
      child: Material(
        color: selected ? AppColors.navbarInk : AppColors.upcyclingSurface,
        shape: StadiumBorder(
          side: BorderSide(
            color: selected
                ? AppColors.navbarGold
                : MarketplaceColors.surfaceBorder,
            width: selected ? 1.5 : 1,
          ),
        ),
        child: InkWell(
          onTap: onTap,
          customBorder: const StadiumBorder(),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 18),
            child: Center(
              widthFactor: 1,
              child: Text(
                label,
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: selected ? FontWeight.bold : FontWeight.normal,
                  color: selected ? AppColors.creamLight : AppColors.brown,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Baris "Menampilkan N karya" dan tombol urutan aktif.
class _ResultInfo extends StatelessWidget {
  const _ResultInfo({
    required this.count,
    required this.sort,
    required this.onOpenSort,
  });

  final int count;
  final String sort;
  final VoidCallback onOpenSort;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 8, 0),
      child: Row(
        children: [
          Expanded(
            child: Text.rich(
              TextSpan(
                text: 'Menampilkan ',
                children: [
                  TextSpan(
                    text: '$count',
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      color: AppColors.brown,
                    ),
                  ),
                  const TextSpan(text: ' karya'),
                ],
              ),
              style: const TextStyle(fontSize: 14, color: AppColors.brownMuted),
            ),
          ),
          TextButton.icon(
            onPressed: onOpenSort,
            iconAlignment: IconAlignment.end,
            icon: const Icon(Icons.expand_more, size: 18),
            label: Text(_sortLabel(sort)),
            style: TextButton.styleFrom(
              foregroundColor: AppColors.brown,
              textStyle: const TextStyle(
                fontFamily: AppFonts.garamond,
                fontSize: 14,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Grid 2 kolom (lebih di layar lebar). Tinggi kartu dihitung dari lebarnya:
/// foto persegi + bagian info yang tingginya tetap.
class _ProductGrid extends StatelessWidget {
  const _ProductGrid({required this.products, required this.onTap});

  final List<Product> products;
  final ValueChanged<Product> onTap;

  static const double _spacing = 10;
  static const double _maxCardWidth = 240;
  static const double _cardInfoHeight = 226;

  @override
  Widget build(BuildContext context) {
    return SliverLayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.crossAxisExtent;
        final columns = math.max(2, (width / _maxCardWidth).ceil());
        final cardWidth = (width - _spacing * (columns - 1)) / columns;
        return SliverGrid.builder(
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: columns,
            mainAxisSpacing: _spacing,
            crossAxisSpacing: _spacing,
            mainAxisExtent: cardWidth + _cardInfoHeight,
          ),
          itemCount: products.length,
          itemBuilder: (context, index) {
            final product = products[index];
            return ProductCard(product: product, onTap: () => onTap(product));
          },
        );
      },
    );
  }
}

/// Bottom sheet pilihan urutan. Mengembalikan nilai urutan yang dipilih.
class _SortSheet extends StatefulWidget {
  const _SortSheet({required this.current});

  final String current;

  @override
  State<_SortSheet> createState() => _SortSheetState();
}

class _SortSheetState extends State<_SortSheet> {
  late String _selected = widget.current;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: MarketplaceColors.summary,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        border: Border(top: BorderSide(color: AppColors.navbarGold, width: 2)),
      ),
      padding: EdgeInsets.fromLTRB(
        20,
        10,
        20,
        20 + MediaQuery.paddingOf(context).bottom,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Center(
            child: Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: const Color(0xFFD8C2AE),
                borderRadius: BorderRadius.circular(999),
              ),
            ),
          ),
          Row(
            children: [
              const Expanded(
                child: Text(
                  'Urutkan',
                  style: TextStyle(
                    fontSize: 25,
                    fontWeight: FontWeight.bold,
                    color: AppColors.navbarInk,
                  ),
                ),
              ),
              IconButton(
                tooltip: 'Tutup',
                onPressed: () => Navigator.pop(context),
                icon: const Icon(Icons.close, color: AppColors.brown),
              ),
            ],
          ),
          for (final option in _sortOptions)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: _SortOptionTile(
                label: option.label,
                hint: option.hint,
                selected: option.value == _selected,
                onTap: () => setState(() => _selected = option.value),
              ),
            ),
          const SizedBox(height: 20),
          PrimaryActionButton(
            label: 'Terapkan',
            trailingIcon: Icons.arrow_forward,
            expand: true,
            onPressed: () => Navigator.pop(context, _selected),
          ),
        ],
      ),
    );
  }
}

class _SortOptionTile extends StatelessWidget {
  const _SortOptionTile({
    required this.label,
    required this.hint,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final String hint;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      selected: selected,
      child: Material(
        color: selected ? const Color(0xFFF3E3CF) : AppColors.upcyclingSurface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: BorderSide(
            color: selected
                ? AppColors.navbarCopper
                : MarketplaceColors.surfaceBorder,
            width: selected ? 1.5 : 1,
          ),
        ),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(14),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        label,
                        style: TextStyle(
                          fontSize: 17,
                          fontWeight: selected
                              ? FontWeight.bold
                              : FontWeight.w600,
                          color: AppColors.navbarInk,
                        ),
                      ),
                      Text(
                        hint,
                        style: const TextStyle(
                          fontSize: 13,
                          color: AppColors.brownMuted,
                        ),
                      ),
                    ],
                  ),
                ),
                Icon(
                  selected
                      ? Icons.radio_button_checked
                      : Icons.radio_button_unchecked,
                  color: AppColors.navbarInk,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
