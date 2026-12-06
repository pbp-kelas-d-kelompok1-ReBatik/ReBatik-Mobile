import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../../../core/api_config.dart';
import '../../auth/services/auth_service.dart';
import '../models/custom_models.dart';

/// Error yang pesannya aman ditampilkan langsung ke pengguna.
class BatikCustomException implements Exception {
  const BatikCustomException(
    this.message, {
    this.statusCode,
    this.fieldErrors = const {},
  });

  final String message;
  final int? statusCode;

  /// Pesan error per field dari validasi server (status 400), contoh
  /// `{'phone': 'Nomor telepon tidak valid.'}`.
  final Map<String, String> fieldErrors;

  @override
  String toString() => message;
}

/// Klien REST untuk fitur Batik Custom (`/api/v1/batik-custom/`).
///
/// Katalog (gaya, palet, motif, model produk) bersifat publik. Desain
/// tersimpan dan pesanan butuh login: autentikasinya memakai session Django
/// yang sama dengan web, jadi request tulis membawa cookie sesi, header
/// `X-CSRFToken`, serta `Origin`/`Referer`.
class BatikCustomService {
  BatikCustomService({http.Client? client}) : _client = client ?? http.Client();

  final http.Client _client;
  static const _base = '/api/v1/batik-custom';
  static const _timeout = Duration(seconds: 15);

  // ---- Katalog -----------------------------------------------------------

  Future<List<StyleOption>> fetchStyles({String gender = ''}) async {
    final data = await _send('GET', '$_base/styles/', query: {'gender': gender});
    return _list(data, StyleOption.fromJson);
  }

  Future<List<ColorPaletteOption>> fetchPalettes() async {
    final data = await _send('GET', '$_base/palettes/');
    return _list(data, ColorPaletteOption.fromJson);
  }

  Future<List<RecommendedMotif>> fetchMotifs({
    int? styleId,
    int? paletteId,
    String preference = '',
  }) async {
    final data = await _send(
      'GET',
      '$_base/motifs/',
      query: {
        'style': styleId?.toString() ?? '',
        'palette': paletteId?.toString() ?? '',
        'preference': preference,
      },
    );
    return _list(data, RecommendedMotif.fromJson);
  }

  Future<List<ProductOption>> fetchProductOptions({
    String productType = '',
  }) async {
    final data = await _send(
      'GET',
      '$_base/product-options/',
      query: {'product_type': productType},
    );
    return _list(data, ProductOption.fromJson);
  }

  // ---- Desain tersimpan (login) -------------------------------------------

  Future<List<SavedDesign>> fetchDesigns({
    String query = '',
    String layout = '',
  }) async {
    final data = await _send(
      'GET',
      '$_base/designs/',
      query: {'q': query.trim(), 'layout': layout},
    );
    return _list(data, SavedDesign.fromJson);
  }

  Future<SavedDesign> createDesign(Map<String, dynamic> body) async {
    final data = await _send('POST', '$_base/designs/', body: body);
    return _object(data, SavedDesign.fromJson);
  }

  Future<SavedDesign> updateDesign(int id, Map<String, dynamic> body) async {
    final data = await _send('PATCH', '$_base/designs/$id/', body: body);
    return _object(data, SavedDesign.fromJson);
  }

  Future<void> deleteDesign(int id) async {
    await _send('DELETE', '$_base/designs/$id/');
  }

  // ---- Pesanan (login) -----------------------------------------------------

  Future<List<BatikOrder>> fetchOrders() async {
    final data = await _send('GET', '$_base/orders/');
    return _list(data, BatikOrder.fromJson);
  }

  Future<BatikOrder> createOrder(OrderDraft draft) async {
    final data = await _send('POST', '$_base/orders/', body: draft.toJson());
    return _object(data, BatikOrder.fromJson);
  }

  /// Membatalkan pesanan milik pengguna (`POST /orders/<id>/cancel/`).
  Future<void> cancelOrder(int id) async {
    await _send('POST', '$_base/orders/$id/cancel/');
  }

  // ---- Internal ------------------------------------------------------------

  List<T> _list<T>(dynamic data, T Function(Map<String, dynamic>) parse) {
    if (data is! List) {
      throw const BatikCustomException(
        'Format data dari server tidak dikenali.',
      );
    }
    return [for (final item in data) parse(item as Map<String, dynamic>)];
  }

  T _object<T>(dynamic data, T Function(Map<String, dynamic>) parse) {
    if (data is! Map<String, dynamic>) {
      throw const BatikCustomException(
        'Format data dari server tidak dikenali.',
      );
    }
    return parse(data);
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
    Map<String, dynamic>? body,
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
      throw BatikCustomException(
        _errorMessage(json, response.statusCode),
        statusCode: response.statusCode,
        fieldErrors: _fieldErrors(json),
      );
    } on BatikCustomException {
      rethrow;
    } on TimeoutException {
      throw const BatikCustomException(
        'Server tidak merespons. Coba lagi sebentar lagi.',
      );
    } catch (_) {
      throw const BatikCustomException(
        'Tidak dapat terhubung ke server. Periksa koneksimu.',
      );
    }
  }

  /// Error validasi DRF berbentuk `{"phone": ["pesan"]}`.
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
    if (status == 401 || status == 403) {
      return 'Silakan masuk terlebih dahulu.';
    }
    if (status == 404) return 'Data tidak ditemukan.';
    if (status >= 500) {
      return 'Server sedang bermasalah (kode $status). Coba lagi nanti.';
    }
    return 'Terjadi kesalahan (kode $status). Coba lagi.';
  }
}