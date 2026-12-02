import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../Constants/AppSizeClass.dart';
import '../../Core/Theme/tokens.dart';
import '../../Core/UI/tp_widgets.dart';
import '../../l10n/app_localizations.dart';
import 'Customerdetailsharead.dart';

/// Every set of measurements on file for one customer, newest first.
class CustomerMeasurementsListScreen extends StatelessWidget {
  final Customer customer;
  final List<CustomerMeasurement> measurements;

  const CustomerMeasurementsListScreen({super.key, required this.customer, required this.measurements});

  @override
  Widget build(BuildContext context) {
    final sizes = AppSizes.of(context);
    final l10n = AppLocalizations.of(context)!;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark,
      child: Scaffold(
        body: Column(
          children: [
            SubHeader(
              sizes: sizes,
              title: l10n.customerMeasurementsTitle(customer.name),
              count: measurements.length,
            ),
            Expanded(
              child: measurements.isEmpty
                  ? EmptyNote(icon: Icons.straighten_rounded, title: l10n.noMeasurementsYet)
                  : ListView.separated(
                      padding: const EdgeInsets.only(top: TpSpace.xs, bottom: TpSpace.xxl),
                      itemCount: measurements.length,
                      separatorBuilder: (_, _) => const SizedBox(height: TpSpace.s),
                      itemBuilder: (context, index) => MeasurementCard(
                        measurement: measurements[index],
                        sizes: sizes,
                        initiallyExpanded: index == 0,
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
