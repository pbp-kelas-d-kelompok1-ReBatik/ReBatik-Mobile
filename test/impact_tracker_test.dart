
dien andriyani <dienandriyani@gmail.com>
23.53 (0 menit yang lalu)
kepada saya

import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'package:rebatik_mobile/core/api_config.dart';
import 'package:rebatik_mobile/screens/auth/services/auth_service.dart';
import 'package:rebatik_mobile/screens/impact_tracker/impact_tracker_page.dart';
import 'package:rebatik_mobile/screens/impact_tracker/models/impact_summary.dart';
import 'package:rebatik_mobile/screens/impact_tracker/services/impact_tracker_service.dart';

const _path = '/api/v1/impact-tracker/summary/';

/// Contoh respons API, bentuknya sama dengan `impact_tracker/api_views.py`.
Map<String, dynamic> _summaryJson({Map<String, dynamic>? personal}) => {
  'community': {
    'donations': {
      'submissions': 701,
      'items_recorded': 702,
      'items_completed': 703,
      'unique_donors': 704,
      'status_counts': {'MENUNGGU': 1, 'DIKONFIRMASI': 0, 'SELESAI': 0},
    },
    'upcycling': {
      'requests': 705,
      'participants': 2,
      'items_completed': 706,
      'pending': 1,
      'processing': 1,
      'completed': 1,
    },
  },
  'personal': personal,
  'journeys': [
    {
      'title': 'Perjalanan Donasi',
      'stages': [
        {'label': 'Diajukan', 'description': 'Donasi masuk.', 'count': 3},
      ],
    },
  ],
  'chart': {
    'period': '12',
    'total': 5,
    'peak': 5,
    'has_data': true,
    'bars': [
      {'label': 'Des', 'total': 5, 'completed': 2, 'in_progress': 3},
    ],
  },
  'period_options': [],
  'recent_activity': [
    {
      'kind': 'donasi',
      'kind_label': 'Donasi',
      'title': 'Kain Batik Tulis',
      'quantity': 3,
      'status': 'MENUNGGU',
      'status_label': 'Menunggu',
      'done': false,
      'date_text': '8 Des 2026',
    },
  ],
};

http.Response _json(Object body, [int status = 200]) => http.Response(
  jsonEncode(body),
  status,
  headers: {'content-type': 'application/json; charset=utf-8'},
);

/// Menjalankan [body] dengan server palsu [client] sebagai pengganti internet.
Future<T> _withServer<T>(MockClient client, Future<T> Function() body) =>
    http.runWithClient(body, () => client);

/// Memastikan error yang dilempar berisi teks [text].
Matcher _errorContaining(String text) =>
    throwsA(predicate((e) => e.toString().contains(text), 'berisi "$text"'));

void _tallScreen(WidgetTester tester) {
  tester.view.physicalSize = const Size(420, 6000);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);
}

void main() {
  setUp(AuthSession.clear);
  tearDown(AuthSession.clear);

  group('ImpactSummary.fromJson', () {
    test('membaca semua bagian respons', () {
      final summary = ImpactSummary.fromJson(_summaryJson());

      expect(summary.community['donations']['submissions'], 701);
      expect(summary.personal, isNull);
      expect(summary.journeys, hasLength(1));
      expect(summary.chart['has_data'], isTrue);
      expect(summary.recentActivity.single['title'], 'Kain Batik Tulis');
    });

    test('membaca data pribadi bila ada', () {
      final summary = ImpactSummary.fromJson(
        _summaryJson(personal: {'requests': 2, 'completed': 1}),
      );

      expect(summary.personal, {'requests': 2, 'completed': 1});
    });
  });

  group('ImpactTrackerService', () {
    test('memanggil endpoint yang benar dengan period dan tanpa cookie', () async {
      late http.Request sent;
      final client = MockClient((request) async {
        sent = request;
        return _json(_summaryJson());
      });

      final summary = await _withServer(
        client,
        () => ImpactTrackerService().fetchSummary(period: '6'),
      );

      expect(sent.method, 'GET');
      expect(sent.url.path, _path);
      expect(sent.url.queryParameters['period'], '6');
      expect(sent.headers['Accept'], 'application/json');
      expect(sent.headers.containsKey('Cookie'), isFalse);
      expect(summary.community['upcycling']['requests'], 705);
    });

    test('mengirim cookie sesi saat sudah login', () async {
      AuthSession.current = const AuthUser(username: 'budi');
      AuthSession.sessionId = 'sess456';
      AuthSession.csrfToken = 'tok123';

      late http.Request sent;
      final client = MockClient((request) async {
        sent = request;
        return _json(_summaryJson(personal: {'requests': 2}));
      });

      final summary = await _withServer(
        client,
        () => ImpactTrackerService().fetchSummary(),
      );

      expect(sent.headers['Cookie'], 'sessionid=sess456; csrftoken=tok123');
      expect(sent.url.queryParameters['period'], '12');
      expect(summary.personal?['requests'], 2);
    });

    test('memakai alamat PWS cadangan bila API_BASE_URL kosong', () async {
      ApiConfig.useTestBase(null);
      addTearDown(() => ApiConfig.useTestBase('https://rebatik.test'));

      late http.Request sent;
      final client = MockClient((request) async {
        sent = request;
        return _json(_summaryJson());
      });

      await _withServer(client, () => ImpactTrackerService().fetchSummary());

      expect(sent.url.host, 'alisa-selvia-rebatik.pws.cs.ui.ac.id');
      expect(sent.url.scheme, 'https');
      expect(sent.url.path, _path);
    },
        skip: const String.fromEnvironment('API_BASE_URL').isNotEmpty
            ? 'API_BASE_URL diisi lewat --dart-define, jadi cadangan tidak dipakai'
            : false);

    test('401 → pesan sesi login tidak valid', () async {
      final client = MockClient((_) async => _json({'detail': 'x'}, 401));

      await expectLater(
        _withServer(client, () => ImpactTrackerService().fetchSummary()),
        _errorContaining('Sesi login tidak valid'),
      );
    });

    test('404 → pesan API belum tersedia di server', () async {
      final client = MockClient((_) async => http.Response('Not Found', 404));

      await expectLater(
        _withServer(client, () => ImpactTrackerService().fetchSummary()),
        _errorContaining('belum tersedia di server'),
      );
    });

    test('500 → pesan berisi kode HTTP', () async {
      final client = MockClient((_) async => http.Response('error', 500));

      await expectLater(
        _withServer(client, () => ImpactTrackerService().fetchSummary()),
        _errorContaining('HTTP 500'),
      );
    });

    test('respons HTML (bukan JSON) → pesan yang jelas', () async {
      final client = MockClient(
        (_) async => http.Response('<html>Halo</html>', 200),
      );

      await expectLater(
        _withServer(client, () => ImpactTrackerService().fetchSummary()),
        _errorContaining('bukan JSON'),
      );
    });

    test('gagal tersambung → pesan berisi alamat dan detail', () async {
      final client = MockClient(
        (_) async => throw http.ClientException('Failed host lookup'),
      );

      await expectLater(
        _withServer(client, () => ImpactTrackerService().fetchSummary()),
        throwsA(
          predicate((e) {
            final text = e.toString();
            return text.contains('Tidak dapat terhubung ke server') &&
                text.contains(_path) &&
                text.contains('Failed host lookup');
          }, 'berisi pesan, alamat, dan detail'),
        ),
      );
    });
  });

  group('ImpactTrackerPage', () {
    testWidgets('menampilkan statistik komunitas dan ajakan login', (
      tester,
    ) async {
      _tallScreen(tester);
      final client = MockClient((_) async => _json(_summaryJson()));

      await _withServer(client, () async {
        await tester.pumpWidget(const MaterialApp(home: ImpactTrackerPage()));
        await tester.pumpAndSettle();
      });

      expect(find.text('Dampak Komunitas'), findsOneWidget);
      expect(find.text('701'), findsOneWidget);
      expect(find.text('706'), findsOneWidget);
      expect(find.textContaining('Masuk ke akun ReBatik'), findsOneWidget);
      expect(find.text('Perjalanan Donasi'), findsOneWidget);
      expect(find.text('Kain Batik Tulis'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('menampilkan kontribusi pribadi saat login', (tester) async {
      _tallScreen(tester);
      AuthSession.current = const AuthUser(username: 'budi');
      AuthSession.sessionId = 'sess456';

      final client = MockClient(
        (_) async => _json(
          _summaryJson(
            personal: {
              'requests': 801,
              'processing': 802,
              'completed': 803,
              'items_completed': 804,
            },
          ),
        ),
      );

      await _withServer(client, () async {
        await tester.pumpWidget(const MaterialApp(home: ImpactTrackerPage()));
        await tester.pumpAndSettle();
      });

      expect(find.text('Kontribusi Upcycling Kamu'), findsOneWidget);
      expect(find.text('801'), findsOneWidget);
      expect(find.text('804'), findsOneWidget);
      expect(find.textContaining('Masuk ke akun ReBatik'), findsNothing);
    });

    testWidgets('error tampil lalu tombol Coba Lagi memuat ulang', (
      tester,
    ) async {
      _tallScreen(tester);
      var calls = 0;
      final client = MockClient((_) async {
        calls++;
        return calls == 1
            ? http.Response('error', 500)
            : _json(_summaryJson());
      });

      await _withServer(client, () async {
        await tester.pumpWidget(const MaterialApp(home: ImpactTrackerPage()));
        await tester.pumpAndSettle();

        expect(find.text('Gagal Memuat Impact Tracker'), findsOneWidget);
        expect(find.textContaining('HTTP 500'), findsOneWidget);

        await tester.tap(find.text('Coba Lagi'));
        await tester.pumpAndSettle();
      });

      expect(calls, 2);
      expect(find.text('Gagal Memuat Impact Tracker'), findsNothing);
      expect(find.text('Dampak Komunitas'), findsOneWidget);
    });

    testWidgets('mengganti periode grafik mengirim period baru', (
      tester,
    ) async {
      _tallScreen(tester);
      final periods = <String?>[];
      final client = MockClient((request) async {
        periods.add(request.url.queryParameters['period']);
        return _json(_summaryJson());
      });

      await _withServer(client, () async {
        await tester.pumpWidget(const MaterialApp(home: ImpactTrackerPage()));
        await tester.pumpAndSettle();

        await tester.tap(find.text('12 bulan'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('6 bulan').last);
        await tester.pumpAndSettle();
      });

      expect(periods, ['12', '6']);
    });
  });
}