import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:storylua/core/extensions/error_extensions.dart';

import '../../core/api_client.dart';
import '../../core/local_storage_service.dart';
import '../../core/models/models.dart';
import 'saved_credentials_controller.dart';

/// Riverpod controller managing user authentication and the current [User].
class AuthController extends AsyncNotifier<User?> {
  static const String accessTokenKey = 'accessToken';

  @override
  Future<User?> build() async {
    final dynamic token = await ref
        .read(localStorageServiceProvider)
        .get(accessTokenKey);
    if (token is! String || token.isEmpty) {
      return null;
    }
    final res = await ref.read(apiClientProvider).getCurrentUser();
    return res.data;
  }

  /// Refreshes the authenticated session by fetching the current user profile
  /// when an access token is present in local storage.
  Future<void> refresh({
    void Function()? onSuccess,
    void Function(Object error)? onError,
  }) async {
    try {
      final dynamic token = await ref
          .read(localStorageServiceProvider)
          .get(accessTokenKey);
      if (token is! String || token.isEmpty) {
       
          throw Exception('missing accessToken');
      }
      final user= await _getCurrentUser();
       state = AsyncData(user);
       onSuccess?.call();

    }  catch (e) {
      onError?.call(e.toReadableError());
    }
  }

  /// Authenticates an existing user using `application/x-www-form-urlencoded`
  /// credentials (`username` can be email or user ID).
  Future<void> login({
    required String username,
    String password = '',
    String? grantType,
    String scope = '',
    String? clientId,
    String? clientSecret,
    void Function()? onSuccess,
    void Function(Object error)? onError,
  }) async {
    state = const AsyncLoading<User?>();
    try {
      final TokenResponse response = await ref
          .read(apiClientProvider)
          .login(
            username: username,
            password: password,
            grantType: grantType,
            scope: scope,
            clientId: clientId,
            clientSecret: clientSecret,
          );
      if(!response.isSuccess) throw Exception(response.detail ?? 'Unable to sign in rignt now');
      
      final String? token = response.accessToken;
      if (token != null && token.isNotEmpty) {
        await ref.read(localStorageServiceProvider).add(accessTokenKey, token);
      }

      final User user = response.user ?? await _getCurrentUser();
      state = AsyncData<User?>(user);
      await ref
          .read(savedCredentialsControllerProvider.notifier)
          .saveCredentials(email: username, password: password);
      onSuccess?.call();
    } catch (error, stackTrace) {
      state = AsyncError<User?>(error, stackTrace);
      onError?.call(error.toReadableError());
    }
  }

  /// Registers a new user account (with or without email/password) and stores
  /// the returned JWT access token.
  Future<void> register({
    String? email,
    String? password,
    String? fullName,
    void Function(BaseResponse<TokenResponse> response)? onSuccess,
    void Function(Object error)? onError,
  }) async {
    state = const AsyncLoading<User?>();
    try {
      final BaseResponse<TokenResponse> response = await ref
          .read(apiClientProvider)
          .register(
            RegisterRequest(
              email: email,
              password: password,
              fullName: fullName,
            ),
          );
        
      if(!response.isSuccess) throw Exception(response.detail ?? 'Unable to sign in rignt now');
      
      final String? token = response.data?.accessToken;
      if (token != null && token.isNotEmpty) {
        await ref.read(localStorageServiceProvider).add(accessTokenKey, token);
      }

      final User user = response.data?.user ?? await _getCurrentUser();
      state = AsyncData<User?>(user);
      onSuccess?.call(response);
    } catch (error, stackTrace) {
      state = AsyncError<User?>(error, stackTrace);
      onError?.call(error.toReadableError());
    }
  }

  /// Fetches the currently authenticated user's profile.
  Future<User> _getCurrentUser() async {
    final response = await ref.read(apiClientProvider).getCurrentUser();
    if (response.isError || response.data == null) throw Exception(response.detail ?? 'Something went wrong');
    return response.data!;
  }

  /// Signs out the current user by removing the stored access token and
  /// resetting auth state to `null`.
  Future<void> logout({
    void Function()? onSuccess,
    void Function(Object error)? onError,
  }) async {
    state = const AsyncLoading<User?>();
    try {
      await ref.read(localStorageServiceProvider).delete(accessTokenKey);
      state = const AsyncData<User?>(null);
      onSuccess?.call();
    } catch (error, stackTrace) {
      state = AsyncError<User?>(error, stackTrace);
      onError?.call(error.toReadableError());
    }
  }
}

/// Riverpod provider for [AuthController].
final AsyncNotifierProvider<AuthController, User?> authControllerProvider =
    AsyncNotifierProvider<AuthController, User?>(AuthController.new);
