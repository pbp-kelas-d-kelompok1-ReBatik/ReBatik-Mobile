import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../../core/api_config.dart';
import '../auth/services/auth_service.dart';
import 'upcycling_request.dart';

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

  String _requestPath(String id) => '$_requests${Uri.encodeComponent(id)}/';

  UpcyclingRequestDetail _parseDetail(Object? data) =>
      UpcyclingRequestDetail.fromJson(data as Map<String, dynamic>);

  Future<T> _send<T>(
    String path,
    T Function(Object?) parse, {
    Map<String, String>? body,
  }) async {
    final cookie = AuthSession.cookieHeader;
    try {
      final uri = ApiConfig.uri(path);
      final headers = {'Accept': 'application/json', 'Cookie': ?cookie};
      final response =
          await (body == null
                  ? http.get(uri, headers: headers)
                  : http.post(
                      uri,
                      headers: {
                        ...headers,
                        'Content-Type': 'application/json',
                        'X-CSRFToken': ?AuthSession.csrfToken,
                        'Origin': ApiConfig.baseUrl,
                        'Referer': '${ApiConfig.baseUrl}/',
                      },
                      body: jsonEncode(body),
                    ))
              .timeout(const Duration(seconds: 15));
      switch (response.statusCode) {
        case 200:
          return parse(jsonDecode(utf8.decode(response.bodyBytes)));
        case 401 || 403:
          throw const UpcyclingException(
            'Masuk kembali untuk mengakses permintaan.',
          );
        case 404:
          throw const UpcyclingException(
            'Permintaan Upcycling tidak ditemukan.',
          );
        case 409:
          throw const UpcyclingException(
            'Status permintaan sudah berubah. Muat ulang detail untuk melihat status terbaru.',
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
    }
  }
}

class UpcyclingException implements Exception {
  const UpcyclingException(this.message);

  final String message;

  @override
  String toString() => message;
}
