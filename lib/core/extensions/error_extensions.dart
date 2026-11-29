import 'dart:async';
import 'dart:io';

import 'package:dio/dio.dart';

/// Parses any thrown error [Object] into a human-readable message.
extension ErrorExtensions on Object {
  /// Returns a user-friendly error message for display in the UI.
  String toReadableError() {
    final Object error = this;

    if (error is DioException) {
      return _parseDioException(error);
    }

    if (error is SocketException) {
      return 'No internet connection. Please check your network.';
    }

    if (error is TimeoutException) {
      return 'Operation timed out. Please try again.';
    }

    if (error is FormatException) {
      return error.message.isNotEmpty
          ? error.message
          : 'Invalid data format received.';
    }

    if (error is String && error.trim().isNotEmpty) {
      return error.trim();
    }

    final String raw = error.toString().trim();
    final String cleaned = raw
        .replaceFirst(RegExp(r'^Exception:\s*'), '')
        .replaceFirst(RegExp(r'^Error:\s*'), '')
        .trim();

    return cleaned.isNotEmpty
        ? cleaned
        : 'Something went wrong. Please try again.';
  }

  String _parseDioException(DioException error) {
    switch (error.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
      case DioExceptionType.transformTimeout:
        return 'Request timed out. Please try again.';
      case DioExceptionType.connectionError:
        return 'No internet connection. Please check your network.';
      case DioExceptionType.cancel:
        return 'Request was cancelled.';
      case DioExceptionType.badCertificate:
        return 'Secure connection failed.';
      case DioExceptionType.badResponse:
        final String? serverMessage = _extractServerMessage(error.response?.data);
        if (serverMessage != null && serverMessage.isNotEmpty) {
          return serverMessage;
        }
        return _statusMessage(error.response?.statusCode);
      case DioExceptionType.unknown:
        if (error.error is SocketException) {
          return 'No internet connection. Please check your network.';
        }
        final String? msg = error.message?.trim();
        if (msg != null && msg.isNotEmpty) {
          return msg;
        }
        return 'An unexpected network error occurred.';
    }
  }

  String? _extractServerMessage(dynamic data) {
    if (data is Map) {
      for (final String key in const <String>['detail', 'message', 'error']) {
        final dynamic value = data[key];
        if (value is String && value.trim().isNotEmpty) {
          return value.trim();
        }
        if (value is List && value.isNotEmpty) {
          final List<String> messages = value
              .map((dynamic item) {
                if (item is Map && item['msg'] is String) {
                  return (item['msg'] as String).trim();
                }
                if (item is String) {
                  return item.trim();
                }
                return '';
              })
              .where((String s) => s.isNotEmpty)
              .toList();
          if (messages.isNotEmpty) {
            return messages.join(', ');
          }
        }
      }
    } else if (data is String && data.trim().isNotEmpty) {
      return data.trim();
    }
    return null;
  }

  String _statusMessage(int? statusCode) {
    switch (statusCode) {
      case 400:
        return 'Invalid request. Please check your details.';
      case 401:
        return 'Unauthorized. Please log in again.';
      case 403:
        return 'You do not have permission to perform this action.';
      case 404:
        return 'The requested resource was not found.';
      case 422:
        return 'Please check your input and try again.';
      case int code when code >= 500:
        return 'Server error. Please try again later.';
      default:
        return statusCode != null
            ? 'Request failed (status $statusCode).'
            : 'Request failed. Please try again.';
    }
  }
}
