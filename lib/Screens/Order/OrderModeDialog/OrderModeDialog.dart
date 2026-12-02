import 'package:flutter/material.dart';
import 'package:tailorproo/Core/Theme/AppFonts.dart';
import 'package:tailorproo/Screens/Order/NewOrder/edit_order_screen.dart';
import 'package:tailorproo/Screens/Customer/Data/Models/CustomerModel.dart';

import '../../../AppColors.dart';
import '../../../Constants/AppSizeClass.dart';
import '../../../l10n/app_localizations.dart';
import '../Data/Models/OrderModel.dart';
import '../NewOrder/new_order_wizard.dart';
import '../Screens/QuickOrderScreen.dart';

enum OrderCreateMode { detailed, quick }

/// Bottom sheet dikhata hai -> user ka choice -> sahi screen par redirect.
/// Screen se jo result (OrderModel) pop hota hai wahi return hota hai,
/// taaki caller list refresh kar sake.
Future<dynamic> startNewOrderFlow(
    BuildContext context, {
      CustomerModel? customer,
    }) async {
  final mode = await showModalBottomSheet<OrderCreateMode>(
    showDragHandle: false,
    context: context,
    backgroundColor: Colors.transparent,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (_) => const _OrderModeSheet(),
  );
  if (mode == null || !context.mounted) return null;

  final Widget screen = mode == OrderCreateMode.quick
      ? QuickOrderScreen(customer: customer)
      : NewOrderWizard(customer: customer);

  return Navigator.of(context).push(MaterialPageRoute(builder: (_) => screen));
}

class _OrderModeSheet extends StatelessWidget {
  const _OrderModeSheet();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final sizes = AppSizes.of(context);

    // Tablet/desktop par sheet ko center me cap kar do.
    return Align(
      alignment: Alignment.bottomCenter,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 640),
        child: Container(
          width: double.infinity,
          padding: EdgeInsets.fromLTRB(
            sizes.horizontalPadding,
            12,
            sizes.horizontalPadding,
            20,
          ),
          decoration: const BoxDecoration(
            color: AppColors.background,
            borderRadius: BorderRadius.only(
              topLeft: Radius.circular(28),
              topRight: Radius.circular(28),
            ),
          ),
          child: SafeArea(
            top: false,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Drag handle
                Center(
                  child: Container(
                    width: 44,
                    height: 4,
                    decoration: BoxDecoration(
                      color: AppColors.black.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                ),
                SizedBox(height: sizes.cardSpacing),
                Text(
                  l10n.orderModeTitle,
                  style: AppFonts.style(
                    color: AppColors.black,
                    fontSize: sizes.titleFontSize - 2,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  l10n.orderModeSubtitle,
                  style: AppFonts.style(
                    color: AppColors.black.withValues(alpha: 0.55),
                    fontSize: sizes.labelFontSize - 1,
                  ),
                ),
                SizedBox(height: sizes.cardSpacing * 1.2),
                _ModeCard(
                  icon: Icons.photo_camera_rounded,
                  title: l10n.orderModeQuickTitle,
                  description: l10n.orderModeQuickDesc,
                  sizes: sizes,
                  badge: l10n.orderModeFastBadge,
                  onTap: () =>
                      Navigator.of(context).pop(OrderCreateMode.quick),
                ),
                SizedBox(height: sizes.cardSpacing * 0.8),
                _ModeCard(
                  icon: Icons.straighten_rounded,
                  title: l10n.orderModeDetailedTitle,
                  description: l10n.orderModeDetailedDesc,
                  sizes: sizes,
                  onTap: () =>
                      Navigator.of(context).pop(OrderCreateMode.detailed),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ModeCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String description;
  final String? badge;
  final AppSizes sizes;
  final VoidCallback onTap;

  const _ModeCard({
    required this.icon,
    required this.title,
    required this.description,
    required this.sizes,
    required this.onTap,
    this.badge,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: AppColors.primary.withValues(alpha: 0.4)),
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(icon,
                    color: AppColors.primaryDark, size: sizes.iconSize * 0.6),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            title,
                            style: AppFonts.style(
                              color: AppColors.black,
                              fontSize: sizes.labelFontSize + 1,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        if (badge != null) ...[
                          const SizedBox(width: 6),
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 7, vertical: 2),
                            decoration: BoxDecoration(
                              color: const Color(0xFF2E7D6B)
                                  .withValues(alpha: 0.15),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              badge!,
                              style: AppFonts.style(
                                color: const Color(0xFF2E7D6B),
                                fontSize: sizes.captionFontSize,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 3),
                    Text(
                      description,
                      style: AppFonts.style(
                        color: AppColors.black.withValues(alpha: 0.55),
                        fontSize: sizes.labelFontSize - 2,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(Icons.chevron_right_rounded,
                  color: AppColors.black.withValues(alpha: 0.3)),
            ],
          ),
        ),
      ),
    );
  }
}
/// Order edit ke liye sahi screen kholta hai (QUICK -> Quick, baaki -> Detailed).
Future<dynamic> openOrderEditor(
    BuildContext context,
    OrderDetailModel order,
    ) {
  final Widget screen = order.isQuickOrder
      ? QuickOrderScreen(existingOrder: order)
      : EditOrderScreen(order: order);
  return Navigator.of(context).push(MaterialPageRoute(builder: (_) => screen));
}