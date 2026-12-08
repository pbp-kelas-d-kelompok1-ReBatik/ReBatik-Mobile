import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:rebatik_mobile/core/theme/app_theme.dart';
import 'package:rebatik_mobile/screens/auth/services/auth_service.dart';
import 'package:rebatik_mobile/screens/marketplace/models/cart_item.dart';
import 'package:rebatik_mobile/screens/marketplace/models/product.dart';
import 'package:rebatik_mobile/screens/marketplace/screens/cart_page.dart';
import 'package:rebatik_mobile/screens/marketplace/screens/product_detail_page.dart';
import 'package:rebatik_mobile/screens/marketplace/services/cart_store.dart';
import 'package:rebatik_mobile/screens/marketplace/services/marketplace_service.dart';
import 'package:rebatik_mobile/widgets/left_drawer.dart';
import 'package:shared_preferences/shared_preferences.dart';

Map<String, dynamic> _product({
  int id = 1,
  String name = 'Celana batik',
  int price = 175000,
  int stock = 5,
}) => {
  'id': id,
  'name': name,
  'motif': 'Gajah',
  'category': 'PAKAIAN',
  'category_display': 'Pakaian',
  'price': price,
  'stock': stock,
  'is_in_stock': stock > 0,
};

final _celana = _product();
final _kemeja = _product(id: 2, name: 'Kemeja batik', price: 200000);

Map<String, dynamic> _order(int productId, String name) => {
  'id': 'order-$productId',
  'reference_code': 'MP-000$productId',
  'product': productId,
  'product_name': name,
  'product_image_url': '',
  'unit_price': 200000,
  'quantity': 2,
  'subtotal_price': 400000,
  'discount_amount': 25000,
  'total_price': 375000,
  'voucher_code': 'RBT-HEMAT25',
  'delivery_method': 'COURIER',
  'delivery_method_display': 'Dikirim Kurir',
  'dropoff_point': null,
  'address': 'Jl. Melati No. 5, Depok',
  'whatsapp': '+6281234567890',
  'notes': '',
  'status': 'PENDING',
  'status_display': 'Menunggu Konfirmasi',
  'can_cancel': true,
  'status_history': const [],
  'created_at': '2026-12-08T09:00:00Z',
};

// Isi keranjang tersimpan untuk akun "rani".
void _seedCart(List<CartItem> items) {
  SharedPreferences.setMockInitialValues({
    'marketplace.cart.rani': jsonEncode([
      for (final item in items) item.toJson(),
    ]),
  });
}

CartItem _item(Map<String, dynamic> json, {int quantity = 1, bool? selected}) {
  final item = CartItem.fromProduct(Product.fromJson(json), quantity: quantity);
  return selected == null ? item : item.copyWith(selected: selected);
}

Future<void> _pump(WidgetTester tester, Widget page) async {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = const Size(390, 844);
  addTearDown(tester.view.resetDevicePixelRatio);
  addTearDown(tester.view.resetPhysicalSize);
  await tester.pumpWidget(MaterialApp(theme: AppTheme.light, home: page));
  await tester.pumpAndSettle();
}

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    AuthSession.clear();
    CartStore.resetForTest();
  });

  test('CartItem dibaca lagi dari JSON yang disimpan', () {
    final item = _item(_product(stock: 3), quantity: 5);
    expect(item.quantity, 3, reason: 'jumlah dibatasi stok');
    expect(item.eyebrow, 'Gajah · Pakaian');

    final copy = CartItem.fromJson(
      jsonDecode(jsonEncode(item.copyWith(selected: false).toJson()))
          as Map<String, dynamic>,
    );
    expect(copy.productId, 1);
    expect(copy.name, 'Celana batik');
    expect(copy.price, 175000);
    expect(copy.addedPrice, 175000);
    expect(copy.quantity, 3);
    expect(copy.selected, isFalse);
    expect(copy.available, isTrue);
    expect(copy.subtotal, 525000);
  });

  test('CartStore menggabung karya yang sama sampai batas stok', () async {
    AuthSession.current = const AuthUser(username: 'rani');
    final celana = Product.fromJson(_product(stock: 3));

    expect(await CartStore.add(celana, quantity: 2), 2);
    expect(await CartStore.add(celana, quantity: 2), 1);
    expect(await CartStore.add(celana), 0, reason: 'sudah maksimal');
    expect(CartStore.items.value.single.quantity, 3);

    await CartStore.add(Product.fromJson(_kemeja));
    expect(CartStore.items.value.map((item) => item.productId), [2, 1]);
    expect(DrawerCounters.cart.value, 2);
  });

  test('Keranjang terpisah per akun dan tamu tidak bisa menambah', () async {
    AuthSession.current = const AuthUser(username: 'rani');
    await CartStore.add(Product.fromJson(_celana));
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getString('marketplace.cart.rani'), contains('Celana batik'));

    AuthSession.current = const AuthUser(username: 'budi');
    await CartStore.ensureLoaded();
    expect(CartStore.items.value, isEmpty);
    expect(DrawerCounters.cart.value, 0);

    AuthSession.current = const AuthUser(username: 'rani');
    await CartStore.ensureLoaded();
    expect(CartStore.items.value.single.name, 'Celana batik');
    expect(DrawerCounters.cart.value, 1);

    AuthSession.clear();
    expect(await CartStore.add(Product.fromJson(_celana)), 0);
    expect(CartStore.items.value, isEmpty);
  });

  test('refresh memperbarui harga dan stok dari katalog', () async {
    _seedCart([
      _item(_product(stock: 10), quantity: 5),
      _item(_kemeja),
      _item(_product(id: 3, name: 'Tote bag')),
    ]);
    AuthSession.current = const AuthUser(username: 'rani');

    await http.runWithClient(
      () => CartStore.refresh(MarketplaceService()),
      () => MockClient((request) async {
        expect(request.url.path, '/api/v1/marketplace/products/');
        return http.Response(
          jsonEncode([
            _product(price: 150000, stock: 2),
            {..._kemeja, 'stock': 0, 'is_in_stock': false},
          ]),
          200,
        );
      }),
    );

    final [celana, kemeja, tote] = CartStore.items.value;
    expect(celana.price, 150000);
    expect(celana.priceChanged, isTrue);
    expect(celana.quantity, 2);
    expect(celana.quantityAdjusted, isTrue);
    expect(kemeja.available, isFalse);
    expect(kemeja.selected, isFalse);
    expect(tote.inCatalog, isFalse);
    expect(tote.available, isFalse);
  });

  testWidgets('Keranjang: pilih semua mengubah total, hapus bisa dibatalkan', (
    tester,
  ) {
    _seedCart([_item(_celana), _item(_kemeja, selected: false)]);
    AuthSession.current = const AuthUser(username: 'rani');
    return http.runWithClient(
      () async {
        await _pump(tester, const CartPage());

        expect(find.text('Checkout (1)'), findsOneWidget);
        expect(find.text('Total (1 karya)'), findsOneWidget);

        await tester.tap(find.text('Semua'));
        await tester.pumpAndSettle();
        expect(find.text('Checkout (2)'), findsOneWidget);
        expect(find.text('Rp375.000'), findsOneWidget);

        await tester.tap(find.byTooltip('Hapus Celana batik dari keranjang'));
        await tester.pumpAndSettle();
        expect(
          find.text('Celana batik dihapus dari keranjang'),
          findsOneWidget,
        );
        expect(CartStore.items.value.single.name, 'Kemeja batik');
        expect(find.text('Checkout (1)'), findsOneWidget);

        await tester.tap(find.text('Batal'));
        await tester.pumpAndSettle();
        expect(CartStore.items.value.map((item) => item.productId), [1, 2]);
        expect(find.text('Checkout (2)'), findsOneWidget);
      },
      () => MockClient(
        (request) async => http.Response(jsonEncode([_celana, _kemeja]), 200),
      ),
    );
  });

  testWidgets('Keranjang kosong mengajak ke katalog', (tester) async {
    AuthSession.current = const AuthUser(username: 'rani');
    await _pump(tester, const CartPage());

    expect(find.text('Keranjangmu masih kosong'), findsOneWidget);
    expect(find.text('Jelajahi Katalog'), findsOneWidget);
  });

  testWidgets(
    'Checkout keranjang: voucher di karya terbesar, yang gagal tetap tinggal',
    (tester) {
      _seedCart([_item(_celana), _item(_kemeja, quantity: 2)]);
      AuthSession.current = const AuthUser(username: 'rani');
      final posts = <Map<String, dynamic>>[];
      return http.runWithClient(
        () async {
          await _pump(tester, const CartPage());
          await tester.tap(find.text('Checkout (2)'));
          await tester.pumpAndSettle();
          expect(find.text('Buat 2 Pesanan'), findsOneWidget);

          await tester.ensureVisible(find.text('Dikirim Kurir'));
          await tester.tap(find.text('Dikirim Kurir'));
          await tester.pumpAndSettle();
          Future<void> fill(String hint, String text) async {
            final field = find.widgetWithText(TextFormField, hint);
            await tester.ensureVisible(field);
            await tester.enterText(field, text);
          }

          await fill(
            'Nama jalan, nomor rumah, kecamatan, kota',
            'Jl. Melati No. 5, Depok',
          );
          await fill('+62 812 3456 7890', '+6281234567890');
          await fill('Kode voucher (opsional)', 'RBT-HEMAT25');
          await tester.pumpAndSettle();
          expect(
            find.textContaining(
              'Voucher dipakai untuk karya dengan subtotal terbesar.',
            ),
            findsOneWidget,
          );

          await tester.tap(find.text('Buat 2 Pesanan'));
          await tester.pumpAndSettle();

          expect(posts.map((body) => body['product']), [2, 1]);
          expect(posts.map((body) => body['voucher_code']), [
            'RBT-HEMAT25',
            '',
          ]);
          expect(find.text('1 pesanan berhasil dibuat!'), findsOneWidget);
          expect(find.text('1 karya gagal dipesan.'), findsOneWidget);
          expect(
            find.text('Celana batik: Stok tidak mencukupi.'),
            findsOneWidget,
          );
          expect(CartStore.items.value.single.productId, 1);
        },
        () => MockClient((request) async {
          final path = request.url.path;
          if (path.endsWith('/vouchers/')) {
            return http.Response(
              jsonEncode([
                {'voucher_code': 'RBT-HEMAT25', 'discount_value': 25000},
              ]),
              200,
            );
          }
          if (request.method == 'POST') {
            final body = jsonDecode(request.body) as Map<String, dynamic>;
            posts.add(body);
            return body['product'] == 2
                ? http.Response(jsonEncode(_order(2, 'Kemeja batik')), 201)
                : http.Response(
                    jsonEncode({
                      'product': ['Stok tidak mencukupi.'],
                    }),
                    400,
                  );
          }
          return http.Response(jsonEncode([_celana, _kemeja]), 200);
        }),
      );
    },
  );

  testWidgets('Detail Produk: karya masuk keranjang lewat tombol keranjang', (
    tester,
  ) {
    AuthSession.current = const AuthUser(username: 'rani');
    return http.runWithClient(
      () async {
        await _pump(tester, const ProductDetailPage(productId: 1));

        await tester.tap(find.byTooltip('Masukkan Keranjang'));
        await tester.pumpAndSettle();
        expect(find.text('Ditambahkan ke keranjang'), findsOneWidget);
        expect(DrawerCounters.cart.value, 1);

        await tester.tap(find.byTooltip('Masukkan Keranjang'));
        await tester.pumpAndSettle();
        expect(find.text('Jumlah di keranjang ditambah'), findsOneWidget);
        expect(CartStore.items.value.single.quantity, 2);
      },
      () => MockClient((request) async {
        final body = request.url.path.endsWith('/products/1/')
            ? _celana
            : [_celana];
        return http.Response(jsonEncode(body), 200);
      }),
    );
  });

  testWidgets('Tamu diminta masuk saat menekan tombol keranjang', (tester) {
    return http.runWithClient(
      () async {
        await _pump(tester, const ProductDetailPage(productId: 1));

        await tester.tap(find.byTooltip('Masukkan Keranjang'));
        await tester.pump();
        expect(
          find.text('Masuk dulu untuk menyimpan karya ke keranjang.'),
          findsOneWidget,
        );
        expect(CartStore.items.value, isEmpty);
      },
      () => MockClient((request) async {
        final body = request.url.path.endsWith('/products/1/')
            ? _celana
            : [_celana];
        return http.Response(jsonEncode(body), 200);
      }),
    );
  });
}
