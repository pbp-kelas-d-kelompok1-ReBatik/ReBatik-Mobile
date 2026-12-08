import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../widgets/left_drawer.dart' show DrawerCounters;
import '../../auth/services/auth_service.dart';
import '../models/cart_item.dart';
import '../models/product.dart';
import 'marketplace_service.dart';

// Keranjang Marketplace. Backend belum punya keranjang, jadi isinya disimpan
// di perangkat, terpisah per akun. Polanya sama dengan NotificationStore:
// [items] untuk tampilan dan badge DrawerCounters.cart.
class CartStore {
  CartStore._();

  static final ValueNotifier<List<CartItem>> items =
      ValueNotifier<List<CartItem>>(const []);

  // Username pemilik isi [items]; null berarti tamu.
  static String? _owner;
  static Future<void> _ready = Future.value();

  static String _keyFor(String username) => 'marketplace.cart.$username';

  // Muat keranjang akun yang sedang masuk. Aman dipanggil berkali-kali:
  // hanya membaca ulang bila akunnya berganti.
  static Future<void> ensureLoaded() {
    final username = AuthSession.current?.username;
    if (username != _owner) {
      _owner = username;
      _ready = _load(username);
    }
    return _ready;
  }

  // Tambah karya. Bila sudah ada, jumlahnya digabung dan karya pindah ke
  // atas. Mengembalikan jumlah yang benar-benar masuk (0 = sudah maksimal).
  static Future<int> add(Product product, {int quantity = 1}) async {
    await ensureLoaded();
    if (_owner == null || !product.isInStock) return 0;
    final list = [...items.value];
    final index = list.indexWhere((item) => item.productId == product.id);
    final before = index < 0 ? 0 : list.removeAt(index).quantity;
    final added = CartItem.fromProduct(product, quantity: before + quantity);
    list.insert(0, added);
    await _commit(list);
    return (added.quantity - before).clamp(0, quantity);
  }

  static Future<void> setQuantity(int productId, int quantity) =>
      _update(productId, (item) => item.copyWith(quantity: quantity));

  static Future<void> toggle(int productId) =>
      _update(productId, (item) => item.copyWith(selected: !item.selected));

  // Pilih atau lepas semua karya yang bisa dibeli.
  static Future<void> selectAll(bool selected) async {
    await ensureLoaded();
    await _commit([
      for (final item in items.value)
        item.available ? item.copyWith(selected: selected) : item,
    ]);
  }

  static Future<void> remove(Iterable<int> productIds) async {
    await ensureLoaded();
    final ids = productIds.toSet();
    await _commit([
      for (final item in items.value)
        if (!ids.contains(item.productId)) item,
    ]);
  }

  // Kembalikan karya yang baru dihapus (tombol "Batal") ke posisinya.
  static Future<void> restore(CartItem item, int index) async {
    await ensureLoaded();
    final list = [...items.value];
    if (list.any((other) => other.productId == item.productId)) return;
    list.insert(index.clamp(0, list.length), item);
    await _commit(list);
  }

  // Perbarui harga dan stok dari katalog. Error dari server diteruskan ke
  // pemanggil supaya bisa ditampilkan.
  static Future<void> refresh(MarketplaceService service) async {
    await ensureLoaded();
    final owner = _owner;
    if (owner == null || items.value.isEmpty) return;
    final products = await service.fetchProducts();
    if (owner != _owner) return;
    final byId = {for (final product in products) product.id: product};
    await _commit([
      for (final item in items.value) item.refreshedFrom(byId[item.productId]),
    ]);
  }

  @visibleForTesting
  static void resetForTest() {
    _owner = null;
    _ready = Future.value();
    _publish(const []);
  }

  static Future<void> _update(
    int productId,
    CartItem Function(CartItem item) change,
  ) async {
    await ensureLoaded();
    await _commit([
      for (final item in items.value)
        item.productId == productId ? change(item) : item,
    ]);
  }

  static Future<void> _load(String? username) async {
    if (username == null) {
      _publish(const []);
      return;
    }
    final list = await _read(username);
    if (_owner == username) _publish(list);
  }

  static Future<List<CartItem>> _read(String username) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_keyFor(username));
      if (raw == null) return const [];
      return [
        for (final item in jsonDecode(raw) as List)
          CartItem.fromJson(item as Map<String, dynamic>),
      ];
    } catch (_) {
      // Data rusak atau format lama: mulai dari keranjang kosong.
      return const [];
    }
  }

  static Future<void> _commit(List<CartItem> list) async {
    final owner = _owner;
    if (owner == null) return;
    _publish(list);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _keyFor(owner),
      jsonEncode([for (final item in list) item.toJson()]),
    );
  }

  static void _publish(List<CartItem> list) {
    items.value = List.unmodifiable(list);
    DrawerCounters.cart.value = list.length;
  }
}