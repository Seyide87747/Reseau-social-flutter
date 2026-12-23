import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../core/config.dart';
import 'api_exception.dart';
import 'token_storage.dart';

class ApiClient {
  ApiClient._();

  static final ApiClient instance = ApiClient._();

  Uri _uri(String path) => Uri.parse('${AppConfig.apiBaseUrl}$path');

  Future<Map<String, String>> _headers() async {
    final token = await TokenStorage.read();
    return {
      'Accept': 'application/json',
      'Content-Type': 'application/json',
      if (token != null) 'Authorization': 'Bearer $token',
    };
  }

  Future<dynamic> get(String path) async {
    return _send(http.get(_uri(path), headers: await _headers()));
  }

  Future<dynamic> post(String path, {Map<String, dynamic>? body}) async {
    return _send(
      http.post(_uri(path), headers: await _headers(), body: jsonEncode(body)),
    );
  }

  Future<dynamic> put(String path, {Map<String, dynamic>? body}) async {
    return _send(
      http.put(_uri(path), headers: await _headers(), body: jsonEncode(body)),
    );
  }

  Future<dynamic> delete(String path) async {
    return _send(http.delete(_uri(path), headers: await _headers()));
  }

  Future<dynamic> postFile(
    String path, {
    required String field,
    required List<int> bytes,
    required String filename,
  }) async {
    final token = await TokenStorage.read();
    final request = http.MultipartRequest('POST', _uri(path))
      ..headers['Accept'] = 'application/json'
      ..files.add(
        http.MultipartFile.fromBytes(field, bytes, filename: filename),
      );
    if (token != null) request.headers['Authorization'] = 'Bearer $token';
    return _send(request.send().then(http.Response.fromStream));
  }

  Future<dynamic> _send(Future<http.Response> request) async {
    try {
      return _handle(await request.timeout(const Duration(seconds: 20)));
    } on TimeoutException {
      throw const ApiException(
        'Le serveur met trop de temps à répondre (délai dépassé).',
      );
    } on ApiException {
      rethrow;
    } catch (e) {
      throw ApiException('Impossible de joindre le serveur ($e).');
    }
  }

  dynamic _handle(http.Response response) {
    final decoded = response.body.isEmpty ? null : jsonDecode(response.body);

    if (response.statusCode >= 200 && response.statusCode < 300) {
      return decoded;
    }

    var message = 'Erreur ${response.statusCode}';
    if (decoded is Map) {
      final errors = decoded['errors'];
      if (errors is Map && errors.isNotEmpty) {
        final first = errors.values.first;
        if (first is List && first.isNotEmpty) message = first.first.toString();
      } else if (decoded['message'] is String) {
        message = decoded['message'];
      }
    }
    throw ApiException(message, statusCode: response.statusCode);
  }
}
