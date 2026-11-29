import 'dart:async';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:storylua/core/extensions/error_extensions.dart';

void main() {
  group('ErrorExtensions.toReadableError', () {
    test('extracts FastAPI string detail from DioException badResponse', () {
      final RequestOptions req = RequestOptions(path: '/auth/login');
      final DioException error = DioException(
        requestOptions: req,
        type: DioExceptionType.badResponse,
        response: Response<dynamic>(
          requestOptions: req,
          statusCode: 401,
          data: <String, dynamic>{'detail': 'Invalid email or password'},
        ),
      );

      expect(error.toReadableError(), 'Invalid email or password');
    });

    test('extracts FastAPI validation list detail from DioException', () {
      final RequestOptions req = RequestOptions(path: '/auth/register');
      final DioException error = DioException(
        requestOptions: req,
        type: DioExceptionType.badResponse,
        response: Response<dynamic>(
          requestOptions: req,
          statusCode: 422,
          data: <String, dynamic>{
            'detail': <Map<String, dynamic>>[
              <String, dynamic>{'msg': 'value is not a valid email address'},
            ],
          },
        ),
      );

      expect(
        error.toReadableError(),
        'value is not a valid email address',
      );
    });

    test('handles timeout, SocketException, and generic Exception', () {
      final DioException timeout = DioException(
        requestOptions: RequestOptions(path: '/'),
        type: DioExceptionType.connectionTimeout,
      );
      expect(timeout.toReadableError(), 'Request timed out. Please try again.');

      const SocketException socket = SocketException('Failed host lookup');
      expect(
        socket.toReadableError(),
        'No internet connection. Please check your network.',
      );

      expect(
        TimeoutException('slow').toReadableError(),
        'Operation timed out. Please try again.',
      );
      expect(Exception('Custom failure').toReadableError(), 'Custom failure');
    });
  });
}

