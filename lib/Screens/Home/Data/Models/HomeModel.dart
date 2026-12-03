import '../../../../Core/Network/api_endpoints.dart';
class HomeStats {
  final OrderStats orders;
  final CustomerStats customers;
  final int pendingDeliveries;
  final List<RecentOrder> recentOrders;
  final TodayWork today;

  const HomeStats({
    required this.orders,
    required this.customers,
    required this.pendingDeliveries,
    required this.recentOrders,
    this.today = TodayWork.empty,
  });

  factory HomeStats.empty() => HomeStats(
    orders: OrderStats.empty(),
    customers: CustomerStats.empty(),
    pendingDeliveries: 0,
    recentOrders: const [],
  );

  factory HomeStats.fromJson(Map<String, dynamic> json) {
    return HomeStats(
      orders: OrderStats.fromJson(
        (json['orders'] as Map?)?.cast<String, dynamic>() ?? const {},
      ),
      customers: CustomerStats.fromJson(
        (json['customers'] as Map?)?.cast<String, dynamic>() ?? const {},
      ),
      pendingDeliveries: _asInt(json['pendingDeliveries']),
      recentOrders: (json['recentOrders'] as List? ?? const [])
          .map((e) => RecentOrder.fromJson((e as Map).cast<String, dynamic>()))
          .toList(),
      today: json['today'] is Map
          ? TodayWork.fromJson((json['today'] as Map).cast<String, dynamic>())
          : TodayWork.empty,
    );
  }
}

/// What the shop has to do today: open orders due today or late, and the
/// counts and money on the Home screen's tiles.
class TodayWork {
  final int dueTodayCount;
  final int overdueCount;
  final int readyCount;
  final num moneyPending;
  final List<TodayOrder> orders;

  /// Open orders due in the next seven days.
  final List<TodayOrder> upcoming;

  const TodayWork({
    required this.dueTodayCount,
    required this.overdueCount,
    required this.readyCount,
    required this.moneyPending,
    required this.orders,
    this.upcoming = const [],
  });

  static const empty = TodayWork(dueTodayCount: 0, overdueCount: 0, readyCount: 0, moneyPending: 0, orders: []);

  factory TodayWork.fromJson(Map<String, dynamic> json) => TodayWork(
        dueTodayCount: _asInt(json['dueTodayCount']),
        overdueCount: _asInt(json['overdueCount']),
        readyCount: _asInt(json['readyCount']),
        moneyPending: _asNum(json['moneyPending']),
        orders: (json['orders'] as List? ?? const [])
            .map((e) => TodayOrder.fromJson((e as Map).cast<String, dynamic>()))
            .toList(),
        upcoming: (json['upcoming'] as List? ?? const [])
            .map((e) => TodayOrder.fromJson((e as Map).cast<String, dynamic>()))
            .toList(),
      );
}

class TodayOrder {
  final int id;
  final String orderNumber;
  final String status;
  final String priority;
  final DateTime? deliveryDate;
  final bool overdue;
  final num totalAmount;
  final num balanceAmount;
  final String customerName;
  final String customerMobile;
  final List<({String name, int quantity})> garments;

  const TodayOrder({
    required this.id,
    required this.orderNumber,
    required this.status,
    required this.priority,
    required this.deliveryDate,
    required this.overdue,
    required this.totalAmount,
    required this.balanceAmount,
    required this.customerName,
    required this.customerMobile,
    required this.garments,
  });

  bool get urgent => priority.toUpperCase() == 'URGENT';

  factory TodayOrder.fromJson(Map<String, dynamic> json) {
    final customer = (json['customer'] as Map?)?.cast<String, dynamic>() ?? const {};
    return TodayOrder(
      id: _asInt(json['id']),
      orderNumber: _asString(json['orderNumber']),
      status: _asString(json['status'], fallback: 'PENDING'),
      priority: _asString(json['priority'], fallback: 'NORMAL'),
      deliveryDate: _asDateTime(json['deliveryDate'])?.toLocal(),
      overdue: json['overdue'] == true,
      totalAmount: _asNum(json['totalAmount']),
      balanceAmount: _asNum(json['balanceAmount']),
      customerName: _asString(customer['name']),
      customerMobile: _asString(customer['mobileNumber']),
      garments: [
        for (final g in (json['garments'] as List? ?? const []))
          if (g is Map) (name: _asString(g['name']), quantity: _asInt(g['quantity'])),
      ],
    );
  }
}

class OrderStats {
  final int totalOrders;
  final int pendingOrders;
  final int inProgressOrders;
  final int deliveredToday;
  final num totalRevenue;
  final num pendingPayments; // backend sends this as a string, e.g. "2300"

  const OrderStats({
    required this.totalOrders,
    required this.pendingOrders,
    required this.inProgressOrders,
    required this.deliveredToday,
    required this.totalRevenue,
    required this.pendingPayments,
  });

  factory OrderStats.empty() => const OrderStats(
    totalOrders: 0,
    pendingOrders: 0,
    inProgressOrders: 0,
    deliveredToday: 0,
    totalRevenue: 0,
    pendingPayments: 0,
  );

  factory OrderStats.fromJson(Map<String, dynamic> json) {
    return OrderStats(
      totalOrders: _asInt(json['totalOrders']),
      pendingOrders: _asInt(json['pendingOrders']),
      inProgressOrders: _asInt(json['inProgressOrders']),
      deliveredToday: _asInt(json['deliveredToday']),
      totalRevenue: _asNum(json['totalRevenue']),
      pendingPayments: _asNum(json['pendingPayments']),
    );
  }
}

class CustomerStats {
  final int total;
  final int newToday;

  const CustomerStats({required this.total, required this.newToday});

  factory CustomerStats.empty() => const CustomerStats(total: 0, newToday: 0);

  factory CustomerStats.fromJson(Map<String, dynamic> json) {
    return CustomerStats(
      total: _asInt(json['total']),
      newToday: _asInt(json['newToday']),
    );
  }
}

class OrderCustomer {
  final int id;
  final String name;
  final String mobileNumber;
  final String? image;

  const OrderCustomer({
    required this.id,
    required this.name,
    required this.mobileNumber,
    this.image,
  });

  static const empty = OrderCustomer(id: 0, name: '', mobileNumber: '');

  factory OrderCustomer.fromJson(Map<String, dynamic> json) {
    return OrderCustomer(
      id: _asInt(json['id']),
      name: _asString(json['name']),
      mobileNumber: _asString(json['mobileNumber']),
      image: fileUrlOrNull(json['image']),
    );
  }
}

/// Nested `template` object on a recent order.
class OrderTemplate {
  final int id;
  final String name;

  const OrderTemplate({required this.id, required this.name});

  static const empty = OrderTemplate(id: 0, name: '');

  factory OrderTemplate.fromJson(Map<String, dynamic> json) {
    return OrderTemplate(id: _asInt(json['id']), name: _asString(json['name']));
  }
}

/// A single row from `recentOrders`, matching the real API shape.
class RecentOrder {
  final int id;
  final int shopId;
  final String orderNumber;
  final int customerId;
  final int? templateId;
  final int? assignedTo;
  final String status; // e.g. "PENDING", "IN_PROGRESS", "READY", "DELIVERED"
  final String priority; // e.g. "HIGH", "MEDIUM", "LOW"
  final DateTime? orderDate;
  final DateTime? deliveryDate;
  final DateTime? promisedDate;
  final DateTime? actualDeliveryDate;
  final num totalAmount;
  final num advanceAmount;
  final num balanceAmount;
  final num discountAmount;
  final String? notes;
  final String? referenceImagePath;
  final String? styleDetails;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final OrderCustomer customer;
  final OrderTemplate? template;

  const RecentOrder({
    required this.id,
    required this.shopId,
    required this.orderNumber,
    required this.customerId,
    required this.templateId,
    required this.assignedTo,
    required this.status,
    required this.priority,
    required this.orderDate,
    required this.deliveryDate,
    required this.promisedDate,
    required this.actualDeliveryDate,
    required this.totalAmount,
    required this.advanceAmount,
    required this.balanceAmount,
    required this.discountAmount,
    required this.notes,
    required this.referenceImagePath,
    required this.styleDetails,
    required this.createdAt,
    required this.updatedAt,
    required this.customer,
    required this.template,
  });

  /// `customerName`/`customerMobile` at the top level are null in practice —
  /// the real values live in the nested `customer` object.
  String get customerName =>
      customer.name.isNotEmpty ? customer.name : 'Unknown';

  String get customerMobile => customer.mobileNumber;

  factory RecentOrder.fromJson(Map<String, dynamic> json) {
    return RecentOrder(
      id: _asInt(json['id']),
      shopId: _asInt(json['shopId']),
      orderNumber: _asString(json['orderNumber']),
      customerId: _asInt(json['customerId']),
      templateId: json['templateId'] == null
          ? null
          : _asInt(json['templateId']),
      assignedTo: json['assignedTo'] == null
          ? null
          : _asInt(json['assignedTo']),
      status: _asString(json['status'], fallback: 'PENDING'),
      priority: _asString(json['priority'], fallback: 'MEDIUM'),
      orderDate: _asDateTime(json['orderDate']),
      deliveryDate: _asDateTime(json['deliveryDate']),
      promisedDate: _asDateTime(json['promisedDate']),
      actualDeliveryDate: _asDateTime(json['actualDeliveryDate']),
      totalAmount: _asNum(json['totalAmount']),
      advanceAmount: _asNum(json['advanceAmount']),
      balanceAmount: _asNum(json['balanceAmount']),
      discountAmount: _asNum(json['discountAmount']),
      notes: json['notes'] as String?,
      referenceImagePath: fileUrlOrNull(json['referenceImagePath']),
      styleDetails: json['styleDetails'] as String?,
      createdAt: _asDateTime(json['createdAt']),
      updatedAt: _asDateTime(json['updatedAt']),
      customer: json['customer'] == null
          ? OrderCustomer.empty
          : OrderCustomer.fromJson(
              (json['customer'] as Map).cast<String, dynamic>(),
            ),
      template: json['template'] == null
          ? null
          : OrderTemplate.fromJson(
              (json['template'] as Map).cast<String, dynamic>(),
            ),
    );
  }
}

int _asInt(dynamic v) {
  if (v == null) return 0;
  if (v is int) return v;
  if (v is num) return v.toInt();
  return int.tryParse(v.toString()) ?? 0;
}

num _asNum(dynamic v) {
  if (v == null) return 0;
  if (v is num) return v;
  return num.tryParse(v.toString()) ?? 0;
}

String _asString(dynamic v, {String fallback = ''}) {
  if (v == null) return fallback;
  return v.toString();
}

DateTime? _asDateTime(dynamic v) {
  if (v == null) return null;
  return DateTime.tryParse(v.toString());
}
