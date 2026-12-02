// -------------------- REQUEST --------------------
import 'TemplateModel.dart';

class CreateGarmentRequest {
  CreateGarmentRequest({
    required this.name,
    required this.description,
    required this.category,
  });

  final String name;
  final String description;
  final String category;

  Map<String, dynamic> toJson() => {
    'name': name,
    'description': description,
    'category': category,
  };
}

// -------------------- RESPONSE --------------------
// -------------------- GARMENT --------------------
class GarmentModel {
  GarmentModel({
    required this.id,
    required this.shopId,
    required this.name,
    required this.description,
    required this.category,
    required this.isActive,
    required this.createdAt,
    required this.updatedAt,
    required this.measurementTemplates,
  });

  final int id;
  final int shopId;
  final String name;
  final String description;
  final String category;
  final bool isActive;
  final String createdAt;
  final String updatedAt;
  final List<TemplateModel> measurementTemplates;

  factory GarmentModel.fromJson(Map<String, dynamic> json) {
    final templatesList = (json['measurementTemplates'] as List<dynamic>? ?? [])
        .map((e) => TemplateModel.fromJson(e as Map<String, dynamic>))
        .toList();

    return GarmentModel(
      id: json['id'],
      shopId: json['shopId'],
      name: json['name'] ?? '',
      description: json['description'] ?? '',
      category: json['category'] ?? '',
      isActive: json['isActive'] ?? true,
      createdAt: json['createdAt'] ?? '',
      updatedAt: json['updatedAt'] ?? '',
      measurementTemplates: templatesList,
    );
  }
  GarmentModel copyWith({
    String? name,
    String? description,
    String? category,
    List<TemplateModel>? measurementTemplates,
  }) {
    return GarmentModel(
      id: id,
      shopId: shopId,
      name: name ?? this.name,
      description: description ?? this.description,
      category: category ?? this.category,
      isActive: isActive,
      createdAt: createdAt,
      updatedAt: updatedAt,
      measurementTemplates: measurementTemplates ?? this.measurementTemplates,
    );
  }


}
// -------------------- PAGINATION --------------------
class GarmentPaginationModel {
  GarmentPaginationModel({
    required this.page,
    required this.limit,
    required this.total,
  });

  final int page;
  final int limit;
  final int total;

  factory GarmentPaginationModel.fromJson(Map<String, dynamic> json) {
    return GarmentPaginationModel(
      page: json['page'] ?? 1,
      limit: json['limit'] ?? 10,
      total: json['total'] ?? 0,
    );
  }

  // Backend doesn't send hasNextPage/totalPages for this endpoint, so we
  // derive it ourselves from page * limit vs total.
  bool get hasNextPage => (page * limit) < total;
}

// -------------------- LIST RESPONSE --------------------
class GarmentListResponse {
  GarmentListResponse({
    required this.garments,
    required this.pagination,
  });

  final List<GarmentModel> garments;
  final GarmentPaginationModel pagination;

  factory GarmentListResponse.fromJson(Map<String, dynamic> json) {
    final list = (json['data'] as List<dynamic>? ?? [])
        .map((e) => GarmentModel.fromJson(e as Map<String, dynamic>))
        .toList();

    return GarmentListResponse(
      garments: list,
      pagination: GarmentPaginationModel.fromJson(json['pagination'] ?? {}),
    );
  }
}

class UpdateGarmentRequest {
  final String name;
  final String description;
  final String category;
  final String priceRange;

  UpdateGarmentRequest({
    required this.name,
    required this.description,
    required this.category,
    this.priceRange = '0-0',
  });

  Map<String, dynamic> toJson() => {
    'name': name,
    'description': description,
    'category': category,
    'priceRange': priceRange,
  };
}

