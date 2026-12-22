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
}
