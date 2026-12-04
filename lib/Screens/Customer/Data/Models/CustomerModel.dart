import 'dart:io';
import 'package:dio/dio.dart';
import '../../../../Core/Network/api_endpoints.dart';

// -------------------- REQUEST --------------------
class AddCustomerRequest {
  AddCustomerRequest({
    required this.name,
    required this.mobileNumber,
    this.email,
    required this.address,
    this.city,
    this.state,
    this.pincode,
    this.notes,
    this.image,
    this.whatsappOptIn = true,
  });

  /// Agreed to order updates on WhatsApp; nothing is sent without it.
  final bool whatsappOptIn;
  final String name;
  final String mobileNumber;
  final String? email;
  final String address;
  final String? city;
  final String? state;
  final String? pincode;
  final String? notes;
  final File? image;

  Future<FormData> toFormData() async {
    final map = <String, dynamic>{
      'name': name,
      'mobileNumber': mobileNumber,
      'address': address,
      'whatsappOptIn': whatsappOptIn.toString(),
    };

    if (email != null && email!.trim().isNotEmpty) map['email'] = email;
    if (city != null && city!.trim().isNotEmpty) map['city'] = city;
    if (state != null && state!.trim().isNotEmpty) map['state'] = state;
    if (pincode != null && pincode!.trim().isNotEmpty) map['pincode'] = pincode;
    if (notes != null && notes!.trim().isNotEmpty) map['notes'] = notes;

    if (image != null) {
      final fileName = image!.path.split('/').last;
      map['image'] = await MultipartFile.fromFile(
        image!.path,
        filename: fileName,
      );
    }

    return FormData.fromMap(map);
  }
}

// -------------------- RESPONSE --------------------
class CustomerModel {
  CustomerModel({
    required this.id,
    required this.shopId,
    required this.name,
    required this.mobileNumber,
    this.email,
    required this.address,
    this.city,
    this.state,
    this.pincode,
    this.notes,
    this.image,
    this.whatsappOptIn = true,
    required this.createdAt,
    required this.updatedAt,
  });

  final bool whatsappOptIn;
  final int id;
  final int shopId;
  final String name;
  final String mobileNumber;
  final String? email;
  final String address;
  final String? city;
  final String? state;
  final String? pincode;
  final String? notes;
  final String? image;
  final String createdAt;
  final String updatedAt;

  factory CustomerModel.fromJson(Map<String, dynamic> json) {
    return CustomerModel(
      id: json['id'],
      shopId: json['shopId'],
      name: json['name'] ?? '',
      mobileNumber: json['mobileNumber'] ?? '',
      email: json['email'],
      address: json['address'] ?? '',
      city: json['city'],
      state: json['state'],
      pincode: json['pincode'],
      notes: json['notes'],
      image: fileUrlOrNull(json['image']),
      whatsappOptIn: json['whatsappOptIn'] != false,
      createdAt: json['createdAt'] ?? '',
      updatedAt: json['updatedAt'] ?? '',
    );
  }
}

// -------------------- PAGINATION --------------------
class PaginationModel {
  PaginationModel({
    required this.page,
    required this.limit,
    required this.total,
    required this.totalPages,
    required this.hasNextPage,
    required this.hasPrevPage,
  });

  final int page;
  final int limit;
  final int total;
  final int totalPages;
  final bool hasNextPage;
  final bool hasPrevPage;

  factory PaginationModel.fromJson(Map<String, dynamic> json) {
    return PaginationModel(
      page: json['page'] ?? 1,
      limit: json['limit'] ?? 10,
      total: json['total'] ?? 0,
      totalPages: json['totalPages'] ?? 0,
      hasNextPage: json['hasNextPage'] ?? false,
      hasPrevPage: json['hasPrevPage'] ?? false,
    );
  }
}

// -------------------- LIST RESPONSE --------------------
class CustomerListResponse {
  CustomerListResponse({
    required this.customers,
    required this.pagination,
  });

  final List<CustomerModel> customers;
  final PaginationModel pagination;

  factory CustomerListResponse.fromJson(Map<String, dynamic> json) {
    final list = (json['data'] as List<dynamic>? ?? [])
        .map((e) => CustomerModel.fromJson(e as Map<String, dynamic>))
        .toList();

    return CustomerListResponse(
      customers: list,
      pagination: PaginationModel.fromJson(json['pagination'] ?? {}),
    );
  }
}

// -------------------- UPDATE REQUEST --------------------
class UpdateCustomerRequest {
  UpdateCustomerRequest({
    required this.name,
    required this.mobileNumber,
    this.email,
    required this.address,
    this.city,
    this.state,
    this.pincode,
    this.notes,
    this.image,
    this.removeImage = false,
    this.whatsappOptIn = true,
  });

  final bool whatsappOptIn;

  final String name;
  final String mobileNumber;
  final String? email;
  final String address;
  final String? city;
  final String? state;
  final String? pincode;
  final String? notes;
  final File? image;

  /// Set true only if the user explicitly removed the existing photo
  /// without picking a new one — sends an empty `image` field so the
  /// backend clears it. Leave false to keep the existing photo untouched.
  final bool removeImage;

  Future<FormData> toFormData() async {
    final map = <String, dynamic>{
      'name': name,
      'mobileNumber': mobileNumber,
      'address': address,
      'whatsappOptIn': whatsappOptIn.toString(),
    };

    if (email != null && email!.trim().isNotEmpty) map['email'] = email;
    if (city != null && city!.trim().isNotEmpty) map['city'] = city;
    if (state != null && state!.trim().isNotEmpty) map['state'] = state;
    if (pincode != null && pincode!.trim().isNotEmpty) map['pincode'] = pincode;
    if (notes != null && notes!.trim().isNotEmpty) map['notes'] = notes;

    if (image != null) {
      final fileName = image!.path.split('/').last;
      map['image'] = await MultipartFile.fromFile(image!.path, filename: fileName);
    } else if (removeImage) {
      // Explicit empty field — mirrors the curl's `-F 'image='` to clear it.
      map['image'] = '';
    }
    // If neither a new image nor removeImage, the `image` key is omitted
    // entirely so the existing photo on the server stays untouched.

    return FormData.fromMap(map);
  }
}

// -------------------- DETAIL (with orders) --------------------
class CustomerOrderItemMeasurement {
  CustomerOrderItemMeasurement({
    required this.fieldName,
    required this.fieldValue,
    required this.unit,
  });

  final String fieldName;
  final String fieldValue;
  final String unit;

  factory CustomerOrderItemMeasurement.fromJson(Map<String, dynamic> json) {
    return CustomerOrderItemMeasurement(
      fieldName: json['fieldName'] ?? '',
      fieldValue: json['fieldValue']?.toString() ?? '',
      unit: json['unit'] ?? '',
    );
  }
}

class CustomerOrderItemModel {
  CustomerOrderItemModel({
    required this.id,
    required this.garmentTypeId,
    required this.quantity,
    required this.unitPrice,
    required this.totalPrice,
    this.description,
    this.garmentTypeName,
    this.garmentCategory,
    required this.measurements,
  });

  final int id;
  final int garmentTypeId;
  final int quantity;
  final String unitPrice;
  final String totalPrice;
  final String? description;
  final String? garmentTypeName;
  final String? garmentCategory;
  final List<CustomerOrderItemMeasurement> measurements;

  factory CustomerOrderItemModel.fromJson(Map<String, dynamic> json) {
    final garmentType = json['garmentType'] as Map<String, dynamic>?;
    final measurementsList = (json['measurements'] as List<dynamic>? ?? [])
        .map((e) => CustomerOrderItemMeasurement.fromJson(e as Map<String, dynamic>))
        .toList();

    return CustomerOrderItemModel(
      id: json['id'],
      garmentTypeId: json['garmentTypeId'],
      quantity: json['quantity'] ?? 0,
      unitPrice: json['unitPrice']?.toString() ?? '0',
      totalPrice: json['totalPrice']?.toString() ?? '0',
      description: json['description'],
      garmentTypeName: garmentType?['name']?.toString(),
      garmentCategory: garmentType?['category']?.toString(),
      measurements: measurementsList,
    );
  }
}

class CustomerOrderModel {
  CustomerOrderModel({
    required this.id,
    required this.orderNumber,
    required this.status,
    required this.priority,
    required this.orderDate,
    required this.deliveryDate,
    required this.totalAmount,
    required this.advanceAmount,
    required this.balanceAmount,
    this.notes,
    required this.items,
  });

  final int id;
  final String orderNumber;
  final String status;
  final String priority;
  final String orderDate;
  final String deliveryDate;
  final String totalAmount;
  final String advanceAmount;
  final String balanceAmount;
  final String? notes;
  final List<CustomerOrderItemModel> items;

  factory CustomerOrderModel.fromJson(Map<String, dynamic> json) {
    final itemsList = (json['items'] as List<dynamic>? ?? [])
        .map((e) => CustomerOrderItemModel.fromJson(e as Map<String, dynamic>))
        .toList();

    return CustomerOrderModel(
      id: json['id'],
      orderNumber: json['orderNumber'] ?? '',
      status: json['status'] ?? '',
      priority: json['priority'] ?? '',
      orderDate: json['orderDate'] ?? '',
      deliveryDate: json['deliveryDate'] ?? '',
      totalAmount: json['totalAmount']?.toString() ?? '0',
      advanceAmount: json['advanceAmount']?.toString() ?? '0',
      balanceAmount: json['balanceAmount']?.toString() ?? '0',
      notes: json['notes'],
      items: itemsList,
    );
  }
}

class CustomerDetailModel {
  CustomerDetailModel({
    required this.id,
    required this.shopId,
    required this.name,
    required this.mobileNumber,
    this.email,
    required this.address,
    this.city,
    this.state,
    this.pincode,
    this.notes,
    this.image,
    required this.createdAt,
    required this.updatedAt,
    required this.orders,
  });

  final int id;
  final int shopId;
  final String name;
  final String mobileNumber;
  final String? email;
  final String address;
  final String? city;
  final String? state;
  final String? pincode;
  final String? notes;
  final String? image;
  final String createdAt;
  final String updatedAt;
  final List<CustomerOrderModel> orders;

  factory CustomerDetailModel.fromJson(Map<String, dynamic> json) {
    final ordersList = (json['orders'] as List<dynamic>? ?? [])
        .map((e) => CustomerOrderModel.fromJson(e as Map<String, dynamic>))
        .toList();

    return CustomerDetailModel(
      id: json['id'],
      shopId: json['shopId'],
      name: json['name'] ?? '',
      mobileNumber: json['mobileNumber'] ?? '',
      email: json['email'],
      address: json['address'] ?? '',
      city: json['city'],
      state: json['state'],
      pincode: json['pincode'],
      notes: json['notes'],
      image: fileUrlOrNull(json['image']),
      createdAt: json['createdAt'] ?? '',
      updatedAt: json['updatedAt'] ?? '',
      orders: ordersList,
    );
  }
}