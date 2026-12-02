import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:tailorproo/Core/Theme/AppFonts.dart';

import '../../AppColors.dart';
import '../../Constants/AppSizeClass.dart';
import '../../l10n/app_localizations.dart';
import '../Customer/Screens/CustomerListScreen.dart';
import '../OrderDetailScreen.dart';
import 'Customerdetailsharead.dart';

// ---------------------------------------------------------------------------
// CustomerOrdersScreen — full list of a customer's orders, with a quick
// status filter row. Reached via "View All" on the detail screen.
//
// NOTE: the filter chip values ('All', 'Pending', 'Ready', 'Delivered')
// are intentionally kept in English — they are compared directly against
// CustomerOrder.status, which is also kept English-only for that same
// reason (see Customerdetailsharead.dart). Localizing the display text
// here without a separate matching key would break the filter logic.
// ---------------------------------------------------------------------------
class CustomerOrdersScreen extends StatefulWidget {
  final Customer customer;
  final List<CustomerOrder> orders;

  const CustomerOrdersScreen({
    super.key,
    required this.customer,
    required this.orders,
  });

  @override
  State<CustomerOrdersScreen> createState() => _CustomerOrdersScreenState();
}

class _CustomerOrdersScreenState extends State<CustomerOrdersScreen> {
  String _filter = 'All';
  bool _changed = false;

  @override
  Widget build(BuildContext context) {
    final sizes = AppSizes.of(context);
    final l10n = AppLocalizations.of(context)!;
    final filtered = _filter == 'All'
        ? widget.orders
        : widget.orders.where((o) => o.status == _filter).toList();

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: AppColors.background,
        body: Column(
          children: [
            SubHeader(
              sizes: sizes,
              title: l10n.customerOrdersTitle(widget.customer.name),
              count: widget.orders.length,
            ),
            Padding(
              padding: EdgeInsets.fromLTRB(
                sizes.horizontalPadding,
                sizes.cardSpacing,
                sizes.horizontalPadding,
                0,
              ),
              child: _FilterRow(
                sizes: sizes,
                selected: _filter,
                options: const ['All', 'Pending', 'Ready', 'Delivered'],
                onSelected: (value) => setState(() => _filter = value),
              ),
            ),
            Expanded(
              child: SafeArea(
                top: false,
                bottom: false,
                child: filtered.isEmpty
                    ? EmptySectionCard(
                        icon: Icons.receipt_long_rounded,
                        text: l10n.noOrdersInStatus,
                        sizes: sizes,
                      )
                    : Center(
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 720),
                          child: ListView.separated(
                            padding: EdgeInsets.fromLTRB(
                              sizes.horizontalPadding,
                              sizes.cardSpacing * 1.2,
                              sizes.horizontalPadding,
                              sizes.cardSpacing * 3,
                            ),
                            itemCount: filtered.length,
                            separatorBuilder: (_, _) =>
                                SizedBox(height: sizes.cardSpacing * 0.7),
                            itemBuilder: (context, index) {
                              final order = filtered[index];
                              return Material(
                                color: Colors.transparent,
                                borderRadius: BorderRadius.circular(20),
                                child: InkWell(
                                  borderRadius: BorderRadius.circular(20),
                                  onTap: () async {
                                    final result = await Navigator.of(context)
                                        .push(
                                          MaterialPageRoute(
                                            builder: (_) => OrderDetailScreen(orderId: order.orderId!)
                                          ),
                                        );
                                    if (result == true) _changed = true;
                                  },
                                  child: OrderCard(order: order, sizes: sizes),
                                ),
                              );
                            },
                          ),
                        ),
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FilterRow extends StatelessWidget {
  final AppSizes sizes;
  final String selected;
  final List<String> options;
  final ValueChanged<String> onSelected;

  const _FilterRow({
    required this.sizes,
    required this.selected,
    required this.options,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 38,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: options.length,
        separatorBuilder: (_, _) => SizedBox(width: sizes.cardSpacing * 0.5),
        itemBuilder: (context, index) {
          final option = options[index];
          final isSelected = option == selected;
          return InkWell(
            borderRadius: BorderRadius.circular(20),
            onTap: () => onSelected(option),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                color: isSelected ? AppColors.primary : AppColors.surface,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: isSelected
                      ? AppColors.primary
                      : AppColors.black.withValues(alpha: 0.08),
                ),
              ),
              child: Text(
                option,
                style: AppFonts.style(
                  color: isSelected
                      ? AppColors.white
                      : AppColors.black.withValues(alpha: 0.6),
                  fontWeight: FontWeight.w700,
                  fontSize: sizes.labelFontSize - 1,
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
