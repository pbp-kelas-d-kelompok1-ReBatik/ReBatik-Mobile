import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:rebatik_mobile/screens/auth/services/auth_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    AuthSession.clear();
  });

  test('login memakai username dan menyimpan sesi web', () async {
    late http.Request sent;
    final service = AuthService(
      client: MockClient((request) async {
        sent = request;
        return http.Response(
          jsonEncode({
            'user': {
              'id': 3,
              'username': 'budi',
              'is_staff': false,
              'role': 'customer',
            },
            'csrfToken': 'tok123',
          }),
          200,
          headers: {
            'set-cookie':
                'csrftoken=tok123; expires=Fri, 04 Dec 2027 00:00:00 GMT; Path=/, '
                'sessionid=sess456; HttpOnly; Path=/',
          },
        );
      }),
    );

    final user = await service.login(username: 'budi', password: 'Pass-12345');

    expect(sent.url.path, '/api/v1/auth/login/');
    expect(jsonDecode(sent.body), {'username': 'budi', 'password': 'Pass-12345'});
    expect(user.username, 'budi');
    expect(user.id, 3);
    expect(AuthSession.isLoggedIn, isTrue);
    expect(AuthSession.sessionId, 'sess456');
    expect(AuthSession.cookieHeader, contains('sessionid=sess456'));
  });

  test('login gagal menampilkan pesan dari server', () async {
    final service = AuthService(
      client: MockClient(
        (_) async => http.Response(
          jsonEncode({'detail': 'Username atau password salah.'}),
          400,
        ),
      ),
    );

    expect(
      () => service.login(username: 'budi', password: 'salah'),
      throwsA(
        isA<AuthException>().having(
          (e) => e.message,
          'message',
          'Username atau password salah.',
        ),
      ),
    );
    expect(AuthSession.isLoggedIn, isFalse);
  });

  test('register mengirim password1 dan password2', () async {
    late http.Request sent;
    final service = AuthService(
      client: MockClient((request) async {
        sent = request;
        return http.Response(
          jsonEncode({
            'user': {'id': 9, 'username': 'siti'},
            'csrfToken': 't',
          }),
          201,
        );
      }),
    );

    final user = await service.register(
      username: 'siti',
      email: 'siti@example.com',
      password: 'Rahasia-9876-abc',
      passwordConfirm: 'Rahasia-9876-abc',
    );

    expect(sent.url.path, '/api/v1/auth/register/');
    expect(jsonDecode(sent.body), {
      'username': 'siti',
      'email': 'siti@example.com',
      'password1': 'Rahasia-9876-abc',
      'password2': 'Rahasia-9876-abc',
    });
    expect(user.username, 'siti');
  });

  test('register menampilkan error validasi per field', () async {
    final service = AuthService(
      client: MockClient(
        (_) async => http.Response(
          jsonEncode({
            'username': ['Username ini sudah dipakai.'],
          }),
          400,
        ),
      ),
    );

    expect(
      () => service.register(
        username: 'siti',
        email: 'siti@example.com',
        password: 'x',
        passwordConfirm: 'x',
      ),
      throwsA(
        isA<AuthException>().having(
          (e) => e.message,
          'message',
          'Username ini sudah dipakai.',
        ),
      ),
    );
  });

  test('login Google mengirim id_token dan menandai akun baru', () async {
    late http.Request sent;
    final service = AuthService(
      googleIdToken: () async => 'google-id-token',
      client: MockClient((request) async {
        sent = request;
        return http.Response(
          jsonEncode({
            'user': {'id': 5, 'username': 'alisa'},
            'csrfToken': 't',
            'created': true,
          }),
          200,
        );
      }),
    );

    final result = await service.loginWithGoogle();

    expect(sent.url.path, '/api/v1/auth/google/');
    expect(jsonDecode(sent.body), {'id_token': 'google-id-token'});
    expect(result, isNotNull);
    expect(result!.isNew, isTrue);
    expect(result.user.username, 'alisa');
    expect(AuthSession.isLoggedIn, isTrue);
  });

  test('login Google dibatalkan tidak memanggil server', () async {
    var called = false;
    final service = AuthService(
      googleIdToken: () async => null,
      client: MockClient((_) async {
        called = true;
        return http.Response('{}', 200);
      }),
    );

    expect(await service.loginWithGoogle(), isNull);
    expect(called, isFalse);
    expect(AuthSession.isLoggedIn, isFalse);
  });

  test('login Google tanpa endpoint di server memberi pesan jelas', () async {
    final service = AuthService(
      googleIdToken: () async => 'token',
      client: MockClient((_) async => http.Response('', 404)),
    );

    expect(
      () => service.loginWithGoogle(),
      throwsA(
        isA<AuthException>().having(
          (e) => e.message,
          'message',
          contains('belum tersedia di server'),
        ),
      ),
    );
  });

  test('lupa password mengirim email ke endpoint password-reset', () async {
    late http.Request sent;
    final service = AuthService(
      client: MockClient((request) async {
        sent = request;
        return http.Response(jsonEncode({'detail': 'ok'}), 200);
      }),
    );

    await service.forgotPassword(email: 'siti@example.com');

    expect(sent.url.path, '/api/v1/auth/password-reset/');
    expect(jsonDecode(sent.body), {'email': 'siti@example.com'});
  });

  test('lupa password tanpa endpoint di server memberi pesan jelas', () async {
    final service = AuthService(
      client: MockClient((_) async => http.Response('', 404)),
    );

    expect(
      () => service.forgotPassword(email: 'siti@example.com'),
      throwsA(
        isA<AuthException>().having(
          (e) => e.message,
          'message',
          contains('belum tersedia di server'),
        ),
      ),
    );
  });

  test('lupa password: email tidak valid tidak disebut salah password', () async {
    final service = AuthService(
      client: MockClient((_) async => http.Response('{}', 400)),
    );

    expect(
      () => service.forgotPassword(email: 'x'),
      throwsA(
        isA<AuthException>().having(
          (e) => e.message,
          'message',
          contains('Format email'),
        ),
      ),
    );
  });

  test('kode reset dipecah di titik pertama (token memakai tanda hubung)', () {
    final parsed = AuthService.parseResetCode(' Mg.cx1abc-def.ghi ');
    expect(parsed?.uid, 'Mg');
    expect(parsed?.token, 'cx1abc-def.ghi');
    expect(AuthService.parseResetCode('tanpa-titik'), isNull);
    expect(AuthService.parseResetCode('.token'), isNull);
    expect(AuthService.parseResetCode('uid.'), isNull);
    expect(AuthService.parseResetCode(null), isNull);
  });

  test('konfirmasi reset mengirim uid, token, dan password baru', () async {
    late http.Request sent;
    final service = AuthService(
      client: MockClient((request) async {
        sent = request;
        return http.Response(jsonEncode({'detail': 'ok'}), 200);
      }),
    );

    await service.confirmPasswordReset(
      code: 'Mg.cx1-abc',
      newPassword: 'Baru-98765',
    );

    expect(sent.url.path, '/api/v1/auth/password-reset/confirm/');
    expect(jsonDecode(sent.body), {
      'uid': 'Mg',
      'token': 'cx1-abc',
      'new_password': 'Baru-98765',
    });
  });

  test('konfirmasi reset: kode salah dari server tampil apa adanya', () async {
    final service = AuthService(
      client: MockClient(
        (_) async => http.Response(
          jsonEncode({'detail': 'Kode tidak valid atau sudah kedaluwarsa.'}),
          400,
        ),
      ),
    );

    expect(
      () => service.confirmPasswordReset(code: 'Mg.x', newPassword: 'Baru-98765'),
      throwsA(
        isA<AuthException>().having(
          (e) => e.message,
          'message',
          contains('kedaluwarsa'),
        ),
      ),
    );
  });

  test('terlalu banyak percobaan (429) memberi pesan berbahasa Indonesia', () async {
    final service = AuthService(
      client: MockClient(
        (_) async => http.Response(
          jsonEncode({'detail': 'Request was throttled.'}),
          429,
        ),
      ),
    );

    expect(
      () => service.forgotPassword(email: 'siti@example.com'),
      throwsA(
        isA<AuthException>().having(
          (e) => e.message,
          'message',
          contains('Terlalu banyak percobaan'),
        ),
      ),
    );
  });
}
