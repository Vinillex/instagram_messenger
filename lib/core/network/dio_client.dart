import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

import '../error/exceptions.dart';
import 'api_endpoints.dart';

/// Signature for a function that returns the current access token, if any.
typedef TokenProvider = Future<String?> Function();

/// Signature invoked when the API reports the access token is no longer
/// valid (expired/revoked), so the auth layer can force a re-login.
typedef OnUnauthorized = Future<void> Function();

/// Thin wrapper around [Dio] that centralizes base configuration, auth
/// header injection, logging, and exception translation so every data
/// source throws the same well-defined [Exception] types instead of raw
/// [DioException]s.
class DioClient {
  final Dio dio;

  DioClient({
    required TokenProvider tokenProvider,
    required OnUnauthorized onUnauthorized,
    Dio? dioOverride,
  }) : dio = dioOverride ??
            Dio(
              BaseOptions(
                baseUrl: ApiEndpoints.graphApiBase,
                connectTimeout: const Duration(seconds: 15),
                receiveTimeout: const Duration(seconds: 15),
                sendTimeout: const Duration(seconds: 15),
              ),
            ) {
    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          final token = await tokenProvider();
          if (token != null) {
            options.headers['Authorization'] = 'Bearer $token';
          }
          handler.next(options);
        },
        onError: (error, handler) async {
          if (error.response?.statusCode == 401) {
            await onUnauthorized();
          }
          handler.next(error);
        },
      ),
    );

    if (kDebugMode) {
      dio.interceptors.add(
        LogInterceptor(
          requestBody: false,
          responseBody: false,
          error: true,
          logPrint: (obj) => debugPrint('[DIO] $obj'),
        ),
      );
    }
  }

  /// Runs [request] and maps any [DioException] to one of our domain
  /// exceptions, so call sites never need to know about Dio.
  Future<T> guard<T>(Future<T> Function(Dio dio) request) async {
    try {
      return await request(dio);
    } on DioException catch (e) {
      throw mapDioException(e);
    }
  }

  static Exception mapDioException(DioException e) {
    switch (e.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
      case DioExceptionType.connectionError:
        return const NetworkException(
          'Could not reach Instagram. Check your connection.',
        );
      case DioExceptionType.badCertificate:
        return const NetworkException(
            'A secure connection could not be established.');
      case DioExceptionType.cancel:
        return const NetworkException('Request was cancelled.');
      case DioExceptionType.badResponse:
        final status = e.response?.statusCode;
        if (status == 401) {
          return const AuthenticationException(
            'Your Instagram session has expired. Please log in again.',
          );
        }
        if (status == 403) {
          return const PermissionException(
            'Instagram denied access to this resource.',
          );
        }
        if (status == 429) {
          return const RateLimitException(
            'Instagram is rate-limiting requests. Please wait a moment.',
          );
        }
        if (status != null && status >= 500) {
          return const ServerException('Instagram servers are having issues.');
        }
        return ServerException(
          _extractMessage(e.response?.data) ??
              'Instagram rejected the request.',
        );
      case DioExceptionType.unknown:
      default:
        return const NetworkException('An unexpected network error occurred.');
    }
  }

  static String? _extractMessage(dynamic data) {
    if (data is Map && data['error'] is Map) {
      final err = data['error'] as Map;
      return err['message']?.toString();
    }
    return null;
  }
}
