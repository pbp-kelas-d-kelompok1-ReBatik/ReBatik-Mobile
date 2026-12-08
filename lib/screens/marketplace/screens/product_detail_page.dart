import 'dart:math' as math;

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';

import 'package:rebatik_mobile/core/theme/app_colors.dart';
import 'package:rebatik_mobile/core/theme/app_fonts.dart';
import 'package:rebatik_mobile/core/widgets/login_guard.dart';
import 'package:rebatik_mobile/core/widgets/primary_action_button.dart';
import 'package:rebatik_mobile/core/widgets/rebatik_home_app_bar.dart';
import 'package:rebatik_mobile/widgets/rebatik_bottom_nav.dart';

import '../marketplace_style.dart';
import '../models/order.dart';
import '../models/product.dart';
import '../services/cart_store.dart';
import '../services/marketplace_service.dart';
import '../widgets/async_states.dart';
import '../widgets/order_widgets.dart';
import '../widgets/product_card.dart';
import 'cart_page.dart';
import 'checkout_page.dart';
import 'order_success_page.dart';
import 'product_list_page.dart';

// Tinggi foto produk; cap "Upcycled" menempel setengah di bawahnya.
const double _galleryHeight = 300;

class ProductDetailPage extends StatefulWidget {
  const ProductDetailPage({super.key, required this.productId});

  final int productId;

  @override
  State<ProductDetailPage> createState() => _ProductDetailPageState();
}

class _ProductDetailPageState extends State<ProductDetailPage> {
  final _service = MarketplaceService();
  late Future<Product> _future = _service.fetchProduct(widget.productId);
  int _quantity = 1;

  void _reload() {
    setState(() {
      _future = _service.fetchProduct(widget.productId);
    });
  }

  // Tamu diminta login dulu. Setelah checkout berhasil, halaman ini diganti
  // halaman "Pesanan Berhasil" supaya tombol kembali menuju katalog.
  Future<void> _buy(Product product) async {
    if (!requireLogin(context, 'Masuk dulu untuk membeli karya ini.')) return;
    final order = await Navigator.push<MarketplaceOrder>(
      context,
      MaterialPageRoute(
        builder: (_) =>
            CheckoutPage(product: product, initialQuantity: _quantity),
      ),
    );
    if (order == null || !mounted) return;
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => OrderSuccessPage(order: order)),
    );
  }

  // Simpan karya ke keranjang dengan jumlah di stepper. Tamu diminta login.
  Future<void> _addToCart(Product product) async {
    if (!requireLogin(
      context,
      'Masuk dulu untuk menyimpan karya ke keranjang.',
    )) {
      return;
    }
    await CartStore.ensureLoaded();
    final inCart = CartStore.items.value.any(
      (item) => item.productId == product.id,
    );
    final added = await CartStore.add(product, quantity: _quantity);
    if (!mounted) return;
    final message = added == 0
        ? 'Jumlah di keranjang sudah maksimal'
        : inCart
        ? 'Jumlah di keranjang ditambah'
        : 'Ditambahkan ke keranjang';
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          action: SnackBarAction(
            label: 'Lihat',
            onPressed: () {
              if (!mounted) return;
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const CartPage()),
              );
            },
          ),
        ),
      );
  }

  Widget _buyBar(Product product) {
    if (!product.isInStock) {
      return const MarketplaceBottomBar(
        child: PrimaryActionButton(
          label: 'Stok Sedang Habis',
          onPressed: null,
          expand: true,
          padding: EdgeInsets.symmetric(vertical: 16),
        ),
      );
    }
    final max = math.min(10, product.stock);
    return MarketplaceBottomBar(
      child: Row(
        children: [
          QuantityStepper(
            value: math.min(_quantity, max),
            max: max,
            onChanged: (value) => setState(() => _quantity = value),
          ),
          const SizedBox(width: 10),
          IconButton.outlined(
            onPressed: () => _addToCart(product),
            tooltip: 'Masukkan Keranjang',
            icon: const Icon(Icons.add_shopping_cart),
            iconSize: 26,
            color: AppColors.brown,
            style: IconButton.styleFrom(
              fixedSize: const Size.square(52),
              backgroundColor: MarketplaceColors.summary,
              side: const BorderSide(color: AppColors.brown, width: 1.5),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: PrimaryActionButton(
              label: 'Beli Sekarang',
              expand: true,
              // Teks 15 dan padding 8 supaya tetap muat di layar 360dp.
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 16),
              fontSize: 15,
              onPressed: () => _buy(product),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // Latar krem polos, sama dengan mockup Detail Produk.
      backgroundColor: AppColors.upcyclingSurface,
      appBar: const RebatikHomeAppBar(subtitle: 'Detail Produk'),
      bottomNavigationBar: FutureBuilder<Product>(
        future: _future,
        builder: (context, snapshot) => snapshot.hasData
            ? _buyBar(snapshot.data!)
            : const ReBatikBottomNav(selected: ReBatikTab.marketplace),
      ),
      body: FutureBuilder<Product>(
        future: _future,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return ErrorRetry(
              message: snapshot.error.toString(),
              onRetry: _reload,
            );
          }
          return _ProductDetailBody(product: snapshot.data!, service: _service);
        },
      ),
    );
  }
}

class _ProductDetailBody extends StatelessWidget {
  const _ProductDetailBody({required this.product, required this.service});

  final Product product;
  final MarketplaceService service;

  @override
  Widget build(BuildContext context) {
    final eyebrow = [
      if (product.motif.isNotEmpty) 'Motif ${product.motif}',
      product.categoryDisplay,
    ].where((text) => text.isNotEmpty).join(' · ');
    return ListView(
      padding: const EdgeInsets.only(bottom: 24),
      children: [
        // Cap ditumpuk di atas foto dan garis putus-putus di bawahnya.
        Stack(
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _ProductGallery(urls: product.gallery),
                const SizedBox(height: 10),
                const _DashedDivider(color: AppColors.brandOutline),
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 18, 20, 0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // Ruang kosong di kanan supaya teks tidak tertutup cap.
                      if (eyebrow.isNotEmpty)
                        Padding(
                          padding: const EdgeInsets.only(right: 96),
                          child: Text(
                            eyebrow,
                            style: const TextStyle(
                              fontSize: 18,
                              fontStyle: FontStyle.italic,
                              fontWeight: FontWeight.w500,
                              color: AppColors.brownMuted,
                            ),
                          ),
                        ),
                      const SizedBox(height: 4),
                      Padding(
                        padding: const EdgeInsets.only(right: 96),
                        child: Text(
                          product.name,
                          style: const TextStyle(
                            fontSize: 34,
                            height: 1.1,
                            fontWeight: FontWeight.bold,
                            color: AppColors.navbarInk,
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      Wrap(
                        alignment: WrapAlignment.spaceBetween,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        spacing: 10,
                        runSpacing: 8,
                        children: [
                          Text(
                            formatRupiah(product.price),
                            style: const TextStyle(
                              fontSize: 29,
                              fontWeight: FontWeight.w800,
                              color: AppColors.brownDark,
                            ),
                          ),
                          _StockPill(product: product),
                        ],
                      ),
                      if (product.description.isNotEmpty) ...[
                        const SizedBox(height: 10),
                        _Description(text: product.description),
                      ],
                      const SizedBox(height: 18),
                      _InfoGrid(product: product),
                      const SizedBox(height: 12),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 12,
                        ),
                        decoration: BoxDecoration(
                          color: MarketplaceColors.summary,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: MarketplaceColors.sectionBorder,
                          ),
                        ),
                        child: const Row(
                          children: [
                            Icon(
                              Icons.storefront_outlined,
                              color: AppColors.brown,
                            ),
                            SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                'Ambil di Drop-off Point ReBatik terdekat, '
                                'atau minta dikirim kurir ke alamatmu.',
                                style: TextStyle(
                                  fontSize: 15,
                                  height: 1.35,
                                  color: AppColors.brown,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      _SimilarProducts(product: product, service: service),
                    ],
                  ),
                ),
              ],
            ),
            const Positioned(
              top: _galleryHeight - 44,
              right: 18,
              child: _UpcycledStamp(),
            ),
          ],
        ),
      ],
    );
  }
}

// Foto produk. Bila fotonya lebih dari satu, foto bisa digeser dan posisi
// foto terlihat dari titik di bawah serta penanda "1/3" di pojok.
class _ProductGallery extends StatefulWidget {
  const _ProductGallery({required this.urls});

  final List<String> urls;

  @override
  State<_ProductGallery> createState() => _ProductGalleryState();
}

class _ProductGalleryState extends State<_ProductGallery> {
  static const _scrim = Color(0x992E1A10);

  final _controller = PageController();
  int _page = 0;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final urls = widget.urls;
    if (urls.length < 2) {
      return SizedBox(
        height: _galleryHeight,
        child: ProductImage(url: urls.firstOrNull),
      );
    }
    return SizedBox(
      height: _galleryHeight,
      child: Stack(
        children: [
          // Di web dan desktop foto juga bisa digeser dengan mouse.
          ScrollConfiguration(
            behavior: ScrollConfiguration.of(context)
                .copyWith(dragDevices: PointerDeviceKind.values.toSet()),
            child: PageView.builder(
              controller: _controller,
              itemCount: urls.length,
              onPageChanged: (page) => setState(() => _page = page),
              itemBuilder: (context, i) => ProductImage(url: urls[i]),
            ),
          ),
          Positioned(
            top: 12,
            right: 12,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: _scrim,
                borderRadius: BorderRadius.circular(999),
              ),
              child: Text(
                '${_page + 1}/${urls.length}',
                semanticsLabel: 'Foto ${_page + 1} dari ${urls.length}',
                style: const TextStyle(
                  fontFamily: AppFonts.plusJakartaSans,
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                  color: AppColors.creamLight,
                ),
              ),
            ),
          ),
          Positioned(
            left: 0,
            right: 0,
            bottom: 14,
            child: Center(
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
                decoration: BoxDecoration(
                  color: _scrim,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    for (var i = 0; i < urls.length; i++)
                      AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        width: i == _page ? 18 : 7,
                        height: 7,
                        margin: const EdgeInsets.symmetric(horizontal: 3),
                        decoration: BoxDecoration(
                          color: i == _page
                              ? AppColors.storyGold
                              : AppColors.creamLight.withValues(alpha: 0.6),
                          borderRadius: BorderRadius.circular(999),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// Cap bundar "UPCYCLED • KARYA PENGRAJIN" di pojok kanan bawah foto.
class _UpcycledStamp extends StatelessWidget {
  const _UpcycledStamp();

  @override
  Widget build(BuildContext context) {
    return Semantics(
      image: true,
      label: 'Upcycled, karya pengrajin',
      child: Container(
        width: 88,
        height: 88,
        decoration: const BoxDecoration(
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: Color(0x593A1408),
              blurRadius: 18,
              offset: Offset(0, 8),
            ),
          ],
        ),
        child: const CustomPaint(painter: _StampPainter()),
      ),
    );
  }
}

class _StampPainter extends CustomPainter {
  const _StampPainter();

  static const _label = 'UPCYCLED • KARYA PENGRAJIN • ';

  @override
  void paint(Canvas canvas, Size size) {
    // Digambar pada kotak 88 x 88, lalu diskalakan ke ukuran sebenarnya.
    canvas.scale(size.width / 88);
    const center = Offset(44, 44);
    final gold = Paint()..color = AppColors.storyGold;
    final outline = Paint()
      ..style = PaintingStyle.stroke
      ..color = AppColors.brandOutline;

    canvas.drawCircle(center, 44, Paint()..color = AppColors.storyMahogany);
    canvas.drawCircle(center, 40.5, outline..strokeWidth = 1.5);

    // Lingkaran dalam putus-putus.
    const inner = 23.0;
    final dashes = (2 * math.pi * inner / 5).floor();
    final step = 2 * math.pi / dashes;
    outline.strokeWidth = 1.2;
    for (var i = 0; i < dashes; i++) {
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: inner),
        i * step,
        step / 2,
        false,
        outline,
      );
    }

    _paintRingText(canvas, center);

    // Bunga delapan kelopak di tengah (koordinat asli 120 x 120).
    canvas.save();
    canvas.translate(29.6, 29.6);
    canvas.scale(0.24);
    final petal = Path()
      ..fillType = PathFillType.evenOdd
      ..addOval(
        Rect.fromCenter(center: const Offset(60, 26), width: 26, height: 48),
      )
      ..addOval(
        Rect.fromCenter(center: const Offset(60, 28), width: 12, height: 30),
      );
    for (var i = 0; i < 8; i++) {
      canvas.save();
      canvas.translate(60, 60);
      canvas.rotate(i * math.pi / 4);
      canvas.translate(-60, -60);
      canvas.drawPath(petal, gold);
      canvas.restore();
    }
    canvas.drawPath(
      Path()
        ..fillType = PathFillType.evenOdd
        ..addOval(Rect.fromCircle(center: const Offset(60, 60), radius: 10))
        ..addOval(Rect.fromCircle(center: const Offset(60, 60), radius: 5)),
      gold,
    );
    canvas.restore();
  }

  // Tulisan melingkar: mulai dari kiri, searah jarum jam lewat atas.
  void _paintRingText(Canvas canvas, Offset center) {
    const radius = 30.0;
    const style = TextStyle(
      fontFamily: AppFonts.plusJakartaSans,
      fontSize: 8,
      fontWeight: FontWeight.w800,
      color: AppColors.storyGold,
    );
    final glyphs = [
      for (final char in _label.split(''))
        TextPainter(
          text: TextSpan(text: char, style: style),
          textDirection: TextDirection.ltr,
        )..layout(),
    ];
    final textWidth = glyphs.fold<double>(0, (sum, g) => sum + g.width);
    final gap = (2 * math.pi * radius - textWidth) / glyphs.length;
    var distance = 0.0;
    for (final glyph in glyphs) {
      final angle = math.pi + (distance + glyph.width / 2) / radius;
      final baseline = glyph.computeDistanceToActualBaseline(
        TextBaseline.alphabetic,
      );
      canvas.save();
      canvas.translate(
        center.dx + radius * math.cos(angle),
        center.dy + radius * math.sin(angle),
      );
      canvas.rotate(angle + math.pi / 2);
      glyph.paint(canvas, Offset(-glyph.width / 2, -baseline));
      canvas.restore();
      distance += glyph.width + gap;
      glyph.dispose();
    }
  }

  @override
  bool shouldRepaint(_StampPainter oldDelegate) => false;
}

// Garis putus-putus selebar layar.
class _DashedDivider extends StatelessWidget {
  const _DashedDivider({required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 1.5,
      child: CustomPaint(painter: _DashPainter(color)),
    );
  }
}

class _DashPainter extends CustomPainter {
  const _DashPainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    const dash = 5.0;
    const gap = 4.0;
    final paint = Paint()
      ..color = color
      ..strokeWidth = size.height;
    final y = size.height / 2;
    for (var x = 0.0; x < size.width; x += dash + gap) {
      canvas.drawLine(
        Offset(x, y),
        Offset(math.min(x + dash, size.width), y),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(_DashPainter oldDelegate) => oldDelegate.color != color;
}

// Deskripsi produk yang bisa disembunyikan atau ditampilkan lagi.
class _Description extends StatefulWidget {
  const _Description({required this.text});

  final String text;

  @override
  State<_Description> createState() => _DescriptionState();
}

class _DescriptionState extends State<_Description> {
  bool _expanded = true;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          button: true,
          expanded: _expanded,
          child: InkWell(
            onTap: () => setState(() => _expanded = !_expanded),
            borderRadius: BorderRadius.circular(10),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Row(
                children: [
                  const Expanded(
                    child: Text(
                      'Deskripsi',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: AppColors.navbarInk,
                      ),
                    ),
                  ),
                  Text(
                    _expanded ? 'Sembunyikan' : 'Tampilkan',
                    style: const TextStyle(
                      fontFamily: AppFonts.plusJakartaSans,
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: AppColors.brown,
                    ),
                  ),
                  const SizedBox(width: 2),
                  AnimatedRotation(
                    turns: _expanded ? 0.5 : 0,
                    duration: const Duration(milliseconds: 200),
                    child: const Icon(
                      Icons.expand_more,
                      color: AppColors.brown,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        AnimatedSize(
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOut,
          alignment: Alignment.topCenter,
          child: _expanded
              ? Text(
                  widget.text,
                  style: const TextStyle(
                    fontSize: 17,
                    height: 1.5,
                    color: AppColors.brown,
                  ),
                )
              : const SizedBox(width: double.infinity),
        ),
      ],
    );
  }
}

class _StockPill extends StatelessWidget {
  const _StockPill({required this.product});

  final Product product;

  @override
  Widget build(BuildContext context) {
    final inStock = product.isInStock;
    final color = inStock
        ? AppColors.statusCompletedText
        : AppColors.statusCancelledText;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
      decoration: BoxDecoration(
        color: inStock ? AppColors.statusCompleted : AppColors.statusCancelled,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            inStock ? Icons.check_circle_outline : Icons.block,
            size: 16,
            color: color,
          ),
          const SizedBox(width: 5),
          Flexible(
            child: Text(
              inStock ? 'Stok tersedia · ${product.stock} buah' : 'Stok Habis',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// Tabel 2 x 2: sumber kain, pengrajin, kategori, penerimaan.
class _InfoGrid extends StatelessWidget {
  const _InfoGrid({required this.product});

  final Product product;

  @override
  Widget build(BuildContext context) {
    const line = BorderSide(color: AppColors.border);
    Widget row(Widget left, Widget right) => IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: DecoratedBox(
              decoration: const BoxDecoration(border: Border(right: line)),
              child: left,
            ),
          ),
          Expanded(child: right),
        ],
      ),
    );
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: AppColors.upcyclingPanel,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.upcyclingCardBorder),
      ),
      child: Column(
        children: [
          row(
            _InfoCell(
              icon: Icons.texture,
              label: 'Sumber kain',
              value: product.materialSource,
            ),
            _InfoCell(
              icon: Icons.person_outline,
              label: 'Pengrajin',
              value: product.artisanOrigin,
            ),
          ),
          const Divider(height: 1, thickness: 1, color: AppColors.border),
          row(
            _InfoCell(
              icon: Icons.category_outlined,
              label: 'Kategori',
              value: product.categoryDisplay,
            ),
            const _InfoCell(
              icon: Icons.local_shipping_outlined,
              label: 'Penerimaan',
              value: 'Drop-off / Kurir',
            ),
          ),
        ],
      ),
    );
  }
}

class _InfoCell extends StatelessWidget {
  const _InfoCell({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(14, 10, 14, 11),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 15, color: AppColors.brownMuted),
              const SizedBox(width: 6),
              Flexible(
                child: Text(
                  label,
                  style: const TextStyle(
                    fontSize: 14,
                    color: AppColors.brownMuted,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 3),
          Text(
            value.isEmpty ? '-' : value,
            style: const TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.bold,
              color: AppColors.navbarInk,
            ),
          ),
        ],
      ),
    );
  }
}

// "Karya Serupa": maksimal tiga produk lain dari kategori yang sama.
class _SimilarProducts extends StatefulWidget {
  const _SimilarProducts({required this.product, required this.service});

  final Product product;
  final MarketplaceService service;

  @override
  State<_SimilarProducts> createState() => _SimilarProductsState();
}

class _SimilarProductsState extends State<_SimilarProducts> {
  late final Future<List<Product>> _future = widget.service.fetchProducts(
    category: widget.product.category,
  );

  void _openCategory() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ProductListPage(
          showDrawer: false,
          initialCategory: widget.product.category,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<Product>>(
      future: _future,
      builder: (context, snapshot) {
        final items = (snapshot.data ?? const <Product>[])
            .where((item) => item.id != widget.product.id)
            .take(3)
            .toList();
        if (items.isEmpty) return const SizedBox.shrink();
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SizedBox(height: 22),
            const _DashedDivider(color: MarketplaceColors.sectionBorder),
            const SizedBox(height: 18),
            const Text(
              'Karya Serupa',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: AppColors.navbarInk,
              ),
            ),
            for (final item in items) ...[
              const SizedBox(height: 12),
              _SimilarTile(product: item),
            ],
            if (widget.product.categoryDisplay.isNotEmpty) ...[
              const SizedBox(height: 12),
              OutlinePillButton(
                label: 'Lihat semua karya ${widget.product.categoryDisplay}',
                onPressed: _openCategory,
              ),
            ],
          ],
        );
      },
    );
  }
}

class _SimilarTile extends StatelessWidget {
  const _SimilarTile({required this.product});

  final Product product;

  @override
  Widget build(BuildContext context) {
    final eyebrow = [
      product.motif,
      product.categoryDisplay,
    ].where((text) => text.isNotEmpty).join(' · ');
    return Material(
      color: AppColors.upcyclingPanel,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: AppColors.upcyclingCardBorder),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => ProductDetailPage(productId: product.id),
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(10),
          child: Row(
            children: [
              ProductThumb(url: product.imageUrl, size: 72),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (eyebrow.isNotEmpty)
                      Text(
                        eyebrow,
                        style: const TextStyle(
                          fontSize: 15,
                          fontStyle: FontStyle.italic,
                          fontWeight: FontWeight.w500,
                          color: AppColors.brownMuted,
                        ),
                      ),
                    Text(
                      product.name,
                      style: const TextStyle(
                        fontSize: 19,
                        height: 1.15,
                        fontWeight: FontWeight.bold,
                        color: AppColors.navbarInk,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      formatRupiah(product.price),
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                        color: AppColors.brownDark,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right, color: AppColors.brownMuted),
            ],
          ),
        ),
      ),
    );
  }
}
