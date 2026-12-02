// -------------------- FIELD --------------------
class TemplateFieldInput {
  TemplateFieldInput({
    required this.name,
    required this.unit,
    this.fieldType = 'text',
    this.isRequired = false,
    required this.sortOrder,
  });

  final String name;
  final String unit;
  final String fieldType;
  final bool isRequired;
  final int sortOrder;

  Map<String, dynamic> toJson() => {
    'name': name,
    'unit': unit,
    'fieldType': fieldType,
    'isRequired': isRequired,
    'sortOrder': sortOrder,
    'options': '',
  };
}

class TemplateFieldModel {
  TemplateFieldModel({
    required this.id,
    required this.name,
    required this.unit,
    required this.fieldType,
    required this.isRequired,
    required this.sortOrder,
  });

  final int id;
  final String name;
  final String unit;
  final String fieldType;
  final bool isRequired;
  final int sortOrder;

  factory TemplateFieldModel.fromJson(Map<String, dynamic> json) {
    return TemplateFieldModel(
      id: json['id'],
      name: json['name'] ?? '',
      unit: json['unit'] ?? '',
      fieldType: json['fieldType'] ?? 'text',
      isRequired: json['isRequired'] ?? false,
      sortOrder: json['sortOrder'] ?? 0,
    );
  }
}

// -------------------- REQUEST --------------------
class CreateTemplateRequest {
  CreateTemplateRequest({
    required this.garmentTypeId,
    required this.name,
    required this.description,
    required this.gender,
    required this.fields,
  });

  final int garmentTypeId;
  final String name;
  final String description;
  final String gender;
  final List<TemplateFieldInput> fields;

  Map<String, dynamic> toJson() => {
    'garmentTypeId': garmentTypeId,
    'name': name,
    'description': description,
    'gender': gender,
    'fields': fields.map((f) => f.toJson()).toList(),
  };
}

// -------------------- RESPONSE --------------------
class TemplateModel {
  TemplateModel({
    required this.id,
    required this.garmentTypeId,
    required this.name,
    required this.description,
    required this.gender,
    required this.isActive,
    required this.fields,
    this.garmentTypeName,
  });

  final int id;
  final int garmentTypeId;
  final String name;
  final String description;
  final String gender;
  final bool isActive;
  final List<TemplateFieldModel> fields;
  final String? garmentTypeName;

  factory TemplateModel.fromJson(Map<String, dynamic> json) {
    final fieldsList = (json['fields'] as List<dynamic>? ?? [])
        .map((e) => TemplateFieldModel.fromJson(e as Map<String, dynamic>))
        .toList();

    return TemplateModel(
      id: json['id'],
      garmentTypeId: json['garmentTypeId'],
      name: json['name'] ?? '',
      description: json['description'] ?? '',
      gender: json['gender'] ?? '',
      isActive: json['isActive'] ?? true,
      fields: fieldsList,
      garmentTypeName:
      json['garmentType'] != null ? json['garmentType']['name']?.toString() : null,
    );
  }
}