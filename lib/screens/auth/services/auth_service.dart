import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart' show PlatformException;
import 'package:google_sign_in/google_sign_in.dart';
import 'package:http/http.dart' as http;

import '../../../core/api_config.dart';

/// Error yang pesannya aman ditampilkan langsung ke pengguna.
class AuthException implements Exception {
  AuthException(this.message, {this.statusCode});
  final String message;
  final int? statusCode;

  @override
  String toString() => message;
}

/// Data pengguna yang sedang masuk (sama dengan akun di website ReBatik).
class AuthUser {
  const AuthUser({
    required this.username,
    this.id,
    this.role,
    this.isStaff = false,
  });

  final int? id;
  final String username;
  final String? role;
  final bool isStaff;
}

/// Hasil masuk dengan Google. [isNew] true bila akun baru dibuat server.
class GoogleAuthResult {
  const GoogleAuthResult(this.user, {this.isNew = false});

  final AuthUser user;
  final bool isNew;
}

/// Penyimpan sesi di memori (hilang saat aplikasi ditutup).
class AuthSession {
  AuthSession._();
  static AuthUser? current;
  static String? sessionId;
  static String? csrfToken;

  static bool get isLoggedIn => current != null;

  /// Nilai header `Cookie` untuk request yang butuh login (null bila belum masuk).
  static String? get cookieHeader {
    final parts = <String>[
      if (sessionId != null) 'sessionid=$sessionId',
      if (csrfToken != null) 'csrftoken=$csrfToken',
    ];
    return parts.isEmpty ? null : parts.join('; ');
  }

  static void clear() {
    current = null;
    sessionId = null;
    csrfToken = null;
  }
}

/// Layanan login dan registrasi ke server Django ReBatik (akun yang sama
/// dengan website, memakai username).
class AuthService {
  AuthService({http.Client? client, Future<String?> Function()? googleIdToken})
    : _client = client ?? http.Client(),
      _googleIdToken = googleIdToken ?? _defaultGoogleIdToken;

  static const bool useMock = bool.fromEnvironment(
    'AUTH_MOCK',
    defaultValue: false,
  );

  static const _base = '/api/v1/auth';
  static final _cookieRe = RegExp(r'(sessionid|csrftoken)=([^;,\s]+)');
  static const _googleServerClientId = String.fromEnvironment(
  'GOOGLE_SERVER_CLIENT_ID',
  defaultValue:
      '1024942341455-1ht4u9e1fdv73d6i253qb4rpbupgh7ts.apps.googleusercontent.com',
  );
  final http.Client _client;
  final Future<String?> Function() _googleIdToken;

  /// Membuka pemilih akun Google dan mengembalikan `id_token`
  /// (null bila pengguna membatalkan).
  static Future<String?> _defaultGoogleIdToken() async {
    debugPrint('GOOGLE: Memulai proses login');
    debugPrint(
      'GOOGLE: Server Client ID tersedia = '
      '${_googleServerClientId.isNotEmpty}',
    );

    if (_googleServerClientId.isEmpty) {
      throw AuthException(
        'Login Google belum dikonfigurasi di aplikasi ini '
        '(GOOGLE_SERVER_CLIENT_ID kosong). Jalankan/build dengan '
        '--dart-define-from-file=env.json, lihat README.',
      );
    }

    final google = GoogleSignIn(
      scopes: const ['email'],
      serverClientId: _googleServerClientId,
    );

    try {
      await google.signOut();

      debugPrint('GOOGLE: Membuka pemilih akun');

      final account = await google.signIn();

      if (account == null) {
        debugPrint('GOOGLE: Pengguna membatalkan login');
        return null;
      }

      debugPrint('GOOGLE: Akun berhasil dipilih');
      debugPrint('GOOGLE: Email = ${account.email}');

      final authentication = await account.authentication;
      final token = authentication.idToken;

      debugPrint('GOOGLE: ID Token tersedia = ${token != null}');

      if (token == null) {
        throw AuthException(
          'Google tidak mengembalikan ID Token. '
          'Periksa konfigurasi OAuth Android dan Web Client ID.',
        );
      }

      return token;
    } on AuthException {
      rethrow;
    } on PlatformException catch (e) {
      debugPrint('GOOGLE PLATFORM ERROR: ${e.code} ${e.message}');
      final text = '${e.code} ${e.message}';
      // Pengguna menutup pemilih akun: bukan error.
      if (e.code == 'sign_in_canceled' || text.contains('12501')) return null;
      throw AuthException(_googleErrorMessage(e.code, e.message));
    } catch (e, stackTrace) {
      debugPrint('GOOGLE SIGN IN ERROR: $e');
      debugPrint('GOOGLE STACK TRACE: $stackTrace');

      throw AuthException('Google Sign-In error: $e');
    }
  }

  /// Menerjemahkan error plugin Google Sign-In menjadi pesan yang bisa
  /// ditindaklanjuti.
  static String _googleErrorMessage(String code, String? message) {
    final text = '$code ${message ?? ''}';
    if (code == 'network_error' || text.contains('ApiException: 7')) {
      return 'Tidak ada koneksi internet. Periksa koneksimu lalu coba lagi.';
    }
    if (text.contains('ApiException: 10') || text.contains('DEVELOPER_ERROR')) {
      return 'Konfigurasi Google belum cocok (kode 10). Daftarkan package '
          'name com.example.rebatik_mobile dan SHA-1 keystore yang dipakai '
          'sebagai OAuth client Android di Google Cloud Console.';
    }
    if (text.contains('12500')) {
      return 'Login Google gagal (12500). Pastikan Google Play Services '
          'terbaru dan OAuth consent screen sudah diatur.';
    }
    return 'Login Google gagal: ${message ?? code}';
  }

  Future<AuthUser> login({
    required String username,
    required String password,
  }) async {
    if (useMock) {
      await Future<void>.delayed(const Duration(milliseconds: 900));
      return AuthSession.current = AuthUser(username: username);
    }
    final data = await _post('$_base/login/', {
      'username': username,
      'password': password,
    });
    return _startSession(data, fallbackUsername: username);
  }

  Future<AuthUser> register({
    required String username,
    required String email,
    required String password,
    required String passwordConfirm,
  }) async {
    if (useMock) {
      await Future<void>.delayed(const Duration(milliseconds: 1000));
      return AuthSession.current = AuthUser(username: username);
    }
    final data = await _post('$_base/register/', {
      'username': username,
      'email': email,
      'password1': password,
      'password2': passwordConfirm,
    });
    return _startSession(data, fallbackUsername: username);
  }

  /// Masuk atau mendaftar dengan akun Google. Mengembalikan null bila
  /// pengguna membatalkan pemilih akun.
  Future<GoogleAuthResult?> loginWithGoogle() async {
    if (useMock) {
      await Future<void>.delayed(const Duration(milliseconds: 900));
      return GoogleAuthResult(const AuthUser(username: 'google-user'));
    }
    final idToken = await _googleIdToken();
    if (idToken == null) return null;
    try {
      final data = await _post('$_base/google/', {'id_token': idToken});
      final user = _startSession(data, fallbackUsername: '');
      return GoogleAuthResult(user, isNew: data['created'] == true);
    } on AuthException catch (e) {
      if (e.statusCode == 404 || e.statusCode == 405) {
        throw AuthException(
          'Masuk dengan Google belum tersedia di server. Hubungi admin ReBatik.',
        );
      }
      rethrow;
    }
  }

  /// Menghapus akun yang sedang masuk di server (permanen). Setelah berhasil,
  /// username dan email yang sama bisa dipakai mendaftar lagi.
  Future<void> deleteAccount() async {
    if (useMock) {
      await Future<void>.delayed(const Duration(milliseconds: 900));
      return;
    }
    final headers = <String, String>{
      'Accept': 'application/json',
      'Content-Type': 'application/json',
      'Origin': ApiConfig.baseUrl,
      'Referer': '${ApiConfig.baseUrl}/',
    };
    final cookie = AuthSession.cookieHeader;
    if (cookie != null) headers['Cookie'] = cookie;
    final csrf = AuthSession.csrfToken;
    if (csrf != null) headers['X-CSRFToken'] = csrf;

    try {
      final response = await _client
          .post(
            ApiConfig.uri('$_base/delete-account/'),
            headers: headers,
            body: '{}',
          )
          .timeout(const Duration(seconds: 15));
      if (response.statusCode >= 200 && response.statusCode < 300) return;
      if (response.statusCode == 404 || response.statusCode == 405) {
        throw AuthException(
          'Hapus akun belum tersedia di server. Hubungi admin ReBatik.',
        );
      }
      if (response.statusCode == 401 || response.statusCode == 403) {
        throw AuthException('Sesi berakhir. Masuk lagi lalu coba hapus akun.');
      }
      throw AuthException(
        'Gagal menghapus akun (kode ${response.statusCode}). Coba lagi.',
      );
    } on AuthException {
      rethrow;
    } on TimeoutException {
      throw AuthException('Server tidak merespons. Coba lagi sebentar lagi.');
    } catch (_) {
      throw AuthException(
        'Tidak dapat terhubung ke server. Periksa koneksimu.',
      );
    }
  }

  /// Meminta server mengirim kode atur ulang password ke [email].
  Future<void> forgotPassword({required String email}) async {
    if (useMock) {
      await Future<void>.delayed(const Duration(milliseconds: 900));
      return;
    }
    try {
      await _post(
        '$_base/password-reset/',
        {'email': email},
        // Server mengirim email lewat SMTP, bisa lebih lambat dari login.
        timeout: const Duration(seconds: 40),
        badRequestMessage: 'Format email tidak valid. Periksa kembali emailmu.',
      );
    } on AuthException catch (e) {
      if (e.statusCode == 404 || e.statusCode == 405) {
        throw AuthException(
          'Fitur lupa password belum tersedia di server. Hubungi admin ReBatik.',
        );
      }
      if ((e.statusCode ?? 0) >= 500) {
        throw AuthException(
          'Server gagal mengirim email reset. Coba lagi nanti atau hubungi '
          'admin ReBatik.',
        );
      }
      rethrow;
    }
  }

  /// Memecah kode dari email ("uid.token") menjadi dua bagian. Token Django
  /// memakai tanda hubung, jadi kode dipecah di titik pertama. Null bila
  /// bentuknya salah.
  static ({String uid, String token})? parseResetCode(String? value) {
    final text = (value ?? '').trim();
    final dot = text.indexOf('.');
    if (dot <= 0 || dot == text.length - 1) return null;
    return (uid: text.substring(0, dot), token: text.substring(dot + 1));
  }

  /// Mengganti password memakai [code] dari email dan [newPassword].
  Future<void> confirmPasswordReset({
    required String code,
    required String newPassword,
  }) async {
    final parsed = parseResetCode(code);
    if (parsed == null) {
      throw AuthException('Kode dari email tidak valid. Salin ulang kodenya.');
    }
    if (useMock) {
      await Future<void>.delayed(const Duration(milliseconds: 900));
      return;
    }
    try {
      await _post(
        '$_base/password-reset/confirm/',
        {
          'uid': parsed.uid,
          'token': parsed.token,
          'new_password': newPassword,
        },
        badRequestMessage:
            'Kode tidak valid atau sudah kedaluwarsa. Minta kode baru.',
      );
    } on AuthException catch (e) {
      if (e.statusCode == 404 || e.statusCode == 405) {
        throw AuthException(
          'Fitur lupa password belum tersedia di server. Hubungi admin ReBatik.',
        );
      }
      rethrow;
    }
  }

  AuthUser _startSession(
    Map<String, dynamic> json, {
    required String fallbackUsername,
  }) {
    final user = json['user'];
    final map = user is Map<String, dynamic> ? user : <String, dynamic>{};
    final token = json['csrfToken'];
    if (token is String && token.isNotEmpty) AuthSession.csrfToken = token;
    return AuthSession.current = AuthUser(
      id: map['id'] is int ? map['id'] as int : null,
      username: (map['username'] ?? fallbackUsername).toString(),
      role: map['role']?.toString(),
      isStaff: map['is_staff'] == true,
    );
  }

  /// Menyimpan cookie sesi dari header `set-cookie` (package http tidak punya
  /// cookie jar, jadi kita ambil sendiri).
  void _captureCookies(http.Response response) {
    final header = response.headers['set-cookie'];
    if (header == null) return;
    for (final m in _cookieRe.allMatches(header)) {
      if (m.group(1) == 'sessionid') AuthSession.sessionId = m.group(2);
      if (m.group(1) == 'csrftoken') AuthSession.csrfToken = m.group(2);
    }
  }

  Future<Map<String, dynamic>> _post(
    String path,
    Map<String, String> body, {
    Duration timeout = const Duration(seconds: 15),
    String? badRequestMessage,
  }) async {
    try {
      final response = await _client
          .post(
            ApiConfig.uri(path),
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode(body),
          )
          .timeout(timeout);

      Map<String, dynamic> json = {};
      try {
        final decoded = jsonDecode(utf8.decode(response.bodyBytes));
        if (decoded is Map<String, dynamic>) json = decoded;
      } catch (_) {}

      if (response.statusCode >= 200 && response.statusCode < 300) {
        _captureCookies(response);
        return json;
      }
      throw AuthException(
        _errorMessage(
          json,
          response.statusCode,
          badRequestMessage: badRequestMessage,
        ),
        statusCode: response.statusCode,
      );
    } on AuthException {
      rethrow;
    } on TimeoutException {
      throw AuthException('Server tidak merespons. Coba lagi sebentar lagi.');
    } catch (_) {
      throw AuthException(
        'Tidak dapat terhubung ke server. Periksa koneksimu.',
      );
    }
  }

  String _errorMessage(
    Map<String, dynamic> json,
    int status, {
    String? badRequestMessage,
  }) {
    if (status == 429) {
      return 'Terlalu banyak percobaan. Tunggu beberapa saat lalu coba lagi.';
    }
    for (final key in ['detail', 'message', 'error']) {
      final value = json[key];
      if (value is String && value.isNotEmpty) return value;
    }
    // Format error per field dari form Django: {"password2": ["..."]}
    for (final value in json.values) {
      if (value is List && value.isNotEmpty) return value.first.toString();
    }
    if (status == 400 && badRequestMessage != null) return badRequestMessage;
    if (status == 401 || status == 400) return 'Username atau password salah.';
    return 'Terjadi kesalahan (kode $status). Coba lagi.';
  }
}
