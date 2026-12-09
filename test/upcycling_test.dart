import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:rebatik_mobile/screens/auth/services/auth_service.dart';
import 'package:rebatik_mobile/screens/upcycling/models/upcycling_request.dart';
import 'package:rebatik_mobile/screens/upcycling/screens/upcycling_request_page.dart';
import 'package:rebatik_mobile/screens/upcycling/upcycling_page.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    AuthSession.clear();
  });

  tearDown(AuthSession.clear);

  testWidgets('Guest dapat masuk tanpa meminta data Upcycling', (tester) async {
    final client = MockClient((_) async {
      fail('Daftar permintaan hanya dimuat setelah login');
    });
    await http.runWithClient(() async {
      await tester.pumpWidget(
        MaterialApp(
          home: const UpcyclingPage(),
          routes: {
            '/login': (_) => const Scaffold(body: Text('Halaman login')),
          },
        ),
      );
      expect(find.text('Masuk untuk melihat permintaan'), findsOneWidget);
      final login = find.text('Sign In');
      await tester.ensureVisible(login);
      await tester.pumpAndSettle();
      await tester.tap(login);
      await tester.pumpAndSettle();
      expect(find.text('Halaman login'), findsOneWidget);
    }, () => client);
  });

  testWidgets('Eco-Member mencoba ulang dan membuka detail permintaan', (
    tester,
  ) async {
    AuthSession.current = const AuthUser(username: 'rani');
    AuthSession.sessionId = 'test-session';
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(320, 700);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);

    const path = '/api/v1/upcycling/requests/';
    const id = '972ae928-c36c-4c8b-89aa-071d9a2a3bed';
    const summary = {
      'id': id,
      'reference_code': 'UPC-001',
      'product_name': 'Tas batik',
      'fabric_label': 'Katun',
      'category_label': 'Tas',
      'status': 'IN_PROGRESS',
      'status_label': 'Dalam Produksi',
      'quantity': 2,
      'created_at': '2026-12-06T14:00:00Z',
    };
    final completed = {
      ...summary,
      'id': '4f8c71a3-c647-498b-9852-90f074370c31',
      'reference_code': 'UPC-002',
      'product_name': 'Dompet',
      'category_label': 'Aksesori',
      'status': 'COMPLETED',
      'status_label': 'Selesai',
    };
    final cancelled = {
      ...summary,
      'id': '747c2e51-d849-43f6-9e7d-419883c53f58',
      'reference_code': 'UPC-003',
      'product_name': 'Selimut',
      'status': 'CANCELLED',
      'status_label': 'Dibatalkan',
    };

    var listCalls = 0;
    var detailCalls = 0;
    final client = MockClient((request) async {
      expect(request.method, 'GET');
      expect(request.headers['cookie'], 'sessionid=test-session');
      if (request.url.path == path) {
        listCalls++;
        final latest = {
          ...summary,
          if (listCalls > 2) 'product_name': 'Tas batik terbaru',
        };
        return listCalls == 1
            ? http.Response('', 503)
            : http.Response(jsonEncode([latest, completed, cancelled]), 200);
      }
      expect(request.url.path, '$path$id/');
      return http.Response(
        jsonEncode({
          ...summary,
          'current_item_form_label': 'Celana',
          'has_batik_pattern_label': 'Ya, bermotif batik',
          'fabric_dimensions': ++detailCalls == 1 ? '1 x 2 m' : '2 x 2 m',
          'fabric_delivery_method_label': 'Drop-off kain',
          'status_timeline': [
            {
              'label': 'Diajukan',
              'state': 'done',
              'created_at': '2026-12-06T14:00:00Z',
            },
            {'label': 'Dalam Produksi', 'state': 'current', 'created_at': null},
          ],
        }),
        200,
      );
    });

    await http.runWithClient(() async {
      await tester.pumpWidget(const MaterialApp(home: UpcyclingPage()));
      await tester.pumpAndSettle();
      expect(find.text('Permintaan Saya'), findsOneWidget);
      expect(
        tester.getTopLeft(find.text('Permintaan Saya')).dy,
        lessThan(tester.getTopLeft(find.text('Daftar Permintaan')).dy),
      );
      final retry = find.text('Coba lagi');
      await tester.ensureVisible(retry);
      await tester.pumpAndSettle();
      await tester.tap(retry);
      await tester.pumpAndSettle();
      expect(listCalls, 2);
      expect(find.textContaining('UPC-001'), findsOneWidget);
      expect(tester.takeException(), isNull, reason: 'Daftar permintaan');

      final completedTab = find.widgetWithText(InkWell, 'Selesai');
      expect(
        tester.getTopLeft(find.text('+ Buat')).dy,
        closeTo(tester.getTopLeft(find.text('Daftar Permintaan')).dy, 15),
      );
      expect(
        tester.getCenter(completedTab).dx,
        lessThan(tester.getCenter(find.text('Filter lainnya')).dx),
      );
      await tester.ensureVisible(completedTab);
      await tester.pumpAndSettle();
      await tester.tap(completedTab);
      await tester.pumpAndSettle();
      expect(find.text('Dompet'), findsOneWidget);
      expect(find.text('Tas batik'), findsNothing);
      expect(find.text('Selimut'), findsNothing);

      await tester.tap(find.widgetWithText(InkWell, 'Berjalan'));
      await tester.pumpAndSettle();
      expect(find.text('Tas batik'), findsOneWidget);
      expect(find.text('Dompet'), findsNothing);
      expect(find.text('Selimut'), findsNothing);

      await tester.tap(find.widgetWithText(InkWell, 'Semua'));
      await tester.pumpAndSettle();
      final openFilters = find.text('Filter lainnya');
      await tester.ensureVisible(openFilters);
      await tester.pumpAndSettle();
      await tester.tap(openFilters);
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull, reason: 'Panel filter');
      await tester.enterText(find.byType(TextField), 'UPC-001');
      await tester.tap(find.text('Terapkan'));
      await tester.pumpAndSettle();
      expect(find.text('Tas batik'), findsOneWidget);
      expect(find.text('Dompet'), findsNothing);
      expect(listCalls, 2);

      await _pullToRefresh(tester);
      expect(listCalls, 3);
      expect(find.text('Tas batik terbaru'), findsOneWidget);
      expect(find.text('Dompet'), findsNothing);

      final detail = find.text('Lihat Detail');
      expect(
        tester.getTopLeft(find.text('Dalam Produksi')).dy,
        lessThan(tester.getTopLeft(find.text('Katun')).dy),
      );
      await tester.ensureVisible(detail);
      await tester.pumpAndSettle();
      await tester.tap(detail);
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull, reason: 'Detail permintaan');
      expect(find.text('Detail Permintaan'), findsOneWidget);
      expect(find.text('Status'), findsOneWidget);
      expect(find.text('Ringkasan'), findsOneWidget);
      expect(find.text('Celana'), findsOneWidget);
      expect(find.text('Ya, bermotif batik'), findsOneWidget);
      expect(find.text('1 x 2 m'), findsOneWidget);
      expect(find.text('2 produk'), findsOneWidget);
      expect(find.text('Diajukan'), findsOneWidget);
      await _pullToRefresh(tester);
      expect(detailCalls, 2);
      expect(find.text('2 x 2 m'), findsOneWidget);
      expect(find.text('1 x 2 m'), findsNothing);

      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();
      expect(find.text('Tas batik terbaru'), findsOneWidget);
      expect(tester.takeException(), isNull);

      tester.view.physicalSize = const Size(640, 700);
      await tester.pumpAndSettle();
      expect(find.text('+ Buat Permintaan'), findsOneWidget);
      expect(tester.takeException(), isNull);
    }, () => client);
  });

  testWidgets('Detail membatalkan permintaan setelah konfirmasi', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(320, 700);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);
    AuthSession.current = const AuthUser(username: 'rani');
    AuthSession.sessionId = 'test-session';
    AuthSession.csrfToken = 'test-csrf';
    const id = '972ae928-c36c-4c8b-89aa-071d9a2a3bed';
    const fixture = {
      'id': id,
      'reference_code': 'UPC-001',
      'product_name': 'Pouch',
      'fabric_label': 'Denim/jeans',
      'quantity': 1,
      'created_at': '2026-12-07T06:34:00Z',
    };
    var cancellations = 0;
    var changed = 0;
    final client = MockClient((response) async {
      final cancel = response.method == 'POST';
      if (cancel) {
        expect(response.url.path, '/api/v1/upcycling/requests/$id/cancel/');
        expect(response.headers['x-csrftoken'], 'test-csrf');
        expect(
          response.headers['cookie'],
          'sessionid=test-session; csrftoken=test-csrf',
        );
        expect(jsonDecode(response.body), {'action': 'cancel'});
        cancellations++;
      }
      final label = cancel ? 'Dibatalkan' : 'Menunggu penugasan artisan';
      return http.Response(
        jsonEncode({
          ...fixture,
          'status': cancel ? 'CANCELLED' : 'PENDING_ASSIGNMENT',
          'status_label': label,
          'status_timeline': [
            {'label': label, 'state': cancel ? 'cancelled' : 'current'},
          ],
          if (cancel) 'cancellation_reason': 'Dibatalkan oleh user.',
        }),
        200,
      );
    });

    await http.runWithClient(() async {
      await tester.pumpWidget(
        MaterialApp(
          home: UpcyclingRequestPage(requestId: id, onChanged: () => changed++),
        ),
      );
      await tester.pumpAndSettle();
      final cancel = find.text('Batalkan permintaan');
      final editButton = find.widgetWithText(OutlinedButton, 'Edit permintaan');
      final cancelButton = find.widgetWithText(
        OutlinedButton,
        'Batalkan permintaan',
      );
      final contactButton = find.byTooltip('Kontak tim sedang disiapkan');
      await tester.ensureVisible(contactButton);
      await tester.pumpAndSettle();
      final editRect = tester.getRect(editButton);
      final cancelRect = tester.getRect(cancelButton);
      final contactRect = tester.getRect(contactButton);
      expect(cancelRect.left, editRect.left);
      expect(contactRect.left, editRect.left);
      expect(cancelRect.width, editRect.width);
      expect(contactRect.width, editRect.width);
      expect(cancelRect.top, greaterThan(editRect.bottom));
      expect(contactRect.top, greaterThan(cancelRect.bottom));
      await tester.tap(cancel);
      await tester.pumpAndSettle();
      expect(cancellations, 0);
      await tester.tap(find.text('Ya, batalkan'));
      await tester.pumpAndSettle();
      expect(cancellations, 1);
      expect(changed, 1);
      expect(find.text('Dibatalkan'), findsOneWidget);
      expect(find.text('Dibatalkan oleh user.'), findsOneWidget);
      expect(cancel, findsNothing);
      expect(tester.takeException(), isNull);
    }, () => client);
  });

  testWidgets(
    'Rencana penyerahan kain tersimpan di detail tanpa mengubah status',
    (tester) async {
      AuthSession.current = const AuthUser(username: 'rani');
      AuthSession.sessionId = 'test-session';
      AuthSession.csrfToken = 'test-csrf';
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(320, 700);
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(tester.view.resetPhysicalSize);

      const id = '972ae928-c36c-4c8b-89aa-071d9a2a3bed';
      http.Request? saveRequest;
      var refreshes = 0;
      final client = MockClient((request) async {
        final saved = request.method == 'POST';
        if (saved) saveRequest = request;
        return http.Response(
          jsonEncode({
            'id': id,
            'reference_code': 'UPC-001',
            'product_name': 'Pouch',
            'fabric_label': 'Denim/jeans',
            'quantity': 1,
            'created_at': '2026-12-07T06:34:00Z',
            'status': 'AWAITING_FABRIC',
            'status_label': 'Menunggu kain diserahkan',
            'status_timeline': [],
            if (saved) ...{
              'fabric_delivery_method': 'SELF_SHIP',
              'fabric_delivery_method_label': 'Kirim kain sendiri',
              'fabric_delivery_location': 'Bisa dikirim hari Senin.',
            },
          }),
          200,
        );
      });

      await http.runWithClient(() async {
        await tester.pumpWidget(
          MaterialApp(
            home: UpcyclingRequestPage(
              requestId: id,
              onChanged: () => refreshes++,
            ),
          ),
        );
        await tester.pumpAndSettle();
        final save = find.text('Simpan rencana penyerahan');
        await tester.ensureVisible(save);
        await tester.pumpAndSettle();
        await tester.tap(save);
        await tester.pumpAndSettle();
        expect(find.text('Pilih cara menyerahkan kain.'), findsOneWidget);
        expect(saveRequest, isNull);

        final method = find.byType(
          DropdownButtonFormField<FabricHandoffMethod>,
        );
        await tester.ensureVisible(method);
        await tester.pumpAndSettle();
        await tester.tap(method);
        await tester.pumpAndSettle();
        await tester.tap(find.text('Kirim kain sendiri').hitTestable().last);
        await tester.pumpAndSettle();
        final note = find.byType(TextFormField);
        await tester.ensureVisible(note);
        await tester.enterText(note, 'Bisa dikirim hari Senin.');
        await tester.ensureVisible(save);
        await tester.pumpAndSettle();
        await tester.tap(save);
        await tester.pumpAndSettle();

        expect(
          saveRequest?.url.path,
          '/api/v1/upcycling/requests/$id/fabric-handoff/',
        );
        expect(saveRequest?.headers['x-csrftoken'], 'test-csrf');
        expect(jsonDecode(saveRequest!.body), {
          'fabric_delivery_method': 'SELF_SHIP',
          'fabric_delivery_location': 'Bisa dikirim hari Senin.',
        });
        expect(refreshes, 1);
        expect(find.text('Menunggu kain diserahkan'), findsOneWidget);
        expect(
          find.text('Kirim kain sendiri · Bisa dikirim hari Senin.'),
          findsOneWidget,
        );
        expect(find.text('Rencana penyerahan kain disimpan.'), findsOneWidget);
        expect(tester.takeException(), isNull);
      }, () => client);
    },
  );
  for (final approve in [true, false]) {
    testWidgets(
      approve
          ? 'Eco-Member menyetujui penawaran harga'
          : 'Eco-Member menolak penawaran harga',
      (tester) async {
        AuthSession.current = const AuthUser(username: 'rani');
        AuthSession.sessionId = 'test-session';
        AuthSession.csrfToken = 'test-csrf';
        tester.view.devicePixelRatio = 1;
        tester.view.physicalSize = const Size(320, 700);
        addTearDown(tester.view.resetDevicePixelRatio);
        addTearDown(tester.view.resetPhysicalSize);

        const id = '972ae928-c36c-4c8b-89aa-071d9a2a3bed';
        const route = '/api/v1/upcycling/requests/$id/';
        http.Request? sent;
        final client = MockClient((request) async {
          if (request.method == 'POST') sent = request;
          final finished = sent != null;
          return http.Response(
            jsonEncode({
              'id': id,
              'reference_code': 'UPC-001',
              'product_name': 'Pouch',
              'fabric_label': 'Denim/jeans',
              'quantity': 1,
              'created_at': '2026-12-07T06:34:00Z',
              'status': !finished
                  ? 'AWAITING_APPROVAL'
                  : approve
                  ? 'AWAITING_DELIVERY_DETAILS'
                  : 'CANCELLED',
              'status_label': !finished
                  ? 'Menunggu persetujuan harga'
                  : approve
                  ? 'Menunggu detail penerimaan produk'
                  : 'Dibatalkan',
              'status_timeline': [],
              'quoted_price': '125000.50',
              'work_price': '100000.00',
              'wants_batik_accent': true,
              'batik_material_price': '20000.00',
              'additional_fee_type': 'Penguat kain',
              'additional_fee_amount': '5000.50',
              'quotation_notes': 'Sudah termasuk penguat.',
              if (finished && !approve) ...{
                'return_status': 'PENDING_RETURN',
                'return_status_label': 'Menunggu pengembalian kain',
              },
            }),
            200,
          );
        });
        await http.runWithClient(() async {
          await tester.pumpWidget(
            const MaterialApp(home: UpcyclingRequestPage(requestId: id)),
          );
          await tester.pumpAndSettle();
          expect(find.text('Rp125.000,50'), findsOneWidget);
          expect(find.text('Rp100.000'), findsOneWidget);
          expect(find.text('Rp20.000'), findsOneWidget);
          expect(find.text('Penguat kain'), findsOneWidget);
          final button = find.text(
            approve ? 'Setujui harga' : 'Tolak penawaran',
          );
          await tester.ensureVisible(button);
          await tester.pumpAndSettle();
          await tester.tap(button);
          await tester.pumpAndSettle();
          expect(sent, isNull);
          await tester.tap(find.text(approve ? 'Ya, setujui' : 'Ya, tolak'));
          await tester.pumpAndSettle();

          expect(
            sent?.url.path,
            '$route${approve ? 'approve-quote' : 'cancel'}/',
          );
          expect(sent?.headers['x-csrftoken'], 'test-csrf');
          expect(
            jsonDecode(sent!.body),
            approve ? <String, String>{} : {'action': 'reject_quote'},
          );
          expect(find.text('Setujui harga'), findsNothing);
          expect(find.text('Tolak penawaran'), findsNothing);
          expect(
            find.text(
              approve ? 'Menunggu detail penerimaan produk' : 'Dibatalkan',
            ),
            findsOneWidget,
          );
          if (!approve) {
            expect(find.text('Menunggu pengembalian kain'), findsOneWidget);
          }
          expect(tester.takeException(), isNull);
        }, () => client);
      },
    );
  }

  testWidgets(
    'Eco-Member mengisi penerimaan lalu mengonfirmasi produk diterima',
    (tester) async {
      AuthSession.current = const AuthUser(username: 'rani');
      AuthSession.sessionId = 'test-session';
      AuthSession.csrfToken = 'test-csrf';
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(320, 740);
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(tester.view.resetPhysicalSize);

      const id = '972ae928-c36c-4c8b-89aa-071d9a2a3bed';
      const path = '/api/v1/upcycling/requests/$id/';
      const address = 'Jalan Batik 12, Jakarta';
      var status = 'AWAITING_DELIVERY_DETAILS';
      final writes = <http.Request>[];
      var refreshes = 0;
      final client = MockClient((request) async {
        if (request.method == 'POST') {
          writes.add(request);
          status = switch ((status, request.url.path)) {
            ('AWAITING_DELIVERY_DETAILS', '${path}product-delivery/') =>
              'IN_PROGRESS',
            ('READY', '${path}confirm-completion/') => 'COMPLETED',
            _ => status,
          };
        }
        return http.Response(
          jsonEncode({
            'id': id,
            'reference_code': 'UPC-001',
            'product_name': 'Pouch',
            'fabric_label': 'Denim/jeans',
            'quantity': 1,
            'created_at': '2026-12-07T06:34:00Z',
            'status': status,
            'status_label': switch (status) {
              'AWAITING_DELIVERY_DETAILS' =>
                'Menunggu detail penerimaan produk',
              'IN_PROGRESS' => 'Sedang diproduksi',
              'READY' => 'Siap diserahkan',
              _ => 'Selesai',
            },
            'status_timeline': [],
            if (writes.isNotEmpty) ...{
              'delivery_method': 'KURIR',
              'address': address,
            },
          }),
          200,
        );
      });

      Future<void> openDetail(String route) async {
        await tester.pumpWidget(
          MaterialApp(
            key: ValueKey(route),
            home: UpcyclingRequestPage(
              requestId: id,
              onChanged: () => refreshes++,
            ),
          ),
        );
        await tester.pumpAndSettle();
      }

      Future<void> tapVisible(Finder finder) async {
        await tester.ensureVisible(finder);
        await tester.pumpAndSettle();
        await tester.tap(finder);
        await tester.pumpAndSettle();
      }

      await http.runWithClient(() async {
        await openDetail('delivery');
        expect(find.text('Konfirmasi produk diterima'), findsNothing);
        final save = find.text('Simpan detail penerimaan');
        await tapVisible(save);
        expect(writes, isEmpty);
        expect(find.text('Pilih cara menerima produk.'), findsOneWidget);

        await tapVisible(
          find.byType(DropdownButtonFormField<ProductDeliveryMethod>),
        );
        await tester.tap(find.text('Dikirim kurir').hitTestable().last);
        await tester.pumpAndSettle();
        await tapVisible(save);
        expect(writes, isEmpty);
        expect(find.text('Alamat pengiriman wajib diisi.'), findsOneWidget);
        final addressField = find.byType(TextFormField);
        await tester.ensureVisible(addressField);
        await tester.enterText(addressField, ' $address ');
        await tapVisible(save);
        expect(writes.single.url.path, '${path}product-delivery/');
        expect(writes.single.headers['x-csrftoken'], 'test-csrf');
        expect(jsonDecode(writes.single.body), {
          'delivery_method': 'KURIR',
          'address': address,
        });
        expect(find.text('Sedang diproduksi'), findsOneWidget);
        expect(find.text('Dikirim kurir'), findsOneWidget);
        expect(find.text(address), findsOneWidget);
        expect(save, findsNothing);

        status = 'READY';
        await openDetail('ready');
        final confirm = find.text('Konfirmasi produk diterima');
        await tapVisible(confirm);
        expect(writes, hasLength(1));
        await tester.tap(find.text('Ya, sudah diterima'));
        await tester.pumpAndSettle();
        expect(writes.last.url.path, '${path}confirm-completion/');
        expect(writes.last.headers['x-csrftoken'], 'test-csrf');
        expect(find.text('Selesai'), findsOneWidget);
        expect(confirm, findsNothing);
        expect(refreshes, 2);
        expect(tester.takeException(), isNull);
      }, () => client);
    },
  );
}

Future<void> _pullToRefresh(WidgetTester tester) async {
  final list = find.byType(ListView);
  final scrollable = find.descendant(
    of: list,
    matching: find.byType(Scrollable),
  );
  tester.state<ScrollableState>(scrollable.first).position.jumpTo(0);
  await tester.pumpAndSettle();
  await tester.drag(list, const Offset(0, 500));
  await tester.pumpAndSettle();
}
