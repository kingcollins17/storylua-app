import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:retrofit/retrofit.dart';
import 'package:storylua/core/dio.dart';

import 'models/models.dart';

part 'api_client.g.dart';

/// Retrofit REST API client for StoryLua backend endpoints.
@RestApi()
abstract class ApiClient {
  factory ApiClient(Dio dio, {String? baseUrl}) = _ApiClient;

  /// Registers a new user account (with or without email/password) and returns a JWT.
  @POST('/auth/register')
  Future<BaseResponse<TokenResponse>> register(
    @Body() RegisterRequest request,
  );

  /// Authenticates with email/user ID (as username) and password to receive a JWT.
  @POST('/auth/login')
  @FormUrlEncoded()
  Future<TokenResponse> login({
    @Field('username') required String username,
    @Field('password') String password = '',
    @Field('grant_type') String? grantType,
    @Field('scope') String scope = '',
    @Field('client_id') String? clientId,
    @Field('client_secret') String? clientSecret,
  });

  /// Returns the authenticated user's profile.
  @GET('/users/me')
  Future<BaseResponse<User>> getCurrentUser();
}



/// Riverpod provider for [ApiClient].
final Provider<ApiClient> apiClientProvider = Provider<ApiClient>(
  (Ref ref) => ApiClient(ref.watch(dioProvider)),
);

