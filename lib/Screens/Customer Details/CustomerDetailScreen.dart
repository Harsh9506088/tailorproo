import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import 'package:tailorproo/Core/Theme/AppFonts.dart';
import 'package:tailorproo/Screens/Customer/Screens/CustomerListScreen.dart';

import '../../AppColors.dart';
import '../../Constants/AppSizeClass.dart';
import '../../Core/Network/api_client.dart';
import '../../Core/whatsapp.dart';
import '../../l10n/app_localizations.dart';

import '../Customer/Bloc/CustomerDetailBloc.dart';
import '../Customer/Bloc/CustomerDetailEvent.dart';
import '../Customer/Bloc/CustomerDetailState.dart';
import '../Customer/Data/Models/CustomerModel.dart';
import '../Customer/Data/Repository/CustomerRepository.dart';

import 'CustomerOrdersScreen.dart';
import 'CustomerMeasurementsListScreen.dart';
import 'Customerdetailsharead.dart';

// ---------------------------------------------------------------------------
// CustomerDetailScreen — backed by GET /customers/{id}, which returns the
// customer profile plus their full order history (each order embedding its
// items + measurements). Push with:
//   Navigator.push(context, MaterialPageRoute(
//     builder: (_) => CustomerDetailScreen(customerId: customer.id)));
// ---------------------------------------------------------------------------
class CustomerDetailScreen extends StatelessWidget {
  final int customerId;

  const CustomerDetailScreen({super.key, required this.customerId});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) =>
          CustomerDetailBloc(CustomerRepository(ApiClient()))
            ..add(CustomerDetailRequested(customerId)),
      child: _CustomerDetailScreenBody(customerId: customerId),
    );
  }
}

class _CustomerDetailScreenBody extends StatelessWidget {
  final int customerId;

  const _CustomerDetailScreenBody({required this.customerId});

  // One order -> one CustomerOrder card (garment names joined together).
  CustomerOrder _toCustomerOrder(CustomerOrderModel o) {
    final garmentNames = o.items
        .map((i) => i.garmentTypeName ?? 'Item')
        .join(', ');
    return CustomerOrder(
      orderId: o.id,
      id: o.orderNumber,
      itemName: garmentNames.isEmpty ? 'Order' : garmentNames,
      orderDate: DateTime.tryParse(o.orderDate) ?? DateTime.now(),
      status: o.status.toUpperCase(),
      notes: (o.notes != null && o.notes!.trim().isNotEmpty) ? o.notes : null,
    );
  }

  // Every order ITEM becomes one measurement card, dated by its order.
  List<CustomerMeasurement> _toMeasurements(List<CustomerOrderModel> orders) {
    final list = <CustomerMeasurement>[];
    for (final order in orders) {
      final orderDate = DateTime.tryParse(order.orderDate) ?? DateTime.now();
      for (final item in order.items) {
        if (item.measurements.isEmpty) continue;
        list.add(
          CustomerMeasurement(
            id: 'ITEM${item.id}',
            garmentType: item.garmentTypeName ?? 'Item',
            takenOn: orderDate,
            values: {
              for (final m in item.measurements)
                m.fieldName: '${m.fieldValue} ${m.unit}',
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

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: AppColors.background,
        body: BlocBuilder<CustomerDetailBloc, CustomerDetailState>(
          builder: (context, state) {
            if (state.customer == null) {
              if (state.status == CustomerDetailStatus.failure) {
                return Center(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 32),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.wifi_off_rounded,
                          size: 48,
                          color: AppColors.black.withValues(alpha: 0.25),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          state.errorMessage ?? 'Failed to load customer',
                          textAlign: TextAlign.center,
                          style: AppFonts.style(
                            color: AppColors.black.withValues(alpha: 0.6),
                          ),
                        ),
                        const SizedBox(height: 16),
                        TextButton(
                          onPressed: () => context
                              .read<CustomerDetailBloc>()
                              .add(CustomerDetailRequested(customerId)),
                          child: Text(
                            'Retry',
                            style: AppFonts.style(
                              color: AppColors.primaryDark,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        const SizedBox(height: 8),
                        TextButton(
                          onPressed: () => Navigator.of(context).maybePop(),
                          child: Text(
                            'Go back',
                            style: AppFonts.style(
                              color: AppColors.black.withValues(alpha: 0.5),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }
              return const Center(
                child: SpinKitWave(color: AppColors.primary, size: 36),
              );
            }

            final customer = state.customer!;
            final orders = customer.orders.map(_toCustomerOrder).toList();
            final measurements = _toMeasurements(customer.orders);

            return Column(
              children: [
                _Header(sizes: sizes, customer: customer),
                Expanded(
                  child: SafeArea(
                    top: false,
                    bottom: false,
                    child: RefreshIndicator(
                      color: AppColors.primary,
                      onRefresh: () async {
                        context.read<CustomerDetailBloc>().add(
                          CustomerDetailRequested(customerId),
                        );
                        await Future.delayed(const Duration(milliseconds: 300));
                      },
                      child: SingleChildScrollView(
                        physics: const AlwaysScrollableScrollPhysics(),
                        padding: EdgeInsets.fromLTRB(
                          sizes.horizontalPadding,
                          sizes.cardSpacing * 1.3,
                          sizes.horizontalPadding,
                          sizes.cardSpacing * 3,
                        ),
                        child: Center(
                          child: ConstrainedBox(
                            constraints: const BoxConstraints(maxWidth: 720),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                _AddressCard(
                                  address: customer.address,
                                  sizes: sizes,
                                ),
                                SizedBox(height: sizes.cardSpacing * 1.5),
                                Row(
                                  children: [
                                    Expanded(
                                      child: StatCard(
                                        icon: Icons.receipt_long_rounded,
                                        value: '${orders.length}',
                                        label: 'Orders',
                                        sizes: sizes,
                                      ),
                                    ),
                                    SizedBox(width: sizes.cardSpacing),
                                    Expanded(
                                      child: StatCard(
                                        icon: Icons.straighten_rounded,
                                        value: '${measurements.length}',
                                        label: 'Measurements',
                                        sizes: sizes,
                                      ),
                                    ),
                                  ],
                                ),
                                SizedBox(height: sizes.cardSpacing * 2),

                                SectionHeader(
                                  title: 'Orders',
                                  count: orders.length,
                                  sizes: sizes,
                                  onViewAll: orders.length > 1
                                      ? () => Navigator.of(context).push(
                                          MaterialPageRoute(
                                            builder: (_) =>
                                                CustomerOrdersScreen(
                                                  customer: Customer(
                                                    name: customer.name,
                                                    number:
                                                        customer.mobileNumber,
                                                    orderCount: orders.length,
                                                  ),
                                                  orders: orders,
                                                ),
                                          ),
                                        )
                                      : null,
                                ),
                                SizedBox(height: sizes.cardSpacing * 0.8),
                                if (orders.isEmpty)
                                  EmptySectionCard(
                                    icon: Icons.receipt_long_rounded,
                                    text: 'No orders yet',
                                    sizes: sizes,
                                  )
                                else
                                  OrderCard(
                                    order: orders.first,
                                    sizes: sizes,
                                    initiallyExpanded: orders.length == 1,
                                  ),
                                SizedBox(height: sizes.cardSpacing * 2),

                                SectionHeader(
                                  title: 'Measurements',
                                  count: measurements.length,
                                  sizes: sizes,
                                  onViewAll: measurements.length > 1
                                      ? () => Navigator.of(context).push(
                                          MaterialPageRoute(
                                            builder: (_) =>
                                                CustomerMeasurementsListScreen(
                                                  customer: Customer(
                                                    name: customer.name,
                                                    number:
                                                        customer.mobileNumber,
                                                    orderCount: orders.length,
                                                  ),
                                                  measurements: measurements,
                                                ),
                                          ),
                                        )
                                      : null,
                                ),
                                SizedBox(height: sizes.cardSpacing * 0.8),
                                if (measurements.isEmpty)
                                  EmptySectionCard(
                                    icon: Icons.straighten_rounded,
                                    text: 'No measurements yet',
                                    sizes: sizes,
                                  )
                                else
                                  MeasurementCard(
                                    measurement: measurements.first,
                                    sizes: sizes,
                                    initiallyExpanded: measurements.length == 1,
                                  ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Header — back button, call button, ring avatar (real network photo),
// name + number. Driven by CustomerDetailModel.
// ---------------------------------------------------------------------------
class _Header extends StatelessWidget {
  final AppSizes sizes;
  final CustomerDetailModel customer;

  const _Header({required this.sizes, required this.customer});

  @override
  Widget build(BuildContext context) {
    final topInset = MediaQuery.of(context).padding.top;
    final hasImage = customer.image != null && customer.image!.isNotEmpty;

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
          24,
        ),
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: AppColors.headerGradient,
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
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
                const Spacer(),
                InkWell(
                  borderRadius: BorderRadius.circular(30),
                  onTap: () => callNumber(customer.mobileNumber),
                  child: Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.15),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.call_rounded,
                      color: Colors.white,
                      size: sizes.iconSize * 0.5,
                    ),
                  ),
                ),
              ],
            ),
            SizedBox(height: sizes.cardSpacing),
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(3),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: AppColors.primary.withValues(alpha: 0.6),
                      width: 1.8,
                    ),
                  ),
                  child: CircleAvatar(
                    radius: sizes.iconSize * 0.85,
                    backgroundColor: Colors.white.withValues(alpha: 0.15),
                    backgroundImage: hasImage
                        ? NetworkImage(customer.image!)
                        : null,
                    child: !hasImage
                        ? Text(
                            customer.name.isNotEmpty
                                ? customer.name[0].toUpperCase()
                                : '?',
                            style: AppFonts.style(
                              color: AppColors.white,
                              fontSize: sizes.titleFontSize,
                              fontWeight: FontWeight.w700,
                            ),
                          )
                        : null,
                  ),
                ),
                SizedBox(width: sizes.cardSpacing),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        customer.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppFonts.style(
                          color: AppColors.white,
                          fontSize: sizes.titleFontSize,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          Icon(
                            Icons.call_rounded,
                            size: sizes.labelFontSize,
                            color: Colors.white.withValues(alpha: 0.7),
                          ),
                          const SizedBox(width: 4),
                          Text(
                            customer.mobileNumber,
                            style: AppFonts.style(
                              color: Colors.white.withValues(alpha: 0.7),
                              fontSize: sizes.labelFontSize,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
            SizedBox(height: sizes.cardSpacing),
            Row(
              children: [
                Expanded(
                  child: _ContactButton(
                    icon: Icons.call_rounded,
                    label: AppLocalizations.of(context)!.callAction,
                    onTap: () => callNumber(customer.mobileNumber),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _ContactButton(
                    icon: Icons.chat_rounded,
                    label: AppLocalizations.of(context)!.whatsappAction,
                    onTap: () => openWhatsApp(context, customer.mobileNumber, ''),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// A big light button on the dark header: call the customer, or open WhatsApp.
class _ContactButton extends StatelessWidget {
  const _ContactButton({required this.icon, required this.label, required this.onTap});

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white.withValues(alpha: 0.14),
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: SizedBox(
          height: 52,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, color: Colors.white, size: 24),
              const SizedBox(width: 8),
              Text(label, style: AppFonts.style(fontSize: 17, fontWeight: FontWeight.w700, color: Colors.white)),
            ],
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Address card — shows the saved address, or a soft "not added" state.
// ---------------------------------------------------------------------------
class _AddressCard extends StatelessWidget {
  final String? address;
  final AppSizes sizes;

  const _AddressCard({required this.address, required this.sizes});

  @override
  Widget build(BuildContext context) {
    final hasAddress = address != null && address!.trim().isNotEmpty;

    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(sizes.cardSpacing),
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
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: AppColors.primary.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              Icons.location_on_rounded,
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
                  'Address',
                  style: AppFonts.style(
                    color: AppColors.black.withValues(alpha: 0.45),
                    fontSize: sizes.labelFontSize - 2,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  hasAddress ? address! : 'No address added',
                  style: AppFonts.style(
                    color: hasAddress
                        ? AppColors.black
                        : AppColors.black.withValues(alpha: 0.4),
                    fontSize: sizes.labelFontSize,
                    fontWeight: FontWeight.w600,
                    fontStyle: hasAddress ? FontStyle.normal : FontStyle.italic,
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
