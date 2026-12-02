import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../Constants/AppSizeClass.dart';
import '../../../Core/Theme/tokens.dart';
import '../../../Core/UI/garment_glyph.dart';
import '../../../Core/UI/tp_widgets.dart';
import '../../../l10n/app_localizations.dart';
import '../NewOrder/garment_words.dart';

/// Short date for rows, e.g. "9 Dec", in the app's language.
String shortDate(DateTime d, [String? locale]) => DateFormat.MMMd(locale).format(d);

/// One order as a row of the Orders list: token, who, where it stands, when
/// it's due, what's being stitched, the money, and its next step.
class OrderSummaryTile extends StatelessWidget {
  final int orderId;
  final String customerName;
  final String? customerImage;
  final String orderNumber;
  final String status;
  final String priority;
  final String totalAmount;
  final DateTime? deliveryDate;
  final List<({String name, int quantity})> garments;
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
    required this.orderId,
    required this.customerName,
    this.customerImage,
    required this.orderNumber,
    required this.status,
    this.priority = 'NORMAL',
    required this.totalAmount,
    this.deliveryDate,
    this.garments = const [],
    this.balanceAmount = 0,
    this.isQuickOrder = false,
    required this.sizes,
    this.onTap,
    this.onEdit,
    this.onDelete,
    this.isBusy = false,
    this.action,
  });

  bool get _open => const {'PENDING', 'CONFIRMED', 'IN_PROGRESS'}.contains(status.toUpperCase());

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final locale = Localizations.localeOf(context).toLanguageTag();
    final money = NumberFormat.decimalPattern('en_IN');
    final today = DateUtils.dateOnly(DateTime.now());
    final late = _open && deliveryDate != null && DateUtils.dateOnly(deliveryDate!).isBefore(today);
    final total = double.tryParse(totalAmount) ?? 0;

    return AnimatedOpacity(
      duration: const Duration(milliseconds: 150),
      opacity: isBusy ? 0.4 : 1,
      child: InkWell(
        onTap: isBusy ? null : onTap,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(TpSpace.gutter, 14, TpSpace.xxs, 14),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              OrderToken(orderId),
              const SizedBox(width: TpSpace.s),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Text(customerName, maxLines: 1, overflow: TextOverflow.ellipsis, style: TpText.bodyStrong()),
                        ),
                        if (priority.toUpperCase() == 'URGENT')
                          const Padding(
                            padding: EdgeInsets.only(left: TpSpace.xxs),
                            child: Icon(Icons.bolt_rounded, size: 20, color: TpColors.late),
                          ),
                      ],
                    ),
                    const SizedBox(height: 2),
                    Wrap(
                      spacing: TpSpace.s,
                      runSpacing: TpSpace.xxs,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        StatusLabel(status, late: late),
                        if (deliveryDate != null)
                          Text(
                            shortDate(deliveryDate!, locale),
                            style: TpText.label(color: late ? TpColors.late : TpColors.ink),
                          ),
                        if (isQuickOrder && garments.isEmpty)
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(Icons.photo_camera_outlined, size: 17, color: TpColors.inkMuted),
                              const SizedBox(width: 3),
                              Text(l10n.quickOrderTitle, style: TpText.caption()),
                            ],
                          ),
                        for (final g in garments)
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              GarmentGlyph(g.name, size: 18, color: TpColors.inkMuted),
                              const SizedBox(width: 3),
                              Text('${GarmentWords.garment(context, g.name)} ×${g.quantity}', style: TpText.caption()),
                            ],
                          ),
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text.rich(
                      TextSpan(
                        style: TpText.caption(),
                        children: [
                          TextSpan(text: '₹${money.format(total.round())}', style: TpText.figure(size: 15, weight: FontWeight.w600)),
                          if (balanceAmount > 0) ...[
                            const TextSpan(text: '  ·  '),
                            TextSpan(
                              text: l10n.owedAmount(money.format(balanceAmount.round())),
                              style: TpText.figure(size: 15, weight: FontWeight.w600, color: TpColors.brass),
                            ),
                          ] else if (total > 0) ...[
                            const TextSpan(text: '  ·  '),
                            TextSpan(text: l10n.fullyPaid, style: TpText.caption(color: TpColors.statusReady)),
                          ],
                        ],
                      ),
                    ),
                    if (action != null) ...[const SizedBox(height: TpSpace.xs), action!],
                  ],
                ),
              ),
              if (onEdit != null || onDelete != null)
                PopupMenuButton<String>(
                  icon: const Icon(Icons.more_vert_rounded, color: TpColors.inkFaint),
                  enabled: !isBusy,
                  onSelected: (value) {
                    if (value == 'edit') onEdit?.call();
                    if (value == 'delete') onDelete?.call();
                  },
                  itemBuilder: (context) => [
                    if (onEdit != null)
                      PopupMenuItem(
                        value: 'edit',
                        child: ListTile(
                          contentPadding: EdgeInsets.zero,
                          leading: const Icon(Icons.edit_outlined),
                          title: Text(l10n.editLabel),
                        ),
                      ),
                    if (onDelete != null)
                      PopupMenuItem(
                        value: 'delete',
                        child: ListTile(
                          contentPadding: EdgeInsets.zero,
                          leading: const Icon(Icons.delete_outline_rounded, color: TpColors.late),
                          title: Text(l10n.delete, style: TpText.bodyStrong(color: TpColors.late)),
                        ),
                      ),
                  ],
                ),
            ],
          ),
        ),
      ),
    );
  }
}
