import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../AppColors.dart';
import '../../Constants/AppSizeClass.dart';
import '../../l10n/app_localizations.dart';
import '../Customer/Screens/CustomerListScreen.dart';
import 'Customerdetailsharead.dart';


// ---------------------------------------------------------------------------
// CustomerMeasurementsListScreen — full list of a customer's saved
// measurement sets. Reached via "View All" on the detail screen.
// ---------------------------------------------------------------------------
class CustomerMeasurementsListScreen extends StatelessWidget {
  final Customer customer;
  final List<CustomerMeasurement> measurements;

  const CustomerMeasurementsListScreen({
    super.key,
    required this.customer,
    required this.measurements,
  });

  @override
  Widget build(BuildContext context) {
    final sizes = AppSizes.of(context);
    final l10n = AppLocalizations.of(context)!;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: AppColors.background,
        body: Column(
          children: [
            SubHeader(
              sizes: sizes,
              title: l10n.customerMeasurementsTitle(customer.name),
              count: measurements.length,
            ),
            Expanded(
              child: SafeArea(
                top: false,
                bottom: false,
                child: measurements.isEmpty
                    ? EmptySectionCard(
                  icon: Icons.straighten_rounded,
                  text: l10n.noMeasurementsYet,
                  sizes: sizes,
                )
                    : Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 720),
                    child: ListView.separated(
                      padding: EdgeInsets.fromLTRB(
                        sizes.horizontalPadding,
                        sizes.cardSpacing * 1.3,
                        sizes.horizontalPadding,
                        sizes.cardSpacing * 3,
                      ),
                      itemCount: measurements.length,
                      separatorBuilder: (_, _) =>
                          SizedBox(height: sizes.cardSpacing * 0.7),
                      itemBuilder: (context, index) => MeasurementCard(
                        measurement: measurements[index],
                        sizes: sizes,
                        initiallyExpanded: index == 0,
                      ),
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