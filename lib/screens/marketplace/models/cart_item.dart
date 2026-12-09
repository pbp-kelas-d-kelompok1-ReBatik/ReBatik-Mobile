import 'dart:math' as math;

import 'order.dart';
import 'product.dart';

// Satu karya di keranjang. Data produknya disalin supaya Keranjang langsung
// tampil saat dibuka; harga dan stok diperbarui lewat [refreshedFrom].
class CartItem {
  // Batas jumlah per pesanan, sama dengan MAX_ORDER_QUANTITY di backend.
  static const maxPerOrder = 10;

  final int productId;
  final String name;
  final String motif;
  final String categoryDisplay;
  final String? imageUrl;
  final int price;

  // Harga saat karya dimasukkan ke keranjang, untuk catatan "Harga berubah".
  final int addedPrice;
  final int stock;
  final int quantity;
  final bool selected;

  // false bila produk sudah tidak ada di katalog (dihapus admin).
  final bool inCatalog;

  // true bila jumlahnya baru saja dikurangi karena stok tinggal sedikit.
  // Hanya untuk tampilan, tidak ikut disimpan.
  final bool quantityAdjusted;

  const CartItem({
    required this.productId,
    required this.name,
    required this.motif,
    required this.categoryDisplay,
    required this.imageUrl,
    required this.price,
    required this.addedPrice,
    required this.stock,
    required this.quantity,
    this.selected = true,
    this.inCatalog = true,
    this.quantityAdjusted = false,
  });

  factory CartItem.fromProduct(Product product, {int quantity = 1}) => CartItem(
    productId: product.id,
    name: product.name,
    motif: product.motif,
    categoryDisplay: product.categoryDisplay,
    imageUrl: product.imageUrl,
    price: product.price,
    addedPrice: product.price,
    stock: product.stock,
    quantity: quantity.clamp(1, _limit(product.stock)),
  );

  factory CartItem.fromJson(Map<String, dynamic> json) => CartItem(
    productId: json['product_id'] as int,
    name: json['name'] as String,
    motif: json['motif'] as String? ?? '',
    categoryDisplay: json['category_display'] as String? ?? '',
    imageUrl: json['image_url'] as String?,
    price: json['price'] as int,
    addedPrice: json['added_price'] as int? ?? json['price'] as int,
    stock: json['stock'] as int? ?? 0,
    quantity: json['quantity'] as int? ?? 1,
    selected: json['selected'] as bool? ?? true,
    inCatalog: json['in_catalog'] as bool? ?? true,
  );

  Map<String, dynamic> toJson() => {
    'product_id': productId,
    'name': name,
    'motif': motif,
    'category_display': categoryDisplay,
    'image_url': imageUrl,
    'price': price,
    'added_price': addedPrice,
    'stock': stock,
    'quantity': quantity,
    'selected': selected,
    'in_catalog': inCatalog,
  };

  // Maksimal 10 per pesanan dan tidak melebihi stok.
  static int _limit(int stock) => math.max(1, math.min(maxPerOrder, stock));

  int get maxQuantity => _limit(stock);

  // Bisa dibeli: masih ada di katalog dan stoknya tersedia.
  bool get available => inCatalog && stock > 0;

  int get subtotal => price * quantity;

  bool get priceChanged => price != addedPrice;

  // Contoh: "Gajah · Pakaian".
  String get eyebrow =>
      [motif, categoryDisplay].where((text) => text.isNotEmpty).join(' · ');

  // Perubahan dari pengguna. Jumlah selalu dijaga di 1..maxQuantity.
  CartItem copyWith({int? quantity, bool? selected}) => CartItem(
    productId: productId,
    name: name,
    motif: motif,
    categoryDisplay: categoryDisplay,
    imageUrl: imageUrl,
    price: price,
    addedPrice: addedPrice,
    stock: stock,
    quantity: (quantity ?? this.quantity).clamp(1, maxQuantity),
    selected: selected ?? this.selected,
    inCatalog: inCatalog,
    quantityAdjusted: quantity == null && quantityAdjusted,
  );

  // Data terbaru dari katalog. [product] null berarti produk sudah tidak ada.
  // Karya yang tidak bisa dibeli otomatis tidak terpilih.
  CartItem refreshedFrom(Product? product) {
    if (product == null) {
      return CartItem(
        productId: productId,
        name: name,
        motif: motif,
        categoryDisplay: categoryDisplay,
        imageUrl: imageUrl,
        price: price,
        addedPrice: addedPrice,
        stock: stock,
        quantity: quantity,
        selected: false,
        inCatalog: false,
      );
    }
    final limit = _limit(product.stock);
    final inStock = product.stock > 0;
    return CartItem(
      productId: productId,
      name: product.name,
      motif: product.motif,
      categoryDisplay: product.categoryDisplay,
      imageUrl: product.imageUrl,
      price: product.price,
      addedPrice: addedPrice,
      stock: product.stock,
      quantity: math.min(quantity, limit),
      selected: selected && inStock,
      quantityAdjusted: inStock && quantity > limit,
    );
  }
}

// Hasil checkout dari keranjang: satu pesanan per karya yang berhasil, dan
// karya yang gagal dipesan (tetap tinggal di keranjang).
class CartCheckoutResult {
  const CartCheckoutResult({required this.orders, required this.failures});

  final List<MarketplaceOrder> orders;
  final List<CartCheckoutFailure> failures;
}

class CartCheckoutFailure {
  const CartCheckoutFailure({required this.item, required this.message});

  final CartItem item;
  final String message;
}