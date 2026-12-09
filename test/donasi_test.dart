import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:image_picker/image_picker.dart';

import 'package:rebatik_mobile/screens/auth/services/auth_service.dart';
import 'package:rebatik_mobile/screens/donasi/donasi_form_page.dart';
import 'package:rebatik_mobile/screens/donasi/donasi_history_page.dart';
import 'package:rebatik_mobile/screens/donasi/models/donasi.dart';
import 'package:rebatik_mobile/screens/donasi/services/donasi_service.dart';
import 'package:rebatik_mobile/screens/donasi/widgets/donasi_card.dart';

const _path = '/api/v1/donasi/';
const _createdAt = '2026-12-08T12:00:00Z';

/// Contoh satu donasi, bentuknya sama dengan respons `/api/v1/donasi/`.
Map<String, dynamic> _donasiJson({
  int id = 1,
  String itemName = 'Kemeja Batik',
  String city = 'Depok',
  String status = 'MENUNGGU',
  String statusDisplay = 'Menunggu Konfirmasi',
  String? photo,
}) => {
  'id': id,
  'item_name': itemName,
  'donation_type': 'PAKAIAN',
  'donation_type_display': 'Pakaian',
  'quantity': 3,
  'condition_display': 'Layak Pakai',
  'description': 'Masih bagus, jarang dipakai.',
  'city': city,
  'status': status,
  'status_display': statusDisplay,
  'photo': photo,
  'created_at': _createdAt,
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

void _loginAs() {
  AuthSession.current = const AuthUser(username: 'budi');
  AuthSession.sessionId = 'sess456';
  AuthSession.csrfToken = 'tok123';
}

void _tallScreen(WidgetTester tester) {
  tester.view.physicalSize = const Size(420, 3000);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);
}

const _fields = {
  'donor_name': 'Budi',
  'item_name': 'Kemeja Batik',
  'quantity': '3',
};

void main() {
  setUp(AuthSession.clear);
  tearDown(AuthSession.clear);

  group('Donasi.fromJson', () {
    test('membaca semua kolom', () {
      final donasi = Donasi.fromJson(_donasiJson(photo: '/media/a.jpg'));

      expect(donasi.id, 1);
      expect(donasi.itemName, 'Kemeja Batik');
      expect(donasi.donationType, 'PAKAIAN');
      expect(donasi.donationTypeDisplay, 'Pakaian');
      expect(donasi.quantity, 3);
      expect(donasi.conditionDisplay, 'Layak Pakai');
      expect(donasi.city, 'Depok');
      expect(donasi.status, 'MENUNGGU');
      expect(donasi.statusDisplay, 'Menunggu Konfirmasi');
      expect(donasi.photo, '/media/a.jpg');
      expect(donasi.createdAt, DateTime.parse(_createdAt));
    });

    test('foto boleh kosong (null)', () {
      expect(Donasi.fromJson(_donasiJson()).photo, isNull);
    });
  });

  group('DonasiService.fetchDonasi', () {
    test('memanggil endpoint yang benar dan membaca daftar', () async {
      late http.Request sent;
      final client = MockClient((request) async {
        sent = request;
        return _json([_donasiJson(), _donasiJson(id: 2, itemName: 'Kain')]);
      });

      final list = await _withServer(
        client,
        () => DonasiService().fetchDonasi(),
      );

      expect(sent.method, 'GET');
      expect(sent.url.path, _path);
      // Kata kunci kosong tidak ikut dikirim.
      expect(sent.url.queryParameters.containsKey('q'), isFalse);
      expect(sent.headers['Accept'], 'application/json');
      expect(sent.headers.containsKey('Cookie'), isFalse);
      expect(list.map((d) => d.itemName), ['Kemeja Batik', 'Kain']);
    });

    test('mengirim kata kunci pencarian dan cookie login', () async {
      _loginAs();
      late http.Request sent;
      final client = MockClient((request) async {
        sent = request;
        return _json([]);
      });

      await _withServer(
        client,
        () => DonasiService().fetchDonasi(query: 'depok'),
      );

      expect(sent.url.queryParameters['q'], 'depok');
      expect(sent.headers['Cookie'], 'sessionid=sess456; csrftoken=tok123');
    });

    test('401 → minta login', () async {
      final client = MockClient((_) async => _json({'detail': 'x'}, 401));

      await expectLater(
        _withServer(client, () => DonasiService().fetchDonasi()),
        _errorContaining('Silakan login terlebih dahulu'),
      );
    });

    test('500 → pesan berisi kode HTTP', () async {
      final client = MockClient((_) async => http.Response('error', 500));

      await expectLater(
        _withServer(client, () => DonasiService().fetchDonasi()),
        _errorContaining('HTTP 500'),
      );
    });
  });

  group('DonasiService.createDonasi', () {
    test('mengirim form multipart dengan CSRF, Origin, dan Referer', () async {
      _loginAs();
      late http.Request sent;
      final client = MockClient((request) async {
        sent = request;
        return _json({'id': 9}, 201);
      });

      await _withServer(
        client,
        () => DonasiService().createDonasi(fields: _fields),
      );

      expect(sent.method, 'POST');
      expect(sent.url.path, _path);
      expect(sent.headers['Content-Type'], startsWith('multipart/form-data'));
      expect(sent.headers['Cookie'], 'sessionid=sess456; csrftoken=tok123');
      expect(sent.headers['X-CSRFToken'], 'tok123');
      expect(sent.headers['Origin'], 'https://rebatik.test');
      expect(sent.headers['Referer'], 'https://rebatik.test/');
      expect(sent.body, contains('name="donor_name"'));
      expect(sent.body, contains('Budi'));
      expect(sent.body, contains('name="item_name"'));
      expect(sent.body, isNot(contains('name="photo"')));
    });

    test('ikut mengirim foto bila dipilih', () async {
      late http.Request sent;
      final client = MockClient((request) async {
        sent = request;
        return _json({'id': 9}, 201);
      });
      final photo = XFile.fromData(
        Uint8List.fromList([1, 2, 3]),
        // Di Android/desktop/CI, nama file diambil dari `path`, bukan `name`.
        name: 'kemeja.jpg',
        path: 'kemeja.jpg',
      );

      await _withServer(
        client,
        () => DonasiService().createDonasi(fields: _fields, photo: photo),
      );

      expect(sent.body, contains('name="photo"'));
      expect(sent.body, contains('filename="kemeja.jpg"'));
    });

    test('foto lebih dari 5 MB ditolak sebelum dikirim', () async {
      var calls = 0;
      final client = MockClient((_) async {
        calls++;
        return _json({}, 201);
      });
      final bigPhoto = XFile.fromData(
        Uint8List(5 * 1024 * 1024 + 1),
        name: 'besar.jpg',
      );

      await expectLater(
        _withServer(
          client,
          () => DonasiService().createDonasi(fields: _fields, photo: bigPhoto),
        ),
        _errorContaining('maksimal 5 MB'),
      );
      expect(calls, 0);
    });

    test('400 → pesan error per kolom dari server', () async {
      final client = MockClient(
        (_) async => _json({
          'errors': {
            'email': [
              {'message': 'Masukkan email yang valid.'},
            ],
            'quantity': [
              {'message': 'Minimal 1.'},
            ],
          },
        }, 400),
      );

      await expectLater(
        _withServer(
          client,
          () => DonasiService().createDonasi(fields: _fields),
        ),
        throwsA(
          predicate((e) {
            final text = e.toString();
            return text.contains('email: Masukkan email yang valid.') &&
                text.contains('quantity: Minimal 1.');
          }, 'berisi semua error kolom'),
        ),
      );
    });

    test('401 → minta login', () async {
      final client = MockClient((_) async => _json({}, 401));

      await expectLater(
        _withServer(
          client,
          () => DonasiService().createDonasi(fields: _fields),
        ),
        _errorContaining('Silakan login terlebih dahulu'),
      );
    });

    test('403 → sesi atau CSRF tidak valid', () async {
      final client = MockClient((_) async => _json({}, 403));

      await expectLater(
        _withServer(
          client,
          () => DonasiService().createDonasi(fields: _fields),
        ),
        _errorContaining('CSRF tidak valid'),
      );
    });

    test('500 → pesan berisi kode HTTP', () async {
      final client = MockClient((_) async => http.Response('error', 500));

      await expectLater(
        _withServer(
          client,
          () => DonasiService().createDonasi(fields: _fields),
        ),
        _errorContaining('Gagal mengirim donasi (HTTP 500)'),
      );
    });
  });

  group('DonasiCard', () {
    testWidgets('menampilkan detail donasi', (tester) async {
      final donasi = Donasi.fromJson(_donasiJson());
      final date = donasi.createdAt.toLocal();

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(body: DonasiCard(donation: donasi)),
        ),
      );

      expect(find.text('Kemeja Batik'), findsOneWidget);
      expect(find.text('Pakaian • 3 pcs'), findsOneWidget);
      expect(find.text('Menunggu Konfirmasi'), findsOneWidget);
      expect(find.text('Kondisi: Layak Pakai'), findsOneWidget);
      expect(find.text('Lokasi: Depok'), findsOneWidget);
      expect(
        find.text('Diajukan: ${date.day}/${date.month}/${date.year}'),
        findsOneWidget,
      );
      // Tanpa foto, kartu menampilkan ikon pengganti.
      expect(find.byIcon(Icons.checkroom_rounded), findsOneWidget);
    });
  });

  group('DonasiHistoryPage', () {
    testWidgets('menampilkan daftar donasi dari API', (tester) async {
      _tallScreen(tester);
      final client = MockClient(
        (_) async => _json([
          _donasiJson(),
          _donasiJson(
            id: 2,
            itemName: 'Kain Sarung',
            status: 'SELESAI',
            statusDisplay: 'Selesai',
          ),
        ]),
      );

      await _withServer(client, () async {
        await tester.pumpWidget(const MaterialApp(home: DonasiHistoryPage()));
        await tester.pumpAndSettle();
      });

      expect(find.text('Jejak Kebaikanmu'), findsOneWidget);
      expect(find.byType(DonasiCard), findsNWidgets(2));
      expect(find.text('Kemeja Batik'), findsOneWidget);
      expect(find.text('Kain Sarung'), findsOneWidget);
      expect(find.text('Selesai'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('menampilkan pesan kosong bila belum ada donasi', (
      tester,
    ) async {
      _tallScreen(tester);
      final client = MockClient((_) async => _json([]));

      await _withServer(client, () async {
        await tester.pumpWidget(const MaterialApp(home: DonasiHistoryPage()));
        await tester.pumpAndSettle();
      });

      expect(find.text('Belum Ada Donasi'), findsOneWidget);
      expect(find.text('Mulai Berdonasi'), findsOneWidget);
    });

    testWidgets('pencarian mengirim kata kunci dan bisa dihapus', (
      tester,
    ) async {
      _tallScreen(tester);
      final queries = <String?>[];
      final client = MockClient((request) async {
        final q = request.url.queryParameters['q'];
        queries.add(q);
        return _json(q == null ? [_donasiJson()] : []);
      });

      await _withServer(client, () async {
        await tester.pumpWidget(const MaterialApp(home: DonasiHistoryPage()));
        await tester.pumpAndSettle();

        await tester.enterText(find.byType(TextField), 'bandung');
        await tester.tap(find.byTooltip('Cari donasi'));
        await tester.pumpAndSettle();

        expect(find.text('Donasi Tidak Ditemukan'), findsOneWidget);

        await tester.tap(find.text('Hapus Pencarian'));
        await tester.pumpAndSettle();
      });

      expect(queries, [null, 'bandung', null]);
      expect(find.text('Kemeja Batik'), findsOneWidget);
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
            : _json([_donasiJson()]);
      });

      await _withServer(client, () async {
        await tester.pumpWidget(const MaterialApp(home: DonasiHistoryPage()));
        await tester.pumpAndSettle();

        expect(find.text('Gagal Memuat Donasi'), findsOneWidget);
        expect(find.textContaining('HTTP 500'), findsOneWidget);

        await tester.tap(find.text('Coba Lagi'));
        await tester.pumpAndSettle();
      });

      expect(calls, 2);
      expect(find.text('Gagal Memuat Donasi'), findsNothing);
      expect(find.text('Kemeja Batik'), findsOneWidget);
    });
  });

  group('DonasiFormPage', () {
    Finder field(String label) => find.widgetWithText(TextFormField, label);

    testWidgets('langkah 1 menolak isian kosong', (tester) async {
      _tallScreen(tester);
      await tester.pumpWidget(const MaterialApp(home: DonasiFormPage()));

      expect(find.text('LANGKAH 1 DARI 3'), findsOneWidget);
      expect(find.text('Informasi Donatur'), findsOneWidget);

      await tester.tap(find.text('Lanjutkan'));
      await tester.pumpAndSettle();

      expect(find.text('Nama Donatur wajib diisi.'), findsOneWidget);
      expect(find.text('LANGKAH 1 DARI 3'), findsOneWidget);
    });

    testWidgets('langkah 1 menolak WhatsApp dan email yang salah', (
      tester,
    ) async {
      _tallScreen(tester);
      await tester.pumpWidget(const MaterialApp(home: DonasiFormPage()));

      await tester.enterText(field('Nomor WhatsApp'), 'abc');
      await tester.enterText(field('Email'), 'bukan-email');
      await tester.tap(find.text('Lanjutkan'));
      await tester.pumpAndSettle();

      expect(find.text('Nomor WhatsApp tidak valid.'), findsOneWidget);
      expect(find.text('Email tidak valid.'), findsOneWidget);
    });

    testWidgets('isian benar lanjut ke langkah 2 dan bisa kembali', (
      tester,
    ) async {
      _tallScreen(tester);
      await tester.pumpWidget(const MaterialApp(home: DonasiFormPage()));

      await tester.enterText(field('Nama Donatur'), 'Budi');
      await tester.enterText(field('Nomor WhatsApp'), '081234567890');
      await tester.enterText(field('Email'), 'budi@example.com');
      await tester.enterText(field('Kota/Kabupaten'), 'Depok');
      await tester.enterText(field('Alamat Lengkap'), 'Jl. Margonda 1');
      await tester.tap(find.text('Lanjutkan'));
      await tester.pumpAndSettle();

      expect(find.text('LANGKAH 2 DARI 3'), findsOneWidget);
      expect(find.text('Detail Barang'), findsOneWidget);

      await tester.tap(find.text('Kembali'));
      await tester.pumpAndSettle();

      expect(find.text('LANGKAH 1 DARI 3'), findsOneWidget);
    });
  });
}
