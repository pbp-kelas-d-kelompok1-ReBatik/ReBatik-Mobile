import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'package:rebatik_mobile/core/theme/app_colors.dart';
import 'package:rebatik_mobile/screens/auth/services/auth_service.dart';
import 'package:rebatik_mobile/screens/batik_custom/fashion_preference_page.dart';
import 'package:rebatik_mobile/screens/batik_custom/models/custom_models.dart';
import 'package:rebatik_mobile/screens/batik_custom/order_confirmation_page.dart';
import 'package:rebatik_mobile/screens/batik_custom/order_form_page.dart';
import 'package:rebatik_mobile/screens/batik_custom/order_history_page.dart';
import 'package:rebatik_mobile/screens/batik_custom/services/batik_custom_service.dart';
import 'package:rebatik_mobile/screens/batik_custom/style_quiz_page.dart';

http.Response _json(Object body, [int status = 200]) => http.Response(
  jsonEncode(body),
  status,
  headers: {'content-type': 'application/json; charset=utf-8'},
);

const _orderJson = {
  'id': 7,
  'motif': 1,
  'motif_name': 'Kawung',
  'palette_name': 'Earthy',
  'design_option_name': 'Kemeja Slim',
  'product_type_display': 'Kemeja',
  'material': 'Katun Premium',
  'quantity': 2,
  'unit': 'pcs',
  'recipient_name': 'Alisa',
  'phone': '081234567890',
  'address': 'Jl. Margonda',
  'province': 'Jawa Barat',
  'city': 'Depok',
  'district': '',
  'postal_code': '16424',
  'payment_method_display': 'QRIS',
  'total_price': 700000,
  'status': 'pending',
  'status_display': 'Menunggu konfirmasi',
  'created_at': '2026-12-01T10:00:00Z',
};

OrderDraft _draft() => const OrderDraft(
  motifId: 1,
  paletteId: 2,
  styleName: 'Casual',
  designSettings: {'layout': 'grid'},
  productType: 'shirt',
  designOptionId: 5,
  material: 'Katun Premium',
  size: 'M',
  sleeveType: '',
  fitType: '',
  motifPlacement: '',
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
  paymentMethod: 'qris',
);

void main() {
  tearDown(AuthSession.clear);

  group('PatternSettings', () {
    test('toSavedFields menyesuaikan nilai ke batas server', () {
      const settings = PatternSettings(
        scale: 150,
        gap: 100,
        rotation: -90,
        color: '#c99a52',
        colorApplied: true,
      );
      final fields = settings.toSavedFields();
      expect(fields['rotation'], 270);
      expect(fields['gap'], 60);
      expect(fields['scale'], 150);
      expect(fields['tint'], 70);
      expect(fields['color'], '#c99a52');
    });

    test('warna asli motif memberi tint 0', () {
      expect(PatternSettings.initial.toSavedFields()['tint'], 0);
    });

    test('toOrderSnapshot mengirim string seperti web', () {
      final snapshot = PatternSettings.initial.toOrderSnapshot();
      expect(snapshot['layout'], 'single');
      expect(snapshot['scale'], '100');
      expect(snapshot['gap'], '50');
      expect(snapshot['background'], 'cream');
    });
  });

  group('helper', () {
    test('rupiah memberi pemisah ribuan', () {
      expect(rupiah(250000), 'Rp250.000');
      expect(rupiah(75000), 'Rp75.000');
    });

    test('validatePhone dan validatePostalCode mengikuti server', () {
      expect(validatePhone('081234567890'), isNull);
      expect(validatePhone('+62 812-3456-7890'), isNull);
      expect(validatePhone('abc'), isNotNull);
      expect(validatePhone(''), isNotNull);
      expect(validatePostalCode('16424'), isNull);
      expect(validatePostalCode('12a'), isNotNull);
    });

    test('parseHexColor menolak nilai tidak valid', () {
      expect(parseHexColor('#ffffff'), Colors.white);
      expect(parseHexColor(AppColors.customTintHex), AppColors.customTint);
      expect(parseHexColor('xyz'), AppColors.customTint);
      expect(isValidHexColor('#874a29'), isTrue);
      expect(isValidHexColor('874a29'), isFalse);
    });
  });

  group('BatikCustomService', () {
    test('fetchMotifs mengirim filter style, palette, dan preference', () async {
      late http.Request seen;
      final service = BatikCustomService(
        client: MockClient((request) async {
          seen = request;
          return _json([
            {
              'id': 1,
              'name': 'Kawung',
              'description': 'Klasik',
              'image_url': 'https://x/k.webp',
              'style_ids': [3],
              'palette_ids': [4],
              'preferences': ['women'],
            },
          ]);
        }),
      );

      final motifs = await service.fetchMotifs(
        styleId: 3,
        paletteId: 4,
        preference: 'women',
      );

      expect(seen.url.path, '/api/v1/batik-custom/motifs/');
      expect(seen.url.queryParameters, {
        'style': '3',
        'palette': '4',
        'preference': 'women',
      });
      expect(motifs.single.name, 'Kawung');
      expect(motifs.single.preferences, ['women']);
    });

    test('createOrder membawa CSRF dan tidak mengirim harga', () async {
      AuthSession.csrfToken = 'tok';
      AuthSession.sessionId = 'sess';
      late http.Request seen;
      final service = BatikCustomService(
        client: MockClient((request) async {
          seen = request;
          return _json(_orderJson, 201);
        }),
      );

      final order = await service.createOrder(_draft());

      expect(seen.method, 'POST');
      expect(seen.headers['X-CSRFToken'], 'tok');
      expect(seen.headers['Cookie'], contains('sessionid=sess'));
      final body = jsonDecode(seen.body) as Map<String, dynamic>;
      expect(body['design_option'], 5);
      expect(body.containsKey('unit_price'), isFalse);
      expect(body.containsKey('total_price'), isFalse);
      expect(order.code, '#RB-7');
      expect(order.totalPrice, 700000);
    });

    test('error validasi 400 dipetakan per field', () async {
      final service = BatikCustomService(
        client: MockClient(
          (_) async => _json({
            'phone': ['Nomor telepon tidak valid.'],
          }, 400),
        ),
      );

      try {
        await service.createOrder(_draft());
        fail('Seharusnya melempar BatikCustomException');
      } on BatikCustomException catch (e) {
        expect(e.statusCode, 400);
        expect(e.fieldErrors['phone'], 'Nomor telepon tidak valid.');
      }
    });

    test('deleteDesign menerima respons 204 tanpa isi', () async {
      late http.Request seen;
      final service = BatikCustomService(
        client: MockClient((request) async {
          seen = request;
          return http.Response('', 204);
        }),
      );

      await service.deleteDesign(9);

      expect(seen.method, 'DELETE');
      expect(seen.url.path, '/api/v1/batik-custom/designs/9/');
    });
  });

  group('halaman', () {
    testWidgets('FashionPreferencePage menampilkan tiga kategori', (
      tester,
    ) async {
      // Layar uji default (800x600) terlalu pendek: ListView bersifat lazy,
      // sehingga kartu paling bawah bisa tidak terbangun/tidak terjangkau tap.
      tester.view.physicalSize = const Size(800, 1600);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(
        const MaterialApp(home: FashionPreferencePage()),
      );

      expect(find.text('Pilih Kategori Fashion'), findsOneWidget);
      expect(find.text('Women'), findsOneWidget);
      expect(find.text('Men'), findsOneWidget);

      expect(find.byIcon(Icons.check), findsNothing);

      final unisex = find.text('Unisex');
      await tester.scrollUntilVisible(unisex, 120);
      await tester.pumpAndSettle();
      expect(unisex.hitTestable(), findsOneWidget);
      await tester.tap(unisex);
      await tester.pump();
      expect(find.byIcon(Icons.check), findsOneWidget);
    });

    testWidgets('StyleQuizPage menggabungkan gaya unisex bernama sama', (
      tester,
    ) async {
      final client = MockClient(
        (_) async => _json([
          {
            'id': 1,
            'name': 'Casual',
            'description': 'Santai',
            'detail': '',
            'gender': 'unisex',
            'icon': '',
            'image_url': '',
          },
          {
            'id': 2,
            'name': 'casual ',
            'description': 'Santai juga',
            'detail': '',
            'gender': 'unisex',
            'icon': '',
            'image_url': '',
          },
        ]),
      );

      await tester.pumpWidget(
        MaterialApp(
          home: StyleQuizPage(
            flow: const CustomFlow(preference: 'unisex'),
            service: BatikCustomService(client: client),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Casual'), findsOneWidget);
      expect(find.text('Santai juga'), findsNothing);
    });

    testWidgets('OrderConfirmationPage membatalkan pesanan setelah konfirmasi', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(800, 2400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      http.BaseRequest? seen;
      final client = MockClient((request) async {
        seen = request;
        return _json({});
      });
      await tester.pumpWidget(
        MaterialApp(
          home: OrderConfirmationPage(
            order: BatikOrder.fromJson(_orderJson),
            fromHistory: true,
            service: BatikCustomService(client: client),
          ),
        ),
      );

      // Tombol menampilkan spinner selama proses batal, yang beranimasi tanpa
      // henti; jadi jangan pakai pumpAndSettle selagi spinner itu tampil.
      await tester.tap(find.text('Batalkan Pesanan'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      expect(find.text('Batalkan pesanan?'), findsOneWidget);

      await tester.tap(find.text('Ya, batalkan'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      // Respons sudah selesai dan spinner hilang, aman menunggu animasi usai.
      await tester.pumpAndSettle();

      expect(seen?.method, 'POST');
      expect(seen?.url.path, endsWith('/orders/7/cancel/'));
      expect(find.text('Dibatalkan'), findsOneWidget);
      expect(find.text('Batalkan Pesanan'), findsNothing);
    });

    testWidgets('OrderHistoryPage kosong menampilkan ajakan mulai custom', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(800, 1600);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      final client = MockClient((_) async => _json([]));
      await tester.pumpWidget(
        MaterialApp(
          home: OrderHistoryPage(service: BatikCustomService(client: client)),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Belum ada pesanan'), findsOneWidget);
      expect(find.text('Mulai Custom'), findsOneWidget);
      expect(find.text('Jelajahi Marketplace'), findsOneWidget);
    });
  });
}
