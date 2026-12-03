import '../../../../Core/Network/api_endpoints.dart';
// -------------------- MEASUREMENT --------------------
class OrderMeasurementInput {
  OrderMeasurementInput({
    required this.fieldName,
    required this.fieldValue,
    required this.unit,
  });

  final String fieldName;
  final String fieldValue;
  final String unit;

  Map<String, dynamic> toJson() => {
    'fieldName': fieldName,
    'fieldValue': fieldValue,
    'unit': unit,
  };
}

// -------------------- ITEM --------------------
class OrderItemInput {
  OrderItemInput({
    required this.garmentTypeId,
    required this.quantity,
    required this.unitPrice,
    this.description,
    required this.measurements,
  });

  final int garmentTypeId;
  final int quantity;
  final double unitPrice;
  final String? description;
  final List<OrderMeasurementInput> measurements;

  Map<String, dynamic> toJson() => {
    'garmentTypeId': garmentTypeId,
    'quantity': quantity,
    'unitPrice': unitPrice,
    if (description != null && description!.trim().isNotEmpty)
      'description': description,
    'measurements': measurements.map((m) => m.toJson()).toList(),
  };
}

// -------------------- REQUEST --------------------
class CreateOrderRequest {
  final int customerId;
  final int templateId;
  final String priority;
  final DateTime deliveryDate;
  final DateTime? promisedDate;
  final double totalAmount;
  final double advanceAmount;
  final double discountAmount;
  final String? notes;
  final String? referenceImagePath;
  final List<OrderItemInput> items;

  /// Editing only: the order's photo was taken off and should be cleared.
  final bool removeReferenceImage;

  CreateOrderRequest({
    required this.customerId,
    required this.templateId,
    required this.priority,
    required this.deliveryDate,
    this.promisedDate,
    required this.totalAmount,
    required this.advanceAmount,
    required this.discountAmount,
    this.notes,
    this.referenceImagePath,
    required this.items,
    this.removeReferenceImage = false,
  });

  Map<String, dynamic> toJson() {
    return {
      'customerId': customerId,
      'templateId': templateId,
      'priority': priority,
      'deliveryDate': deliveryDate.toIso8601String(),
      if (promisedDate != null) 'promisedDate': promisedDate!.toIso8601String(),
      'totalAmount': totalAmount,
      'advanceAmount': advanceAmount,
      'discountAmount': discountAmount,
      if (notes != null) 'notes': notes,
      if (referenceImagePath != null)
        'referenceImagePath': referenceImagePath, // NEW
      'items': items.map((i) => i.toJson()).toList(),
    };
  }
}

// -------------------- RESPONSE --------------------
class OrderModel {
  OrderModel({
    required this.id,
    required this.orderNumber,
    required this.customerId,
    required this.status,
    required this.priority,
    required this.totalAmount,
    required this.advanceAmount,
    required this.balanceAmount,
    required this.deliveryDate,
  });

  final int id;
  final String orderNumber;
  final int customerId;
  final String status;
  final String priority;
  final String totalAmount;
  final String advanceAmount;
  final String balanceAmount;
  final String deliveryDate;

  factory OrderModel.fromJson(Map<String, dynamic> json) {
    return OrderModel(
      id: json['id'],
      orderNumber: json['orderNumber'] ?? '',
      customerId: json['customerId'],
      status: json['status'] ?? '',
      priority: json['priority'] ?? '',
      totalAmount: json['totalAmount']?.toString() ?? '0',
      advanceAmount: json['advanceAmount']?.toString() ?? '0',
      balanceAmount: json['balanceAmount']?.toString() ?? '0',
      deliveryDate: json['deliveryDate'] ?? '',
    );
  }
}

// -------------------- ORDER (list/detail) --------------------
class OrderCustomerSummary {
  OrderCustomerSummary({
    required this.id,
    required this.name,
    required this.mobileNumber,
    this.image, // NEW
  });

  final int id;
  final String name;
  final String mobileNumber;
  final String? image; // NEW

  factory OrderCustomerSummary.fromJson(Map<String, dynamic> json) {
    return OrderCustomerSummary(
      id: json['id'],
      name: json['name'] ?? '',
      mobileNumber: json['mobileNumber'] ?? '',
      image: fileUrlOrNull(json['image'])
    );
  }
}

class OrderItemSummary {
  OrderItemSummary({
    required this.id,
    required this.garmentTypeId,
    required this.quantity,
    required this.unitPrice,
    required this.totalPrice,
    this.description,
    this.garmentTypeName,
    this.garmentCategory,
  });

  final int id;
  final int garmentTypeId;
  final int quantity;
  final String unitPrice;
  final String totalPrice;
  final String? description;
  final String? garmentTypeName;
  final String? garmentCategory;

  factory OrderItemSummary.fromJson(Map<String, dynamic> json) {
    final garmentType = json['garmentType'] as Map<String, dynamic>?;
    return OrderItemSummary(
      id: json['id'],
      garmentTypeId: json['garmentTypeId'],
      quantity: json['quantity'] ?? 0,
      unitPrice: json['unitPrice']?.toString() ?? '0',
      totalPrice: json['totalPrice']?.toString() ?? '0',
      description: json['description'],
      garmentTypeName: garmentType?['name']?.toString(),
      garmentCategory: garmentType?['category']?.toString(),
    );
  }
}

class OrderSummary {
  OrderSummary({
    required this.id,
    required this.orderNumber,
    required this.status,
    this.isQuickOrder = false,
    required this.priority,
    required this.orderDate,
    required this.deliveryDate,
    required this.totalAmount,
    required this.advanceAmount,
    required this.balanceAmount,
    required this.notes,
    this.customer,
    required this.items,
  });

  final int id;
  final String orderNumber;
  final String status;
  final String priority;
  final String orderDate;
  final bool isQuickOrder;
  final String deliveryDate;
  final String totalAmount;
  final String advanceAmount;
  final String balanceAmount;
  final String? notes;
  final OrderCustomerSummary? customer;
  final List<OrderItemSummary> items;

  factory OrderSummary.fromJson(Map<String, dynamic> json) {
    final itemsList = (json['items'] as List<dynamic>? ?? [])
        .map((e) => OrderItemSummary.fromJson(e as Map<String, dynamic>))
        .toList();

    return OrderSummary(
      id: json['id'],
      orderNumber: json['orderNumber'] ?? '',
      status: json['status'] ?? '',
      priority: json['priority'] ?? '',
      isQuickOrder: () {
        final style = json['styleDetails'] ?? json['style_details'];
        return json['isQuickOrder'] == true ||
            json['is_quick_order'] == true ||
            json['orderType'] == 'QUICK' ||
            json['order_type'] == 'QUICK' ||
            (style is Map &&
                (style['orderType'] == 'QUICK' ||
                    style['isQuickOrder'] == true)) ||
            json['measurementSnapshot'] == 'QUICK_ORDER';
      }(),
      orderDate: json['orderDate'] ?? '',
      deliveryDate: json['deliveryDate'] ?? '',
      totalAmount: json['totalAmount']?.toString() ?? '0',
      advanceAmount: json['advanceAmount']?.toString() ?? '0',
      balanceAmount: json['balanceAmount']?.toString() ?? '0',
      notes: json['notes'],
      customer: json['customer'] != null
          ? OrderCustomerSummary.fromJson(json['customer'])
          : null,
      items: itemsList,
    );
  }
}

// -------------------- PAGINATION --------------------
class OrderPaginationModel {
  OrderPaginationModel({
    required this.page,
    required this.limit,
    required this.total,
  });

  final int page;
  final int limit;
  final int total;

  factory OrderPaginationModel.fromJson(Map<String, dynamic> json) {
    return OrderPaginationModel(
      page: json['page'] ?? 1,
      limit: json['limit'] ?? 10,
      total: json['total'] ?? 0,
    );
  }

  bool get hasNextPage => (page * limit) < total;
}

// -------------------- LIST RESPONSE --------------------
class OrderListResponse {
  OrderListResponse({required this.orders, required this.pagination});

  final List<OrderSummary> orders;
  final OrderPaginationModel pagination;

  factory OrderListResponse.fromJson(Map<String, dynamic> json) {
    final list = (json['data'] as List<dynamic>? ?? [])
        .map((e) => OrderSummary.fromJson(e as Map<String, dynamic>))
        .toList();

    return OrderListResponse(
      orders: list,
      pagination: OrderPaginationModel.fromJson(json['pagination'] ?? {}),
    );
  }
}

// -------------------- DETAIL (full item incl. measurements) --------------------
class OrderItemMeasurement {
  OrderItemMeasurement({
    required this.fieldName,
    required this.fieldValue,
    required this.unit,
  });

  final String fieldName;
  final String fieldValue;
  final String unit;

  factory OrderItemMeasurement.fromJson(Map<String, dynamic> json) {
    return OrderItemMeasurement(
      fieldName: json['fieldName'] ?? '',
      fieldValue: json['fieldValue']?.toString() ?? '',
      unit: json['unit'] ?? '',
    );
  }
}

class OrderItemDetail {
  OrderItemDetail({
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
  final List<OrderItemMeasurement> measurements;

  factory OrderItemDetail.fromJson(Map<String, dynamic> json) {
    final garmentType = json['garmentType'] as Map<String, dynamic>?;
    final measurementsList = (json['measurements'] as List<dynamic>? ?? [])
        .map((e) => OrderItemMeasurement.fromJson(e as Map<String, dynamic>))
        .toList();

    return OrderItemDetail(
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

class OrderAssignedUser {
  OrderAssignedUser({required this.id, required this.name, required this.role});

  final int id;
  final String name;
  final String role;

  factory OrderAssignedUser.fromJson(Map<String, dynamic> json) {
    return OrderAssignedUser(
      id: json['id'],
      name: json['name'] ?? '',
      role: json['role'] ?? '',
    );
  }
}

class OrderDetailModel {
  OrderDetailModel({
    required this.id,
    required this.orderNumber,
    required this.customerId,
    required this.status,
    required this.priority,
    required this.orderDate,
    required this.deliveryDate,
    this.promisedDate,
    this.actualDeliveryDate,
    required this.totalAmount,
    required this.advanceAmount,
    required this.balanceAmount,
    required this.discountAmount,
    this.notes,
    this.isQuickOrder = false,
    this.referenceImagePath,
    this.customer,
    required this.items,
    this.assignedUser,
  });

  final int id;
  final String orderNumber;
  final int customerId;
  final String status;
  final bool isQuickOrder;
  final String priority;
  final String orderDate;
  final String deliveryDate;
  final String? promisedDate;
  final String? actualDeliveryDate;
  final String totalAmount;
  final String advanceAmount;
  final String balanceAmount;
  final String discountAmount;
  final String? notes;
  final String? referenceImagePath;
  final OrderCustomerSummary? customer;
  final List<OrderItemDetail> items;
  final OrderAssignedUser? assignedUser;

  factory OrderDetailModel.fromJson(Map<String, dynamic> json) {
    final itemsList = (json['items'] as List<dynamic>? ?? [])
        .map((e) => OrderItemDetail.fromJson(e as Map<String, dynamic>))
        .toList();

    return OrderDetailModel(
      id: json['id'],
      isQuickOrder: () {
        final style = json['styleDetails'] ?? json['style_details'];
        return json['isQuickOrder'] == true ||
            json['is_quick_order'] == true ||
            json['orderType'] == 'QUICK' ||
            json['order_type'] == 'QUICK' ||
            (style is Map &&
                (style['orderType'] == 'QUICK' ||
                    style['isQuickOrder'] == true)) ||
            json['measurementSnapshot'] == 'QUICK_ORDER';
      }(),
      orderNumber: json['orderNumber'] ?? '',
      customerId: json['customerId'],
      status: json['status'] ?? 'PENDING',
      priority: json['priority'] ?? 'MEDIUM',
      orderDate: json['orderDate'] ?? '',
      deliveryDate: json['deliveryDate'] ?? '',
      promisedDate: json['promisedDate'],
      actualDeliveryDate: json['actualDeliveryDate'],
      totalAmount: json['totalAmount']?.toString() ?? '0',
      advanceAmount: json['advanceAmount']?.toString() ?? '0',
      balanceAmount: json['balanceAmount']?.toString() ?? '0',
      discountAmount: json['discountAmount']?.toString() ?? '0',
      notes: json['notes'],
      referenceImagePath: fileUrlOrNull(json['referenceImagePath']),
      customer: json['customer'] != null
          ? OrderCustomerSummary.fromJson(json['customer'])
          : null,
      items: itemsList,
      assignedUser: json['assignedUser'] != null
          ? OrderAssignedUser.fromJson(json['assignedUser'])
          : null,
    );
  }
}

// -------------------- MEASUREMENT HISTORY --------------------
class MeasurementHistoryFieldValue {
  MeasurementHistoryFieldValue({
    required this.fieldName,
    required this.fieldValue,
    required this.unit,
  });

  final String fieldName;
  final String fieldValue;
  final String unit;

  factory MeasurementHistoryFieldValue.fromJson(Map<String, dynamic> json) {
    return MeasurementHistoryFieldValue(
      fieldName: json['fieldName'] ?? '',
      fieldValue: json['fieldValue']?.toString() ?? '',
      unit: json['unit'] ?? '',
    );
  }
}

class MeasurementHistoryItem {
  MeasurementHistoryItem({
    required this.garmentTypeId,
    required this.garmentTypeName,
    required this.quantity,
    required this.measurements,
  });

  final int garmentTypeId;
  final String garmentTypeName;
  final int quantity;
  final List<MeasurementHistoryFieldValue> measurements;

  factory MeasurementHistoryItem.fromJson(Map<String, dynamic> json) {
    final list = (json['measurements'] as List<dynamic>? ?? [])
        .map(
          (e) =>
              MeasurementHistoryFieldValue.fromJson(e as Map<String, dynamic>),
        )
        .toList();
    return MeasurementHistoryItem(
      garmentTypeId: json['garmentTypeId'],
      garmentTypeName: json['garmentTypeName'] ?? '',
      quantity: json['quantity'] ?? 0,
      measurements: list,
    );
  }
}

class MeasurementHistoryEntry {
  MeasurementHistoryEntry({
    required this.orderId,
    required this.orderNumber,
    required this.createdAt,
    required this.status,
    required this.items,
  });

  final int orderId;
  final String orderNumber;
  final String createdAt;
  final String status;
  final List<MeasurementHistoryItem> items;

  factory MeasurementHistoryEntry.fromJson(Map<String, dynamic> json) {
    final itemsList = (json['items'] as List<dynamic>? ?? [])
        .map((e) => MeasurementHistoryItem.fromJson(e as Map<String, dynamic>))
        .toList();
    return MeasurementHistoryEntry(
      orderId: json['orderId'],
      orderNumber: json['orderNumber'] ?? '',
      createdAt: json['createdAt'] ?? '',
      status: json['status'] ?? '',
      items: itemsList,
    );
  }
}

class MeasurementHistoryResponse {
  MeasurementHistoryResponse({required this.history, this.latest});

  final List<MeasurementHistoryEntry> history;
  final MeasurementHistoryEntry? latest;

  factory MeasurementHistoryResponse.fromJson(Map<String, dynamic> json) {
    final historyList = (json['history'] as List<dynamic>? ?? [])
        .map((e) => MeasurementHistoryEntry.fromJson(e as Map<String, dynamic>))
        .toList();
    return MeasurementHistoryResponse(
      history: historyList,
      latest: json['latest'] != null
          ? MeasurementHistoryEntry.fromJson(json['latest'])
          : null,
    );
  }
}

// -------------------- QUICK ORDER REQUEST --------------------
class QuickOrderRequest {
  final int customerId;
  final DateTime deliveryDate;
  final DateTime? promisedDate;
  final double totalAmount;
  final double advanceAmount;
  final double discountAmount;
  final String? notes;
  final String? imagePath;

  QuickOrderRequest({
    required this.customerId,
    required this.deliveryDate,
    this.promisedDate,
    required this.totalAmount,
    required this.advanceAmount,
    this.discountAmount = 0,
    this.notes,
    this.imagePath,
  });
}
