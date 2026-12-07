import 'dart:async';

import 'package:rebatik_mobile/core/api_config.dart';

/// Dijalankan otomatis oleh `flutter test` untuk semua tes di folder ini.
/// Jika API_BASE_URL tidak diberikan lewat --dart-define, pakai alamat tiruan
/// supaya tes tidak melempar ApiConfigurationException.
Future<void> testExecutable(FutureOr<void> Function() testMain) async {
  if (const String.fromEnvironment('API_BASE_URL').isEmpty) {
    ApiConfig.useTestBase('https://rebatik.test');
  }
  await testMain();
}