import 'package:json_annotation/json_annotation.dart';

import 'user_model.dart';

part 'token_response.g.dart';

/// Authentication token payload returned on user registration/login.
@JsonSerializable()
class TokenResponse {
  const TokenResponse({
    this.detail,
    this.accessToken,
    this.tokenType,
    this.user,
    this.statusCode,
  });

  factory TokenResponse.fromJson(Map<String, dynamic> json) =>
      _$TokenResponseFromJson(json);

  @JsonKey(name: 'access_token')
  final String? accessToken;

  final String? detail;

  @JsonKey(name: 'token_type')
  final String? tokenType;

  final User? user;

  final int? statusCode;

  bool get isSuccess => statusCode != null && (statusCode! >= 200 && statusCode!< 300);
  Map<String, dynamic> toJson() => _$TokenResponseToJson(this);
}

