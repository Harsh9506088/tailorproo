import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../Constants/AppSizeClass.dart';
import '../../Core/Theme/tokens.dart';
import '../../Core/UI/tp_widgets.dart';
import '../../l10n/app_localizations.dart';
import '../Order/order_status.dart';
import 'Customerdetailsharead.dart';

/// All of one customer's orders, with the stage named across the top to
/// narrow them down. Reached from "View All" on the customer's page.
class CustomerOrdersScreen extends StatefulWidget {
  final Customer customer;
  final List<CustomerOrder> orders;

  const CustomerOrdersScreen({super.key, required this.customer, required this.orders});

  @override
  State<CustomerOrdersScreen> createState() => _CustomerOrdersScreenState();
}

class _CustomerOrdersScreenState extends State<CustomerOrdersScreen> {
  static const _options = ['All', 'PENDING', 'IN_PROGRESS', 'READY', 'DELIVERED'];
  String _filter = 'All';

  @override
  Widget build(BuildContext context) {
    final sizes = AppSizes.of(context);
    final l10n = AppLocalizations.of(context)!;
    final filtered = _filter == 'All' ? widget.orders : widget.orders.where((o) => o.status == _filter).toList();

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark,
      child: Scaffold(
        body: Column(
          children: [
            SubHeader(
              sizes: sizes,
              title: l10n.customerOrdersTitle(widget.customer.name),
              count: widget.orders.length,
            ),
            SizedBox(
              height: 48,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: TpSpace.s),
                children: [
                  for (final option in _options)
                    _TextTab(
                      label: option == 'All' ? l10n.allFilter : OrderStatusWords.label(context, option),
                      selected: option == _filter,
                      onTap: () {
                        HapticFeedback.selectionClick();
                        setState(() => _filter = option);
                      },
                    ),
                ],
              ),
            ),
            const Divider(height: 1),
            Expanded(
              child: filtered.isEmpty
                  ? EmptyNote(icon: Icons.receipt_long_outlined, title: l10n.noOrdersInStatus)
                  : ListView.separated(
                      padding: const EdgeInsets.only(top: TpSpace.xs, bottom: TpSpace.xxl),
                      itemCount: filtered.length,
                      separatorBuilder: (_, _) => const Divider(indent: 76),
                      itemBuilder: (context, index) => CustomerOrderRow(order: filtered[index], sizes: sizes),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TextTab extends StatelessWidget {
  const _TextTab({required this.label, required this.selected, required this.onTap});

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: TpSpace.s),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          border: Border(
            bottom: BorderSide(color: selected ? TpColors.brand : Colors.transparent, width: 2.5),
          ),
        ),
        child: Text(
          label,
          style: TpText.label(color: selected ? TpColors.ink : TpColors.inkMuted)
              .copyWith(fontWeight: selected ? FontWeight.w700 : FontWeight.w500),
        ),
      ),
    );
  }
}
