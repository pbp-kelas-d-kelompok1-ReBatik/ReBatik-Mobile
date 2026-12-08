import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:rebatik_mobile/core/theme/app_theme.dart';
import 'package:rebatik_mobile/screens/auth/services/auth_service.dart';
import 'package:rebatik_mobile/screens/marketplace/models/order.dart';
import 'package:rebatik_mobile/screens/marketplace/models/product.dart';
import 'package:rebatik_mobile/screens/marketplace/screens/checkout_page.dart';
import 'package:rebatik_mobile/screens/marketplace/screens/marketplace_orders_page.dart';
import 'package:rebatik_mobile/screens/marketplace/screens/product_detail_page.dart';
import 'package:shared_preferences/shared_preferences.dart';

Map<String, dynamic> _product({int stock = 5}) => {
  'id': 1,
  'name': 'Celana batik',
  'motif': 'Gajah',
  'category': 'PAKAIAN',
  'category_display': 'Pakaian',
  'price': 175000,
  'stock': stock,
  'is_in_stock': stock > 0,
};

Map<String, dynamic> _order(String id, String status) => {
  'id': id,
  'reference_code': 'MP-${id.toUpperCase()}',
  'product': 1,
  'product_name': 'Celana batik',
  'product_image_url': '',
  'unit_price': 175000,
  'quantity': 1,
  'subtotal_price': 175000,
  'discount_amount': 25000,
  'total_price': 150000,
  'voucher_code': 'RBT-HEMAT25',
  'delivery_method': 'DROP_OFF',
  'delivery_method_display': 'Ambil di Drop-off Point',
  'dropoff_point': {
    'id': 3,
    'name': 'Drop-off Cempaka Putih',
    'address': 'Jl. Cempaka Putih Tengah No. 18',
    'city': 'Jakarta Pusat',
  },
  'address': '',
  'whatsapp': '+6282212345678',
  'notes': '',
  'status': status,
  'status_display': status == 'PENDING' ? 'Menunggu Konfirmasi' : 'Dibatalkan',
  'can_cancel': status == 'PENDING',
  'status_history': [
    {
      'to_status': status,
      'to_status_display': 'Menunggu Konfirmasi',
      'changed_at': '2026-12-06T12:21:00Z',
    },
  ],
  'created_at': '2026-12-06T12:21:00Z',
};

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
  });

  test('MarketplaceOrder dibaca dari JSON API', () {
    final order = MarketplaceOrder.fromJson(_order('721b8e33', 'PENDING'));

    expect(order.referenceCode, 'MP-721B8E33');
    expect(order.totalPrice, 150000);
    expect(order.voucherCode, 'RBT-HEMAT25');
    expect(order.isDropOff, isTrue);
    expect(order.dropoffPoint?.city, 'Jakarta Pusat');
    expect(order.canCancel, isTrue);
    expect(order.isOngoing, isTrue);
    expect(order.statusHistory.single.toStatus, OrderStatus.pending);
  });

  test('Product.gallery memakai image_urls bila ada', () {
    expect(Product.fromJson(_product()).gallery, isEmpty);
    expect(Product.fromJson({..._product(), 'image_url': 'a.jpg'}).gallery, [
      'a.jpg',
    ]);
    expect(
      Product.fromJson({
        ..._product(),
        'image_url': 'a.jpg',
        'image_urls': ['a.jpg', ' ', 'b.jpg'],
      }).gallery,
      ['a.jpg', 'b.jpg'],
    );
  });

  testWidgets(
    'Detail Produk: foto bisa digeser, deskripsi bisa disembunyikan',
    (tester) {
      const description = 'Dijahit ulang dari sarung bekas.';
      return http.runWithClient(
        () async {
          await _pump(tester, const ProductDetailPage(productId: 1));

          expect(find.text('1/2'), findsOneWidget);
          await tester.drag(find.byType(PageView), const Offset(-300, 0));
          await tester.pumpAndSettle();
          expect(find.text('2/2'), findsOneWidget);

          expect(find.text(description), findsOneWidget);
          await tester.tap(find.text('Sembunyikan'));
          await tester.pumpAndSettle();
          expect(find.text(description), findsNothing);

          await tester.tap(find.text('Tampilkan'));
          await tester.pumpAndSettle();
          expect(find.text(description), findsOneWidget);
        },
        () => MockClient((request) async {
          final Object body = request.url.path.endsWith('/products/1/')
              ? {
                  ..._product(),
                  'description': description,
                  'image_urls': [
                    'https://rebatik.test/a.jpg',
                    'https://rebatik.test/b.jpg',
                  ],
                }
              : const <Object>[];
          return http.Response(jsonEncode(body), 200);
        }),
      );
    },
  );

  testWidgets('Checkout memeriksa isian sebelum mengirim pesanan', (tester) {
    return http.runWithClient(
      () async {
        await _pump(
          tester,
          CheckoutPage(product: Product.fromJson(_product())),
        );

        await tester.tap(find.text('Buat Pesanan'));
        await tester.pumpAndSettle();
        expect(
          find.text('Pilih lokasi Drop-off Point pengambilan produk.'),
          findsOneWidget,
        );
        expect(find.text('Masukkan nomor WhatsApp.'), findsOneWidget);

        await tester.enterText(find.byType(TextFormField).first, '12345');
        await tester.tap(find.text('Buat Pesanan'));
        await tester.pumpAndSettle();
        expect(
          find.text(
            'Masukkan nomor HP Indonesia yang valid, misalnya +6281234567890.',
          ),
          findsOneWidget,
        );

        await tester.ensureVisible(find.text('Dikirim Kurir'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Dikirim Kurir'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Buat Pesanan'));
        await tester.pumpAndSettle();
        expect(find.text('Masukkan alamat pengiriman produk.'), findsOneWidget);
      },
      () => MockClient((request) async {
        // Hanya daftar voucher yang boleh diminta; form tidak valid = tanpa POST.
        expect(request.method, 'GET');
        expect(request.url.path, '/api/v1/marketplace/vouchers/');
        return http.Response('[]', 200);
      }),
    );
  });

  testWidgets('Tamu diminta masuk saat menekan Beli Sekarang', (tester) {
    return http.runWithClient(
      () async {
        await _pump(tester, const ProductDetailPage(productId: 1));

        await tester.tap(find.text('Beli Sekarang'));
        await tester.pump();
        expect(
          find.text('Masuk dulu untuk membeli karya ini.'),
          findsOneWidget,
        );
        expect(find.byType(CheckoutPage), findsNothing);
      },
      () => MockClient((request) async {
        final body = request.url.path.endsWith('/products/1/')
            ? _product()
            : [_product()];
        return http.Response(jsonEncode(body), 200);
      }),
    );
  });

  testWidgets('Pesanan Saya memfilter status dan membatalkan pesanan', (
    tester,
  ) {
    var cancelled = false;
    return http.runWithClient(
      () async {
        await _pump(tester, const MarketplaceOrdersPage());

        expect(find.text('Semua (2)'), findsOneWidget);
        expect(find.text('Berjalan (1)'), findsOneWidget);
        expect(find.text('Dibatalkan (1)'), findsOneWidget);

        await tester.tap(find.text('Batalkan Pesanan'));
        await tester.pumpAndSettle();
        expect(find.text('Batalkan Celana batik?'), findsOneWidget);

        await tester.tap(find.text('Ya, batalkan pesanan'));
        await tester.pumpAndSettle();
        expect(cancelled, isTrue);
        expect(find.text('Pesanan #MP-AAAA dibatalkan.'), findsOneWidget);
        expect(find.text('Dibatalkan (2)'), findsOneWidget);
      },
      () => MockClient((request) async {
        final path = request.url.path;
        if (request.method == 'POST' && path.endsWith('/aaaa/cancel/')) {
          cancelled = true;
          return http.Response(jsonEncode(_order('aaaa', 'CANCELLED')), 200);
        }
        expect(path, '/api/v1/marketplace/orders/');
        return http.Response(
          jsonEncode([
            _order('aaaa', cancelled ? 'CANCELLED' : 'PENDING'),
            _order('bbbb', 'CANCELLED'),
          ]),
          200,
        );
      }),
    );
  });
}
