import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';

import '../../../core/api_config.dart';
import '../../auth/services/auth_service.dart';
import '../profile_overview.dart';

class ProfileService {
  const ProfileService();

  static const _overviewPath = '/api/v1/profile/overview/';
  static const _profilePath = '/api/v1/profile/';

  Map<String, String> _headers({bool write = false}) {
    final headers = <String, String>{
      'Accept': 'application/json',
      if (AuthSession.cookieHeader != null) 'Cookie': AuthSession.cookieHeader!,
    };

    if (write) {
      headers.addAll({
        'X-CSRFToken': AuthSession.csrfToken!,
        'Origin': ApiConfig.baseUrl,
        'Referer': '${ApiConfig.baseUrl}/',
      });
    }

    return headers;
  }

  void _checkSession({bool write = false}) {
    if (!AuthSession.isLoggedIn || AuthSession.sessionId == null) {
      throw const ProfileException(
        'Masuk kembali untuk mengakses profil.',
        requiresLogin: true,
      );
    }

    if (write &&
        (AuthSession.csrfToken == null || AuthSession.csrfToken!.isEmpty)) {
      throw const ProfileException(
        'Sesi login tidak valid. Silakan masuk kembali.',
        requiresLogin: true,
      );
    }
  }

  Future<ProfileOverview> fetchOverview() async {
    _checkSession();

    try {
      final response = await http
          .get(ApiConfig.uri(_overviewPath), headers: _headers())
          .timeout(const Duration(seconds: 30));

      if (response.statusCode == 200) {
        return ProfileOverview.fromJson(
          jsonDecode(utf8.decode(response.bodyBytes)),
        );
      }

      if (response.statusCode == 401 || response.statusCode == 403) {
        throw const ProfileException(
          'Sesi login berakhir. Silakan masuk kembali.',
          requiresLogin: true,
        );
      }

      if (response.statusCode == 404) {
        throw const ProfileException('API profil belum tersedia di server.');
      }

      if (response.statusCode == 429) {
        throw const ProfileException('Tunggu sebentar lalu coba lagi.');
      }

      throw ProfileException(
        'Profil tidak dapat dimuat (HTTP ${response.statusCode}).',
      );
    } on ProfileException {
      rethrow;
    } on ApiConfigurationException {
      throw const ProfileException(ApiConfigurationException.message);
    } on TimeoutException {
      throw const ProfileException('Server tidak merespons. Coba lagi.');
    } on http.ClientException {
      throw const ProfileException('Periksa koneksi internetmu.');
    } on FormatException {
      throw const ProfileException('Data profil dari server tidak valid.');
    }
  }

  Future<void> saveProfile({
    required bool profileExists,
    required ProfileUpdate update,
    XFile? avatar,
  }) async {
    _checkSession(write: true);

    final uri = ApiConfig.uri(_profilePath);

    try {
      late http.Response response;

      if (avatar != null) {
        final bytes = await avatar.readAsBytes();

        if (bytes.length > 5 * 1024 * 1024) {
          throw const ProfileException('Ukuran foto maksimal 5 MB.');
        }

        final request = http.MultipartRequest(
          profileExists ? 'PATCH' : 'POST',
          uri,
        );

        request.headers.addAll(_headers(write: true));
        request.fields.addAll(
          update.toJson().map((key, value) => MapEntry(key, value.toString())),
        );
        request.files.add(
          http.MultipartFile.fromBytes('avatar', bytes, filename: avatar.name),
        );

        final streamed = await request.send().timeout(
          const Duration(seconds: 30),
        );
        response = await http.Response.fromStream(streamed)
            .timeout(const Duration(seconds: 30));
      } else {
        final headers = {
          ..._headers(write: true),
          'Content-Type': 'application/json; charset=UTF-8',
        };

        response = profileExists
            ? await http
                  .patch(
                    uri,
                    headers: headers,
                    body: jsonEncode(update.toJson()),
                  )
                  .timeout(const Duration(seconds: 30))
            : await http
                  .post(
                    uri,
                    headers: headers,
                    body: jsonEncode(update.toJson()),
                  )
                  .timeout(const Duration(seconds: 30));
      }

      if (response.statusCode == 200 || response.statusCode == 201) return;

      throw _responseError(response);
    } on ProfileException {
      rethrow;
    } on ApiConfigurationException {
      throw const ProfileException(ApiConfigurationException.message);
    } on TimeoutException {
      throw const ProfileException('Server tidak merespons. Coba lagi.');
    } on http.ClientException {
      throw const ProfileException('Tidak dapat mengirim perubahan profil.');
    }
  }

  ProfileException _responseError(http.Response response) {
    if (response.statusCode == 401 || response.statusCode == 403) {
      return const ProfileException(
        'Sesi login atau CSRF tidak valid. Silakan masuk kembali.',
        requiresLogin: true,
      );
    }

    var message = 'Profil gagal disimpan.';

    try {
      final data = jsonDecode(utf8.decode(response.bodyBytes));

      if (data is Map) {
        if (data['detail'] is String) {
          message = data['detail'] as String;
        } else {
          final errors = <String>[];
          data.forEach((key, value) {
            if (value is List) errors.add('$key: ${value.join(', ')}');
          });
          if (errors.isNotEmpty) message = errors.join('\n');
        }
      }
    } on FormatException {
      // Gunakan pesan umum jika respons bukan JSON.
    }

    return ProfileException(message);
  }
}

class ProfileException implements Exception {
  const ProfileException(this.message, {this.requiresLogin = false});

  final String message;
  final bool requiresLogin;

  @override
  String toString() => message;
}
