import 'dart:async';
import 'dart:convert';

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
///
/// Server memakai session Django yang sama dengan website, jadi yang disimpan
/// adalah cookie `sessionid` dan token CSRF. Pakai [cookieHeader] dan
/// [csrfToken] untuk request lain yang butuh login.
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
///
/// Endpoint (lihat `main/api_urls.py` di backend):
///   POST /api/v1/auth/login/     {username, password}  (username boleh diisi email)
///   POST /api/v1/auth/register/  {username, email, password1, password2}
///   POST /api/v1/auth/google/    {id_token}
///   POST /api/v1/auth/password-reset/  {email}
/// Respons sukses login/register/google: `{user: {id, username, role, ...},
/// csrfToken, created?}` dan cookie `sessionid`. Respons gagal: `{detail: ...}`
/// atau error per field. Endpoint google dan password-reset belum ada di
/// backend; aplikasi menampilkan pesan jelas selama endpoint itu belum ada.
///
/// Google: jalankan dengan `--dart-define=GOOGLE_SERVER_CLIENT_ID=<web client id>`
/// agar Google mengembalikan `id_token` yang bisa diverifikasi server.
///
/// Mode mock hanya untuk mencoba UI tanpa server:
/// `flutter run --dart-define=AUTH_MOCK=true`
class AuthService {
  AuthService({
    http.Client? client,
    Future<String?> Function()? googleIdToken,
  }) : _client = client ?? http.Client(),
       _googleIdToken = googleIdToken ?? _defaultGoogleIdToken;

  static const bool useMock = bool.fromEnvironment(
    'AUTH_MOCK',
    defaultValue: false,
  );

  static const _base = '/api/v1/auth';
  static final _cookieRe = RegExp(r'(sessionid|csrftoken)=([^;,\s]+)');
  static const _googleServerClientId = String.fromEnvironment(
    'GOOGLE_SERVER_CLIENT_ID',
  );
  final http.Client _client;
  final Future<String?> Function() _googleIdToken;

  /// Membuka pemilih akun Google dan mengembalikan `id_token`
  /// (null bila pengguna membatalkan).
  static Future<String?> _defaultGoogleIdToken() async {
    final google = GoogleSignIn(
      scopes: const ['email'],
      serverClientId: _googleServerClientId.isEmpty
          ? null
          : _googleServerClientId,
    );
    try {
      await google.signOut(); // supaya pilihan akun selalu tampil
      final account = await google.signIn();
      if (account == null) return null;
      final token = (await account.authentication).idToken;
      if (token == null) {
        throw AuthException(
          'Google tidak mengembalikan token. Pastikan GOOGLE_SERVER_CLIENT_ID sudah diatur.',
        );
      }
      return token;
    } on AuthException {
      rethrow;
    } catch (_) {
      throw AuthException('Masuk dengan Google gagal. Coba lagi.');
    }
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

  /// Meminta server mengirim link atur ulang password ke [email].
  ///
  /// Server sengaja tidak memberi tahu apakah email terdaftar, jadi respons
  /// sukses selalu ditampilkan sebagai "link dikirim jika email terdaftar".
  Future<void> forgotPassword({required String email}) async {
    if (useMock) {
      await Future<void>.delayed(const Duration(milliseconds: 900));
      return;
    }
    try {
      await _post('$_base/password-reset/', {'email': email});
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
    Map<String, String> body,
  ) async {
    try {
      final response = await _client
          .post(
            ApiConfig.uri(path),
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode(body),
          )
          .timeout(const Duration(seconds: 15));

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
        _errorMessage(json, response.statusCode),
        statusCode: response.statusCode,
      );
    } on AuthException {
      rethrow;
    } on TimeoutException {
      throw AuthException('Server tidak merespons. Coba lagi sebentar lagi.');
    } catch (_) {
      throw AuthException('Tidak dapat terhubung ke server. Periksa koneksimu.');
    }
  }

  String _errorMessage(Map<String, dynamic> json, int status) {
    for (final key in ['detail', 'message', 'error']) {
      final value = json[key];
      if (value is String && value.isNotEmpty) return value;
    }
    // Format error per field dari form Django: {"password2": ["..."]}
    for (final value in json.values) {
      if (value is List && value.isNotEmpty) return value.first.toString();
    }
    if (status == 401 || status == 400) return 'Username atau password salah.';
    return 'Terjadi kesalahan (kode $status). Coba lagi.';
  }
}
