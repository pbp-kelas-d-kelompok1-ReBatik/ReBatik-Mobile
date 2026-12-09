import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../../../core/api_config.dart';
import '../../auth/services/auth_service.dart';
import '../models/upcycling_draft.dart';
import '../models/upcycling_request.dart';

class UpcyclingService {
  const UpcyclingService();

  static const _requests = '/api/v1/upcycling/requests/';

  Future<List<UpcyclingRequest>> fetchRequests() {
    return _send(
      _requests,
      (data) => [
        for (final item in data as List<dynamic>)
          UpcyclingRequest.fromJson(item as Map<String, dynamic>),
      ],
    );
  }

  Future<UpcyclingRequestDetail> fetchRequest(String id) {
    return _send(_requestPath(id), _parseDetail);
  }

  Future<UpcyclingRequestDetail> cancelRequest(String id) {
    return _send(
      '${_requestPath(id)}cancel/',
      _parseDetail,
      body: const {'action': 'cancel'},
    );
  }

  Future<UpcyclingRequestDetail> approveQuote(String id) {
    return _send(
      '${_requestPath(id)}approve-quote/',
      _parseDetail,
      body: const {},
    );
  }

  Future<UpcyclingRequestDetail> rejectQuote(String id) {
    return _send(
      '${_requestPath(id)}cancel/',
      _parseDetail,
      body: const {'action': 'reject_quote'},
    );
  }

  Future<UpcyclingRequestDetail> saveFabricHandoff(
    String id,
    FabricHandoffMethod method,
    String note,
  ) {
    return _send(
      '${_requestPath(id)}fabric-handoff/',
      _parseDetail,
      body: {
        'fabric_delivery_method': method.code,
        'fabric_delivery_location': note.trim(),
      },
    );
  }

  Future<UpcyclingRequestDetail> saveProductDelivery(
    String id,
    ProductDeliveryMethod method,
    String address,
  ) {
    return _send(
      '${_requestPath(id)}product-delivery/',
      _parseDetail,
      body: {'delivery_method': method.code, 'address': address.trim()},
    );
  }

  Future<UpcyclingRequestDetail> confirmCompletion(String id) {
    return _send(
      '${_requestPath(id)}confirm-completion/',
      _parseDetail,
      body: const {},
    );
  }

  Future<UpcyclingRequestDetail> saveRequest(UpcyclingDraft draft) async {
    final id = draft.requestId;
    final path = id == null ? _requests : _requestPath(id);
    final fields = draft.toFields();
    final fabricPhotos = List.of(draft.fabricPhotos);
    final referencePhotos = List.of(draft.referencePhotos);
    final multipart = http.MultipartRequest(
      id == null ? 'POST' : 'PATCH',
      ApiConfig.uri(path),
    )..fields.addAll(fields);
    try {
      for (final (field, photos) in [
        ('fabric_photos', fabricPhotos),
        ('reference_photos', referencePhotos),
      ]) {
        for (final photo in photos) {
          multipart.files.add(
            http.MultipartFile(
              field,
              photo.openRead(),
              await photo.length(),
              filename: photo.name,
            ),
          );
        }
      }
    } on Exception {
      throw const UpcyclingException(
        'Foto tidak bisa dibaca. Pilih kembali foto dan coba lagi.',
      );
    }
    return _send(path, _parseDetail, multipart: multipart);
  }

  String _requestPath(String id) => '$_requests${Uri.encodeComponent(id)}/';

  UpcyclingRequestDetail _parseDetail(Object? data) =>
      UpcyclingRequestDetail.fromJson(data as Map<String, dynamic>);

  Future<T> _send<T>(
    String path,
    T Function(Object?) parse, {
    Map<String, String>? body,
    http.MultipartRequest? multipart,
  }) async {
    final cookie = AuthSession.cookieHeader;
    final client = http.Client();
    try {
      final request =
          multipart ??
          http.Request(body == null ? 'GET' : 'POST', ApiConfig.uri(path));
      request.headers.addAll({
        'Accept': 'application/json',
        'Cookie': ?cookie,
        if (request.method != 'GET') ...{
          'X-CSRFToken': ?AuthSession.csrfToken,
          'Origin': ApiConfig.baseUrl,
          'Referer': '${ApiConfig.baseUrl}/',
        },
      });
      if (request is http.Request && body != null) {
        request.headers['Content-Type'] = 'application/json';
        request.body = jsonEncode(body);
      }
      final response = await client
          .send(request)
          .then(http.Response.fromStream)
          .timeout(const Duration(seconds: 30));
      switch (response.statusCode) {
        case 200 || 201:
          return parse(jsonDecode(utf8.decode(response.bodyBytes)));
        case 400:
          throw UpcyclingException(
            _responseMessage(response) ?? 'Periksa kembali isian pengajuan.',
          );
        case 401 || 403:
          throw const UpcyclingException(
            'Masuk kembali untuk mengakses permintaan.',
          );
        case 404:
          throw const UpcyclingException(
            'Permintaan Upcycling tidak ditemukan.',
          );
        case 409:
          throw UpcyclingException(
            _responseMessage(response) ?? 'Status permintaan sudah berubah. Muat ulang halaman untuk melihat status terbaru.',
          );
        case 429:
          throw const UpcyclingException(
            'Terlalu banyak percobaan. Coba lagi nanti.',
          );
        default:
          throw const UpcyclingException(
            'Layanan Upcycling sedang bermasalah.',
          );
      }
    } on TimeoutException {
      throw const UpcyclingException('Koneksi terlalu lama.');
    } on http.ClientException {
      throw const UpcyclingException('Periksa koneksi internetmu.');
    } on FormatException {
      throw const UpcyclingException('Data Upcycling tidak dapat dibaca.');
    } on TypeError {
      throw const UpcyclingException('Data Upcycling tidak dapat dibaca.');
    } finally {
      client.close();
    }
  }

  String? _responseMessage(http.Response response) {
    try {
      final data = jsonDecode(utf8.decode(response.bodyBytes));
      if (data is! Map<String, dynamic>) return null;
      if (data['detail'] case final String message) return message;
      for (final value in data.values) {
        if (value is List && value.isNotEmpty && value.first is String) {
          return value.first as String;
        }
      }
    } on FormatException {
      return null;
    }
    return null;
  }
}

class UpcyclingException implements Exception {
  const UpcyclingException(this.message);

  final String message;

  @override
  String toString() => message;
}
