import 'package:json_annotation/json_annotation.dart';

part 'register_request.g.dart';

/// Request body for registering a new user account.
@JsonSerializable()
class RegisterRequest {
  const RegisterRequest({
    this.email,
    this.password,
    this.fullName,
  });

  factory RegisterRequest.fromJson(Map<String, dynamic> json) =>
      _$RegisterRequestFromJson(json);

  final String? email;
  final String? password;

  @JsonKey(name: 'full_name')
  final String? fullName;

  Map<String, dynamic> toJson() => _$RegisterRequestToJson(this);
}

