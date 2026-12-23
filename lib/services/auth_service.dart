import 'dart:typed_data';

import '../models/user_model.dart';

abstract class AuthService {
  Future<UserModel> register({
    required String username,
    required String email,
    required String password,
  });
  Future<UserModel> login({required String email, required String password});
  Future<void> logout();
  Future<UserModel?> currentUser();
  Future<UserModel> updateProfile({
    String? username,
    String? bio,
    String? photoUrl,
    Uint8List? photoBytes,
    String? photoName,
  });
}

class FakeAuthService implements AuthService {
  UserModel? _user;

  @override
  Future<UserModel> register({
    required String username,
    required String email,
    required String password,
  }) async {
    await Future.delayed(const Duration(milliseconds: 400));
    _user = UserModel(
      id: '1',
      username: username,
      email: email,
      createdAt: DateTime.now(),
    );
    return _user!;
  }

  @override
  Future<UserModel> login({
    required String email,
    required String password,
  }) async {
    await Future.delayed(const Duration(milliseconds: 400));
    _user = UserModel(
      id: '1',
      username: email.split('@').first,
      email: email,
      createdAt: DateTime.now(),
    );
    return _user!;
  }

  @override
  Future<void> logout() async {
    _user = null;
  }

  @override
  Future<UserModel?> currentUser() async => _user;
  @override
  Future<UserModel> updateProfile({
    String? username,
    String? bio,
    String? photoUrl,
    Uint8List? photoBytes,
    String? photoName,
  }) async {
    await Future.delayed(const Duration(milliseconds: 300));
    _user = _user!.copyWith(
      username: username,
      bio: bio,
      photoUrl: photoUrl ?? _user!.photoUrl,
    );
    return _user!;
  }
}
