import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../../../core/api_config.dart';
import '../../auth/services/auth_service.dart';
import '../models/dropoff_point.dart';
import '../models/order.dart';
import '../models/product.dart';
import '../models/voucher.dart';

// Klien REST Marketplace. Katalog publik; pesanan & voucher butuh login
// (cookie sesi + CSRF, sama seperti modul Batik Custom).
class MarketplaceService {
  MarketplaceService({http.Client? client}) : _client = client ?? http.Client();

  final http.Client _client;
  static const _base = '/api/v1/marketplace';
  static const _timeout = Duration(seconds: 15);

  void close() => _client.close();

  // ---- Katalog -------------------------------------------------------------

  Future<List<Product>> fetchProducts({
    String query = '',
    String category = '',
    String sort = 'newest',
  }) async {
    final data = await _send(
      'GET',
      '$_base/products/',
      query: {'q': query, 'category': category, 'sort': sort},
    );
    return _list(data, Product.fromJson);
  }

  Future<Product> fetchProduct(int id) async {
    final data = await _send('GET', '$_base/products/$id/');
    return _object(data, Product.fromJson);
  }

  Future<List<ProductCategory>> fetchCategories() async {
    final data = await _send('GET', '$_base/categories/');
    return _list(data, ProductCategory.fromJson);
  }

  Future<List<DropOffPoint>> fetchDropOffPoints({
    String query = '',
    String city = '',
  }) async {
    final data = await _send(
      'GET',
      '$_base/dropoff-points/',
      query: {'q': query, 'city': city},
    );
    return _list(data, DropOffPoint.fromJson);
  }

  Future<List<String>> fetchDropOffCities() async {
    final data = await _send('GET', '$_base/dropoff-points/cities/');
    if (data is! List) throw _badFormat;
    return [for (final city in data) city.toString()];
  }

  // ---- Pesanan & voucher (login) -------------------------------------------

  Future<MarketplaceOrder> createOrder({
    required int productId,
    required int quantity,
    required String deliveryMethod,
    int? dropoffPointId,
    String address = '',
    required String whatsapp,
    String notes = '',
    String voucherCode = '',
  }) async {
    final data = await _send(
      'POST',
      '$_base/orders/',
      body: {
        'product': productId,
        'quantity': quantity,
        'delivery_method': deliveryMethod,
        'dropoff_point': ?dropoffPointId,
        'address': address,
        'whatsapp': whatsapp,
        'notes': notes,
        'voucher_code': voucherCode,
      },
    );
    return _object(data, MarketplaceOrder.fromJson);
  }

  Future<List<MarketplaceOrder>> fetchOrders() async {
    final data = await _send('GET', '$_base/orders/');
    return _list(data, MarketplaceOrder.fromJson);
  }

  Future<MarketplaceOrder> fetchOrder(String id) async {
    final data = await _send('GET', '$_base/orders/$id/');
    return _object(data, MarketplaceOrder.fromJson);
  }

  // Hanya bisa saat status masih PENDING; server membalas 409 bila tidak.
  Future<MarketplaceOrder> cancelOrder(String id) async {
    final data = await _send('POST', '$_base/orders/$id/cancel/');
    return _object(data, MarketplaceOrder.fromJson);
  }

  Future<List<MarketplaceVoucher>> fetchVouchers() async {
    final data = await _send('GET', '$_base/vouchers/');
    return _list(data, MarketplaceVoucher.fromJson);
  }

  // ---- Internal ------------------------------------------------------------

  static const _badFormat = MarketplaceException(
    'Format data dari server tidak dikenali.',
  );

  List<T> _list<T>(dynamic data, T Function(Map<String, dynamic>) parse) {
    if (data is! List) throw _badFormat;
    return [for (final item in data) parse(item as Map<String, dynamic>)];
  }

  T _object<T>(dynamic data, T Function(Map<String, dynamic>) parse) {
    if (data is! Map<String, dynamic>) throw _badFormat;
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
      throw MarketplaceException(
        _errorMessage(json, response.statusCode),
        statusCode: response.statusCode,
        fieldErrors: _fieldErrors(json),
      );
    } on MarketplaceException {
      rethrow;
    } on TimeoutException {
      throw const MarketplaceException(
        'Server tidak merespons. Coba lagi sebentar lagi.',
      );
    } catch (_) {
      throw const MarketplaceException(
        'Tidak dapat terhubung ke server. Periksa koneksimu.',
      );
    }
  }

  // Error validasi dari server: {field: [pesan, ...]} -> {field: pesan}.
  Map<String, String> _fieldErrors(dynamic json) {
    if (json is! Map<String, dynamic>) return const {};
    return {
      for (final entry in json.entries)
        if (entry.value is List && (entry.value as List).isNotEmpty)
          entry.key: (entry.value as List).first.toString(),
    };
  }

  String _errorMessage(dynamic json, int status) {
    if (status == 401 || status == 403) {
      return 'Sesi login berakhir. Silakan masuk lagi.';
    }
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
    if (status == 404) return 'Data tidak ditemukan.';
    if (status >= 500) {
      return 'Server sedang bermasalah (kode $status). Coba lagi nanti.';
    }
    return 'Terjadi kesalahan (kode $status). Coba lagi.';
  }
}

// Error yang aman ditampilkan ke pengguna.
class MarketplaceException implements Exception {
  const MarketplaceException(
    this.message, {
    this.statusCode,
    this.fieldErrors = const {},
  });

  final String message;
  final int? statusCode;

  // Pesan error per field dari server, mis. {'whatsapp': '...'}.
  final Map<String, String> fieldErrors;

  @override
  String toString() => message;
}
