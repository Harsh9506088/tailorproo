import 'package:flutter/material.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import 'package:tailorproo/Core/Theme/AppFonts.dart';

import '../../../AppColors.dart';
import '../../../Constants/AppSizeClass.dart';
import '../../../l10n/app_localizations.dart';

/// Shared order tile (Home + Order list).
/// onEdit / onDelete dono null ho to 3-dot menu hide hota hai.
class OrderListTile extends StatelessWidget {
  final String customerName;
  final String? customerImage;
  final String orderNumber;
  final String garmentSummary;
  final String statusLabel;
  final Color statusColor;
  final String totalAmount;
  final String dueDateLabel;
  final AppSizes sizes;
  final bool isQuickOrder;
  final double? balanceAmount; // null = balance column hide
  final VoidCallback? onTap;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;
  final bool isBusy;

  /// Shown under the details, e.g. the order's one-tap next step.
  final Widget? action;

  const OrderListTile({
    super.key,
    required this.customerName,
    this.customerImage,
    this.isQuickOrder = false,
    this.balanceAmount,
    required this.orderNumber,
    required this.garmentSummary,
    required this.statusLabel,
    required this.statusColor,
    required this.totalAmount,
    required this.dueDateLabel,
    required this.sizes,
    this.action,
    this.onTap,
    this.onEdit,
    this.onDelete,
    this.isBusy = false,
  });

  static const _green = Color(0xFF2E7D6B);

  bool get _showMenu => onEdit != null || onDelete != null;

  String _fmt(double v) =>
      v == v.roundToDouble() ? v.toStringAsFixed(0) : v.toStringAsFixed(2);

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final hasImage = customerImage != null && customerImage!.isNotEmpty;

    return Material(
      color: AppColors.white,
      borderRadius: BorderRadius.circular(20),
      elevation: 0,
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: isBusy ? null : onTap,
        splashColor: AppColors.primary.withValues(alpha: 0.12),
        highlightColor: AppColors.primary.withValues(alpha: 0.06),
        child: Ink(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: AppColors.black.withValues(alpha: 0.06)),
            boxShadow: [
              BoxShadow(
                color: AppColors.black.withValues(alpha: 0.05),
                blurRadius: 14,
                offset: const Offset(0, 5),
              ),
            ],
          ),
          padding: const EdgeInsets.fromLTRB(14, 14, 8, 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ───────── Header ─────────
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  CircleAvatar(
                    radius: sizes.iconSize * 0.48,
                    backgroundColor: AppColors.primary.withValues(alpha: 0.14),
                    backgroundImage: hasImage
                        ? NetworkImage(customerImage!)
                        : null,
                    child: hasImage
                        ? null
                        : Text(
                            customerName.isNotEmpty
                                ? customerName[0].toUpperCase()
                                : '?',
                            style: AppFonts.style(
                              color: AppColors.primaryDark,
                              fontSize: sizes.labelFontSize + 2,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          customerName,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppFonts.style(
                            color: AppColors.black,
                            fontSize: sizes.labelFontSize + 2,
                            fontWeight: FontWeight.w700,
                            height: 1.2,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Row(
                          children: [
                            Flexible(
                              child: Text(
                                orderNumber,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: AppFonts.style(
                                  color: AppColors.black.withValues(
                                    alpha: 0.45,
                                  ),
                                  fontSize: sizes.labelFontSize - 2,
                                  fontWeight: FontWeight.w500,
                                  letterSpacing: 0.2,
                                ),
                              ),
                            ),
                            if (isQuickOrder) ...[
                              const SizedBox(width: 4),
                              const Icon(
                                Icons.bolt_rounded,
                                size: 15,
                                color: _green,
                              ),
                            ],
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  _StatusPill(
                    label: statusLabel,
                    color: statusColor,
                    sizes: sizes,
                  ),
                  if (isBusy)
                    const Padding(
                      padding: EdgeInsets.all(10),
                      child: SizedBox(
                        width: 18,
                        height: 18,
                        child: SpinKitWave(color: AppColors.primary, size: 18),
                      ),
                    )
                  else if (_showMenu)
                    _buildMenu()
                  else
                    const SizedBox(width: 6),
                ],
              ),

              // ───────── Summary ─────────
              if (garmentSummary.isNotEmpty) ...[
                const SizedBox(height: 10),
                Padding(
                  padding: const EdgeInsets.only(right: 6),
                  child: Row(
                    children: [
                      Icon(
                        isQuickOrder
                            ? Icons.photo_camera_outlined
                            : Icons.checkroom_outlined,
                        size: sizes.labelFontSize + 2,
                        color: AppColors.black.withValues(alpha: 0.35),
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          garmentSummary,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppFonts.style(
                            color: AppColors.black.withValues(alpha: 0.6),
                            fontSize: sizes.labelFontSize - 1,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],

              const SizedBox(height: 12),

              // ───────── Info strip ─────────
              Container(
                margin: const EdgeInsets.only(right: 6),
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 10,
                ),
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.05),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: AppColors.primary.withValues(alpha: 0.10),
                  ),
                ),
                child: Row(
                  children: [
                    Expanded(
                      flex: 5,
                      child: _InfoCell(
                        label: l10n.deliveryLabel,
                        sizes: sizes,
                        child: Row(
                          children: [
                            Icon(
                              Icons.event_rounded,
                              size: sizes.labelFontSize + 1,
                              color: AppColors.primaryDark,
                            ),
                            const SizedBox(width: 4),
                            Flexible(
                              child: Text(
                                dueDateLabel,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: _valueStyle(AppColors.black),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    _divider(),
                    Expanded(
                      flex: 4,
                      child: _InfoCell(
                        label: l10n.totalAmountAmountLabel,
                        sizes: sizes,
                        child: Text(
                          '₹$totalAmount',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: _valueStyle(AppColors.black),
                        ),
                      ),
                    ),
                    if (balanceAmount != null) ...[
                      _divider(),
                      Expanded(
                        flex: 4,
                        child: _InfoCell(
                          label: l10n.balanceDueLabel2,
                          sizes: sizes,
                          child: balanceAmount! > 0
                              ? Text(
                                  '₹${_fmt(balanceAmount!)}',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: _valueStyle(Colors.orange.shade800),
                                )
                              : Row(
                                  children: [
                                    const Icon(
                                      Icons.check_circle_rounded,
                                      size: 14,
                                      color: _green,
                                    ),
                                    const SizedBox(width: 4),
                                    Flexible(
                                      child: Text(
                                        l10n.fullyPaid,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: _valueStyle(_green),
                                      ),
                                    ),
                                  ],
                                ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              if (action != null) ...[
                const SizedBox(height: 12),
                SizedBox(width: double.infinity, child: action!),
              ],
            ],
          ),
        ),
      ),
    );
  }

  TextStyle _valueStyle(Color color) => AppFonts.style(
    color: color,
    fontSize: sizes.labelFontSize + 1,
    fontWeight: FontWeight.w800,
  );

  Widget _divider() => Container(
    width: 1,
    height: 28,
    margin: const EdgeInsets.symmetric(horizontal: 10),
    color: AppColors.black.withValues(alpha: 0.08),
  );

  Widget _buildMenu() {
    return PopupMenuButton<String>(
      icon: Icon(
        Icons.more_vert_rounded,
        color: AppColors.black.withValues(alpha: 0.4),
        size: sizes.iconSize * 0.45,
      ),
      padding: EdgeInsets.zero,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      onSelected: (value) {
        if (value == 'edit') onEdit?.call();
        if (value == 'delete') onDelete?.call();
      },
      itemBuilder: (context) => [
        if (onEdit != null)
          PopupMenuItem(
            value: 'edit',
            child: Row(
              children: [
                Icon(
                  Icons.edit_outlined,
                  size: sizes.iconSize * 0.4,
                  color: AppColors.primaryDark,
                ),
                const SizedBox(width: 10),
                Text(
                  AppLocalizations.of(context)!.editLabel,
                  style: AppFonts.style(
                    color: AppColors.black,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        if (onDelete != null)
          PopupMenuItem(
            value: 'delete',
            child: Row(
              children: [
                Icon(
                  Icons.delete_outline_rounded,
                  size: sizes.iconSize * 0.4,
                  color: Colors.red.shade600,
                ),
                const SizedBox(width: 10),
                Text(
                  AppLocalizations.of(context)!.delete,
                  style: AppFonts.style(
                    color: Colors.red.shade600,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

// Label (chhota, grey) + value (bold) ka ek column.
class _InfoCell extends StatelessWidget {
  final String label;
  final Widget child;
  final AppSizes sizes;

  const _InfoCell({
    required this.label,
    required this.child,
    required this.sizes,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: AppFonts.style(
            color: AppColors.black.withValues(alpha: 0.45),
            fontSize: sizes.captionFontSize,
            fontWeight: FontWeight.w600,
            letterSpacing: 0.2,
          ),
        ),
        const SizedBox(height: 4),
        child,
      ],
    );
  }
}

class _StatusPill extends StatelessWidget {
  final String label;
  final Color color;
  final AppSizes sizes;

  const _StatusPill({
    required this.label,
    required this.color,
    required this.sizes,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 6,
            height: 6,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
          const SizedBox(width: 5),
          Text(
            label,
            style: AppFonts.style(
              color: color,
              fontSize: sizes.labelFontSize - 2,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}
