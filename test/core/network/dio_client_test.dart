import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:insta_messenger/core/error/exceptions.dart';
import 'package:insta_messenger/core/network/dio_client.dart';

void main() {
  final requestOptions = RequestOptions(path: '/test');

  Exception mapWithStatus(int status) {
    return DioClient.mapDioException(DioException(
      requestOptions: requestOptions,
      type: DioExceptionType.badResponse,
      response: Response(requestOptions: requestOptions, statusCode: status),
    ));
  }

  test('401 maps to AuthenticationException', () {
    expect(mapWithStatus(401), isA<AuthenticationException>());
  });

  test('403 maps to PermissionException', () {
    expect(mapWithStatus(403), isA<PermissionException>());
  });

  test('429 maps to RateLimitException', () {
    expect(mapWithStatus(429), isA<RateLimitException>());
  });

  test('500 maps to ServerException', () {
    expect(mapWithStatus(500), isA<ServerException>());
  });

  test('connection timeout maps to NetworkException', () {
    final exception = DioClient.mapDioException(DioException(
      requestOptions: requestOptions,
      type: DioExceptionType.connectionTimeout,
    ));
    expect(exception, isA<NetworkException>());
  });
}
