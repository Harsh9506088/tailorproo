import 'package:flutter/material.dart';

import '../AppColors.dart';

// ---------------------------------------------------------------------------
// SINGLE SOURCE OF TRUTH for order-related models.
// Both OrderListScreen.dart and OrderDetailScreen.dart must import THIS
// file and must NOT redeclare OrderStatus / OrderItem themselves.
// ---------------------------------------------------------------------------

enum OrderStatus { pending, inProgress, ready, delivered, cancelled }

extension OrderStatusX on OrderStatus {
  String get label {
    switch (this) {
      case OrderStatus.pending:
        return 'Pending';
      case OrderStatus.inProgress:
        return 'In Progress';
      case OrderStatus.ready:
        return 'Ready';
      case OrderStatus.delivered:
        return 'Delivered';
      case OrderStatus.cancelled:
        return 'Cancelled';
    }
  }

  Color get color {
    switch (this) {
      case OrderStatus.pending:
        return AppColors.statusPending;
      case OrderStatus.inProgress:
        return AppColors.statusInProgress;
      case OrderStatus.ready:
        return AppColors.statusReady;
      case OrderStatus.delivered:
        return AppColors.statusDelivered;
      case OrderStatus.cancelled:
        return Colors.red.shade700;
    }
  }
}

// One category that was added to the order, with its quantity and the
// measurements entered for it (field name -> value string, e.g. "Chest": "38").
class OrderMeasurementItem {
  final String categoryName;
  final IconData icon;
  final int quantity;
  final Map<String, String> measurements;

  const OrderMeasurementItem({
    required this.categoryName,
    required this.icon,
    required this.quantity,
    required this.measurements,
  });
}

class OrderItem {
  final String id;
  final String customerName;
  final OrderStatus status;
  final String? customerImage;
  final DateTime dueDate;
  final double amount;

  // Full order detail, filled from CreateOrderScreen.
  final List<OrderMeasurementItem> items; // categories + qty + measurements
  final Map<String, String> styles; // e.g. {"Collar Type": "Mandarin"}
  final String? referenceImagePath; // null if none added
  final String? notes;
  final double advanceAmount;

  const OrderItem({
    required this.id,
    required this.customerName,
    required this.status,
    required this.dueDate,
    this.customerImage,
    required this.amount,
    this.items = const [],
    this.styles = const {},
    this.referenceImagePath,
    this.notes,
    this.advanceAmount = 0,
  });

  // Convenience getters so old code referencing `garment` / `itemCount`
  // still works without needing those as stored fields.
  String get garment =>
      items.isEmpty ? 'General' : items.map((e) => e.categoryName).join(', ');

  int get itemCount =>
      items.isEmpty ? 1 : items.fold(0, (sum, e) => sum + e.quantity);

  double get balanceAmount => (amount - advanceAmount).clamp(0, amount);

  // Sample/dummy order — use while real save/fetch isn't wired up yet.
  static OrderItem dummy() {
    return OrderItem(
      id: '-1042',
      customerName: 'Ramesh Kumar',
      status: OrderStatus.inProgress,
      dueDate: DateTime.now().add(const Duration(days: 3)),
      amount: 2500,
      advanceAmount: 500,
      notes:
          'Prefers slightly loose fit around the shoulder. Contrast buttons.',
      styles: const {
        'Collar Type': 'Mandarin',
        'Sleeve': 'Full',
        'Fit': 'Slim',
      },
      items: [
        OrderMeasurementItem(
          categoryName: 'Shirt',
          icon: Icons.checkroom_rounded,
          quantity: 2,
          measurements: const {
            'Shoulder': '18',
            'Collar': '15.5',
            'Chest': '38',
            'Length': '29',
            'Sleeve': '24',
          },
        ),
        OrderMeasurementItem(
          categoryName: 'Pant',
          icon: Icons.dry_cleaning_rounded,
          quantity: 1,
          measurements: const {
            'Waist': '34',
            'Hip': '40',
            'Length': '41',
            'Thigh': '23',
            'Bottom': '14',
          },
        ),
      ],
    );
  }
}
