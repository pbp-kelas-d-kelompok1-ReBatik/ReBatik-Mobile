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
  static const _vouchersPath = '/api/v1/rewards/vouchers/';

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

  Future<List<RewardsRedemption>> fetchVouchers() => _get(_vouchersPath, (
    data,
  ) {
    if (data is! List<dynamic>) throw const FormatException('Invalid vouchers');
    return data.map(RewardsRedemption.fromJson).toList();
  }, 'voucher saya');

  Future<RewardsRedemption> redeemVoucher(int voucherId) async {
    final cookie = AuthSession.cookieHeader;
    final csrf = AuthSession.csrfToken;
    if (AuthSession.sessionId == null ||
        cookie == null ||
        csrf == null ||
        csrf.isEmpty) {
      throw const RewardsException(
        'Masuk kembali untuk menukar voucher.',
        requiresLogin: true,
      );
    }

    const unknownOutcome = RewardsException(
      'Hasil penukaran belum bisa dikonfirmasi. Periksa Voucher Saya sebelum menukar lagi.',
      outcomeUnknown: true,
    );
    try {
      final response = await http
          .post(
            ApiConfig.uri('$_catalogPath$voucherId/redeem/'),
            headers: {
              'Accept': 'application/json',
              'Cookie': cookie,
              'X-CSRFToken': csrf,
              'Origin': ApiConfig.baseUrl,
              'Referer': '${ApiConfig.baseUrl}/',
            },
          )
          .timeout(const Duration(seconds: 30));
      switch (response.statusCode) {
        case 201:
          final json = jsonDecode(utf8.decode(response.bodyBytes));
          if (json case {'redemption': final Object? redemption}) {
            return RewardsRedemption.fromJson(redemption);
          }
          throw unknownOutcome;
        case 400:
          final json = jsonDecode(utf8.decode(response.bodyBytes));
          if (json case {'detail': final String detail}
              when detail.isNotEmpty) {
            throw RewardsException(detail);
          }
          throw const RewardsException('Penukaran voucher ditolak.');
        case 401:
        case 403:
          throw const RewardsException(
            'Masuk kembali untuk menukar voucher.',
            requiresLogin: true,
          );
        case 404:
          throw const RewardsException('Voucher tidak tersedia.');
        case 429:
          throw const RewardsException('Tunggu sebentar lalu coba lagi.');
        default:
          throw unknownOutcome;
      }
    } on ApiConfigurationException {
      throw const RewardsException(ApiConfigurationException.message);
    } on TimeoutException {
      throw unknownOutcome;
    } on http.ClientException {
      throw unknownOutcome;
    } on FormatException {
      throw unknownOutcome;
    }
  }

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
  const RewardsException(
    this.message, {
    this.requiresLogin = false,
    this.outcomeUnknown = false,
  });

  final String message;
  final bool requiresLogin;
  final bool outcomeUnknown;
}
