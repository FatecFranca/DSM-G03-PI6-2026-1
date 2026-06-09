import '../../core/api_client.dart';

class AuthService {
  AuthService(this._client);

  final ApiClient _client;

  Future<Map<String, dynamic>> login({
    required String email,
    required String password,
  }) async {
    final response = await _client.postJson(
      '/auth/login',
      body: {
        'email': email,
        'password': password,
      },
    );
    return response;
  }

  Future<Map<String, dynamic>> register({
    required String name,
    required String email,
    required String password,
  }) async {
    final response = await _client.postJson(
      '/auth/register',
      body: {
        'name': name,
        'email': email,
        'password': password,
      },
    );
    return response;
  }
}