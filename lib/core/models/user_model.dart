import 'package:json_annotation/json_annotation.dart';

part 'user_model.g.dart';

/// User account model returned in auth responses.
@JsonSerializable()
class User {
  const User({
    this.id,
    this.email,
    this.fullName,
    this.createdAt,
  });

  factory User.fromJson(Map<String, dynamic> json) =>
      _$UserFromJson(json);

  final String? id;
  final String? email;

  @JsonKey(name: 'full_name')
  final String? fullName;

  @JsonKey(name: 'created_at')
  final DateTime? createdAt;

  Map<String, dynamic> toJson() => _$UserToJson(this);
}

