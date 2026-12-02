import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';

import '../../../Core/Theme/tokens.dart';
import '../../../Core/UI/tp_widgets.dart';
import '../../../l10n/app_localizations.dart';
import '../Data/Models/OrderModel.dart';

String _rupees(String v) => NumberFormat.decimalPattern('en_IN').format((double.tryParse(v) ?? 0).round());

/// The top of an order: a solid green pass, like a ticket in a wallet.
/// Who it's for and the token first, then where it stands and when it's
/// due, and the money across the bottom with what's owed in brass.
class OrderPass extends StatelessWidget {
  const OrderPass({super.key, required this.order, required this.onBack, required this.onEdit});

  final OrderDetailModel order;
  final VoidCallback onBack;
  final VoidCallback onEdit;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final locale = Localizations.localeOf(context).toLanguageTag();
    final due = DateTime.tryParse(order.deliveryDate)?.toLocal();
    final open = const {'PENDING', 'CONFIRMED', 'IN_PROGRESS'}.contains(order.status.toUpperCase());
    final late = open && due != null && DateUtils.dateOnly(due).isBefore(DateUtils.dateOnly(DateTime.now()));
    final owed = (double.tryParse(order.balanceAmount) ?? 0) > 0;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Container(
        color: TpColors.brandDeep,
        padding: EdgeInsets.fromLTRB(TpSpace.xs, MediaQuery.paddingOf(context).top + TpSpace.xs, TpSpace.xs, TpSpace.l),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                IconButton(
                  tooltip: MaterialLocalizations.of(context).backButtonTooltip,
                  onPressed: onBack,
                  color: TpColors.onBrand,
                  icon: const Icon(Icons.arrow_back_rounded),
                ),
                const Spacer(),
                IconButton(
                  tooltip: l10n.editLabel,
                  onPressed: onEdit,
                  color: TpColors.onBrand,
                  icon: const Icon(Icons.edit_outlined),
                ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: TpSpace.s),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: TpSpace.xs),
                  Row(
                    children: [
                      OrderToken(order.id, size: 56, onDark: true),
                      const SizedBox(width: TpSpace.m),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              order.customer?.name ?? '',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TpText.title(color: TpColors.onBrand),
                            ),
                            Text(order.orderNumber, style: TpText.caption(color: TpColors.onBrandMuted)),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: TpSpace.m),
                  Wrap(
                    spacing: TpSpace.m,
                    runSpacing: TpSpace.xs,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      StatusLabel(order.status, onDark: true),
                      if (due != null)
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.event_outlined, size: 18, color: late ? TpColors.brassBright : TpColors.onBrandMuted),
                            const SizedBox(width: 4),
                            Text(
                              DateFormat.MMMEd(locale).format(due),
                              style: TpText.label(color: late ? TpColors.brassBright : TpColors.onBrand),
                            ),
                          ],
                        ),
                      if (order.priority.toUpperCase() == 'URGENT')
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(Icons.bolt_rounded, size: 18, color: TpColors.brassBright),
                            const SizedBox(width: 2),
                            Text(l10n.priorityUrgent, style: TpText.label(color: TpColors.brassBright)),
                          ],
                        ),
                    ],
                  ),
                  const SizedBox(height: TpSpace.l),
                  const Divider(color: Color(0x33FFFFFF)),
                  const SizedBox(height: TpSpace.s),
                  Row(
                    children: [
                      _PassFigure(label: l10n.wizTotal, value: '₹${_rupees(order.totalAmount)}'),
                      _PassFigure(label: l10n.advancePaidLabel, value: '₹${_rupees(order.advanceAmount)}'),
                      _PassFigure(
                        label: l10n.balanceLabel,
                        value: '₹${_rupees(order.balanceAmount)}',
                        highlight: owed,
                      ),
                    ],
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

class _PassFigure extends StatelessWidget {
  const _PassFigure({required this.label, required this.value, this.highlight = false});

  final String label;
  final String value;
  final bool highlight;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, maxLines: 1, overflow: TextOverflow.ellipsis, style: TpText.caption(color: TpColors.onBrandMuted)),
          const SizedBox(height: 2),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              value,
              style: TpText.figure(size: 22, color: highlight ? TpColors.brassBright : TpColors.onBrand),
            ),
          ),
        ],
      ),
    );
  }
}

/// A labelled fact as one row: the label at the left, the value at the
/// right, for an order's dates, number and the like.
class FactRow extends StatelessWidget {
  const FactRow({super.key, required this.label, required this.value, this.valueColor});

  final String label;
  final String value;
  final Color? valueColor;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: TpSpace.gutter, vertical: 13),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: TpText.body(color: TpColors.inkMuted)),
          const SizedBox(width: TpSpace.m),
          Expanded(
            child: Text(value, textAlign: TextAlign.end, style: TpText.bodyStrong(color: valueColor ?? TpColors.ink)),
          ),
        ],
      ),
    );
  }
}

/// Rows grouped on one white sheet with hairlines between them: the one
/// place a container earns its keep, holding facts that belong together.
class GroupedRows extends StatelessWidget {
  const GroupedRows({super.key, required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: TpSpace.m),
      decoration: BoxDecoration(
        color: TpColors.surface,
        borderRadius: const BorderRadius.all(Radius.circular(16)),
        border: Border.all(color: TpColors.line),
      ),
      child: Column(
        children: [
          for (var i = 0; i < children.length; i++) ...[
            if (i > 0) const Divider(indent: TpSpace.gutter),
            children[i],
          ],
        ],
      ),
    );
  }
}
