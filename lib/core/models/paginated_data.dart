import 'package:json_annotation/json_annotation.dart';

part 'paginated_data.g.dart';

/// Generic paginated list wrapper returned by list endpoints.
@JsonSerializable(genericArgumentFactories: true, explicitToJson: true)
class PaginatedData<T> {
  const PaginatedData({
    this.items,
    this.page,
    this.perPage,
    this.total,
    this.totalPages,
  });

  factory PaginatedData.fromJson(
    Map<String, dynamic> json,
    T Function(Object? json) fromJsonT,
  ) =>
      _$PaginatedDataFromJson(json, fromJsonT);

  final List<T>? items;
  final int? page;

  @JsonKey(name: 'per_page')
  final int? perPage;

  final int? total;

  @JsonKey(name: 'total_pages')
  final int? totalPages;

  Map<String, dynamic> toJson(Object? Function(T value) toJsonT) =>
      _$PaginatedDataToJson(this, toJsonT);
}

