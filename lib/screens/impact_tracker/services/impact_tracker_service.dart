import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:http/http.dart' as http;

import '../../../core/api_config.dart';
import '../../auth/services/auth_service.dart';
import '../models/impact_summary.dart';

class ImpactTrackerService {
  static const String _endpoint = '/api/v1/impact-tracker/summary/';

  static const String _fallbackBaseUrl =
      'https://alisa-selvia-rebatik.pws.cs.ui.ac.id';

  Uri _summaryUri(String period) {
    try {
      return ApiConfig.uri(_endpoint, {'period': period});
    } on ApiConfigurationException {
      return Uri.parse(_fallbackBaseUrl)
          .resolve(_endpoint)
          .replace(queryParameters: {'period': period});
    }
  }

  Future<ImpactSummary> fetchSummary({String period = '12'}) async {
    final headers = <String, String>{'Accept': 'application/json'};

    // Browser tidak boleh mengatur Cookie secara manual.
    // Data komunitas dapat diakses tanpa login.
    final cookie = AuthSession.cookieHeader;

    if (!kIsWeb && cookie != null) {
      headers['Cookie'] = cookie;
    }

    final uri = _summaryUri(period);

    final http.Response response;

    try {
      response = await http
          .get(uri, headers: headers)
          .timeout(const Duration(seconds: 25));
    } on TimeoutException {
      throw Exception('Server terlalu lama merespons. Coba lagi.');
    } on http.ClientException catch (e) {
      throw Exception(
        'Koneksi API gagal. Periksa CORS dan server PWS. Detail: $e',
      );
    }

    if (response.statusCode != 200) {
      throw Exception(
        'Gagal mengambil Impact Tracker '
        '(HTTP ${response.statusCode}).',
      );
    }

    final Object? decoded;

    try {
      decoded = jsonDecode(utf8.decode(response.bodyBytes));
    } on FormatException {
      throw Exception('Respons API bukan JSON yang valid.');
    }

    if (decoded is! Map<String, dynamic>) {
      throw const FormatException('Format respons Impact Tracker tidak valid.');
    }

    return ImpactSummary.fromJson(decoded);
  }
}
