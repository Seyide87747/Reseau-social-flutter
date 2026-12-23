import 'dart:typed_data';

import '../models/user_model.dart';
import 'api_client.dart';
import 'api_exception.dart';
import 'auth_service.dart';
import 'token_storage.dart';

class ApiAuthService implements AuthService {
  final ApiClient _api = ApiClient.instance;

  @override
  Future<UserModel> register({
    required String username,
    required String email,
    required String password,
  }) async {
    final data = await _api.post(
      '/register',
      body: {'username': username, 'email': email, 'password': password},
    );
    return _saveSession(data);
  }

  @override
  Future<UserModel> login({
    required String email,
    required String password,
  }) async {
    final data = await _api.post(
      '/login',
      body: {'email': email, 'password': password},
    );
    return _saveSession(data);
  }

  @override
  Future<void> logout() async {
    try {
      await _api.post('/logout');
    } on ApiException {
      // Le token est de toute façon supprimé localement.
    }
    await TokenStorage.clear();
  }

  @override
  Future<UserModel?> currentUser() async {
    if (await TokenStorage.read() == null) return null;
    try {
      final data = await _api.get('/me') as Map<String, dynamic>;
      return UserModel.fromMap(data['id'].toString(), data);
    } on ApiException catch (e) {
      if (e.statusCode == 401) await TokenStorage.clear();
      return null;
    }
  }

  @override
  Future<UserModel> updateProfile({
    String? username,
    String? bio,
    String? photoUrl,
    Uint8List? photoBytes,
    String? photoName,
  }) async {
    String? resolvedPhotoUrl = photoUrl;
    if (photoBytes != null) {
      final upload = await _api.postFile(
        '/uploads',
        field: 'image',
        bytes: photoBytes,
        filename: photoName ?? 'avatar.jpg',
      ) as Map<String, dynamic>;
      resolvedPhotoUrl =
          (upload['data'] as Map<String, dynamic>)['url'] as String;
    }
    final data = await _api.put(
      '/me',
      body: {'username': ?username, 'bio': ?bio, 'photoUrl': ?resolvedPhotoUrl},
    ) as Map<String, dynamic>;
    return UserModel.fromMap(data['id'].toString(), data);
  }

  Future<UserModel> _saveSession(dynamic data) async {
    await TokenStorage.save(data['token'] as String);
    final user = data['user'] as Map<String, dynamic>;
    return UserModel.fromMap(user['id'].toString(), user);
  }
}
