import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../Core/Theme/tokens.dart';
import '../../../Core/UI/garment_glyph.dart';
import '../../../Core/UI/tp_widgets.dart';
import '../../../l10n/app_localizations.dart';
import '../../Order/NewOrder/garment_words.dart';
import '../../Order/Widget/next_step_button.dart';
import '../../OrderDetailScreen.dart';
import '../Data/Models/HomeModel.dart';

String _rupees(num v) => NumberFormat.decimalPattern('en_IN').format(v.round());

/// The top of Today: the date, then the day's work said in two plain lines.
/// Late work is named in red; money still to collect is the one brass figure.
class TodaySummary extends StatelessWidget {
  const TodaySummary({super.key, required this.today, required this.loading, this.trailing});

  final TodayWork today;
  final bool loading;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final date = DateFormat.MMMMEEEEd(Localizations.localeOf(context).toLanguageTag()).format(DateTime.now());
    final due = today.dueTodayCount + today.overdueCount;

    return Padding(
      padding: const EdgeInsets.fromLTRB(TpSpace.gutter, 0, TpSpace.gutter, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(date, style: TpText.label()),
                    const SizedBox(height: TpSpace.xxs),
                    Text(l10n.homeTodayTitle, style: TpText.display()),
                  ],
                ),
              ),
              ?trailing,
            ],
          ),
          const SizedBox(height: TpSpace.m),
          if (loading) ...const [
            _Bar(width: 220),
            SizedBox(height: TpSpace.xs),
            _Bar(width: 170),
          ] else ...[
            Text.rich(
              TextSpan(
                style: TpText.heading(),
                children: [
                  TextSpan(text: due == 0 ? l10n.homeNothingDue : l10n.homeDueLine('$due')),
                  if (today.overdueCount > 0) ...[
                    const TextSpan(text: '  ·  '),
                    TextSpan(text: l10n.homeLateWord('${today.overdueCount}'), style: TpText.heading(color: TpColors.late)),
                  ],
                ],
              ),
            ),
            const SizedBox(height: TpSpace.xxs),
            Text.rich(
              TextSpan(
                style: TpText.body(color: TpColors.inkMuted),
                children: [
                  TextSpan(text: '₹${_rupees(today.moneyPending)}', style: TpText.figure(size: 17, color: TpColors.brass)),
                  TextSpan(text: ' ${l10n.homeToCollect}'),
                  if (today.readyCount > 0) TextSpan(text: '  ·  ${l10n.homeReadyCount('${today.readyCount}')}'),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _Bar extends StatelessWidget {
  const _Bar({required this.width});
  final double width;

  @override
  Widget build(BuildContext context) => Container(
        width: width,
        height: 18,
        decoration: BoxDecoration(color: TpColors.sunk, borderRadius: BorderRadius.circular(6)),
      );
}

/// Today's orders, late ones first, as a ruled list. Each row: the token,
/// who it's for, what's being stitched, where it stands, and its next step.
class TodayList extends StatelessWidget {
  const TodayList({super.key, required this.orders, required this.onChanged, this.showDate = false});

  final List<TodayOrder> orders;
  final VoidCallback onChanged;

  /// Upcoming rows say which day they're due instead of "late".
  final bool showDate;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        for (var i = 0; i < orders.length; i++) ...[
          if (i > 0) const Divider(indent: TpSpace.gutter + 44 + TpSpace.s, endIndent: TpSpace.gutter),
          _TodayRow(order: orders[i], onChanged: onChanged, showDate: showDate),
        ],
      ],
    );
  }
}

/// Grey rows while the day loads, shaped like the real ones.
class TodayListSkeleton extends StatelessWidget {
  const TodayListSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        for (var i = 0; i < 3; i++)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: TpSpace.gutter, vertical: TpSpace.m),
            child: Row(
              children: [
                Container(width: 44, height: 44, decoration: const BoxDecoration(color: TpColors.sunk, shape: BoxShape.circle)),
                const SizedBox(width: TpSpace.s),
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [_Bar(width: 140), SizedBox(height: TpSpace.xs), _Bar(width: 200)],
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

class _TodayRow extends StatelessWidget {
  const _TodayRow({required this.order, required this.onChanged, required this.showDate});

  final TodayOrder order;
  final VoidCallback onChanged;
  final bool showDate;

  int get _daysLate {
    final due = order.deliveryDate;
    if (due == null) return 0;
    return DateUtils.dateOnly(DateTime.now()).difference(DateUtils.dateOnly(due)).inDays;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final late = order.overdue && _daysLate > 0;

    return InkWell(
      onTap: () async {
        await Navigator.of(context).push(MaterialPageRoute(builder: (_) => OrderDetailScreen(orderId: order.id)));
        onChanged();
      },
      child: Padding(
        padding: const EdgeInsets.fromLTRB(TpSpace.gutter, 14, TpSpace.gutter, 14),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            OrderToken(order.id),
            const SizedBox(width: TpSpace.s),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(order.customerName,
                            maxLines: 1, overflow: TextOverflow.ellipsis, style: TpText.bodyStrong()),
                      ),
                      if (order.urgent)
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
                      StatusLabel(order.status, late: late),
                      if (late)
                        Text(l10n.lateByDays('$_daysLate'), style: TpText.label(color: TpColors.late)),
                      if (showDate && order.deliveryDate != null)
                        Text(
                          DateFormat.MMMEd(Localizations.localeOf(context).toLanguageTag()).format(order.deliveryDate!),
                          style: TpText.label(color: TpColors.ink),
                        ),
                      for (final g in order.garments)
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
                  if (order.balanceAmount > 0) ...[
                    const SizedBox(height: 2),
                    Text(l10n.owedAmount(_rupees(order.balanceAmount)),
                        style: TpText.figure(size: 15, weight: FontWeight.w600, color: TpColors.brass)),
                  ],
                  const SizedBox(height: TpSpace.xs),
                  NextStepButton(
                    compact: true,
                    order: OrderStep(
                      id: order.id,
                      number: order.orderNumber,
                      status: order.status,
                      balance: order.balanceAmount.toDouble(),
                      customerName: order.customerName,
                      customerMobile: order.customerMobile,
                    ),
                    onChanged: onChanged,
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
