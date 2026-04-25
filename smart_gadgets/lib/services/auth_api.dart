import '../core/config/api_endpoints.dart';
import '../core/network/api_client.dart';
import '../models/auth_response.dart';
import '../models/user.dart';

class AuthApi {
  final ApiClient _client;

  AuthApi(this._client);

  Future<AuthResponse> login({
    required String email,
    required String password,
  }) async {
    final data = await _client.post(
      ApiEndpoints.login,
      data: {
        'email': email,
        'password': password,
      },
    );
    return AuthResponse.fromJson((data as Map).cast<String, dynamic>());
  }

  Future<AuthResponse> register({
    required String fullName,
    required String email,
    required String password,
  }) async {
    final data = await _client.post(
      ApiEndpoints.register,
      data: {
        'fullName': fullName,
        'email': email,
        'password': password,
      },
    );
    return AuthResponse.fromJson((data as Map).cast<String, dynamic>());
  }

  Future<User> me() async {
    final data = await _client.get(ApiEndpoints.authMe);
    return User.fromJson((data as Map).cast<String, dynamic>());
  }

  Future<void> logout() async {
    await _client.post(ApiEndpoints.logout);
  }
}
