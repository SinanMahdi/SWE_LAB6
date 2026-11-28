import 'package:flutter/foundation.dart';

/// Backend address. Override at build time, e.g.
///   flutter run --dart-define=API_BASE_URL=http://192.168.0.10:8000
/// Defaults: the Android emulator reaches the host PC at 10.0.2.2,
/// a web build served next to the API uses localhost.
class AppConfig {
  static const String _fromEnvironment = String.fromEnvironment('API_BASE_URL');

  static String get apiBaseUrl {
    if (_fromEnvironment.isNotEmpty) return _fromEnvironment;
    return kIsWeb ? 'http://localhost:8000' : 'http://10.0.2.2:8000';
  }
}
