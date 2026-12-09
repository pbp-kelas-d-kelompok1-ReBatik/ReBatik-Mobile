import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../../../core/api_config.dart';
import '../../auth/services/auth_service.dart';
import '../models/rewards_history.dart';
import '../models/rewards_overview.dart';
import '../models/rewards_voucher.dart';

class RewardsService {
  const RewardsService();

  static const _overviewPath = '/api/v1/rewards/overview/';
  static const _historyPath = '/api/v1/rewards/history/';
  static const _catalogPath = '/api/v1/rewards/catalog/';

  Future<RewardsOverview> fetchOverview() =>
      _get(_overviewPath, RewardsOverview.fromJson, 'saldo dan level');

  Future<RewardsHistoryPageData> fetchHistory({required int page}) => _get(
    _historyPath,
    RewardsHistoryPageData.fromJson,
    'riwayat poin',
    query: {'page': '$page'},
  );

  Future<List<RewardsVoucher>> fetchCatalog() => _get(_catalogPath, (data) {
    if (data is! List<dynamic>) throw const FormatException('Invalid catalog');
    return data.map(RewardsVoucher.fromJson).toList();
  }, 'katalog voucher');

  Future<T> _get<T>(
    String path,
    T Function(Object?) parse,
    String subject, {
    Map<String, String>? query,
  }) async {
    try {
      final response = await http
          .get(
            ApiConfig.uri(path, query),
            headers: {
              'Accept': 'application/json',
              'Cookie': ?AuthSession.cookieHeader,
            },
          )
          .timeout(const Duration(seconds: 30));
      return switch (response.statusCode) {
        200 => parse(jsonDecode(utf8.decode(response.bodyBytes))),
        401 || 403 => throw RewardsException(
          'Masuk kembali untuk melihat $subject.',
          requiresLogin: true,
        ),
        429 => throw const RewardsException('Tunggu sebentar lalu coba lagi.'),
        _ => throw RewardsException(
          '${subject[0].toUpperCase()}${subject.substring(1)} tidak dapat dimuat.',
        ),
      };
    } on ApiConfigurationException {
      throw const RewardsException(ApiConfigurationException.message);
    } on TimeoutException {
      throw const RewardsException('Koneksi terlalu lama.');
    } on http.ClientException {
      throw const RewardsException('Periksa koneksi internetmu.');
    } on FormatException {
      throw RewardsException('Data $subject tidak dapat dibaca.');
    }
  }
}

class RewardsException implements Exception {
  const RewardsException(this.message, {this.requiresLogin = false});

  final String message;
  final bool requiresLogin;
}
