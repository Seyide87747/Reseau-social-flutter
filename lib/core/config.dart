import 'package:flutter/foundation.dart';

class AppConfig {
  AppConfig._();

  /// true : les services renvoient des données de test.
  /// false : les services appellent l'API Laravel.
  static const bool useFakeData = true;

  /// Adresse de l'API selon l'appareil.
  static String get apiBaseUrl {
    if (kIsWeb) return 'http://localhost:8000/api';
    if (defaultTargetPlatform == TargetPlatform.android) {
      return 'http://10.0.2.2:8000/api'; // émulateur Android
    }
    return 'http://localhost:8000/api';
  }
}
