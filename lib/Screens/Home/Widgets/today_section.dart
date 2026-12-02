import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:tailorproo/Core/Theme/AppFonts.dart';

import '../../../AppColors.dart';
import '../../../Core/whatsapp.dart';
import '../../../l10n/app_localizations.dart';
import '../../Order/NewOrder/garment_words.dart';
import '../../Order/Widget/next_step_button.dart';
import '../../Order/order_status.dart';
import '../../OrderDetailScreen.dart';
import '../Data/Models/HomeModel.dart';

String _rupees(num v) => NumberFormat.decimalPattern('en_IN').format(v.round());

/// The top of Home: one big New Order button, then what's due today and
/// the money still to collect.
class TodayTiles extends StatelessWidget {
  const TodayTiles({super.key, required this.today, required this.loading, required this.onNewOrder});

  final TodayWork today;
  final bool loading;
  final VoidCallback onNewOrder;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Column(
      children: [
        SizedBox(
          width: double.infinity,
          height: 68,
          child: FilledButton.icon(
            onPressed: onNewOrder,
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.primary,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
              elevation: 2,
            ),
            icon: const Icon(Icons.add_rounded, size: 32),
            label: Text(l10n.actionNewOrder,
                style: AppFonts.style(fontSize: 22, fontWeight: FontWeight.w800, color: AppColors.white)),
          ),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _Tile(
                icon: Icons.event_available_rounded,
                tint: AppColors.primary,
                label: l10n.homeDueToday,
                value: loading ? null : '${today.dueTodayCount}',
                badge: today.overdueCount > 0 ? l10n.homeLate('${today.overdueCount}') : null,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _Tile(
                icon: Icons.currency_rupee_rounded,
                tint: AppColors.secondaryDark,
                label: l10n.homeToCollect,
                value: loading ? null : '₹${_rupees(today.moneyPending)}',
                caption: today.readyCount > 0 ? l10n.homeReadyCount('${today.readyCount}') : null,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _Tile extends StatelessWidget {
  const _Tile({
    required this.icon,
    required this.tint,
    required this.label,
    required this.value,
    this.badge,
    this.caption,
  });

  final IconData icon;
  final Color tint;
  final String label;
  final String? value; // null while loading
  final String? badge;
  final String? caption;

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(minHeight: 128),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.black.withValues(alpha: 0.08)),
        boxShadow: const [BoxShadow(color: AppColors.shadow, blurRadius: 10, offset: Offset(0, 3))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: tint, size: 24),
              const SizedBox(width: 6),
              Expanded(
                child: Text(label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppFonts.style(fontSize: 16, fontWeight: FontWeight.w600, color: AppColors.black.withValues(alpha: 0.7))),
              ),
            ],
          ),
          const SizedBox(height: 8),
          value == null
              ? Container(
                  height: 34,
                  width: 70,
                  decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(8)),
                )
              : FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(value!, style: AppFonts.style(fontSize: 32, fontWeight: FontWeight.w800, height: 1.1)),
                ),
          if (badge != null) ...[
            const SizedBox(height: 6),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
              decoration: BoxDecoration(color: Colors.red.shade50, borderRadius: BorderRadius.circular(20)),
              child: Text(badge!, style: AppFonts.style(fontSize: 14, fontWeight: FontWeight.w700, color: Colors.red.shade700)),
            ),
          ],
          if (caption != null) ...[
            const SizedBox(height: 6),
            Text(caption!, style: AppFonts.style(fontSize: 14, color: Colors.green.shade800, fontWeight: FontWeight.w600)),
          ],
        ],
      ),
    );
  }
}

/// The orders to hand over today (late ones first), each a big card with
/// its one-tap next step.
class TodayList extends StatelessWidget {
  const TodayList({super.key, required this.orders, required this.onChanged});

  final List<TodayOrder> orders;
  final VoidCallback onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    if (orders.isEmpty) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 28, horizontal: 16),
        decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(20)),
        child: Column(
          children: [
            const Text('☕', style: TextStyle(fontSize: 40)),
            const SizedBox(height: 8),
            Text(l10n.homeNothingDue,
                textAlign: TextAlign.center,
                style: AppFonts.style(fontSize: 18, fontWeight: FontWeight.w600, color: AppColors.black.withValues(alpha: 0.6))),
          ],
        ),
      );
    }
    return Column(
      children: [
        for (final order in orders)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: _TodayCard(order: order, onChanged: onChanged),
          ),
      ],
    );
  }
}

class _TodayCard extends StatelessWidget {
  const _TodayCard({required this.order, required this.onChanged});

  final TodayOrder order;
  final VoidCallback onChanged;

  int get _daysLate {
    final due = order.deliveryDate;
    if (due == null) return 0;
    final today = DateUtils.dateOnly(DateTime.now());
    return today.difference(DateUtils.dateOnly(due)).inDays;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final statusColor = OrderStatusWords.color(order.status);
    final garments = order.garments
        .map((g) => '${GarmentWords.picture(g.name)} ${GarmentWords.garment(context, g.name)} ×${g.quantity}')
        .join('   ');
    final late = order.overdue && _daysLate > 0;

    return Material(
      color: AppColors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(color: late ? Colors.red.shade300 : AppColors.black.withValues(alpha: 0.08), width: late ? 1.5 : 1),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: () async {
          await Navigator.of(context).push(MaterialPageRoute(builder: (_) => OrderDetailScreen(orderId: order.id)));
          onChanged();
        },
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  CircleAvatar(
                    radius: 22,
                    backgroundColor: AppColors.primary.withValues(alpha: 0.12),
                    child: Text(order.customerName.trim().isEmpty ? '?' : order.customerName.trim()[0].toUpperCase(),
                        style: AppFonts.style(fontSize: 20, fontWeight: FontWeight.w700, color: AppColors.primaryDark)),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Flexible(
                              child: Text(order.customerName,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: AppFonts.style(fontSize: 19, fontWeight: FontWeight.w700, height: 1.2)),
                            ),
                            if (order.urgent) ...[
                              const SizedBox(width: 6),
                              Icon(Icons.bolt_rounded, color: Colors.red.shade600, size: 22),
                            ],
                          ],
                        ),
                        Text(
                          late ? l10n.lateByDays('$_daysLate') : l10n.dueToday,
                          style: AppFonts.style(
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                            color: late ? Colors.red.shade700 : AppColors.black.withValues(alpha: 0.6),
                            height: 1.2,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(color: statusColor.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(20)),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(OrderStatusWords.icon(order.status), size: 16, color: statusColor),
                        const SizedBox(width: 4),
                        Text(OrderStatusWords.label(context, order.status),
                            style: AppFonts.style(fontSize: 14, fontWeight: FontWeight.w700, color: statusColor)),
                      ],
                    ),
                  ),
                ],
              ),
              if (garments.isNotEmpty) ...[
                const SizedBox(height: 10),
                Text(garments, style: AppFonts.style(fontSize: 17)),
              ],
              if (order.balanceAmount > 0) ...[
                const SizedBox(height: 6),
                Text(l10n.owedAmount(_rupees(order.balanceAmount)),
                    style: AppFonts.style(fontSize: 17, fontWeight: FontWeight.w700, color: AppColors.secondaryDark)),
              ],
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: NextStepButton(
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
                  ),
                  if (order.customerMobile.isNotEmpty) ...[
                    const SizedBox(width: 10),
                    SizedBox(
                      width: 56,
                      height: 56,
                      child: IconButton.outlined(
                        tooltip: l10n.callAction,
                        onPressed: () => callNumber(order.customerMobile),
                        style: IconButton.styleFrom(
                          side: const BorderSide(color: AppColors.primary, width: 1.5),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                        ),
                        icon: const Icon(Icons.call_rounded, color: AppColors.primary, size: 26),
                      ),
                    ),
                  ],
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
