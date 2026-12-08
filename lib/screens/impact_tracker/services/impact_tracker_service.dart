import 'dart:convert';

import 'package:http/http.dart' as http;

import '../../../core/api_config.dart';
import '../../auth/services/auth_service.dart';
import '../models/impact_summary.dart';

class ImpactTrackerService {
  static const String _endpoint = '/api/v1/impact-tracker/summary/';

  Future<ImpactSummary> fetchSummary({String period = '12'}) async {
    final headers = <String, String>{'Accept': 'application/json'};

    final cookie = AuthSession.cookieHeader;

    if (cookie != null) {
      headers['Cookie'] = cookie;
    }

    final response = await http
        .get(ApiConfig.uri(_endpoint, {'period': period}), headers: headers)
        .timeout(const Duration(seconds: 25));

    if (response.statusCode != 200) {
      if (response.statusCode == 401) {
        throw Exception('Sesi login tidak valid.');
      }

      throw Exception(
        'Gagal mengambil Impact Tracker '
        '(HTTP ${response.statusCode}).',
      );
    }

    final decoded = jsonDecode(utf8.decode(response.bodyBytes));

    if (decoded is! Map<String, dynamic>) {
      throw const FormatException('Format respons Impact Tracker tidak valid.');
    }

    return ImpactSummary.fromJson(decoded);
  }
}
