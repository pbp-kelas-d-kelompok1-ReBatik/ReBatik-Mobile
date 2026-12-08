import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../../../core/api_config.dart';
import '../../auth/services/auth_service.dart';
import '../models/impact_summary.dart';

class ImpactTrackerService {
  static const String _endpoint = '/api/v1/impact-tracker/summary/';

  /// Alamat PWS ReBatik, sama dengan nilai di `env.example.json`.
  /// Dipakai hanya bila aplikasi dijalankan tanpa `--dart-define`
  /// sehingga `ApiConfig` belum punya `API_BASE_URL`.
  static const String _fallbackBaseUrl =
      'https://alisa-selvia-rebatik.pws.cs.ui.ac.id';

  Uri _summaryUri(String period) {
    final query = {'period': period};
    try {
      return ApiConfig.uri(_endpoint, query);
    } on ApiConfigurationException {
      return Uri.parse(_fallbackBaseUrl)
          .resolve(_endpoint)
          .replace(queryParameters: query);
    }
  }

  Future<ImpactSummary> fetchSummary({String period = '12'}) async {
    final headers = <String, String>{'Accept': 'application/json'};

    final cookie = AuthSession.cookieHeader;

    if (cookie != null) {
      headers['Cookie'] = cookie;
    }

    final http.Response response;
    try {
      response = await http
          .get(_summaryUri(period), headers: headers)
          .timeout(const Duration(seconds: 25));
    } on TimeoutException {
      throw Exception(
        'Server tidak merespons dalam 25 detik.\n'
        'Alamat: ${_summaryUri(period)}',
      );
    } on http.ClientException catch (error) {
      // Tampilkan alamat dan pesan asli supaya penyebabnya kelihatan
      // (misalnya salah alamat, server mati, atau diblokir CORS di Chrome).
      throw Exception(
        'Tidak dapat terhubung ke server.\n'
        'Alamat: ${_summaryUri(period)}\n'
        'Detail: ${error.message}',
      );
    }

    if (response.statusCode != 200) {
      if (response.statusCode == 401) {
        throw Exception('Sesi login tidak valid.');
      }

      if (response.statusCode == 404) {
        throw Exception(
          'API Impact Tracker belum tersedia di server (HTTP 404). '
          'Pastikan backend terbaru sudah di-deploy.',
        );
      }

      throw Exception(
        'Gagal mengambil Impact Tracker '
        '(HTTP ${response.statusCode}).',
      );
    }

    final Object? decoded;
    try {
      decoded = jsonDecode(utf8.decode(response.bodyBytes));
    } on FormatException {
      throw Exception(
        'Server mengirim respons yang bukan JSON. '
        'Kemungkinan API Impact Tracker belum di-deploy.',
      );
    }

    if (decoded is! Map<String, dynamic>) {
      throw const FormatException('Format respons Impact Tracker tidak valid.');
    }

    return ImpactSummary.fromJson(decoded);
  }
}
