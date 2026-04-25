import 'package:dio/dio.dart';

import '../config/app_config.dart';
import '../storage/token_storage.dart';
import 'api_exception.dart';
import 'auth_interceptor.dart';

class ApiClient {
  final Dio _dio;

  ApiClient({
    required TokenStorage tokenStorage,
    Dio? dio,
  }) : _dio = dio ??
            Dio(
              BaseOptions(
                baseUrl: AppConfig.baseUrl,
                connectTimeout: AppConfig.connectTimeout,
                receiveTimeout: AppConfig.receiveTimeout,
                headers: const {
                  'Accept': 'application/json',
                  'Content-Type': 'application/json',
                },
              ),
            ) {
    _dio.interceptors.add(AuthInterceptor(tokenStorage: tokenStorage));
  }

  Future<dynamic> get(
    String path, {
    Map<String, dynamic>? queryParameters,
  }) async {
    try {
      final response = await _dio.get(
        path,
        queryParameters: queryParameters,
      );
      return _unwrap(response.data);
    } on DioException catch (error) {
      throw _toApiException(error);
    }
  }

  Future<dynamic> post(
    String path, {
    Object? data,
    Map<String, dynamic>? queryParameters,
  }) async {
    try {
      final response = await _dio.post(
        path,
        data: data,
        queryParameters: queryParameters,
      );
      return _unwrap(response.data);
    } on DioException catch (error) {
      throw _toApiException(error);
    }
  }

  Future<dynamic> put(
    String path, {
    Object? data,
    Map<String, dynamic>? queryParameters,
  }) async {
    try {
      final response = await _dio.put(
        path,
        data: data,
        queryParameters: queryParameters,
      );
      return _unwrap(response.data);
    } on DioException catch (error) {
      throw _toApiException(error);
    }
  }

  Future<void> delete(String path) async {
    try {
      await _dio.delete(path);
    } on DioException catch (error) {
      throw _toApiException(error);
    }
  }

  Future<dynamic> sendMultipart(
    String path, {
    required FormData formData,
    required String method,
  }) async {
    try {
      final response = await _dio.request(
        path,
        data: formData,
        options: Options(
          method: method,
          contentType: Headers.multipartFormDataContentType,
        ),
      );
      return _unwrap(response.data);
    } on DioException catch (error) {
      throw _toApiException(error);
    }
  }

  dynamic _unwrap(dynamic data) {
    if (data is Map<String, dynamic> && data.containsKey('data')) {
      return data['data'];
    }
    return data;
  }

  ApiException _toApiException(DioException error) {
    final statusCode = error.response?.statusCode;

    if (statusCode == 401) {
      return ApiException(
        message: 'Phiên đăng nhập đã hết hạn. Vui lòng đăng nhập lại.',
        statusCode: statusCode,
        rawError: error,
      );
    }

    if (error.type == DioExceptionType.connectionTimeout ||
        error.type == DioExceptionType.receiveTimeout ||
        error.type == DioExceptionType.sendTimeout ||
        error.type == DioExceptionType.connectionError) {
      return ApiException(
        message: 'Không thể kết nối máy chủ.',
        statusCode: statusCode,
        rawError: error,
      );
    }

    final responseData = error.response?.data;
    if (responseData is Map && responseData['message'] is String) {
      return ApiException(
        message: responseData['message'] as String,
        statusCode: statusCode,
        rawError: error,
      );
    }

    return ApiException(
      message: 'Đã có lỗi xảy ra. Vui lòng thử lại.',
      statusCode: statusCode,
      rawError: error,
    );
  }
}
