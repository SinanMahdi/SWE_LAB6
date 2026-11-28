import 'package:healthfinder/core/api_client.dart';
import 'package:healthfinder/models/app_user.dart';

class AuthSession {
  const AuthSession({required this.token, required this.user});

  final String token;
  final AppUser user;

  factory AuthSession.fromJson(Map<String, dynamic> json) => AuthSession(
        token: json['token'] as String,
        user: AppUser.fromJson(json['user'] as Map<String, dynamic>),
      );
}

abstract class AuthRepository {
  Future<AuthSession> login(String phone, String password);

  Future<AuthSession> register(String name, String phone, String password);

  Future<void> logout();
}

class ApiAuthRepository implements AuthRepository {
  ApiAuthRepository(this._api);

  final ApiClient _api;

  @override
  Future<AuthSession> login(String phone, String password) async {
    final json = await _api.post('/api/auth/login',
        body: {'phone': phone.trim(), 'password': password});
    return AuthSession.fromJson(json['data'] as Map<String, dynamic>);
  }

  @override
  Future<AuthSession> register(String name, String phone, String password) async {
    final json = await _api.post('/api/auth/register',
        body: {'name': name.trim(), 'phone': phone.trim(), 'password': password});
    return AuthSession.fromJson(json['data'] as Map<String, dynamic>);
  }

  @override
  Future<void> logout() => _api.post('/api/auth/logout');
}
