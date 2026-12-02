import 'package:flutter/material.dart';

import '../../../Constants/AppSizeClass.dart';
import '../../../l10n/app_localizations.dart';
import '../Screens/OrderListScreen.dart' show statusColor, statusLabel;
import 'OrderListTile.dart';

const _months = [
  'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
  'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
];

String shortDate(DateTime d) => '${d.day} ${_months[d.month - 1]}';

/// Home aur Order list dono isi ko use karenge. Screens ko sirf
/// plain values dene hain, mapping (due label, summary, status) yahin hai.
class OrderSummaryTile extends StatelessWidget {
  final String customerName;
  final String? customerImage;
  final String orderNumber;
  final String status;
  final String totalAmount;
  final DateTime? deliveryDate;
  final DateTime? orderDate;
  final String itemsSummary; // khali ho to fallback dikhega
  final double balanceAmount;
  final bool isQuickOrder;
  final AppSizes sizes;
  final VoidCallback? onTap;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;
  final bool isBusy;
  final Widget? action;

  const OrderSummaryTile({
    super.key,
    required this.customerName,
    this.customerImage,
    required this.orderNumber,
    required this.status,
    required this.totalAmount,
    this.deliveryDate,
    this.orderDate,
    this.itemsSummary = '',
    this.balanceAmount = 0,
    this.isQuickOrder = false,
    required this.sizes,
    this.onTap,
    this.onEdit,
    this.onDelete,
    this.isBusy = false,
    this.action,
  });

  String _dateLabel(AppLocalizations l10n) {
    if (deliveryDate != null) return shortDate(deliveryDate!);
    if (orderDate != null) return shortDate(orderDate!);
    return '—';
  }

  String _summary(AppLocalizations l10n) {
    if (itemsSummary.isNotEmpty) return itemsSummary;
    if (isQuickOrder) return l10n.orderModeQuickDesc;
    if (balanceAmount > 0) return l10n.balanceDueLabel(balanceAmount.toString());
    return l10n.fullyPaid;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return OrderListTile(
      customerName: customerName,
      customerImage: customerImage,
      orderNumber: orderNumber,
      balanceAmount: balanceAmount,
      garmentSummary: _summary(l10n),
      statusLabel: statusLabel(context, status),
      statusColor: statusColor(status),
      totalAmount: totalAmount,
      dueDateLabel: _dateLabel(l10n),
      isQuickOrder: isQuickOrder,
      sizes: sizes,
      onTap: onTap,
      onEdit: onEdit,
      onDelete: onDelete,
      isBusy: isBusy,
      action: action,
    );
  }
}