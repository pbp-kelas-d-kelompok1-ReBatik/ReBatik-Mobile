// Alamat server Django ReBatik dari konfigurasi build.
class ApiConfig {
  static const _configuredUrl = String.fromEnvironment('API_BASE_URL');
  static final _base = _parseBase();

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
    return _base.resolve(path)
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
