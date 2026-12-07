import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:rebatik_mobile/screens/auth/services/auth_service.dart';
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
    final client = MockClient((request) async {
      expect(request.method, 'GET');
      expect(request.headers['cookie'], 'sessionid=test-session');
      if (request.url.path == path) {
        listCalls++;
        return listCalls == 1
            ? http.Response('', 503)
            : http.Response(jsonEncode([summary, completed, cancelled]), 200);
      }
      expect(request.url.path, '$path$id/');
      return http.Response(
        jsonEncode({
          ...summary,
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
      expect(find.text('Katun · 2 buah'), findsOneWidget);
      expect(find.text('Diajukan'), findsOneWidget);

      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();
      expect(find.text('Tas batik'), findsOneWidget);
      expect(tester.takeException(), isNull);

      tester.view.physicalSize = const Size(640, 700);
      await tester.pumpAndSettle();
      expect(find.text('+ Buat Permintaan'), findsOneWidget);
      expect(tester.takeException(), isNull);
    }, () => client);
  });
}
