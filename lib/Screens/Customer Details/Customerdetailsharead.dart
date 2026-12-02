import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../AppColors.dart';
import '../../Constants/AppSizeClass.dart';
import '../../l10n/app_localizations.dart';
import '../Customer/Screens/CustomerListScreen.dart';

// ---------------------------------------------------------------------------
// Models
// TODO: replace dummy generators below with real API / BLoC data.
// ---------------------------------------------------------------------------

class CustomerOrder {
  final int? orderId;
  final String id;
  final String itemName;
  final DateTime orderDate;
  final String status;
  final String? notes;

  const CustomerOrder({
    this.orderId,
    required this.id,
    required this.itemName,
    required this.orderDate,
    required this.status,
    this.notes,
  });
}

class CustomerMeasurement {
  final String id;
  final String garmentType;
  final DateTime takenOn;
  final Map<String, String> values;

  const CustomerMeasurement({
    required this.id,
    required this.garmentType,
    required this.takenOn,
    required this.values,
  });
}

List<CustomerOrder> generateDummyOrders(Customer customer) {
  if (customer.orderCount == 0) return [];
  final now = DateTime.now();
  const items = ['Shirt', 'Pant', 'Kurta', 'Blazer', 'Blouse'];
  const statuses = ['Pending', 'Ready', 'Delivered'];
  final list = List.generate(customer.orderCount.clamp(0, 8), (i) {
    return CustomerOrder(
      id: '${1000 + i}',
      itemName: items[i % items.length],
      orderDate: now.subtract(Duration(days: i * 9 + 2)),
      status: statuses[i % statuses.length],
      notes: i.isEven ? 'Regular fit, extra sleeve length.' : null,
    );
  });
  list.sort((a, b) => b.orderDate.compareTo(a.orderDate));
  return list;
}

List<CustomerMeasurement> generateDummyMeasurements(Customer customer) {
  if (customer.orderCount == 0) return [];
  final now = DateTime.now();
  const garments = ['Shirt', 'Pant', 'Kurta'];
  final count = (customer.orderCount / 3).ceil().clamp(0, 4);
  final list = List.generate(count, (i) {
    return CustomerMeasurement(
      id: 'MSR${100 + i}',
      garmentType: garments[i % garments.length],
      takenOn: now.subtract(Duration(days: i * 20 + 5)),
      values: const {
        'Chest': '40 in',
        'Waist': '34 in',
        'Shoulder': '18 in',
        'Sleeve': '24 in',
        'Length': '29 in',
      },
    );
  });
  list.sort((a, b) => b.takenOn.compareTo(a.takenOn));
  return list;
}

// ---------------------------------------------------------------------------
// Helpers
// ---------------------------------------------------------------------------

String formatOrderDate(DateTime date) {
  const months = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];
  return '${date.day} ${months[date.month - 1]} ${date.year}';
}

Color orderStatusColor(String status) {
  switch (status.toLowerCase()) {
    case 'delivered':
      return const Color(0xFF2E7D32);
    case 'ready':
      return const Color(0xFF1565C0);
    default:
      return const Color(0xFFB26A00);
  }
}

// ---------------------------------------------------------------------------
// ExpandableCard — tap header to expand/collapse details. Used by both
// OrderCard and MeasurementCard so the interaction feels consistent.
// ---------------------------------------------------------------------------
class ExpandableCard extends StatefulWidget {
  final Widget header;
  final Widget details;
  final bool initiallyExpanded;

  const ExpandableCard({
    super.key,
    required this.header,
    required this.details,
    this.initiallyExpanded = false,
  });

  @override
  State<ExpandableCard> createState() => _ExpandableCardState();
}

class _ExpandableCardState extends State<ExpandableCard> {
  late bool _expanded = widget.initiallyExpanded;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.black.withValues(alpha: 0.05)),
        boxShadow: [
          BoxShadow(
            color: AppColors.shadow,
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        children: [
          Material(
            color: Colors.transparent,
            borderRadius: BorderRadius.circular(18),
            child: InkWell(
              borderRadius: BorderRadius.circular(18),
              onTap: () => setState(() => _expanded = !_expanded),
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Row(
                  children: [
                    Expanded(child: widget.header),
                    const SizedBox(width: 6),
                    AnimatedRotation(
                      turns: _expanded ? 0.5 : 0,
                      duration: const Duration(milliseconds: 200),
                      child: Icon(
                        Icons.keyboard_arrow_down_rounded,
                        color: AppColors.black.withValues(alpha: 0.4),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          AnimatedSize(
            duration: const Duration(milliseconds: 200),
            curve: Curves.easeInOut,
            child: _expanded
                ? Padding(
                    padding: const EdgeInsets.fromLTRB(14, 0, 14, 14),
                    child: widget.details,
                  )
                : const SizedBox(width: double.infinity, height: 0),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// OrderCard
// ---------------------------------------------------------------------------
class OrderCard extends StatelessWidget {
  final CustomerOrder order;
  final AppSizes sizes;
  final bool initiallyExpanded;

  const OrderCard({
    super.key,
    required this.order,
    required this.sizes,
    this.initiallyExpanded = false,
    void Function()? onComplete,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final statusColor = orderStatusColor(order.status);
    return ExpandableCard(
      initiallyExpanded: initiallyExpanded,
      header: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: AppColors.primary.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              Icons.checkroom_rounded,
              color: AppColors.primaryDark,
              size: sizes.iconSize * 0.45,
            ),
          ),
          SizedBox(width: sizes.cardSpacing * 0.7),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  order.itemName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.inter(
                    color: AppColors.black,
                    fontWeight: FontWeight.w700,
                    fontSize: sizes.labelFontSize + 1,
                  ),
                ),
                const SizedBox(height: 2),
                Row(
                  children: [
                    Icon(
                      Icons.calendar_today_rounded,
                      size: sizes.labelFontSize - 2,
                      color: AppColors.black.withValues(alpha: 0.4),
                    ),
                    const SizedBox(width: 4),
                    Text(
                      formatOrderDate(order.orderDate),
                      style: GoogleFonts.inter(
                        color: AppColors.black.withValues(alpha: 0.5),
                        fontSize: sizes.labelFontSize - 2,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          SizedBox(width: sizes.cardSpacing * 0.5),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            decoration: BoxDecoration(
              color: statusColor.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Text(
              order.status,
              style: GoogleFonts.inter(
                color: statusColor,
                fontWeight: FontWeight.w700,
                fontSize: sizes.labelFontSize - 2,
              ),
            ),
          ),
        ],
      ),
      details: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(height: 1, color: AppColors.black.withValues(alpha: 0.06)),
          SizedBox(height: sizes.cardSpacing * 0.7),
          Text(
            l10n.orderIdLabel,
            style: GoogleFonts.inter(
              color: AppColors.black.withValues(alpha: 0.45),
              fontSize: sizes.labelFontSize - 2,
            ),
          ),
          Text(
            order.id,
            style: GoogleFonts.inter(
              color: AppColors.black,
              fontWeight: FontWeight.w600,
              fontSize: sizes.labelFontSize,
            ),
          ),
          if (order.notes != null) ...[
            SizedBox(height: sizes.cardSpacing * 0.6),
            Text(
              l10n.sectionNotes,
              style: GoogleFonts.inter(
                color: AppColors.black.withValues(alpha: 0.45),
                fontSize: sizes.labelFontSize - 2,
              ),
            ),
            Text(
              order.notes!,
              style: GoogleFonts.inter(
                color: AppColors.black,
                fontSize: sizes.labelFontSize,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// MeasurementCard
// ---------------------------------------------------------------------------
class MeasurementCard extends StatelessWidget {
  final CustomerMeasurement measurement;
  final AppSizes sizes;
  final bool initiallyExpanded;

  const MeasurementCard({
    super.key,
    required this.measurement,
    required this.sizes,
    this.initiallyExpanded = false,
  });

  @override
  Widget build(BuildContext context) {
    return ExpandableCard(
      initiallyExpanded: initiallyExpanded,
      header: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: AppColors.primary.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              Icons.straighten_rounded,
              color: AppColors.primaryDark,
              size: sizes.iconSize * 0.45,
            ),
          ),
          SizedBox(width: sizes.cardSpacing * 0.7),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  measurement.garmentType,
                  style: GoogleFonts.inter(
                    color: AppColors.black,
                    fontWeight: FontWeight.w700,
                    fontSize: sizes.labelFontSize + 1,
                  ),
                ),
                const SizedBox(height: 2),
                Row(
                  children: [
                    Icon(
                      Icons.calendar_today_rounded,
                      size: sizes.labelFontSize - 2,
                      color: AppColors.black.withValues(alpha: 0.4),
                    ),
                    const SizedBox(width: 4),
                    Text(
                      formatOrderDate(measurement.takenOn),
                      style: GoogleFonts.inter(
                        color: AppColors.black.withValues(alpha: 0.5),
                        fontSize: sizes.labelFontSize - 2,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
      details: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(height: 1, color: AppColors.black.withValues(alpha: 0.06)),
          SizedBox(height: sizes.cardSpacing * 0.8),
          Wrap(
            spacing: sizes.cardSpacing * 0.6,
            runSpacing: sizes.cardSpacing * 0.6,
            children: measurement.values.entries.map((e) {
              return Container(
                width: 92,
                padding: const EdgeInsets.symmetric(
                  vertical: 8,
                  horizontal: 10,
                ),
                decoration: BoxDecoration(
                  color: AppColors.background,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: AppColors.black.withValues(alpha: 0.06),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      e.key,
                      style: GoogleFonts.inter(
                        color: AppColors.black.withValues(alpha: 0.45),
                        fontSize: sizes.labelFontSize - 3,
                      ),
                    ),
                    Text(
                      e.value,
                      style: GoogleFonts.inter(
                        color: AppColors.black,
                        fontWeight: FontWeight.w700,
                        fontSize: sizes.labelFontSize,
                      ),
                    ),
                  ],
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// SectionHeader — title + count badge + optional "View All" action.
// ---------------------------------------------------------------------------
class SectionHeader extends StatelessWidget {
  final String title;
  final int count;
  final AppSizes sizes;
  final VoidCallback? onViewAll;

  const SectionHeader({
    super.key,
    required this.title,
    required this.count,
    required this.sizes,
    this.onViewAll,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Row(
      children: [
        Text(
          title,
          style: GoogleFonts.inter(
            color: AppColors.black,
            fontSize: sizes.labelFontSize + 3,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(width: 8),
        if (count > 0)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
            decoration: BoxDecoration(
              color: AppColors.primary.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Text(
              '$count',
              style: GoogleFonts.inter(
                color: AppColors.primaryDark,
                fontWeight: FontWeight.w700,
                fontSize: sizes.labelFontSize - 2,
              ),
            ),
          ),
        const Spacer(),
        if (onViewAll != null)
          InkWell(
            onTap: onViewAll,
            borderRadius: BorderRadius.circular(10),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    l10n.viewAllLabel,
                    style: GoogleFonts.inter(
                      color: AppColors.primaryDark,
                      fontWeight: FontWeight.w700,
                      fontSize: sizes.labelFontSize - 1,
                    ),
                  ),
                  Icon(
                    Icons.chevron_right_rounded,
                    color: AppColors.primaryDark,
                    size: sizes.iconSize * 0.45,
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// EmptySectionCard
// ---------------------------------------------------------------------------
class EmptySectionCard extends StatelessWidget {
  final IconData icon;
  final String text;
  final AppSizes sizes;

  const EmptySectionCard({
    super.key,
    required this.icon,
    required this.text,
    required this.sizes,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(vertical: sizes.cardSpacing * 1.6),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.black.withValues(alpha: 0.05)),
      ),
      child: Column(
        children: [
          Icon(
            icon,
            color: AppColors.black.withValues(alpha: 0.2),
            size: sizes.iconSize * 1.2,
          ),
          SizedBox(height: sizes.cardSpacing * 0.6),
          Text(
            text,
            style: GoogleFonts.inter(
              color: AppColors.black.withValues(alpha: 0.45),
              fontWeight: FontWeight.w600,
              fontSize: sizes.labelFontSize,
            ),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// StatCard — small metric card (used on the detail screen's stats row).
// ---------------------------------------------------------------------------
class StatCard extends StatelessWidget {
  final IconData icon;
  final String value;
  final String label;
  final AppSizes sizes;

  const StatCard({
    super.key,
    required this.icon,
    required this.value,
    required this.label,
    required this.sizes,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: AppColors.shadow,
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Row(
        children: [
          Icon(icon, color: AppColors.primaryDark, size: sizes.iconSize * 0.55),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  value,
                  style: GoogleFonts.inter(
                    color: AppColors.black,
                    fontSize: sizes.labelFontSize + 4,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Text(
                  label,
                  style: GoogleFonts.inter(
                    color: AppColors.black.withValues(alpha: 0.55),
                    fontSize: sizes.labelFontSize - 2,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// SubHeader — gradient header used by the "View All" list screens.
// ---------------------------------------------------------------------------
class SubHeader extends StatelessWidget {
  final AppSizes sizes;
  final String title;
  final int count;

  const SubHeader({
    super.key,
    required this.sizes,
    required this.title,
    required this.count,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final topInset = MediaQuery.of(context).padding.top;
    return ClipRRect(
      borderRadius: const BorderRadius.only(
        bottomLeft: Radius.circular(32),
        bottomRight: Radius.circular(32),
      ),
      child: Container(
        padding: EdgeInsets.fromLTRB(
          sizes.horizontalPadding,
          topInset + 16,
          sizes.horizontalPadding,
          22,
        ),
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: AppColors.headerGradient,
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: Row(
          children: [
            InkWell(
              borderRadius: BorderRadius.circular(30),
              onTap: () => Navigator.of(context).maybePop(),
              child: Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.15),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.arrow_back_rounded,
                  color: Colors.white,
                  size: sizes.iconSize * 0.55,
                ),
              ),
            ),
            SizedBox(width: sizes.cardSpacing),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.inter(
                      color: AppColors.primary,
                      fontSize: sizes.titleFontSize,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    l10n.totalCountSuffix(count),
                    style: GoogleFonts.inter(
                      color: Colors.white.withValues(alpha: 0.7),
                      fontSize: sizes.labelFontSize,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
