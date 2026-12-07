import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';

import '../../../core/api_config.dart';
import '../../auth/services/auth_service.dart';
import '../models/donasi.dart';

class DonasiService {
  static const String _endpoint = '/api/v1/donasi/';

  Map<String, String> _headers({bool write = false}) {
    final headers = <String, String>{'Accept': 'application/json'};

    final cookie = AuthSession.cookieHeader;

    if (cookie != null) {
      headers['Cookie'] = cookie;
    }

    if (write) {
      final csrf = AuthSession.csrfToken;

      if (csrf != null) {
        headers['X-CSRFToken'] = csrf;
      }

      headers['Origin'] = ApiConfig.baseUrl;
      headers['Referer'] = '${ApiConfig.baseUrl}/';
    }

    return headers;
  }

  Future<List<Donasi>> fetchDonasi({String query = ''}) async {
    final response = await http
        .get(ApiConfig.uri(_endpoint, {'q': query}), headers: _headers())
        .timeout(const Duration(seconds: 20));

    if (response.statusCode == 401) {
      throw Exception('Silakan login terlebih dahulu.');
    }

    if (response.statusCode != 200) {
      throw Exception(
        'Gagal mengambil riwayat '
        '(HTTP ${response.statusCode}).',
      );
    }

    final data = jsonDecode(utf8.decode(response.bodyBytes)) as List;

    return data
        .map((item) => Donasi.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  Future<void> createDonasi({
    required Map<String, String> fields,
    XFile? photo,
  }) async {
    final request = http.MultipartRequest('POST', ApiConfig.uri(_endpoint));

    request.headers.addAll(_headers(write: true));

    request.fields.addAll(fields);

    if (photo != null) {
      final bytes = await photo.readAsBytes();

      if (bytes.length > 5 * 1024 * 1024) {
        throw Exception('Ukuran foto maksimal 5 MB.');
      }

      request.files.add(
        http.MultipartFile.fromBytes('photo', bytes, filename: photo.name),
      );
    }

    final streamed = await request.send().timeout(const Duration(seconds: 30));

    final response = await http.Response.fromStream(streamed)
        .timeout(const Duration(seconds: 30));

    if (response.statusCode == 201) {
      return;
    }

    if (response.statusCode == 401) {
      throw Exception('Silakan login terlebih dahulu.');
    }

    if (response.statusCode == 403) {
      throw Exception(
        'Sesi atau CSRF tidak valid. '
        'Coba login kembali.',
      );
    }

    if (response.statusCode == 400) {
      final data =
          jsonDecode(utf8.decode(response.bodyBytes)) as Map<String, dynamic>;

      final errors = data['errors'];

      if (errors is Map) {
        final messages = <String>[];

        errors.forEach((key, value) {
          if (value is List) {
            for (final error in value) {
              messages.add('$key: ${error['message']}');
            }
          }
        });

        if (messages.isNotEmpty) {
          throw Exception(messages.join('\n'));
        }
      }
    }

    throw Exception(
      'Gagal mengirim donasi '
      '(HTTP ${response.statusCode}).',
    );
  }
}
