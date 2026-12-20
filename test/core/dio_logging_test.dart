import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:storylua/core/dio.dart';
import 'package:storylua/core/extensions/object_extensions.dart';

class _StubHttpClientAdapter implements HttpClientAdapter {
  _StubHttpClientAdapter(this._handler);

  final ResponseBody Function(RequestOptions options) _handler;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async =>
      _handler(options);

  @override
  void close({bool force = false}) {}
}

void main() {
  setUp(() {
    DebugCache.instance.clear();
  });

  test('withDebugLogging logs request and response maps to DebugCache', () async {
    final Dio dio = Dio(BaseOptions(baseUrl: 'https://example.com'))
      ..httpClientAdapter = _StubHttpClientAdapter(
        (RequestOptions _) => ResponseBody.fromString(
          jsonEncode(<String, dynamic>{'ok': true}),
          200,
          headers: <String, List<String>>{
            Headers.contentTypeHeader: <String>[Headers.jsonContentType],
          },
        ),
      )
      ..withDebugLogging();

    await dio.post<Map<String, dynamic>>(
      '/auth/register',
      data: <String, dynamic>{'email': 'user@example.com'},
    );

    expect(DebugCache.instance.cache, hasLength(2));

    final DebugData requestEntry = DebugCache.instance.cache[0];
    expect(requestEntry.level, DebugLevel.network);
    expect((requestEntry.data as Map<String, dynamic>)['type'], 'REQUEST');
    expect((requestEntry.data as Map<String, dynamic>)['method'], 'POST');

    final DebugData responseEntry = DebugCache.instance.cache[1];
    expect(responseEntry.level, DebugLevel.network);
    expect((responseEntry.data as Map<String, dynamic>)['type'], 'RESPONSE');
    expect((responseEntry.data as Map<String, dynamic>)['statusCode'], 200);
  });

  test('withResponseStatusCode injects statusCode into map responses', () async {
    final Dio dio = Dio(BaseOptions(baseUrl: 'https://example.com'))
      ..httpClientAdapter = _StubHttpClientAdapter(
        (RequestOptions _) => ResponseBody.fromString(
          jsonEncode(<String, dynamic>{'ok': true}),
          201,
          headers: <String, List<String>>{
            Headers.contentTypeHeader: <String>[Headers.jsonContentType],
          },
        ),
      )
      ..withResponseStatusCode();

    final Response<Map<String, dynamic>> response =
        await dio.get<Map<String, dynamic>>('/items');

    expect(response.data?['ok'], isTrue);
    expect(response.data?['statusCode'], 201);
  });
}

