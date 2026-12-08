import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:rebatik_mobile/core/constants/app_assets.dart';
import 'package:rebatik_mobile/screens/batik_custom/models/custom_models.dart';
import 'package:rebatik_mobile/screens/batik_custom/order_form_page.dart';
import 'package:rebatik_mobile/screens/batik_custom/services/batik_custom_service.dart';
import 'package:rebatik_mobile/screens/batik_custom/widgets/order_summary.dart';
import 'package:rebatik_mobile/screens/marketplace/models/dropoff_point.dart';
import 'package:rebatik_mobile/screens/marketplace/services/marketplace_service.dart';

http.Response _json(Object body, [int status = 200]) => http.Response(
  jsonEncode(body),
  status,
  headers: {'content-type': 'application/json; charset=utf-8'},
);

const _pointJson = {
  'id': 3,
  'code': 'DPK',
  'name': 'Drop-off Depok',
  'address': 'Jl. Margonda Raya 1',
  'city': 'Depok',
  'province': 'Jawa Barat',
  'operating_hours': '09.00 - 17.00',
  'phone': '0211234567',
  'accepted_items': <String>[],
  'maps_url': null,
};

Map<String, dynamic> _orderJson({Map<String, dynamic> extra = const {}}) => {
  'id': 12,
  'motif_name': 'Kawung',
  'palette_name': 'Earthy',
  'design_option_name': 'Kemeja Slim',
  'product_type_display': 'Kemeja',
  'material': 'Katun Premium',
  'quantity': 2,
  'unit': 'pcs',
  'recipient_name': 'Alisa Selvia',
  'phone': '081234567890',
  'address': 'Jl. Margonda',
  'province': 'Jawa Barat',
  'city': 'Depok',
  'district': '',
  'postal_code': '16424',
  'payment_method': 'bank',
  'payment_method_display': 'Transfer Bank',
  'unit_price': 125000,
  'total_price': 250000,
  'status': 'pending',
  'status_display': 'Menunggu konfirmasi',
  'created_at': '2026-12-07T10:30:00Z',
  ...extra,
};

OrderDraft _draft({String? method, int? pointId}) => OrderDraft(
  motifId: 1,
  paletteId: 2,
  styleName: 'Casual',
  designSettings: const {'layout': 'grid'},
  productType: 'shirt',
  designOptionId: 5,
  material: 'Katun Premium',
  size: 'M',
  sleeveType: '',
  fitType: '',
  motifPlacement: 'front',
  customRequirements: '',
  quantity: 2,
  unit: 'pcs',
  notes: '',
  recipientName: 'Alisa',
  phone: '081234567890',
  address: 'Jl. Margonda',
  province: 'Jawa Barat',
  city: 'Depok',
  district: '',
  postalCode: '16424',
  paymentMethod: 'bank',
  deliveryMethod: method,
  dropoffPointId: pointId,
);

bool _isMascot(Widget w) =>
    w is Image &&
    w.image is AssetImage &&
    (w.image as AssetImage).assetName == AppAssets.happyMascot;

void main() {
  group('opsi penerimaan pesanan', () {
    test('OrderDraft mengirim delivery_method dan dropoff_point bila ada', () {
      final json = _draft(method: 'DROP_OFF', pointId: 3).toJson();
      expect(json['delivery_method'], 'DROP_OFF');
      expect(json['dropoff_point'], 3);
    });

    test('OrderDraft tanpa opsi penerimaan tidak menambah field baru', () {
      final json = _draft().toJson();
      expect(json.containsKey('delivery_method'), isFalse);
      expect(json.containsKey('dropoff_point'), isFalse);
    });

    test('BatikOrder membaca titik drop-off bersarang dari server', () {
      final order = BatikOrder.fromJson(
        _orderJson(
          extra: {'delivery_method': 'DROP_OFF', 'dropoff_point': _pointJson},
        ),
      );
      expect(order.isDropOff, isTrue);
      expect(order.dropoffName, 'Drop-off Depok');
      expect(order.dropoffAddress, 'Jl. Margonda Raya 1');
      expect(order.dropoffHours, '09.00 - 17.00');
    });

    test('withDelivery melengkapi pesanan lama tapi tidak menimpa server', () {
      final old = BatikOrder.fromJson(_orderJson());
      expect(old.isDropOff, isFalse);

      final merged = old.withDelivery(
        method: 'DROP_OFF',
        name: 'Drop-off Depok',
        address: 'Jl. Margonda Raya 1',
        hours: '09.00 - 17.00',
      );
      expect(merged.isDropOff, isTrue);
      expect(merged.dropoffName, 'Drop-off Depok');

      // Server sudah mengembalikan metode: pilihan lokal tidak menimpanya.
      final fromServer = BatikOrder.fromJson(
        _orderJson(extra: {'delivery_method': 'KURIR'}),
      );
      expect(fromServer.withDelivery(method: 'DROP_OFF').isDropOff, isFalse);
    });

    test('asCancelled mempertahankan info drop-off', () {
      final order = BatikOrder.fromJson(
        _orderJson(
          extra: {'delivery_method': 'DROP_OFF', 'dropoff_point': _pointJson},
        ),
      ).asCancelled();
      expect(order.isCancelled, isTrue);
      expect(order.dropoffName, 'Drop-off Depok');
    });

    test('alamat drop-off dibatasi 255 karakter seperti server', () {
      final point = DropOffPoint.fromJson(_pointJson);
      expect(
        dropOffAddressLine(point),
        'Drop-off Point Drop-off Depok, Jl. Margonda Raya 1',
      );

      final long = DropOffPoint.fromJson({
        ..._pointJson,
        'address': 'Jalan ' * 80,
      });
      expect(dropOffAddressLine(long).length, 255);
    });
  });

  group('ringkasan pesanan', () {
    testWidgets('menampilkan maskot tersenyum dan titik drop-off', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(800, 3200);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      final order = BatikOrder.fromJson(
        _orderJson(
          extra: {'delivery_method': 'DROP_OFF', 'dropoff_point': _pointJson},
        ),
      );
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SingleChildScrollView(child: OrderSummaryCard(order: order)),
          ),
        ),
      );

      expect(find.byWidgetPredicate(_isMascot), findsOneWidget);
      expect(find.text('Pesanan Berhasil Dibuat!'), findsOneWidget);
      expect(find.textContaining('Terima kasih, Alisa!'), findsOneWidget);
      expect(find.text('Ambil di Drop-off Point'), findsOneWidget);
      expect(find.text('Drop-off Depok'), findsOneWidget);
      expect(find.text('Rp250.000'), findsOneWidget);
    });

    testWidgets('pesanan kurir menampilkan alamat pengiriman', (tester) async {
      tester.view.physicalSize = const Size(800, 3200);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SingleChildScrollView(
              child: OrderSummaryCard(order: BatikOrder.fromJson(_orderJson())),
            ),
          ),
        ),
      );

      expect(find.text('Dikirim Kurir'), findsOneWidget);
      expect(find.text('Jl. Margonda'), findsOneWidget);
      expect(find.text('Ambil di Drop-off Point'), findsNothing);
    });
  });

  group('OrderFormPage', () {
    Future<void> pumpForm(WidgetTester tester) async {
      SharedPreferences.setMockInitialValues({});
      tester.view.physicalSize = const Size(800, 6000);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      final custom = BatikCustomService(
        client: MockClient((request) async => _json(<Object>[])),
      );
      final marketplace = MarketplaceService(
        client: MockClient((request) async {
          expect(request.url.path, endsWith('/dropoff-points/'));
          return _json([_pointJson]);
        }),
      );

      await tester.pumpWidget(
        MaterialApp(
          home: OrderFormPage(
            motif: const RecommendedMotif(
              id: 1,
              name: 'Kawung',
              description: '',
              imageUrl: '',
              preferences: [],
            ),
            palette: null,
            styleName: '',
            settings: PatternSettings.initial,
            service: custom,
            marketplaceService: marketplace,
          ),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
    }

    testWidgets('form kosong ditandai merah saat dilanjutkan', (tester) async {
      await pumpForm(tester);

      expect(find.textContaining('bagian belum lengkap'), findsNothing);

      await tester.tap(find.text('Lanjut ke Konfirmasi'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));

      expect(find.text('4 bagian belum lengkap'), findsOneWidget);
      expect(find.text('Nama Penerima wajib diisi.'), findsOneWidget);
      expect(find.text('Pilih metode pembayaran.'), findsOneWidget);
      expect(find.text('Belum lengkap'), findsWidgets);
    });

    testWidgets('pilihan drop-off memuat titik dari API marketplace', (
      tester,
    ) async {
      await pumpForm(tester);

      // Default kurir: kolom alamat tampil, pilihan titik belum ada.
      expect(find.text('Pilih titik Drop-off Point'), findsNothing);

      await tester.tap(find.text('Ambil di Drop-off'));
      await tester.pump();
      expect(find.text('Pilih titik Drop-off Point'), findsOneWidget);

      await tester.tap(find.text('Pilih titik Drop-off Point'));
      await tester.pumpAndSettle();
      expect(find.text('Drop-off Depok'), findsOneWidget);

      await tester.tap(find.text('Drop-off Depok'));
      await tester.pump();
      await tester.tap(find.text('Pilih Lokasi Ini'));
      await tester.pumpAndSettle();

      // Titik terpilih tampil di form lengkap dengan alamat dan jam buka.
      expect(find.text('Drop-off Depok'), findsOneWidget);
      expect(find.text('Jl. Margonda Raya 1'), findsOneWidget);
      expect(find.text('09.00 - 17.00'), findsOneWidget);
    });
  });
}
