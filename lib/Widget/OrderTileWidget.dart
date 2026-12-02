import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../AppColors.dart';
import '../Constants/AppSizeClass.dart';
import '../TestModel/OrderModel.dart';

/// Shared tile used by BOTH HomeScreen ("Today's Delivery") and
/// OrderListScreen (main orders list) — so both screens use the same
/// card language instead of two hand-rolled widgets.
///
/// compact = true  -> Home style: icon avatar, name, garment, time.
/// compact = false -> Full order-list style: initial avatar, status
///                     badge, due-date row, amount. (default)
class OrderTileWidget extends StatelessWidget {
  final OrderItem order;
  final AppSizes sizes;
  final bool compact;
  final VoidCallback? onTap;

  const OrderTileWidget({
    super.key,
    required this.order,
    required this.sizes,
    this.compact = false,
    this.onTap,
  });

  String _formatDueDate() {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final target =
    DateTime(order.dueDate.year, order.dueDate.month, order.dueDate.day);
    final diff = target.difference(today).inDays;
    if (diff == 0) return 'Due today';
    if (diff == 1) return 'Due tomorrow';
    if (diff < 0) return '${-diff}d overdue';
    return 'Due in ${diff}d';
  }

  bool get _isOverdue =>
      order.status != OrderStatus.delivered &&
          _formatDueDate().contains('overdue');

  String _formatTime(BuildContext context) =>
      TimeOfDay.fromDateTime(order.dueDate).format(context);

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      borderRadius: BorderRadius.circular(compact ? 16 : 20),
      child: InkWell(
        borderRadius: BorderRadius.circular(compact ? 16 : 20),
        onTap: onTap,
        splashColor: AppColors.primary.withValues(alpha: 0.15),
        highlightColor: AppColors.primary.withValues(alpha: 0.08),
        child: Container(
          padding: EdgeInsets.all(compact ? 12 : 14),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(compact ? 16 : 20),
            border: Border.all(color: AppColors.black.withValues(alpha: 0.05)),
            boxShadow: [
              BoxShadow(
                color: AppColors.shadow,
                blurRadius: compact ? 8 : 10,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: Row(
            crossAxisAlignment:
            compact ? CrossAxisAlignment.center : CrossAxisAlignment.start,
            children: [
              _buildAvatar(),
              SizedBox(width: sizes.cardSpacing * 0.8),
              Expanded(child: compact ? _buildCompactBody() : _buildFullBody()),
              if (compact) _buildCompactTrailing(context),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAvatar() {
    if (compact) {
      final hasImage =
          order.customerImage != null && order.customerImage!.isNotEmpty;

      return CircleAvatar(
        radius: sizes.iconSize * 0.45,
        backgroundColor: AppColors.primary.withValues(alpha: 0.2),
        backgroundImage: hasImage ? NetworkImage(order.customerImage!) : null,
        child: hasImage
            ? null
            : Icon(
          order.items.isNotEmpty
              ? order.items.first.icon
              : Icons.checkroom_rounded,
          color: AppColors.primaryDark,
          size: sizes.iconSize * 0.5,
        ),
      );
    }
    return Container(
      padding: const EdgeInsets.all(2.5),
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: AppColors.primary.withValues(alpha: 0.5), width: 1.6),
      ),
      child: CircleAvatar(
        radius: sizes.iconSize * 0.5,
        backgroundColor: AppColors.primary.withValues(alpha: 0.15),
        child: Text(
          order.customerName.isNotEmpty
              ? order.customerName[0].toUpperCase()
              : '?',
          style: GoogleFonts.inter(
            color: AppColors.primaryDark,
            fontSize: sizes.labelFontSize + 2,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }
  Widget _buildCompactBody() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          order.customerName,
          style: GoogleFonts.inter(
            color: AppColors.black,
            fontSize: sizes.labelFontSize + 1,
            fontWeight: FontWeight.w700,
          ),
        ),
        Text(
          order.garment,
          style: GoogleFonts.inter(
            color: AppColors.black.withValues(alpha: 0.55),
            fontSize: sizes.labelFontSize - 1,
          ),
        ),
      ],
    );
  }

  Widget _buildCompactTrailing(BuildContext context) {
    return Text(
      _formatTime(context),
      style: GoogleFonts.inter(
        color: AppColors.primaryDark,
        fontSize: sizes.labelFontSize - 1,
        fontWeight: FontWeight.w600,
      ),
    );
  }

  Widget _buildFullBody() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                order.customerName,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: GoogleFonts.inter(
                  color: AppColors.black,
                  fontSize: sizes.labelFontSize + 2,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            _StatusBadge(status: order.status, sizes: sizes),
          ],
        ),
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 6),
          child: Container(
            height: 1,
            width: 28,
            color: AppColors.primary.withValues(alpha: 0.4),
          ),
        ),
        Text(
          '${order.garment} · ${order.itemCount} item${order.itemCount > 1 ? 's' : ''} · ${order.id}',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: GoogleFonts.inter(
            color: AppColors.black.withValues(alpha: 0.55),
            fontSize: sizes.labelFontSize - 1,
          ),
        ),
        SizedBox(height: sizes.cardSpacing * 0.6),
        Row(
          children: [
            Icon(
              Icons.event_rounded,
              size: sizes.labelFontSize + 1,
              color: _isOverdue ? Colors.redAccent : AppColors.black.withValues(alpha: 0.4),
            ),
            const SizedBox(width: 4),
            Text(
              _formatDueDate(),
              style: GoogleFonts.inter(
                fontSize: sizes.labelFontSize - 2,
                fontWeight: FontWeight.w600,
                color: _isOverdue ? Colors.redAccent : AppColors.black.withValues(alpha: 0.55),
              ),
            ),
            const Spacer(),
            Text(
              '₹${order.amount.toStringAsFixed(0)}',
              style: GoogleFonts.inter(
                fontSize: sizes.labelFontSize + 1,
                fontWeight: FontWeight.w800,
                color: AppColors.primaryDark,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _StatusBadge extends StatelessWidget {
  final OrderStatus status;
  final AppSizes sizes;

  const _StatusBadge({required this.status, required this.sizes});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: status.color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        status.label,
        style: GoogleFonts.inter(
          fontSize: sizes.labelFontSize - 4,
          fontWeight: FontWeight.w700,
          color: status.color,
        ),
      ),
    );
  }
}