import '../core/storage/token_storage.dart';
import '../models/user.dart';
import '../services/auth_api.dart';

class AuthRepository {
  final AuthApi _api;
  final TokenStorage _tokenStorage;

  User? currentUser;

  AuthRepository({
    required AuthApi api,
    required TokenStorage tokenStorage,
  })  : _api = api,
        _tokenStorage = tokenStorage;

  Future<User> login({
    required String email,
    required String password,
  }) async {
    final response = await _api.login(email: email, password: password);
    await _tokenStorage.saveTokens(
      accessToken: response.accessToken,
      refreshToken: response.refreshToken,
    );
    currentUser = response.user;
    return response.user;
  }

  Future<User> register({
    required String fullName,
    required String email,
    required String password,
  }) async {
    final response = await _api.register(
      fullName: fullName,
      email: email,
      password: password,
    );
    await _tokenStorage.saveTokens(
      accessToken: response.accessToken,
      refreshToken: response.refreshToken,
    );
    currentUser = response.user;
    return response.user;
  }

  Future<bool> restoreSession() async {
    final token = await _tokenStorage.readAccessToken();
    if (token == null || token.isEmpty) {
      return false;
    }

    try {
      currentUser = await _api.me();
      return true;
    } catch (_) {
      await _tokenStorage.clear();
      currentUser = null;
      return false;
    }
  }

  Future<void> logout() async {
    try {
      await _api.logout();
    } catch (_) {
      // Local logout must still happen when the network is unavailable.
    }

    await _tokenStorage.clear();
    currentUser = null;
  }
}
