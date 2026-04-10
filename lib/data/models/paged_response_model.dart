import '../../domain/entities/paged_result.dart';

/// Modelo de datos para la respuesta paginada del backend.
/// Mapea la estructura PagedResponse del backend ASP.NET Core.
class PagedResponseModel<T> extends PagedResult<T> {
  const PagedResponseModel({
    required super.data,
    required super.pageNumber,
    required super.pageSize,
    required super.totalRecords,
    required super.totalPages,
    required super.hasNextPage,
    required super.hasPreviousPage,
  });

  /// Factory que parsea el JSON y usa un converter para cada item.
  factory PagedResponseModel.fromJson(
    Map<String, dynamic> json,
    T Function(Map<String, dynamic>) fromJsonItem,
  ) {
    final dataList = json['data'] as List<dynamic>? ?? [];

    return PagedResponseModel(
      data: dataList
          .map((e) => fromJsonItem(e as Map<String, dynamic>))
          .toList(),
      pageNumber: json['pageNumber'] as int? ?? 1,
      pageSize: json['pageSize'] as int? ?? 10,
      totalRecords: json['totalRecords'] as int? ?? 0,
      totalPages: json['totalPages'] as int? ?? 1,
      hasNextPage: json['hasNextPage'] as bool? ?? false,
      hasPreviousPage: json['hasPreviousPage'] as bool? ?? false,
    );
  }
}
