import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';
import 'package:storylua/core/api_client.dart';
import 'package:storylua/core/dio.dart';
import 'package:storylua/core/local_storage_service.dart';
import 'package:storylua/core/models/models.dart';
import 'package:storylua/presentation/controllers/auth_controller.dart';

class _StubAdapter implements HttpClientAdapter {
  _StubAdapter(this._onFetch);

  final ResponseBody Function(RequestOptions options) _onFetch;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async =>
      _onFetch(options);

  @override
  void close({bool force = false}) {}
}

void main() {
  late Directory tempDir;
  late LocalStorageService storage;

  setUp(() async {
    tempDir = await Directory.systemTemp.createTemp('storylua_auth_test_');
    Hive.init(tempDir.path);
    storage = LocalStorageService();
  });

  tearDown(() async {
    await storage.close();
    if (await tempDir.exists()) {
      await tempDir.delete(recursive: true);
    }
  });

  test('login posts form-urlencoded, stores token, and invokes onSuccess', () async {
    RequestOptions? capturedOptions;
    final Dio dio = Dio(BaseOptions(baseUrl: 'https://storylua-api.onrender.com/api/v1'))
      ..httpClientAdapter = _StubAdapter((RequestOptions options) {
        capturedOptions = options;
        return ResponseBody.fromString(
          jsonEncode(<String, dynamic>{
            'access_token': 'jwt_login_token',
            'token_type': 'bearer',
          }),
          200,
          headers: <String, List<String>>{
            Headers.contentTypeHeader: <String>[Headers.jsonContentType],
          },
        );
      });

    final ProviderContainer container = ProviderContainer(
      overrides: [
        apiClientProvider.overrideWithValue(ApiClient(dio)),
        localStorageServiceProvider.overrideWithValue(storage),
      ],
    );
    addTearDown(container.dispose);

    bool didSucceed = false;
    Object? errorResponse;

    await container.read(authControllerProvider.notifier).login(
          username: 'user@example.com',
          password: 'secret',
          onSuccess: () => didSucceed = true,
          onError: (Object err) => errorResponse = err,
        );

    expect(errorResponse, isNull);
    expect(didSucceed, isTrue);
    expect(capturedOptions?.path, '/auth/login');
    expect(
      capturedOptions?.contentType,
      Headers.formUrlEncodedContentType,
    );
    expect(
      await storage.get(AuthController.accessTokenKey),
      'jwt_login_token',
    );
  });

  test('register stores token and invokes onSuccess', () async {
    final Dio dio = Dio(BaseOptions(baseUrl: 'https://storylua-api.onrender.com/api/v1'))
      ..httpClientAdapter = _StubAdapter(
        (RequestOptions _) => ResponseBody.fromString(
          jsonEncode(<String, dynamic>{
            'detail': 'User created',
            'data': <String, dynamic>{
              'access_token': 'jwt_register_token',
              'token_type': 'bearer',
              'user': <String, dynamic>{
                'id': '497f6eca-6276-4993-bfeb-53cbbbba6f08',
                'email': 'user@example.com',
                'full_name': 'Test User',
              },
            },
          }),
          200,
          headers: <String, List<String>>{
            Headers.contentTypeHeader: <String>[Headers.jsonContentType],
          },
        ),
      );

    final ProviderContainer container = ProviderContainer(
      overrides: [
        apiClientProvider.overrideWithValue(ApiClient(dio)),
        localStorageServiceProvider.overrideWithValue(storage),
      ],
    );
    addTearDown(container.dispose);

    BaseResponse<TokenResponse>? successResponse;

    await container.read(authControllerProvider.notifier).register(
          email: 'user@example.com',
          password: 'secret',
          fullName: 'Test User',
          onSuccess: (BaseResponse<TokenResponse> res) => successResponse = res,
        );

    expect(successResponse?.data?.accessToken, 'jwt_register_token');
    expect(
      await storage.get(AuthController.accessTokenKey),
      'jwt_register_token',
    );
  });

  test('login invokes onError when request fails', () async {
    final Dio dio = Dio(BaseOptions(baseUrl: 'https://storylua-api.onrender.com/api/v1'))
      ..httpClientAdapter = _StubAdapter(
        (RequestOptions options) => throw DioException(
          requestOptions: options,
          message: 'Network failure',
        ),
      );

    final ProviderContainer container = ProviderContainer(
      overrides: [
        apiClientProvider.overrideWithValue(ApiClient(dio)),
        localStorageServiceProvider.overrideWithValue(storage),
      ],
    );
    addTearDown(container.dispose);

    await container.read(authControllerProvider.future);

    Object? capturedError;
    await container.read(authControllerProvider.notifier).login(
          username: 'user@example.com',
          onError: (Object err) => capturedError = err,
        );

    expect(capturedError, isA<String>());
    expect(container.read(authControllerProvider).hasError, isTrue);
  });

  test('refresh sends Bearer token and updates state with User', () async {
    await storage.add(AuthController.accessTokenKey, 'stored_jwt_token');

    RequestOptions? capturedOptions;
    final Dio dio = Dio(BaseOptions(baseUrl: 'https://storylua-api.onrender.com/api/v1'))
      ..httpClientAdapter = _StubAdapter((RequestOptions options) {
        capturedOptions = options;
        return ResponseBody.fromString(
          jsonEncode(<String, dynamic>{
            'detail': 'ok',
            'statusCode': 200,
            'data': <String, dynamic>{
              'email': 'user@example.com',
              'full_name': 'Jane Doe',
              'id': '497f6eca-6276-4993-bfeb-53cbbbba6f08',
              'created_at': '2019-08-24T14:15:22Z',
            },
          }),
          200,
          headers: <String, List<String>>{
            Headers.contentTypeHeader: <String>[Headers.jsonContentType],
          },
        );
      })
      ..withAuthToken(storage);

    final ProviderContainer container = ProviderContainer(
      overrides: [
        apiClientProvider.overrideWithValue(ApiClient(dio)),
        localStorageServiceProvider.overrideWithValue(storage),
      ],
    );
    addTearDown(container.dispose);

    bool didSucceed = false;
    await container.read(authControllerProvider.notifier).refresh(
          onSuccess: () => didSucceed = true,
        );

    final User? user = container.read(authControllerProvider).value;
    expect(didSucceed, isTrue);
    expect(capturedOptions?.path, '/users/me');
    expect(
      capturedOptions?.headers['Authorization'],
      'Bearer stored_jwt_token',
    );
    expect(user?.email, 'user@example.com');
    expect(user?.fullName, 'Jane Doe');
    expect(user?.id, '497f6eca-6276-4993-bfeb-53cbbbba6f08');
  });

  test('refresh calls onError when no token is stored', () async {
    final ProviderContainer container = ProviderContainer(
      overrides: [
        localStorageServiceProvider.overrideWithValue(storage),
      ],
    );
    addTearDown(container.dispose);

    Object? capturedError;
    await container.read(authControllerProvider.notifier).refresh(
          onError: (Object err) => capturedError = err,
        );
    expect(capturedError, isNotNull);
  });

  test('logout deletes accessToken, resets state to null, and calls onSuccess', () async {
    await storage.add(AuthController.accessTokenKey, 'stored_jwt_token');

    final Dio dio = Dio(BaseOptions(baseUrl: 'https://storylua-api.onrender.com/api/v1'))
      ..httpClientAdapter = _StubAdapter(
        (RequestOptions _) => ResponseBody.fromString(
          jsonEncode(<String, dynamic>{
            'detail': 'ok',
            'statusCode': 200,
            'data': <String, dynamic>{
              'email': 'user@example.com',
              'id': '123',
            },
          }),
          200,
          headers: <String, List<String>>{
            Headers.contentTypeHeader: <String>[Headers.jsonContentType],
          },
        ),
      );

    final ProviderContainer container = ProviderContainer(
      overrides: [
        apiClientProvider.overrideWithValue(ApiClient(dio)),
        localStorageServiceProvider.overrideWithValue(storage),
      ],
    );
    addTearDown(container.dispose);

    await container.read(authControllerProvider.future);

    bool didLogout = false;
    await container.read(authControllerProvider.notifier).logout(
          onSuccess: () => didLogout = true,
        );

    expect(didLogout, isTrue);
    expect(await storage.get(AuthController.accessTokenKey), isNull);
    expect(container.read(authControllerProvider).value, isNull);
  });
}
