import 'package:dio/dio.dart';

import '../config/env_config.dart';
import '../errors/app_exception.dart';
import '../storage/secure_storage_service.dart';

typedef OnUnauthorizedCallback = Future<void> Function();

/// Dio interceptor that attaches the bearer access token from secure storage
/// and triggers [onUnauthorized] when the backend returns HTTP 401.
class AuthInterceptor extends Interceptor {
  AuthInterceptor({
    required this.storage,
    this.onUnauthorized,
  });

  final SecureStorageService storage;
  final OnUnauthorizedCallback? onUnauthorized;

  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    final token = await storage.read(key: StorageKeys.accessToken);
    if (token != null && token.isNotEmpty) {
      options.headers['Authorization'] = 'Bearer $token';
    }
    handler.next(options);
  }

  @override
  Future<void> onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    if (err.response?.statusCode == 401 && onUnauthorized != null) {
      await onUnauthorized!();
    }
    handler.next(err);
  }
}

/// Centralized HTTP client abstraction for the shared loyalty platform API.
///
/// Final endpoint paths, request payloads, and response schemas will be wired
/// into feature data sources once the backend API contract is supplied.
class ApiClient {
  ApiClient({
    required SecureStorageService storage,
    OnUnauthorizedCallback? onUnauthorized,
    Dio? dio,
  }) : _dio = dio ??
            Dio(
              BaseOptions(
                baseUrl: EnvConfig.apiBaseUrl,
                connectTimeout: EnvConfig.connectTimeout,
                receiveTimeout: EnvConfig.receiveTimeout,
                headers: const {
                  'Accept': 'application/json',
                  'Content-Type': 'application/json',
                },
              ),
            ) {
    _dio.interceptors.add(
      AuthInterceptor(storage: storage, onUnauthorized: onUnauthorized),
    );
  }

  final Dio _dio;

  Dio get raw => _dio;

  Future<Response<T>> get<T>(
    String path, {
    Map<String, dynamic>? queryParameters,
    Options? options,
  }) async {
    try {
      return await _dio.get<T>(
        path,
        queryParameters: queryParameters,
        options: options,
      );
    } on DioException catch (e) {
      throw _mapDioException(e);
    }
  }

  Future<Response<T>> post<T>(
    String path, {
    Object? data,
    Map<String, dynamic>? queryParameters,
    Options? options,
  }) async {
    try {
      return await _dio.post<T>(
        path,
        data: data,
        queryParameters: queryParameters,
        options: options,
      );
    } on DioException catch (e) {
      throw _mapDioException(e);
    }
  }

  AppException _mapDioException(DioException e) {
    final statusCode = e.response?.statusCode;
    if (e.type == DioExceptionType.connectionTimeout ||
        e.type == DioExceptionType.receiveTimeout ||
        e.type == DioExceptionType.connectionError) {
      return NetworkException(
        'Unable to reach the server. Please check your internet connection.',
        cause: e,
      );
    }
    if (statusCode == 401) {
      return UnauthorizedException(
        'Your session has expired. Please sign in again.',
        cause: e,
      );
    }
    if (statusCode == 400 || statusCode == 422) {
      return ValidationException(
        'Please check the submitted details and try again.',
        cause: e,
      );
    }
    if (statusCode == 409) {
      return ConflictException(
        'This action conflicts with an existing record.',
        cause: e,
      );
    }
    if (statusCode != null && statusCode >= 500) {
      return ServerException(
        'The service is temporarily unavailable. Please try again shortly.',
        cause: e,
      );
    }
    return UnknownException(
      e.message ?? 'An unexpected network error occurred.',
      cause: e,
    );
  }
}
