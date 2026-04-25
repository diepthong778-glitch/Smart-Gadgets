import 'package:dio/dio.dart';

import '../storage/token_storage.dart';
import 'unauthorized_handler.dart';

class AuthInterceptor extends Interceptor {
  final TokenStorage tokenStorage;

  AuthInterceptor({
    required this.tokenStorage,
  });

  @override
  void onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    final path = options.path;
    final isAuthRequest = path.contains('/api/auth/login') ||
        path.contains('/api/auth/register');

    if (!isAuthRequest) {
      final token = await tokenStorage.readAccessToken();
      if (token != null && token.isNotEmpty) {
        options.headers['Authorization'] = 'Bearer $token';
      }
    }

    handler.next(options);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) async {
    if (err.response?.statusCode == 401) {
      await tokenStorage.clear();
      UnauthorizedHandler.instance.notify();
    }

    handler.next(err);
  }
}
