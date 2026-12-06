import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../../../core/api_config.dart';
import '../../auth/services/auth_service.dart';
import '../models/story_motif.dart';

/// Error yang pesannya aman ditampilkan langsung ke pengguna.
class BatikStoryException implements Exception {
  const BatikStoryException(
    this.message, {
    this.statusCode,
    this.fieldErrors = const {},
  });

  final String message;
  final int? statusCode;

  /// Pesan error per field dari validasi server (status 400), contoh
  /// `{'nama': 'Nama motif tidak boleh kosong.'}`.
  final Map<String, String> fieldErrors;

  @override
  String toString() => message;
}

/// Klien REST untuk fitur Batik Story.
///
/// Membaca katalog bersifat publik. Favorit butuh login, sedangkan tambah,
/// ubah, dan hapus hanya untuk staff. Autentikasinya memakai session Django
/// yang sama dengan web, jadi request tulis harus membawa cookie sesi,
/// header `X-CSRFToken`, serta `Origin`/`Referer` (dicek Django pada HTTPS).
class BatikStoryService {
  BatikStoryService({http.Client? client}) : _client = client ?? http.Client();

  final http.Client _client;
  static const _base = '/api/v1/batik-story';
  static const _timeout = Duration(seconds: 15);

  /// Daftar motif. [sort] bernilai `nama_asc` atau `nama_desc`.
  Future<List<StoryMotif>> fetchMotifs({
    String query = '',
    String origin = '',
    String sort = 'nama_asc',
  }) async {
    final data = await _send(
      'GET',
      '$_base/motifs/',
      query: {'q': query.trim(), 'asal': origin, 'sort': sort},
    );
    if (data is! List) {
      throw const BatikStoryException('Format data dari server tidak dikenali.');
    }
    return [
      for (final item in data) StoryMotif.fromJson(item as Map<String, dynamic>),
    ];
  }

  Future<StoryMotif> fetchMotif(String id) async {
    final data = await _send('GET', '$_base/motifs/$id/');
    return _parseMotif(data);
  }

  Future<List<StoryOrigin>> fetchOrigins() async {
    final data = await _send('GET', '$_base/origins/');
    if (data is! List) {
      throw const BatikStoryException('Format data dari server tidak dikenali.');
    }
    return [
      for (final item in data) StoryOrigin.fromJson(item as Map<String, dynamic>),
    ];
  }

  /// Menyukai atau membatalkan suka. Mengembalikan motif terbaru.
  Future<StoryMotif> toggleFavorite(String id) async {
    final data = await _send('POST', '$_base/motifs/$id/favorite/');
    return _parseMotif(data);
  }

  Future<StoryMotif> createMotif(StoryMotifDraft draft) async {
    final data = await _send('POST', '$_base/motifs/', body: draft.toJson());
    return _parseMotif(data);
  }

  Future<StoryMotif> updateMotif(String id, StoryMotifDraft draft) async {
    final data = await _send('PATCH', '$_base/motifs/$id/', body: draft.toJson());
    return _parseMotif(data);
  }

  Future<void> deleteMotif(String id) async {
    await _send('DELETE', '$_base/motifs/$id/');
  }

  StoryMotif _parseMotif(dynamic data) {
    if (data is! Map<String, dynamic>) {
      throw const BatikStoryException('Format data dari server tidak dikenali.');
    }
    return StoryMotif.fromJson(data);
  }

  Map<String, String> _headers({required bool write, required bool hasBody}) {
    final headers = <String, String>{'Accept': 'application/json'};
    final cookie = AuthSession.cookieHeader;
    if (cookie != null) headers['Cookie'] = cookie;
    if (write) {
      final csrf = AuthSession.csrfToken;
      if (csrf != null) headers['X-CSRFToken'] = csrf;
      headers['Origin'] = ApiConfig.baseUrl;
      headers['Referer'] = '${ApiConfig.baseUrl}/';
    }
    if (hasBody) headers['Content-Type'] = 'application/json';
    return headers;
  }

  Future<dynamic> _send(
    String method,
    String path, {
    Map<String, String>? query,
    Map<String, String>? body,
  }) async {
    final request = http.Request(method, ApiConfig.uri(path, query));
    request.headers.addAll(
      _headers(write: method != 'GET', hasBody: body != null),
    );
    if (body != null) request.body = jsonEncode(body);

    try {
      final streamed = await _client.send(request).timeout(_timeout);
      final response = await http.Response.fromStream(streamed);

      dynamic json;
      if (response.bodyBytes.isNotEmpty) {
        try {
          json = jsonDecode(utf8.decode(response.bodyBytes));
        } catch (_) {
          json = null;
        }
      }

      if (response.statusCode >= 200 && response.statusCode < 300) return json;
      throw BatikStoryException(
        _errorMessage(json, response.statusCode),
        statusCode: response.statusCode,
        fieldErrors: _fieldErrors(json),
      );
    } on BatikStoryException {
      rethrow;
    } on TimeoutException {
      throw const BatikStoryException(
        'Server tidak merespons. Coba lagi sebentar lagi.',
      );
    } catch (_) {
      throw const BatikStoryException(
        'Tidak dapat terhubung ke server. Periksa koneksimu.',
      );
    }
  }

  /// Error validasi DRF berbentuk `{"nama": ["pesan"]}`.
  Map<String, String> _fieldErrors(dynamic json) {
    if (json is! Map<String, dynamic>) return const {};
    return {
      for (final entry in json.entries)
        if (entry.value is List && (entry.value as List).isNotEmpty)
          entry.key: (entry.value as List).first.toString(),
    };
  }

  String _errorMessage(dynamic json, int status) {
    if (status == 429) {
      return 'Terlalu banyak permintaan. Tunggu sebentar lalu coba lagi.';
    }
    if (json is Map<String, dynamic>) {
      final detail = json['detail'];
      if (detail is String && detail.isNotEmpty) return detail;
      for (final value in json.values) {
        if (value is List && value.isNotEmpty) return value.first.toString();
      }
    }
    if (status == 401) return 'Silakan masuk terlebih dahulu.';
    if (status == 403) return 'Kamu tidak punya izin untuk aksi ini.';
    if (status == 404) return 'Motif batik tidak ditemukan.';
    if (status >= 500) {
      return 'Server sedang bermasalah (kode $status). Coba lagi nanti.';
    }
    return 'Terjadi kesalahan (kode $status). Coba lagi.';
  }
}
