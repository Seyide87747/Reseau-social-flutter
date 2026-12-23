import 'package:flutter/foundation.dart';

class AppConfig {
  AppConfig._();

  /// true : les services renvoient des données de test.
  /// false : les services appellent l'API Laravel.
  /// Surchargeable au build via `--dart-define=USE_FAKE_DATA=false`.
  static const bool useFakeData = bool.fromEnvironment(
    'USE_FAKE_DATA',
    defaultValue: true,
  );

  /// Adresse personnalisable via `--dart-define=API_BASE_URL=https://...`
  static const String _envApiBaseUrl = String.fromEnvironment('API_BASE_URL');

  /// Adresse de l'API selon l'appareil.
  static String get apiBaseUrl {
    if (_envApiBaseUrl.isNotEmpty) return _envApiBaseUrl;
    if (kIsWeb) return 'http://localhost:8000/api';
    if (defaultTargetPlatform == TargetPlatform.android) {
      return 'http://10.0.2.2:8000/api'; // émulateur Android
    }
    return 'http://localhost:8000/api';
  }
}
