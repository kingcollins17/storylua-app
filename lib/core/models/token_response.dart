import 'package:json_annotation/json_annotation.dart';

import 'user_model.dart';

part 'token_response.g.dart';

/// Authentication token payload returned on user registration/login.
@JsonSerializable()
class TokenResponse {
  const TokenResponse({
    this.accessToken,
    this.tokenType,
    this.user,
  });

  factory TokenResponse.fromJson(Map<String, dynamic> json) =>
      _$TokenResponseFromJson(json);

  @JsonKey(name: 'access_token')
  final String? accessToken;

  @JsonKey(name: 'token_type')
  final String? tokenType;

  final User? user;

  Map<String, dynamic> toJson() => _$TokenResponseToJson(this);
}

