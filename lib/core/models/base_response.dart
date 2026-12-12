import 'package:json_annotation/json_annotation.dart';

part 'base_response.g.dart';

/// Generic API response wrapper matching `{ "detail": ..., "data": ... }`.
@JsonSerializable(genericArgumentFactories: true, explicitToJson: true)
class BaseResponse<T> {
  const BaseResponse({this.detail, this.data, this.statusCode});

  factory BaseResponse.fromJson(
    Map<String, dynamic> json,
    T Function(Object? json) fromJsonT,
  ) => _$BaseResponseFromJson(json, fromJsonT);

  final String? detail;
  final T? data;

  final int? statusCode;

  bool get success =>
      statusCode != null && statusCode! >= 200 && statusCode! < 300;
  
  bool get isSuccess => success;

  bool get isError => !success;

  Map<String, dynamic> toJson(Object? Function(T value) toJsonT) =>
      _$BaseResponseToJson(this, toJsonT);
}
