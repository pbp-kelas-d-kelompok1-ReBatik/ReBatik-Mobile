import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'package:rebatik_mobile/screens/auth/services/auth_service.dart';
import 'package:rebatik_mobile/screens/batik_story/batik_story_form_page.dart';
import 'package:rebatik_mobile/screens/batik_story/batik_story_page.dart';
import 'package:rebatik_mobile/screens/batik_story/models/story_motif.dart';
import 'package:rebatik_mobile/screens/batik_story/services/batik_story_service.dart';
import 'package:rebatik_mobile/screens/batik_story/utils/story_text.dart';

const _parang = {
  'id': '11111111-1111-1111-1111-111111111111',
  'nama': 'Parang Rusak',
  'asal': 'YOGYAKARTA',
  'asal_display': 'Yogyakarta',
  'deskripsi': 'Motif klasik keraton.',
  'filosofi': 'Simbol perjuangan.',
  'gambar_url': '',
  'favorite_count': 3,
  'is_favorited': false,
};

const _mega = {
  'id': '22222222-2222-2222-2222-222222222222',
  'nama': 'Mega Mendung',
  'asal': 'CIREBON',
  'asal_display': 'Cirebon',
  'deskripsi': 'Awan bergradasi.',
  'filosofi': 'Kesabaran.',
  'gambar_url': '',
  'favorite_count': 0,
  'is_favorited': false,
};

const _origins = [
  {'value': 'CIREBON', 'label': 'Cirebon'},
  {'value': 'YOGYAKARTA', 'label': 'Yogyakarta'},
];

http.Response _json(Object body, [int status = 200]) => http.Response(
  jsonEncode(body),
  status,
  headers: {'content-type': 'application/json; charset=utf-8'},
);

/// Server palsu: daftar motif (dengan filter q), origins, dan favorit.
MockClient _fakeServer(List<http.Request> log) {
  return MockClient((request) async {
    log.add(request);
    final path = request.url.path;
    if (path.endsWith('/origins/')) return _json(_origins);
    if (path.endsWith('/favorite/')) {
      return _json({..._parang, 'favorite_count': 4, 'is_favorited': true});
    }
    if (path.endsWith('/motifs/') && request.method == 'POST') {
      return _json({..._mega, 'nama': 'Kawung'}, 201);
    }
    if (path.endsWith('/motifs/')) {
      final q = (request.url.queryParameters['q'] ?? '').toLowerCase();
      final all = [_parang, _mega];
      return _json([
        for (final item in all)
          if ((item['nama'] as String).toLowerCase().contains(q)) item,
      ]);
    }
    return _json({'detail': 'Tidak ditemukan.'}, 404);
  });
}

void _tallScreen(WidgetTester tester) {
  tester.view.physicalSize = const Size(420, 6000);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);
}

void _loginAs({bool staff = false}) {
  AuthSession.current = AuthUser(username: staff ? 'staff' : 'budi', isStaff: staff);
  AuthSession.sessionId = 'sess456';
  AuthSession.csrfToken = 'tok123';
}

void main() {
  setUp(AuthSession.clear);
  tearDown(AuthSession.clear);

  group('model dan helper', () {
    test('StoryMotif dibaca dari JSON API', () {
      final motif = StoryMotif.fromJson(_parang);

      expect(motif.id, '11111111-1111-1111-1111-111111111111');
      expect(motif.name, 'Parang Rusak');
      expect(motif.originDisplay, 'Yogyakarta');
      expect(motif.imageUrl, isNull);
      expect(motif.favoriteCount, 3);
      expect(motif.isFavorited, isFalse);

      final liked = motif.copyWith(favoriteCount: 4, isFavorited: true);
      expect(liked.favoriteCount, 4);
      expect(liked.isFavorited, isTrue);
      expect(liked.name, 'Parang Rusak');
    });

    test('locationLabel memakai Nusantara bila daerah kosong', () {
      final motif = StoryMotif.fromJson({..._parang, 'asal_display': ''});
      expect(motif.locationLabel, 'Nusantara');
    });

    test('StoryOrigin.labelOf mencari label dari kode', () {
      final origins = [for (final o in _origins) StoryOrigin.fromJson(o)];
      expect(StoryOrigin.labelOf(origins, 'CIREBON'), 'Cirebon');
      expect(StoryOrigin.labelOf(origins, 'ATLANTIS'), isNull);
    });

    test('firstSentence mengambil kalimat pertama dan memotong yang panjang', () {
      expect(firstSentence('Simbol kesucian. Juga keseimbangan.'), 'Simbol kesucian.');
      expect(firstSentence('  tanpa titik  '), 'tanpa titik');
      expect(firstSentence(''), '');
      final long = '${'kata ' * 40}selesai.';
      final cut = firstSentence(long, maxChars: 20);
      expect(cut.endsWith('…'), isTrue);
      expect(cut.length, lessThanOrEqualTo(21));
    });

    test('truncateWords memotong seperti truncatewords Django', () {
      expect(truncateWords('satu dua tiga', 5), 'satu dua tiga');
      expect(truncateWords('satu dua tiga empat', 2), 'satu dua …');
      expect(truncateWords('   ', 3), '');
    });
  });

  group('BatikStoryService', () {
    test('fetchMotifs mengirim q, asal, sort dan cookie sesi', () async {
      _loginAs();
      final log = <http.Request>[];
      final service = BatikStoryService(client: _fakeServer(log));

      final motifs = await service.fetchMotifs(
        query: ' parang ',
        origin: 'YOGYAKARTA',
        sort: 'nama_desc',
      );

      expect(motifs.single.name, 'Parang Rusak');
      final sent = log.single;
      expect(sent.url.path, '/api/v1/batik-story/motifs/');
      expect(sent.url.queryParameters, {
        'q': 'parang',
        'asal': 'YOGYAKARTA',
        'sort': 'nama_desc',
      });
      expect(sent.headers['Cookie'], contains('sessionid=sess456'));
      expect(sent.headers.containsKey('X-CSRFToken'), isFalse);
    });

    test('parameter kosong tidak ikut dikirim', () async {
      final log = <http.Request>[];
      await BatikStoryService(client: _fakeServer(log)).fetchMotifs();
      expect(log.single.url.queryParameters, {'sort': 'nama_asc'});
    });

    test('toggleFavorite mengirim CSRF, Origin, dan Referer', () async {
      _loginAs();
      final log = <http.Request>[];
      final service = BatikStoryService(client: _fakeServer(log));

      final motif = await service.toggleFavorite(_parang['id']! as String);

      expect(motif.isFavorited, isTrue);
      expect(motif.favoriteCount, 4);
      final sent = log.single;
      expect(sent.method, 'POST');
      expect(sent.url.path, '/api/v1/batik-story/motifs/${_parang['id']}/favorite/');
      expect(sent.headers['X-CSRFToken'], 'tok123');
      expect(sent.headers['Origin'], startsWith('https://'));
      expect(sent.headers['Referer'], endsWith('/'));
      expect(sent.headers['Cookie'], contains('csrftoken=tok123'));
    });

    test('createMotif mengirim JSON dan updateMotif memakai PATCH', () async {
      _loginAs(staff: true);
      final log = <http.Request>[];
      final service = BatikStoryService(client: _fakeServer(log));
      const draft = StoryMotifDraft(
        name: 'Kawung',
        origin: 'SOLO',
        description: 'Bulatan.',
        philosophy: 'Kesucian.',
      );

      await service.createMotif(draft);

      expect(log.single.method, 'POST');
      expect(jsonDecode(log.single.body), {
        'nama': 'Kawung',
        'asal': 'SOLO',
        'deskripsi': 'Bulatan.',
        'filosofi': 'Kesucian.',
      });
      expect(log.single.headers['Content-Type'], contains('application/json'));

      final patchLog = <http.Request>[];
      final patcher = BatikStoryService(
        client: MockClient((request) async {
          patchLog.add(request);
          return _json(_parang);
        }),
      );
      await patcher.updateMotif('abc', draft);
      expect(patchLog.single.method, 'PATCH');
      expect(patchLog.single.url.path, '/api/v1/batik-story/motifs/abc/');
    });

    test('deleteMotif menerima 204 tanpa isi', () async {
      _loginAs(staff: true);
      final service = BatikStoryService(
        client: MockClient((_) async => http.Response('', 204)),
      );
      await service.deleteMotif('abc');
    });

    test('403 menjadi pesan yang bisa ditampilkan', () async {
      final service = BatikStoryService(
        client: MockClient(
          (_) async => _json({'detail': 'Hanya staff yang dapat mengelola cerita batik.'}, 403),
        ),
      );

      expect(
        () => service.deleteMotif('abc'),
        throwsA(
          isA<BatikStoryException>()
              .having((e) => e.statusCode, 'statusCode', 403)
              .having((e) => e.message, 'message', contains('staff')),
        ),
      );
    });

    test('400 membawa pesan error per field', () async {
      final service = BatikStoryService(
        client: MockClient(
          (_) async => _json({
            'nama': ['Nama motif tidak boleh kosong.'],
          }, 400),
        ),
      );

      try {
        await service.createMotif(
          const StoryMotifDraft(name: ' ', origin: 'SOLO', description: 'a', philosophy: 'b'),
        );
        fail('seharusnya melempar BatikStoryException');
      } on BatikStoryException catch (e) {
        expect(e.fieldErrors, {'nama': 'Nama motif tidak boleh kosong.'});
        expect(e.message, 'Nama motif tidak boleh kosong.');
      }
    });

    test('gagal terhubung menjadi pesan ramah', () async {
      final service = BatikStoryService(
        client: MockClient((_) async => throw Exception('offline')),
      );
      expect(
        service.fetchOrigins,
        throwsA(
          isA<BatikStoryException>().having(
            (e) => e.message,
            'message',
            contains('Tidak dapat terhubung'),
          ),
        ),
      );
    });
  });

  group('BatikStoryPage', () {
    Future<List<http.Request>> pumpPage(WidgetTester tester) async {
      _tallScreen(tester);
      final log = <http.Request>[];
      await tester.pumpWidget(
        MaterialApp(
          home: BatikStoryPage(
            service: BatikStoryService(client: _fakeServer(log)),
          ),
        ),
      );
      await tester.pumpAndSettle();
      return log;
    }

    testWidgets('menampilkan hero, kartu motif dari API, dan jumlah cerita', (
      tester,
    ) async {
      await pumpPage(tester);

      expect(find.text('Parang Rusak'), findsOneWidget);
      expect(find.text('Mega Mendung'), findsOneWidget);
      expect(find.text('2 Cerita'), findsOneWidget);
      // Teks status hanya muncul saat ada pencarian atau filter aktif.
      expect(find.textContaining('Menampilkan'), findsNothing);
      expect(find.text('Baca Cerita'), findsNWidgets(2));
      // Tamu tidak melihat aksi staff.
      expect(find.text('Edit'), findsNothing);
      expect(find.text('Tambahkan Motif Batik'), findsNothing);
    });

    testWidgets('pencarian memanggil API dengan q setelah debounce', (tester) async {
      final log = await pumpPage(tester);

      await tester.enterText(find.byType(TextField), 'mega');
      await tester.pump(const Duration(milliseconds: 350));
      await tester.pumpAndSettle();

      expect(log.last.url.queryParameters['q'], 'mega');
      expect(find.text('Mega Mendung'), findsOneWidget);
      expect(find.text('Parang Rusak'), findsNothing);
      expect(find.textContaining('kata kunci “mega”'), findsOneWidget);
    });

    testWidgets('pencarian tanpa hasil menampilkan empty state', (tester) async {
      await pumpPage(tester);

      await tester.enterText(find.byType(TextField), 'zzz');
      await tester.pump(const Duration(milliseconds: 350));
      await tester.pumpAndSettle();

      expect(find.text('Motif tidak ditemukan'), findsOneWidget);
      expect(find.text('Parang Rusak'), findsNothing);
    });

    testWidgets('tamu menekan favorit diarahkan untuk masuk', (tester) async {
      final log = await pumpPage(tester);

      await tester.tap(find.byIcon(Icons.favorite_border).first);
      await tester.pump();

      expect(find.text('Masuk dulu untuk menyukai motif batik.'), findsOneWidget);
      expect(log.where((r) => r.method == 'POST'), isEmpty);
    });

    testWidgets('pengguna login dapat menyukai motif', (tester) async {
      _loginAs();
      final log = await pumpPage(tester);

      await tester.tap(find.byIcon(Icons.favorite_border).first);
      await tester.pumpAndSettle();

      expect(log.where((r) => r.method == 'POST'), hasLength(1));
      expect(find.byIcon(Icons.favorite), findsOneWidget);
      expect(find.text('4'), findsOneWidget);
    });

    testWidgets('staff melihat Edit, Hapus, dan kartu tambah motif', (tester) async {
      _loginAs(staff: true);
      await pumpPage(tester);

      expect(find.text('Edit'), findsNWidgets(2));
      expect(find.text('Hapus'), findsNWidgets(2));
      expect(find.text('Tambahkan Motif Batik'), findsOneWidget);
    });

    testWidgets('tamu menekan Baca Cerita diminta masuk dulu', (tester) async {
      await pumpPage(tester);

      await tester.tap(find.text('Baca Cerita').first);
      await tester.pumpAndSettle();

      expect(
        find.text('Masuk dulu untuk membaca cerita batik.'),
        findsOneWidget,
      );
      expect(find.text('Makna'), findsNothing);
    });

    testWidgets('Baca Cerita membuka detail dengan Sejarah, Filosofi, Makna', (
      tester,
    ) async {
      _loginAs();
      await pumpPage(tester);

      await tester.tap(find.text('Baca Cerita').first);
      await tester.pumpAndSettle();

      // 'Sejarah' muncul di tab dan sebagai judul isi tab yang aktif.
      expect(find.text('Sejarah'), findsNWidgets(2));
      expect(find.text('Filosofi'), findsWidgets);
      expect(find.text('Makna'), findsOneWidget);
      expect(find.text('Motif klasik keraton.'), findsOneWidget);
    });

    testWidgets('tab Filosofi di detail menampilkan filosofi motif', (
      tester,
    ) async {
      _loginAs();
      await pumpPage(tester);

      await tester.tap(find.text('Baca Cerita').first);
      await tester.pumpAndSettle();
      // Kutipan di atas tab juga memuat filosofi, jadi sebelum pindah tab
      // teks itu baru muncul satu kali.
      expect(find.text('Simbol perjuangan.'), findsOneWidget);

      await tester.tap(find.widgetWithText(InkWell, 'Filosofi'));
      await tester.pumpAndSettle();

      expect(find.text('Simbol perjuangan.'), findsNWidgets(2));
      expect(find.text('Motif klasik keraton.'), findsNothing);
    });
  });

  group('Pop up waktu baca', () {
    Finder popupImage() => find.byWidgetPredicate(
      (w) =>
          w is Image &&
          w.image is AssetImage &&
          (w.image as AssetImage).assetName.contains('reading-popup'),
    );

    Future<void> openDetail(WidgetTester tester) async {
      _loginAs();
      _tallScreen(tester);
      await tester.pumpWidget(
        MaterialApp(
          home: BatikStoryPage(
            service: BatikStoryService(client: _fakeServer([])),
          ),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Baca Cerita').first);
      await tester.pumpAndSettle();
    }

    testWidgets('belum muncul sebelum 2 menit', (tester) async {
      await openDetail(tester);

      await tester.pump(const Duration(seconds: 119));

      expect(popupImage(), findsNothing);
    });

    testWidgets('muncul setelah 2 menit, bisa ditutup, dan hanya sekali', (
      tester,
    ) async {
      await openDetail(tester);

      await tester.pump(const Duration(minutes: 2));
      await tester.pumpAndSettle();
      expect(popupImage(), findsOneWidget);

      // Tombol "Tutup" ada di bawah tengah gambar.
      final rect = tester.getRect(popupImage());
      await tester.tapAt(Offset(rect.center.dx, rect.top + rect.height * 0.93));
      await tester.pumpAndSettle();
      expect(popupImage(), findsNothing);

      await tester.pump(const Duration(minutes: 3));
      await tester.pumpAndSettle();
      expect(popupImage(), findsNothing);
    });
  });

  group('BatikStoryFormPage', () {
    testWidgets('menolak isian kosong', (tester) async {
      _tallScreen(tester);
      _loginAs(staff: true);
      await tester.pumpWidget(
        MaterialApp(
          home: BatikStoryFormPage(
            origins: [for (final o in _origins) StoryOrigin.fromJson(o)],
            service: BatikStoryService(client: _fakeServer([])),
          ),
        ),
      );

      await tester.tap(find.text('Simpan Motif Batik'));
      await tester.pumpAndSettle();

      expect(find.text('Nama motif wajib diisi.'), findsOneWidget);
      expect(find.text('Asal daerah wajib dipilih.'), findsOneWidget);
      expect(find.text('Deskripsi wajib diisi.'), findsOneWidget);
      expect(find.text('Filosofi wajib diisi.'), findsOneWidget);
    });

    testWidgets('menyimpan motif baru lalu kembali ke halaman sebelumnya', (
      tester,
    ) async {
      _tallScreen(tester);
      _loginAs(staff: true);
      final log = <http.Request>[];
      final service = BatikStoryService(client: _fakeServer(log));
      final origins = [for (final o in _origins) StoryOrigin.fromJson(o)];
      bool? result;

      await tester.pumpWidget(
        MaterialApp(
          home: Builder(
            builder: (context) => Scaffold(
              body: Center(
                child: ElevatedButton(
                  onPressed: () async {
                    result = await Navigator.of(context).push<bool>(
                      MaterialPageRoute<bool>(
                        builder: (_) => BatikStoryFormPage(origins: origins, service: service),
                      ),
                    );
                  },
                  child: const Text('buka form'),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('buka form'));
      await tester.pumpAndSettle();

      await tester.enterText(
        find.widgetWithText(TextFormField, 'Nama Motif Batik'),
        'Kawung',
      );
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Deskripsi Singkat'),
        'Motif bulatan.',
      );
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Filosofi dan Makna'),
        'Kesucian dan keadilan.',
      );
      await tester.tap(find.text('Pilih asal daerah'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Cirebon'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Simpan Motif Batik'));
      await tester.pumpAndSettle();

      final post = log.singleWhere((r) => r.method == 'POST');
      expect(jsonDecode(post.body), {
        'nama': 'Kawung',
        'asal': 'CIREBON',
        'deskripsi': 'Motif bulatan.',
        'filosofi': 'Kesucian dan keadilan.',
      });
      expect(result, isTrue);
      expect(find.text('buka form'), findsOneWidget);
    });
  });
}
