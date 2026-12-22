import 'dart:io';
import 'package:application/core/network/clients/neutral_client.dart';
import 'package:application/core/network/errors/errors.dart';
import 'package:application/core/network/errors/failure.dart';
import 'package:application/features/auth/data/source/local/auth_storage.dart';
import 'package:application/shared/utils/device_info.dart';
import 'package:dio/dio.dart';

class AuthInterceptor extends Interceptor {
  final AuthStorage _storage;
  final NeutralClient _client;
  const AuthInterceptor(this._client, this._storage);

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) async {
    final token = await _storage.getAniblaTokens();
    final staticToken =
        "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJ1c2VyX2lkIjoiNmIyYTg0YmJmMTNhMjA0ZjdhZjg0MmRhIiwidG9rZW5faWQiOiI0OTVkM2I5Zi0zMzcyLTQ2ZDctYjE2MC05YzU1MTU2NjJmYmUiLCJ0eXBlIjoiYWNjZXNzIiwiaWF0IjoxNzk3OTQ4NjAzLCJleHAiOjE3OTkxNTgyMDN9.jmKQh34tzydhzwnfGTCuoRi73ZtUyMYkAIz164wVQIQ";
    final newOptions = await setHeaders(options, token?.accessToken ?? staticToken);
    handler.next(newOptions);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) async {
    if (err.type == DioExceptionType.badResponse && err.response?.statusCode == HttpStatus.unauthorized) {
      try {
        final refreshToken = await _storage.getAniblaTokens();
        if (refreshToken == null) return handler.next(err);
        final options = await setHeaders(err.requestOptions, refreshToken.refreshToken);
        final response = await _client.fetch(options);
        return handler.resolve(response);
      } on DioException catch (err) {
        await _storage.clearAniblaTokens();
        return handler.next(err);
      }
    }
    handler.next(err);
  }

  @override
  void onResponse(Response<dynamic> response, ResponseInterceptorHandler handler) => switch (response.data['error']) {
    Errors.tooManySessions => handler.reject(ExceptionMapper.mapResponseToDio(response)),
    _ => handler.next(response),
  };

  Future<RequestOptions> setHeaders(RequestOptions options, String token) async {
    final device = await DeviceInfo.getDeviceInfo();
    options.headers['x-device'] = device.name;
    options.headers['x-platform-os'] = device.platformOS;
    options.headers['x-platform'] = device.platform;
    options.headers['Authorization'] = 'Bearer $token';
    return options;
  }
}
