import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';

import '../../Constants/AppSizeClass.dart';
import '../../Core/Theme/tokens.dart';
import '../../Core/UI/garment_glyph.dart';
import '../../Core/whatsapp.dart';
import '../../l10n/app_localizations.dart';
import '../Customer/Screens/CustomerListScreen.dart' show CustomerAvatar;
import '../Order/NewOrder/garment_words.dart';
import '../Order/Widget/OrderSummaryTile.dart';
import '../OrderDetailScreen.dart';

/// Who the customer is, carried to the "all orders" and "all measurements"
/// screens for their titles.
class Customer {
  final String name;
  final String number;
  final int orderCount;
  final String? imagePath;
  final String? address;

  const Customer({
    required this.name,
    required this.number,
    required this.orderCount,
    this.imagePath,
    this.address,
  });
}

/// One of a customer's orders, as the customer screens show it.
class CustomerOrder {
  final int? orderId;
  final String id;
  final String itemName;
  final DateTime orderDate;
  final String status;
  final String? notes;
  final String priority;
  final DateTime? deliveryDate;
  final String totalAmount;
  final double balanceAmount;
  final List<({String name, int quantity})> garments;

  const CustomerOrder({
    this.orderId,
    required this.id,
    required this.itemName,
    required this.orderDate,
    required this.status,
    this.notes,
    this.priority = 'NORMAL',
    this.deliveryDate,
    this.totalAmount = '0',
    this.balanceAmount = 0,
    this.garments = const [],
  });
}

/// One garment's measurements from one order, and when they were taken.
class CustomerMeasurement {
  final String id;
  final String garmentType;
  final DateTime takenOn;
  final Map<String, String> values;

  const CustomerMeasurement({
    required this.id,
    required this.garmentType,
    required this.takenOn,
    required this.values,
  });
}

String formatOrderDate(DateTime date, [String? locale]) => DateFormat.yMMMd(locale).format(date);

/// The top of a customer's page: a solid green pass with their initial,
/// name and number, where they live, and the two ways to reach them.
class CustomerPass extends StatelessWidget {
  const CustomerPass({
    super.key,
    required this.name,
    required this.mobile,
    this.image,
    this.address,
    this.onEdit,
  });

  final String name;
  final String mobile;
  final String? image;
  final String? address;
  final VoidCallback? onEdit;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final place = (address ?? '').trim();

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
                  onPressed: () => Navigator.of(context).maybePop(),
                  color: TpColors.onBrand,
                  icon: const Icon(Icons.arrow_back_rounded),
                ),
                const Spacer(),
                if (onEdit != null)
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
                      CustomerAvatar(name: name, image: image, size: 56, onDark: true),
                      const SizedBox(width: TpSpace.m),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TpText.title(color: TpColors.onBrand),
                            ),
                            Text(
                              mobile,
                              style: TpText.figure(size: 16, weight: FontWeight.w500, color: TpColors.onBrandMuted),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  if (place.isNotEmpty) ...[
                    const SizedBox(height: TpSpace.s),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Padding(
                          padding: EdgeInsets.only(top: 2),
                          child: Icon(Icons.place_outlined, size: 18, color: TpColors.onBrandMuted),
                        ),
                        const SizedBox(width: 6),
                        Expanded(child: Text(place, style: TpText.body(color: TpColors.onBrand))),
                      ],
                    ),
                  ],
                  const SizedBox(height: TpSpace.l),
                  Row(
                    children: [
                      Expanded(
                        child: _PassButton(
                          icon: Icons.call_outlined,
                          label: l10n.callAction,
                          onTap: () => callNumber(mobile),
                        ),
                      ),
                      const SizedBox(width: TpSpace.s),
                      Expanded(
                        child: _PassButton(
                          icon: Icons.chat_outlined,
                          label: l10n.whatsappAction,
                          onTap: () => openWhatsApp(context, mobile, ''),
                        ),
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

class _PassButton extends StatelessWidget {
  const _PassButton({required this.icon, required this.label, required this.onTap});

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return OutlinedButton.icon(
      onPressed: onTap,
      icon: Icon(icon, size: 22),
      label: Text(label),
      style: OutlinedButton.styleFrom(
        foregroundColor: TpColors.onBrand,
        side: const BorderSide(color: Color(0x55FFFFFF)),
        minimumSize: const Size.fromHeight(52),
      ),
    );
  }
}

/// A light title bar for the customer's "all orders" and "all
/// measurements" screens: back, the title, and how many there are.
class SubHeader extends StatelessWidget {
  final AppSizes sizes;
  final String title;
  final int count;

  const SubHeader({super.key, required this.sizes, required this.title, required this.count});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Padding(
      padding: EdgeInsets.fromLTRB(TpSpace.xxs, MediaQuery.paddingOf(context).top + TpSpace.xxs, TpSpace.gutter, TpSpace.xs),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          IconButton(
            tooltip: MaterialLocalizations.of(context).backButtonTooltip,
            onPressed: () => Navigator.of(context).maybePop(),
            icon: const Icon(Icons.arrow_back_rounded),
          ),
          const SizedBox(width: TpSpace.xxs),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, maxLines: 2, overflow: TextOverflow.ellipsis, style: TpText.heading()),
                  Text(l10n.totalCountSuffix(count), style: TpText.caption(color: TpColors.inkMuted)),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// A section heading with its count and, when there's more than shown,
/// a way to see them all.
class SectionHeader extends StatelessWidget {
  final String title;
  final int count;
  final AppSizes sizes;
  final VoidCallback? onViewAll;

  const SectionHeader({super.key, required this.title, required this.count, required this.sizes, this.onViewAll});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Padding(
      padding: const EdgeInsets.fromLTRB(TpSpace.gutter, TpSpace.l, TpSpace.xs, TpSpace.xxs),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.baseline,
        textBaseline: TextBaseline.alphabetic,
        children: [
          Text(title, style: TpText.heading()),
          if (count > 0) ...[
            const SizedBox(width: TpSpace.xs),
            Text('$count', style: TpText.figure(size: 17, weight: FontWeight.w600, color: TpColors.inkFaint)),
          ],
          const Spacer(),
          if (onViewAll != null) TextButton(onPressed: onViewAll, child: Text(l10n.viewAllLabel)),
        ],
      ),
    );
  }
}

/// One line saying a section is empty.
class EmptySectionCard extends StatelessWidget {
  final IconData icon;
  final String text;
  final AppSizes sizes;

  const EmptySectionCard({super.key, required this.icon, required this.text, required this.sizes});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: TpSpace.gutter, vertical: TpSpace.s),
      child: Row(
        children: [
          Icon(icon, color: TpColors.inkFaint, size: 22),
          const SizedBox(width: TpSpace.xs),
          Expanded(child: Text(text, style: TpText.body(color: TpColors.inkMuted))),
        ],
      ),
    );
  }
}

/// One of the customer's orders as a ruled row; tapping it opens the order.
class CustomerOrderRow extends StatelessWidget {
  const CustomerOrderRow({super.key, required this.order, required this.sizes, this.onChanged});

  final CustomerOrder order;
  final AppSizes sizes;
  final VoidCallback? onChanged;

  @override
  Widget build(BuildContext context) {
    final locale = Localizations.localeOf(context).toLanguageTag();
    return OrderSummaryTile(
      orderId: order.orderId ?? 0,
      customerName: formatOrderDate(order.orderDate, locale),
      orderNumber: order.id,
      status: order.status,
      priority: order.priority,
      totalAmount: order.totalAmount,
      deliveryDate: order.deliveryDate,
      garments: order.garments,
      balanceAmount: order.balanceAmount,
      sizes: sizes,
      onTap: order.orderId == null
          ? null
          : () async {
              final changed = await Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => OrderDetailScreen(orderId: order.orderId!)),
              );
              if (changed == true) onChanged?.call();
            },
    );
  }
}

/// One garment's measurements from one visit: its drawing, name and date,
/// and the numbers beneath, name over value. Tap to fold it away.
class MeasurementCard extends StatefulWidget {
  final CustomerMeasurement measurement;
  final AppSizes sizes;
  final bool initiallyExpanded;

  const MeasurementCard({super.key, required this.measurement, required this.sizes, this.initiallyExpanded = false});

  @override
  State<MeasurementCard> createState() => _MeasurementCardState();
}

class _MeasurementCardState extends State<MeasurementCard> {
  late bool _open = widget.initiallyExpanded;

  @override
  Widget build(BuildContext context) {
    final m = widget.measurement;
    final locale = Localizations.localeOf(context).toLanguageTag();
    final columns = widget.sizes.sizeClass == AppSizeClass.small ? 3 : 4;

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: TpSpace.m),
      decoration: BoxDecoration(
        color: TpColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: TpColors.line),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          InkWell(
            onTap: () => setState(() => _open = !_open),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(TpSpace.m, TpSpace.s, TpSpace.s, TpSpace.s),
              child: Row(
                children: [
                  GarmentGlyph(m.garmentType, size: 30, color: TpColors.ink),
                  const SizedBox(width: TpSpace.s),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(GarmentWords.garment(context, m.garmentType), style: TpText.bodyStrong()),
                        Text(formatOrderDate(m.takenOn, locale), style: TpText.caption(color: TpColors.inkMuted)),
                      ],
                    ),
                  ),
                  AnimatedRotation(
                    turns: _open ? 0.5 : 0,
                    duration: const Duration(milliseconds: 200),
                    child: const Icon(Icons.keyboard_arrow_down_rounded, color: TpColors.inkFaint),
                  ),
                ],
              ),
            ),
          ),
          AnimatedSize(
            duration: const Duration(milliseconds: 220),
            curve: Curves.easeOutCubic,
            alignment: Alignment.topCenter,
            child: !_open
                ? const SizedBox(width: double.infinity)
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const Divider(height: 1),
                      Padding(
                        padding: const EdgeInsets.fromLTRB(TpSpace.m, TpSpace.s, TpSpace.m, TpSpace.m),
                        child: LayoutBuilder(
                          builder: (context, c) {
                            final w = (c.maxWidth - (columns - 1) * TpSpace.s) / columns;
                            return Wrap(
                              spacing: TpSpace.s,
                              runSpacing: TpSpace.s,
                              children: [
                                for (final e in m.values.entries)
                                  SizedBox(
                                    width: w,
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          GarmentWords.field(context, e.key),
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: TpText.caption(color: TpColors.inkMuted),
                                        ),
                                        _Reading(e.value),
                                      ],
                                    ),
                                  ),
                              ],
                            );
                          },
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

/// "28½ inch" with the number in bold figures and the unit quiet beside it.
class _Reading extends StatelessWidget {
  const _Reading(this.value);

  final String value;

  @override
  Widget build(BuildContext context) {
    final cut = value.indexOf(' ');
    final number = cut < 0 ? value : value.substring(0, cut);
    final unit = cut < 0 ? '' : value.substring(cut);
    return Text.rich(
      TextSpan(
        children: [
          TextSpan(text: number, style: TpText.figure(size: 20, weight: FontWeight.w700)),
          if (unit.isNotEmpty) TextSpan(text: unit, style: TpText.caption(color: TpColors.inkFaint)),
        ],
      ),
    );
  }
}
