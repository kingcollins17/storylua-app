import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'extensions/object_extensions.dart';
import 'local_storage_service.dart';

/// Logging helpers for [Dio] using [InterceptorsWrapper] and [ObjectExtensions.debugLog].
extension DioLoggingExtension on Dio {
  /// Attaches an [InterceptorsWrapper] that logs requests, responses, and
  /// errors as structured maps via [ObjectExtensions.debugLog].
  Dio withDebugLogging() {
    interceptors.add(
      InterceptorsWrapper(
        onRequest: (RequestOptions options, RequestInterceptorHandler handler) {
          <String, dynamic>{
            'type': 'REQUEST',
            'method': options.method,
            'uri': options.uri.toString(),
            if (options.queryParameters.isNotEmpty)
              'queryParameters': options.queryParameters,
            if (options.headers.isNotEmpty) 'headers': options.headers,
            if (options.data != null) 'data': options.data,
          }.debugLog(level: DebugLevel.network);
          handler.next(options);
        },
        onResponse:
            (Response<dynamic> response, ResponseInterceptorHandler handler) {
              <String, dynamic>{
                'type': 'RESPONSE',
                'method': response.requestOptions.method,
                'uri': response.requestOptions.uri.toString(),
                'statusCode': response.statusCode,
                if (response.data != null) 'data': response.data,
              }.debugLog(level: DebugLevel.network);
              handler.next(response);
            },
        onError: (DioException error, ErrorInterceptorHandler handler) {
          <String, dynamic>{
            'type': 'ERROR',
            'method': error.requestOptions.method,
            'uri': error.requestOptions.uri.toString(),
            if (error.response?.statusCode != null)
              'statusCode': error.response?.statusCode,
            if (error.message != null) 'message': error.message,
            if (error.response?.data != null) 'data': error.response?.data,
          }.debugLog(level: DebugLevel.error);
          handler.next(error);
        },
      ),
    );
    return this;
  }

  /// Attaches an [InterceptorsWrapper] that injects the stored Bearer token
  /// from [LocalStorageService] into outgoing requests.
  Dio withAuthToken(LocalStorageService storage) {
    interceptors.add(
      InterceptorsWrapper(
        onRequest:
            (RequestOptions options, RequestInterceptorHandler handler) async {
              final dynamic token = await storage.get('accessToken');
              if (token is String &&
                  token.isNotEmpty &&
                  !options.headers.containsKey('Authorization')) {
                options.headers['Authorization'] = 'Bearer $token';
              }
              handler.next(options);
            },
      ),
    );
    return this;
  }

  /// Attaches an [InterceptorsWrapper] that injects the HTTP status code into
  /// map response bodies.
  Dio withResponseStatusCode() {
    interceptors.add(
      InterceptorsWrapper(
        onResponse:
            (Response<dynamic> response, ResponseInterceptorHandler handler) {
              // Pass the status code to the response body if it's a map
              if (response.data is Map) {
                response.data['statusCode'] = response.statusCode;
              }
              handler.next(response);
            },
      ),
    );
    return this;
  }
}

/// Riverpod provider for the shared [Dio] HTTP client.
final Provider<Dio> dioProvider = Provider<Dio>((Ref ref) {
  final dio = Dio(
    BaseOptions(
      baseUrl: 'https://storylua-api.onrender.com/api/v1',
      validateStatus: (_) => true,
      connectTimeout: Duration(seconds: 60),
      
      headers: <String, dynamic>{
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      },
    ),
  ).withAuthToken(appStorage).withResponseStatusCode();
  if (kDebugMode) {
    dio.withDebugLogging();
  }
  return dio;
});
