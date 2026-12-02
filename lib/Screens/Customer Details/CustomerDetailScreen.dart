import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../Constants/AppSizeClass.dart';
import '../../Core/Network/api_client.dart';
import '../../Core/Theme/tokens.dart';
import '../../Core/UI/tp_widgets.dart';
import '../../l10n/app_localizations.dart';
import '../Customer/Bloc/CustomerDetailBloc.dart';
import '../Customer/Bloc/CustomerDetailEvent.dart';
import '../Customer/Bloc/CustomerDetailState.dart';
import '../Customer/Data/Models/CustomerModel.dart';
import '../Customer/Data/Repository/CustomerRepository.dart';
import '../Order/NewOrder/inch_format.dart';
import 'CustomerMeasurementsListScreen.dart';
import 'CustomerOrdersScreen.dart';
import 'Customerdetailsharead.dart';

/// A customer's page, from GET /customers/{id}: a green pass with how to
/// reach them, then their latest orders and the measurements on file.
class CustomerDetailScreen extends StatelessWidget {
  final int customerId;

  const CustomerDetailScreen({super.key, required this.customerId});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => CustomerDetailBloc(CustomerRepository(ApiClient()))..add(CustomerDetailRequested(customerId)),
      child: _CustomerDetailScreenBody(customerId: customerId),
    );
  }
}

class _CustomerDetailScreenBody extends StatelessWidget {
  final int customerId;

  const _CustomerDetailScreenBody({required this.customerId});

  static const _shown = 3;

  CustomerOrder _toCustomerOrder(CustomerOrderModel o) {
    final garmentNames = o.items.map((i) => i.garmentTypeName ?? '').where((n) => n.isNotEmpty).join(', ');
    return CustomerOrder(
      orderId: o.id,
      id: o.orderNumber,
      itemName: garmentNames,
      orderDate: DateTime.tryParse(o.orderDate)?.toLocal() ?? DateTime.now(),
      status: o.status.toUpperCase(),
      notes: (o.notes != null && o.notes!.trim().isNotEmpty) ? o.notes : null,
      priority: o.priority,
      deliveryDate: DateTime.tryParse(o.deliveryDate)?.toLocal(),
      totalAmount: o.totalAmount,
      balanceAmount: double.tryParse(o.balanceAmount) ?? 0,
      garments: [for (final i in o.items) (name: i.garmentTypeName ?? '', quantity: i.quantity)],
    );
  }

  /// Every order item with measurements becomes one set, newest first.
  List<CustomerMeasurement> _toMeasurements(List<CustomerOrderModel> orders) {
    final list = <CustomerMeasurement>[];
    for (final order in orders) {
      final orderDate = DateTime.tryParse(order.orderDate)?.toLocal() ?? DateTime.now();
      for (final item in order.items) {
        if (item.measurements.isEmpty) continue;
        list.add(
          CustomerMeasurement(
            id: 'ITEM${item.id}',
            garmentType: item.garmentTypeName ?? '',
            takenOn: orderDate,
            values: {
              for (final m in item.measurements)
                m.fieldName: m.fieldValue.isEmpty ? '—' : '${InchFormat.show(m.fieldValue)} ${m.unit}'.trim(),
            },
          ),
        );
      }
    }
    list.sort((a, b) => b.takenOn.compareTo(a.takenOn));
    return list;
  }

  @override
  Widget build(BuildContext context) {
    final sizes = AppSizes.of(context);
    final l10n = AppLocalizations.of(context)!;
    void reload() => context.read<CustomerDetailBloc>().add(CustomerDetailRequested(customerId));

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        body: BlocBuilder<CustomerDetailBloc, CustomerDetailState>(
          builder: (context, state) {
            if (state.customer == null) {
              if (state.status == CustomerDetailStatus.failure) {
                return SafeArea(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      IconButton(
                        tooltip: MaterialLocalizations.of(context).backButtonTooltip,
                        onPressed: () => Navigator.of(context).maybePop(),
                        icon: const Icon(Icons.arrow_back_rounded),
                      ),
                      Expanded(
                        child: Center(
                          child: ErrorNote(
                            message: state.errorMessage ?? l10n.failedToLoadCustomers,
                            retryLabel: l10n.retry,
                            onRetry: reload,
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              }
              return const Center(child: CircularProgressIndicator());
            }

            final customer = state.customer!;
            final orders = customer.orders.map(_toCustomerOrder).toList();
            final measurements = _toMeasurements(customer.orders);
            final who = Customer(name: customer.name, number: customer.mobileNumber, orderCount: orders.length);

            return Stack(
              children: [
                RefreshIndicator(
                  onRefresh: () async {
                    reload();
                    await Future.delayed(const Duration(milliseconds: 300));
                  },
                  child: ListView(
                    padding: const EdgeInsets.only(bottom: TpSpace.xxl),
                    physics: const AlwaysScrollableScrollPhysics(),
                    children: [
                      CustomerPass(
                        name: customer.name,
                        mobile: customer.mobileNumber,
                        image: customer.image,
                        address: customer.address,
                      ),
                      SectionHeader(
                        title: l10n.ordersTitle,
                        count: orders.length,
                        sizes: sizes,
                        onViewAll: orders.length > _shown
                            ? () => Navigator.of(context).push(
                                  MaterialPageRoute(
                                    builder: (_) => CustomerOrdersScreen(customer: who, orders: orders),
                                  ),
                                )
                            : null,
                      ),
                      if (orders.isEmpty)
                        EmptySectionCard(icon: Icons.receipt_long_outlined, text: l10n.noOrdersYet, sizes: sizes)
                      else
                        for (var i = 0; i < orders.length && i < _shown; i++) ...[
                          if (i > 0) const Divider(indent: 76),
                          CustomerOrderRow(order: orders[i], sizes: sizes, onChanged: reload),
                        ],
                      SectionHeader(
                        title: l10n.measurementsTitle,
                        count: measurements.length,
                        sizes: sizes,
                        onViewAll: measurements.length > 2
                            ? () => Navigator.of(context).push(
                                  MaterialPageRoute(
                                    builder: (_) => CustomerMeasurementsListScreen(
                                      customer: who,
                                      measurements: measurements,
                                    ),
                                  ),
                                )
                            : null,
                      ),
                      if (measurements.isEmpty)
                        EmptySectionCard(icon: Icons.straighten_rounded, text: l10n.noMeasurementsYet, sizes: sizes)
                      else
                        for (var i = 0; i < measurements.length && i < 2; i++)
                          Padding(
                            padding: const EdgeInsets.only(bottom: TpSpace.s),
                            child: MeasurementCard(
                              measurement: measurements[i],
                              sizes: sizes,
                              initiallyExpanded: i == 0,
                            ),
                          ),
                    ],
                  ),
                ),
                Positioned(
                  top: 0,
                  left: 0,
                  right: 0,
                  height: MediaQuery.paddingOf(context).top,
                  child: const ColoredBox(color: TpColors.brandDeep),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
