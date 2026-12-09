import 'package:flutter/foundation.dart' show visibleForTesting;

// Alamat server Django ReBatik.
class ApiConfig {
  static const _configuredUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'https://alisa-selvia-rebatik.pws.cs.ui.ac.id',
  );

  static Uri? _testBase;
  static Uri? _parsedBase;

  static Uri get _base => _testBase ?? (_parsedBase ??= _parseBase());

  /// Khusus untuk pengujian.
  @visibleForTesting
  static void useTestBase(String? url) =>
      _testBase = url == null ? null : Uri.parse(url);

  static String get baseUrl => _base.origin;

  static Uri _parseBase() {
    final url = Uri.tryParse(_configuredUrl.trim());

    if (url == null ||
        (url.scheme != 'https' && url.scheme != 'http') ||
        url.host.isEmpty ||
        url.userInfo.isNotEmpty ||
        (url.path.isNotEmpty && url.path != '/') ||
        url.hasQuery ||
        url.hasFragment) {
      throw const ApiConfigurationException();
    }

    return url;
  }

  static Uri uri(String path, [Map<String, String>? query]) {
    final cleanQuery = <String, String>{
      for (final entry in (query ?? const <String, String>{}).entries)
        if (entry.value.isNotEmpty) entry.key: entry.value,
    };

    return _base
        .resolve(path)
        .replace(queryParameters: cleanQuery.isEmpty ? null : cleanQuery);
  }
}

class ApiConfigurationException implements Exception {
  const ApiConfigurationException();

  static const message =
      'API_BASE_URL belum dikonfigurasi. Jalankan aplikasi dengan file konfigurasi di README.';

  @override
  String toString() => message;
}
