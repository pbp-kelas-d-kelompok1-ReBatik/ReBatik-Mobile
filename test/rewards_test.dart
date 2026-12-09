import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:rebatik_mobile/core/theme/app_theme.dart';
import 'package:rebatik_mobile/core/widgets/primary_action_button.dart';
import 'package:rebatik_mobile/screens/auth/services/auth_service.dart';
import 'package:rebatik_mobile/screens/rewards/rewards_page.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    AuthSession.clear();
  });

  testWidgets('Ringkasan mempratinjau voucher dan transaksi dari API', (
    tester,
  ) {
    _signIn();
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(320, 844);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);
    final vouchers = [
      _voucher(1, 'Belanja Hemat'),
      _voucher(2, 'Pilihan Perca'),
      _voucher(3, 'Voucher Ketiga'),
    ];
    final transactions = [
      _transaction('Tukar voucher: Python', -2),
      _transaction('Upcycling selesai', 60),
      _transaction('Donasi kain terverifikasi', 100),
      _transaction('Transaksi keempat', 25),
    ];
    return http.runWithClient(
      () async {
        await _openRewards(tester);
        await tester.pumpAndSettle();

        expect(find.text('Belanja Hemat'), findsOneWidget);
        expect(find.text('Pilihan Perca'), findsOneWidget);
        expect(find.text('Diskon Rp8.000'), findsNWidgets(2));
        expect(find.text('2 poin · Kuota 63'), findsNWidgets(2));
        expect(find.text('Voucher Ketiga'), findsNothing);
        expect(find.text('Tukar voucher: Python'), findsOneWidget);
        expect(find.text('−2'), findsOneWidget);
        expect(find.text('Donasi kain terverifikasi'), findsOneWidget);
        expect(find.text('Transaksi keempat'), findsNothing);

        final catalog = find.text('Lihat semua voucher →');
        await tester.ensureVisible(catalog);
        await tester.pumpAndSettle();
        await tester.tap(catalog);
        await tester.pumpAndSettle();
        expect(find.text('Voucher Ketiga'), findsOneWidget);

        await tester.tap(find.text('Ringkasan'));
        await tester.pumpAndSettle();
        final history = find.text('Lihat riwayat →');
        await tester.ensureVisible(history);
        await tester.pumpAndSettle();
        await tester.tap(history);
        await tester.pumpAndSettle();
        expect(find.text('Saldo tersedia · 1.600 poin'), findsOneWidget);
        expect(find.text('Transaksi keempat'), findsOneWidget);
        expect(tester.takeException(), isNull);
      },
      () => MockClient((request) async {
        expect(request.method, 'GET');
        expect(request.headers['cookie'], 'sessionid=test-session');
        return switch (request.url.path) {
          '/api/v1/rewards/overview/' => _overviewResponse({
            'featured_vouchers': vouchers,
            'recent_transactions': transactions,
          }),
          '/api/v1/rewards/catalog/' => http.Response(
            jsonEncode(vouchers),
            200,
          ),
          '/api/v1/rewards/history/' => http.Response(
            jsonEncode({'next': null, 'results': transactions}),
            200,
          ),
          _ => throw StateError('Unexpected request ${request.url.path}'),
        };
      }),
    );
  });

  testWidgets('Kartu voucher memerlukan saldo tersedia yang cukup', (
    tester,
  ) async {
    _signIn();
    final overview = Completer<http.Response>();
    final vouchers = [
      _voucher(1, 'Poin pas'),
      {..._voucher(2, 'Poin kurang'), 'points_required': 3},
    ];

    Iterable<VoidCallback?> actions() => tester
        .widgetList<PrimaryActionButton>(find.byType(PrimaryActionButton))
        .map((button) => button.onPressed);

    await http.runWithClient(
      () async {
        await _openRewards(tester);
        await tester.tap(find.text('Katalog'));
        await tester.pumpAndSettle();
        expect(actions(), [isNull, isNull]);

        overview.complete(
          _overviewResponse({
            'available_points': 2,
            'featured_vouchers': vouchers,
          }),
        );
        await tester.pumpAndSettle();
        expect(actions(), [isNotNull, isNull]);

        await tester.tap(find.text('Ringkasan'));
        await tester.pumpAndSettle();
        expect(actions(), [isNotNull, isNull]);
      },
      () => MockClient((request) async {
        expect(request.method, 'GET');
        return switch (request.url.path) {
          '/api/v1/rewards/overview/' => overview.future,
          '/api/v1/rewards/catalog/' => http.Response(
            jsonEncode(vouchers),
            200,
          ),
          _ => throw StateError('Unexpected request ${request.url.path}'),
        };
      }),
    );
  });

  testWidgets(
    'Tukar poin mengonfirmasi lalu memuat saldo, kuota, dan voucher',
    (tester) async {
      _signIn();
      AuthSession.csrfToken = 'test-csrf';
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(320, 844);
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(tester.view.resetPhysicalSize);

      final voucher = _voucher(1, 'Belanja Hemat');
      final redemption = {
        'reward': voucher,
        'points_spent': 2,
        'discount_value_snapshot': '8000.00',
        'voucher_code': 'RB-SGXZ43',
        'status': 'FULFILLED',
        'voucher_status': 'AVAILABLE',
        'redeemed_at': '2026-11-21T12:00:00',
      };
      final post = Completer<http.Response>();
      var postCount = 0;
      var redeemed = false;
      final requests = <String>[];

      Future<void> tap(String label) async {
        final target = find.text(label).first;
        await tester.ensureVisible(target);
        await tester.pumpAndSettle();
        await tester.tap(target);
        await tester.pumpAndSettle();
      }

      await http.runWithClient(
        () async {
          await _openRewards(tester);
          await tester.pumpAndSettle();
          await tap('Tukar poin');
          expect(
            find.text('Sisa setelah penukaran · 1.598 poin'),
            findsOneWidget,
          );
          await tap('Batal');
          expect(postCount, 0);

          await tap('Tukar poin');
          await tap('Konfirmasi dan tukar');
          expect(find.text('Kuota voucher berubah.'), findsOneWidget);
          expect(find.text('Penukaran Berhasil!'), findsNothing);

          final confirm = find.text('Konfirmasi dan tukar');
          await tester.tap(confirm);
          await tester.tap(confirm);
          await tester.pumpAndSettle();
          expect(postCount, 2);
          expect(find.text('Sedang menukar…'), findsOneWidget);

          redeemed = true;
          post.complete(
            http.Response(
              jsonEncode({'redemption': redemption, 'available_points': 1598}),
              201,
            ),
          );
          await tester.pumpAndSettle();
          expect(find.text('Penukaran Berhasil!'), findsOneWidget);
          expect(find.text('RB-SGXZ43'), findsOneWidget);
          await tap('Lihat Voucher Saya');
          expect(find.text('Diskon Rp8.000 · Belum digunakan'), findsOneWidget);
          expect(find.text('RB-SGXZ43'), findsOneWidget);

          await tap('Katalog');
          expect(find.text('2 poin · Kuota 62'), findsOneWidget);
          await tap('Ringkasan');
          expect(find.text('1.598 poin'), findsOneWidget);
          expect(find.text('Tukar voucher: Belanja Hemat'), findsOneWidget);
          expect(
            requests.where((path) => path.endsWith('/catalog/')),
            hasLength(2),
          );
          expect(tester.takeException(), isNull);
        },
        () => MockClient((request) async {
          final path = request.url.path;
          requests.add(path);
          expect(
            request.headers['cookie'],
            'sessionid=test-session; csrftoken=test-csrf',
          );
          if (path.endsWith('/redeem/')) {
            expect(path, '/api/v1/rewards/catalog/1/redeem/');
            expect(request.method, 'POST');
            expect(request.headers['x-csrftoken'], 'test-csrf');
            expect(request.headers['origin'], request.url.origin);
            expect(request.headers['referer'], '${request.url.origin}/');
            postCount++;
            if (postCount == 1) {
              return http.Response(
                jsonEncode({'detail': 'Kuota voucher berubah.'}),
                400,
              );
            }
            return post.future;
          }
          expect(request.method, 'GET');
          final catalog = [
            {...voucher, 'stock': redeemed ? 62 : 63},
          ];
          return switch (path) {
            '/api/v1/rewards/overview/' => _overviewResponse({
              'featured_vouchers': catalog,
              if (redeemed) 'available_points': 1598,
              if (redeemed)
                'recent_transactions': [
                  _transaction('Tukar voucher: Belanja Hemat', -2),
                ],
            }),
            '/api/v1/rewards/catalog/' => http.Response(
              jsonEncode(catalog),
              200,
            ),
            '/api/v1/rewards/vouchers/' => http.Response(
              jsonEncode([redemption]),
              200,
            ),
            _ => throw StateError('Unexpected request $path'),
          };
        }),
      );
    },
  );

  testWidgets(
    'Tamu dapat membuka Rewards tanpa meminta saldo',
    (tester) => http.runWithClient(() async {
      await _openRewards(tester);
      expect(find.text('Masuk untuk melihat saldo dan level'), findsOneWidget);
      expect(find.byType(LinearProgressIndicator), findsNothing);
    }, () => MockClient((_) async => throw StateError('Unexpected request'))),
  );

  testWidgets('Saldo dan progres menggunakan data API yang berbeda', (tester) {
    _signIn();
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(320, 844);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);

    final response = Completer<http.Response>();
    return http.runWithClient(
      () async {
        await _openRewards(tester);
        expect(find.text('Memuat saldo dan level…'), findsOneWidget);
        response.complete(_overviewResponse());
        await tester.pumpAndSettle();

        expect(find.text('1.600 poin'), findsOneWidget);
        expect(find.text('Penenun Mahir'), findsOneWidget);
        expect(find.text('2 kg'), findsOneWidget);
        expect(find.text('Cara Mendapatkan Poin'), findsOneWidget);
        expect(
          find.text('Poin masuk ke akun setelah donasi diverifikasi.'),
          findsOneWidget,
        );
        expect(
          find.text('Menuju Penenun Ahli · 500 / 3.000 poin'),
          findsOneWidget,
        );
        final progress = tester.widget<LinearProgressIndicator>(
          find.byType(LinearProgressIndicator),
        );
        expect(progress.value, 0.17);
        expect(progress.semanticsLabel, contains('Total diperoleh 2.500 poin'));
        final guide = find.text('Cara Mendapatkan Poin');
        await tester.ensureVisible(guide);
        await tester.pumpAndSettle();
        await tester.tap(guide);
        await tester.pumpAndSettle();
        expect(
          find.text('Poin masuk ke akun setelah donasi diverifikasi.'),
          findsNothing,
        );
        expect(tester.takeException(), isNull);
      },
      () => MockClient((request) {
        expect(request.method, 'GET');
        expect(request.url.path, '/api/v1/rewards/overview/');
        expect(request.headers['cookie'], 'sessionid=test-session');
        return response.future;
      }),
    );
  });

  testWidgets('Saldo bisa dimuat ulang dan level tertinggi ditampilkan', (
    tester,
  ) {
    _signIn();
    var requests = 0;
    return http.runWithClient(
      () async {
        await _openRewards(tester);
        await tester.pumpAndSettle();
        expect(
          find.text('Saldo dan level tidak dapat dimuat.'),
          findsOneWidget,
        );
        final retry = find.text('Coba lagi');
        await tester.ensureVisible(retry);
        await tester.pumpAndSettle();
        await tester.tap(retry);
        await tester.pumpAndSettle();

        expect(requests, 2);
        expect(
          find.text('Kamu sudah mencapai level tertinggi.'),
          findsOneWidget,
        );
        final progress = tester.widget<LinearProgressIndicator>(
          find.byType(LinearProgressIndicator),
        );
        expect(progress.value, 1);
      },
      () => MockClient((_) async {
        requests++;
        if (requests == 1) return http.Response('', 503);
        return _overviewResponse({
          'lifetime_points': 5000,
          'current_level': 'Penenun Ahli',
          'next_level': null,
          'level_progress': 0,
          'level_target': 0,
          'level_progress_percent': 100,
        });
      }),
    );
  });

  testWidgets(
    'Tarik ke bawah memuat ulang Ringkasan, Katalog, dan Voucher Saya',
    (tester) async {
      _signIn();
      var overviewReads = 0;
      var catalogReads = 0;
      var voucherReads = 0;
      final voucher = _voucher(1, 'Voucher baru');

      await http.runWithClient(
        () async {
          await _openRewards(tester);
          await tester.pumpAndSettle();
          expect(find.text('1.600 poin'), findsOneWidget);
          await _pullToRefresh(tester);
          expect(find.text('1.601 poin'), findsOneWidget);

          await tester.tap(find.text('Katalog'));
          await tester.pumpAndSettle();
          expect(find.text('Voucher lama'), findsOneWidget);
          await _pullToRefresh(tester);
          expect(find.text('Voucher baru'), findsOneWidget);
          expect(find.text('Voucher lama'), findsNothing);

          await tester.tap(find.text('Voucher Saya').last);
          await tester.pumpAndSettle();
          expect(find.text('Belum ada voucher.'), findsOneWidget);
          await _pullToRefresh(tester);
          expect(find.text('RB-BARU'), findsOneWidget);
          expect([overviewReads, catalogReads, voucherReads], [3, 2, 2]);
        },
        () => MockClient((request) async {
          expect(request.method, 'GET');
          expect(request.headers['cookie'], 'sessionid=test-session');
          switch (request.url.path) {
            case '/api/v1/rewards/overview/':
              return _overviewResponse({
                'available_points': 1600 + overviewReads++,
              });
            case '/api/v1/rewards/catalog/':
              return http.Response(
                jsonEncode([
                  if (catalogReads++ == 0)
                    _voucher(1, 'Voucher lama')
                  else
                    voucher,
                ]),
                200,
              );
            case '/api/v1/rewards/vouchers/':
              return http.Response(
                jsonEncode([
                  if (voucherReads++ > 0)
                    {
                      'reward': voucher,
                      'points_spent': 2,
                      'discount_value_snapshot': '8000.00',
                      'voucher_code': 'RB-BARU',
                      'status': 'FULFILLED',
                      'voucher_status': 'AVAILABLE',
                      'redeemed_at': '2026-11-21T12:00:00',
                    },
                ]),
                200,
              );
            default:
              throw StateError('Unexpected request ${request.url.path}');
          }
        }),
      );
    },
  );

  testWidgets(
    'Riwayat memuat halaman berikutnya dan kembali ke halaman pertama saat disegarkan',
    (tester) async {
      _signIn();
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(320, 844);
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(tester.view.resetPhysicalSize);
      final pages = <String?>[];
      await http.runWithClient(
        () async {
          await tester.pumpWidget(
            MaterialApp(
              theme: AppTheme.light,
              home: const RewardsPage(openHistory: true),
            ),
          );
          await tester.pumpAndSettle();

          expect(find.text('Saldo tersedia · 1.600 poin'), findsOneWidget);
          expect(find.text('Tukar voucher: Python'), findsOneWidget);
          expect(find.text('21 Nov 2026'), findsOneWidget);
          expect(find.text('−2'), findsOneWidget);

          final more = find.text('Muat lagi');
          await tester.ensureVisible(more);
          await tester.pumpAndSettle();
          await tester.tap(more);
          await tester.pumpAndSettle();
          expect(pages, ['1', '2']);
          expect(find.text('Tukar voucher: Python'), findsOneWidget);
          expect(find.text('Donasi kain terverifikasi'), findsOneWidget);
          expect(find.text('+100'), findsOneWidget);
          expect(more, findsNothing);

          await tester.ensureVisible(find.text('Riwayat Poin'));
          await tester.pumpAndSettle();
          await _pullToRefresh(tester);
          expect(pages, ['1', '2', '1']);
          expect(find.text('Tukar voucher: Python'), findsOneWidget);
          expect(find.text('Donasi kain terverifikasi'), findsNothing);
          expect(more, findsOneWidget);

          final summary = find.text('Ringkasan');
          await tester.ensureVisible(summary);
          await tester.pumpAndSettle();
          await tester.tap(summary);
          await tester.pumpAndSettle();
          expect(find.text('Cara Mendapatkan Poin'), findsOneWidget);
          expect(tester.takeException(), isNull);
        },
        () => MockClient((request) async {
          if (request.url.path.endsWith('/overview/')) {
            return _overviewResponse();
          }
          expect(request.url.path, '/api/v1/rewards/history/');
          expect(request.headers['cookie'], 'sessionid=test-session');
          final page = request.url.queryParameters['page'];
          pages.add(page);
          final first = page == '1';
          return http.Response(
            jsonEncode({
              'next': first
                  ? 'https://rebatik.test/api/v1/rewards/history/?page=2'
                  : null,
              'results': [
                {
                  'kind': first ? 'redemption' : 'donation',
                  'description': first ? 'Tukar voucher: Python' : '',
                  'points': first ? -2 : 100,
                  'created_at': '2026-11-21T12:00:00',
                },
              ],
            }),
            200,
          );
        }),
      );
    },
  );
}

Future<void> _openRewards(WidgetTester tester) => tester.pumpWidget(
  MaterialApp(theme: AppTheme.light, home: const RewardsPage()),
);

Future<void> _pullToRefresh(WidgetTester tester) async {
  await tester.drag(find.byType(SingleChildScrollView), const Offset(0, 450));
  await tester.pumpAndSettle();
}

void _signIn() {
  AuthSession.current = const AuthUser(username: 'rani');
  AuthSession.sessionId = 'test-session';
}

http.Response _overviewResponse([Map<String, Object?> overrides = const {}]) =>
    http.Response(
      jsonEncode({
        'available_points': 1600,
        'lifetime_points': 2500,
        'current_level': 'Penenun Mahir',
        'next_level': 'Penenun Ahli',
        'level_progress': 500,
        'level_target': 3000,
        'level_progress_percent': 17,
        'donated_count': 1,
        'upcycling_count': 1,
        'saved_weight_kg': '2.000000',
        ...overrides,
      }),
      200,
      headers: {'content-type': 'application/json; charset=utf-8'},
    );

Map<String, Object?> _voucher(int id, String name) => {
  'id': id,
  'name': name,
  'points_required': 2,
  'stock': 63,
  'discount_value': '8000.00',
  'image': null,
};

Map<String, Object?> _transaction(String description, int points) => {
  'kind': points < 0 ? 'redemption' : 'donation',
  'description': description,
  'points': points,
  'created_at': '2026-11-21T12:00:00',
};
