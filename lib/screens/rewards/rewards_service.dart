import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../../core/api_config.dart';
import '../auth/services/auth_service.dart';
import 'rewards_overview.dart';

class RewardsService {
  const RewardsService();

  static const _overviewPath = '/api/v1/rewards/overview/';

  Future<RewardsOverview> fetchOverview() async {
    try {
      final response = await http
          .get(
            ApiConfig.uri(_overviewPath),
            headers: {
              'Accept': 'application/json',
              'Cookie': ?AuthSession.cookieHeader,
            },
          )
          .timeout(const Duration(seconds: 30));
      return switch (response.statusCode) {
        200 => RewardsOverview.fromJson(
          jsonDecode(utf8.decode(response.bodyBytes)),
        ),
        401 || 403 => throw const RewardsException(
          'Masuk kembali untuk melihat saldo dan level.',
          requiresLogin: true,
        ),
        429 => throw const RewardsException('Tunggu sebentar lalu coba lagi.'),
        _ => throw const RewardsException(
          'Saldo dan level tidak dapat dimuat.',
        ),
      };
    } on ApiConfigurationException {
      throw const RewardsException(ApiConfigurationException.message);
    } on TimeoutException {
      throw const RewardsException('Koneksi terlalu lama.');
    } on http.ClientException {
      throw const RewardsException('Periksa koneksi internetmu.');
    } on FormatException {
      throw const RewardsException('Data saldo dan level tidak dapat dibaca.');
    }
  }
}

class RewardsException implements Exception {
  const RewardsException(this.message, {this.requiresLogin = false});

  final String message;
  final bool requiresLogin;
}
