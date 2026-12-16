import 'package:flutter/foundation.dart';

class ApiConfig {
  /// Override at build/run time via:
  /// flutter run --dart-define=API_BASE_URL=http://localhost:8000
  static const String _envBaseUrl = String.fromEnvironment('API_BASE_URL');

  static String get baseUrl {
    if (_envBaseUrl.isNotEmpty) {
      return _envBaseUrl;
    }
    if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
      // Android emulator routes host loopback through 10.0.2.2
      return 'http://10.0.2.2:8000';
    }
    return 'http://localhost:8000';
  }
}
