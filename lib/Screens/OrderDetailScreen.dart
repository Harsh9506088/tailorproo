import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:tailorproo/Core/Theme/AppFonts.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import '../Core/Theme/tokens.dart';
import '../Core/UI/tp_widgets.dart';
import '../Core/whatsapp.dart';
import 'Order/Detail/order_pass.dart';
import 'Order/Widget/next_step_button.dart';
import 'package:intl/intl.dart';
import '../Core/UI/garment_glyph.dart';
import 'Order/NewOrder/garment_words.dart';
import 'Order/NewOrder/inch_format.dart';
import 'Order/OrderModeDialog/OrderModeDialog.dart';
import 'Order/Screens/MeasurementPdfScreen.dart';
import '../AppColors.dart';
import '../Constants/AppSizeClass.dart';
import '../Core/Network/api_client.dart';
import '../l10n/app_localizations.dart';
import 'Order/Bloc/OrderDetailBloc.dart';
import 'Order/Bloc/OrderDetailEvent.dart';
import 'Order/Bloc/OrderDetailState.dart';
import 'Order/Data/Models/OrderModel.dart';
import 'Order/Data/Repository/OrderRepository.dart';
import 'Order/Screens/OrderListScreen.dart';

// ---------------------------------------------------------------------------
// Order Detail Screen — backed by GET /orders/{id}. Shows status, full
// order info, every item with its measurements, amount breakdown, notes,
// and assigned staff. "Edit" in the header opens EditOrderScreen
// pre-filled for this order.
// ---------------------------------------------------------------------------

class OrderDetailScreen extends StatelessWidget {
  final int orderId;

  const OrderDetailScreen({super.key, required this.orderId});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => OrderDetailBloc(OrderRepository(ApiClient()))..add(OrderDetailRequested(orderId)),
      child: _OrderDetailScreenBody(orderId),
    );
  }
}

class _OrderDetailScreenBody extends StatelessWidget {
  const _OrderDetailScreenBody(this.orderId);

  final int orderId;

  double _maxWidthFor(AppSizeClass sizeClass) {
    switch (sizeClass) {
      case AppSizeClass.small:
        return double.infinity;
      case AppSizeClass.medium:
        return 720;
      case AppSizeClass.large:
        return 900;
    }
  }

  Future<void> _openEdit(BuildContext context, OrderDetailModel order) async {
    final result = await openOrderEditor(context, order);
    if (result != null && context.mounted) {
      context.read<OrderDetailBloc>().add(OrderDetailRequested(order.id));
    }
  }

  @override
  Widget build(BuildContext context) {
    final sizes = AppSizes.of(context);
    final l10n = AppLocalizations.of(context)!;
    final maxWidth = _maxWidthFor(sizes.sizeClass);

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) return;
        Navigator.of(context).pop(true);
      },
      child: AnnotatedRegion<SystemUiOverlayStyle>(
        value: SystemUiOverlayStyle.light,
        child: Scaffold(
          body: BlocConsumer<OrderDetailBloc, OrderDetailState>(
            listenWhen: (previous, current) => previous.errorMessage != current.errorMessage,
            listener: (context, state) {
              if (state.errorMessage != null) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(state.errorMessage!),
                    backgroundColor: Colors.red.shade600,
                    behavior: SnackBarBehavior.floating,
                  ),
                );
              }
            },
            builder: (context, state) {
              if (state.order == null) {
                if (state.status == OrderDetailStatus.failure) {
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
                              message: state.errorMessage ?? l10n.failedToLoadOrderDetail,
                              retryLabel: l10n.retry,
                              onRetry: () => context.read<OrderDetailBloc>().add(OrderDetailRequested(orderId)),
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                }
                // covers loading, initial, or any other status while order is still null
                return const Center(child: CircularProgressIndicator());
              }

              final order = state.order!;

              return Stack(
                children: [
                  Column(
                    children: [
                      Expanded(
                        child: SafeArea(
                          top: false,
                          bottom: false,
                          child: Center(
                            child: ConstrainedBox(
                              constraints: BoxConstraints(maxWidth: maxWidth),
                              child: RefreshIndicator(
                                onRefresh: () async {
                                  context.read<OrderDetailBloc>().add(OrderDetailRequested(order.id));
                                  await Future.delayed(const Duration(milliseconds: 300));
                                },
                                child: SingleChildScrollView(
                                  physics: const AlwaysScrollableScrollPhysics(),
                                  padding: const EdgeInsets.only(bottom: TpSpace.xxl),
                                  child: Column(
                                    children: [
                                      OrderPass(
                                        order: order,
                                        onBack: () => Navigator.of(context).pop(true),
                                        onEdit: () => _openEdit(context, order),
                                      ),
                                      _OrderBody(
                                        order: order,
                                        sizes: sizes,
                                        onChanged: () =>
                                            context.read<OrderDetailBloc>().add(OrderDetailRequested(order.id)),
                                        onChangeStatus: () => _showChangeStatusSheet(context, order),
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
                  ),
                  Positioned(
                    top: 0,
                    left: 0,
                    right: 0,
                    height: MediaQuery.paddingOf(context).top,
                    child: const ColoredBox(color: TpColors.brandDeep),
                  ),
                  if (state.isUpdatingStatus)
                    Container(
                      color: Colors.black.withValues(alpha: 0.35),
                      child: const Center(child: CircularProgressIndicator(color: TpColors.onBrand)),
                    ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Reference photo card — shows the design/reference image attached to the
// order, if any. referenceImagePath comes back as a full Supabase storage
// URL once uploaded (same pattern as customer.image), so it's used as-is.
// ---------------------------------------------------------------------------
class _ReferencePhotoCard extends StatelessWidget {
  final String? imagePath;
  final AppSizes sizes;

  const _ReferencePhotoCard({required this.imagePath, required this.sizes});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final hasImage = imagePath != null && imagePath!.isNotEmpty;

    if (!hasImage) {
      return _EmptyStateCard(icon: Icons.image_outlined, text: l10n.noReferencePhotoForOrder, sizes: sizes);
    }

    return ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: GestureDetector(
        onTap: () => _openFullScreen(context, imagePath!),
        child: Image.network(
          imagePath!,
          width: double.infinity,
          height: 220,
          fit: BoxFit.cover,
          loadingBuilder: (context, child, progress) {
            if (progress == null) return child;
            return Container(
              color: AppColors.surface,
              child: const Center(child: CircularProgressIndicator(strokeWidth: 2)),
            );
          },
          errorBuilder: (context, error, stackTrace) => Container(
            color: TpColors.sunk,
            padding: const EdgeInsets.all(TpSpace.m),
            child: Row(
              children: [
                const Icon(Icons.broken_image_outlined, color: TpColors.inkFaint, size: 22),
                const SizedBox(width: TpSpace.xs),
                Text(l10n.photoUnavailable, style: TpText.body(color: TpColors.inkMuted)),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _openFullScreen(BuildContext context, String url) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => Scaffold(
          backgroundColor: Colors.black,
          appBar: AppBar(
            backgroundColor: Colors.black,
            iconTheme: const IconThemeData(color: Colors.white),
          ),
          body: Center(
            child: InteractiveViewer(child: Image.network(url, fit: BoxFit.contain)),
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// One selectable status row inside the "Update Order Status" sheet.
// ---------------------------------------------------------------------------
class _StatusOptionTile extends StatelessWidget {
  final String status;
  final bool isSelected;
  final AppSizes sizes;
  final VoidCallback onTap;

  const _StatusOptionTile({required this.status, required this.isSelected, required this.sizes, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final color = statusColor(status);

    return Material(
      color: Colors.transparent,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: Container(
          margin: EdgeInsets.only(bottom: sizes.cardSpacing * 0.5),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
          decoration: BoxDecoration(
            color: isSelected ? AppColors.primary.withValues(alpha: 0.08) : AppColors.surface,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: isSelected ? AppColors.primary.withValues(alpha: 0.5) : AppColors.black.withValues(alpha: 0.06),
            ),
          ),
          child: Row(
            children: [
              Container(
                width: 9,
                height: 9,
                decoration: BoxDecoration(color: color, shape: BoxShape.circle),
              ),
              SizedBox(width: sizes.cardSpacing * 0.7),
              Expanded(
                child: Text(
                  statusLabel(context, status),
                  style: AppFonts.style(
                    color: AppColors.black,
                    fontSize: sizes.labelFontSize + 1,
                    fontWeight: isSelected ? FontWeight.w800 : FontWeight.w600,
                  ),
                ),
              ),
              if (isSelected)
                Icon(Icons.check_circle_rounded, color: AppColors.primaryDark, size: sizes.iconSize * 0.45),
            ],
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Bottom sheet listing every status; tapping one fires
// OrderStatusChangeRequested on the existing OrderDetailBloc.
// ---------------------------------------------------------------------------
Future<void> _showChangeStatusSheet(BuildContext context, OrderDetailModel order) async {
  final sizes = AppSizes.of(context);
  final l10n = AppLocalizations.of(context)!;
  final bloc = context.read<OrderDetailBloc>();
  const statuses = ['PENDING', 'IN_PROGRESS', 'READY', 'DELIVERED', 'CANCELLED'];
  final currentStatus = order.status.toUpperCase();

  await showModalBottomSheet<void>(
    showDragHandle: false,
    context: context,
    backgroundColor: Colors.transparent,
    builder: (sheetContext) {
      return Container(
        padding: EdgeInsets.fromLTRB(sizes.horizontalPadding, 20, sizes.horizontalPadding, 24),
        decoration: const BoxDecoration(
          color: AppColors.background,
          borderRadius: BorderRadius.only(topLeft: Radius.circular(28), topRight: Radius.circular(28)),
        ),
        child: SafeArea(
          top: false,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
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
                l10n.updateOrderStatusTitle,
                style: AppFonts.style(
                  color: AppColors.black,
                  fontSize: sizes.titleFontSize - 2,
                  fontWeight: FontWeight.w700,
                ),
              ),
              SizedBox(height: sizes.cardSpacing * 1.3),
              for (final s in statuses)
                _StatusOptionTile(
                  status: s,
                  isSelected: s == currentStatus,
                  sizes: sizes,
                  onTap: () async {
                    Navigator.of(sheetContext).pop();
                    if (s == currentStatus) return;

                    final balance = double.tryParse(order.balanceAmount) ?? 0;

                    if (s == 'DELIVERED' && balance > 0) {
                      if (!context.mounted) return;
                      final amount = await _askDeliveryAmount(context, order);
                      if (amount == null) return;
                      bloc.add(OrderStatusChangeRequested(order.id, s, amount: amount));
                    } else {
                      bloc.add(OrderStatusChangeRequested(order.id, s));
                    }
                  },
                ),
            ],
          ),
        ),
      );
    },
  );
}

class _EmptyStateCard extends StatelessWidget {
  final IconData icon;
  final String text;
  final AppSizes sizes;

  const _EmptyStateCard({required this.icon, required this.text, required this.sizes});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, color: TpColors.inkFaint, size: 22),
        const SizedBox(width: TpSpace.xs),
        Expanded(
          child: Text(text, style: TpText.body(color: TpColors.inkMuted)),
        ),
      ],
    );
  }
}

/// Where the order is on its way out of the shop: four steps as a ruled
/// strip, the ones behind it in green, the current one named in ink.
class _StatusTimeline extends StatelessWidget {
  final String current;
  final AppSizes sizes;

  const _StatusTimeline({required this.current, required this.sizes});

  static const _flow = ['PENDING', 'IN_PROGRESS', 'READY', 'DELIVERED'];

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final upper = current.toUpperCase();
    if (upper == 'CANCELLED' || upper == 'RETURNED') {
      return Row(
        children: [
          const Icon(Icons.close_rounded, color: TpColors.late, size: 22),
          const SizedBox(width: TpSpace.xs),
          Text(
            upper == 'CANCELLED' ? l10n.orderCancelled : statusLabel(context, upper),
            style: TpText.bodyStrong(color: TpColors.late),
          ),
        ],
      );
    }

    final at = _flow.indexOf(upper == 'CONFIRMED' ? 'PENDING' : upper).clamp(0, _flow.length - 1);

    return Row(
      children: [
        for (var i = 0; i < _flow.length; i++) ...[
          if (i > 0) const SizedBox(width: 4),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AnimatedContainer(
                  duration: const Duration(milliseconds: 240),
                  curve: Curves.easeOut,
                  height: 4,
                  decoration: BoxDecoration(
                    color: i <= at ? TpColors.brand : TpColors.line,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  statusLabel(context, _flow[i]),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TpText.caption(
                    color: i == at ? TpColors.ink : (i < at ? TpColors.inkMuted : TpColors.inkFaint),
                  ).copyWith(fontWeight: i == at ? FontWeight.w700 : FontWeight.w500),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}

/// One garment on the order: its drawing, name and count, its price, and
/// its measurements laid out like a tailor's notebook, name over number.
class _ItemMeasurementCard extends StatelessWidget {
  final OrderItemDetail item;
  final AppSizes sizes;

  const _ItemMeasurementCard({required this.item, required this.sizes});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final name = item.garmentTypeName ?? '';
    final columns = sizes.sizeClass == AppSizeClass.small ? 3 : 4;

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: TpColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: TpColors.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(TpSpace.m, TpSpace.s, TpSpace.m, TpSpace.s),
            child: Row(
              children: [
                GarmentGlyph(name, size: 32, color: TpColors.ink),
                const SizedBox(width: TpSpace.s),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${name.isEmpty ? '—' : GarmentWords.garment(context, name)} × ${item.quantity}',
                        style: TpText.bodyStrong(),
                      ),
                      Text(
                        l10n.unitPriceTotalLabel(item.unitPrice.toString(), item.totalPrice.toString()),
                        style: TpText.caption(color: TpColors.inkMuted),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          if (item.description != null && item.description!.isNotEmpty)
            Padding(
              padding: const EdgeInsets.fromLTRB(TpSpace.m, 0, TpSpace.m, TpSpace.s),
              child: Text(item.description!, style: TpText.body(color: TpColors.inkMuted)),
            ),
          if (item.measurements.isNotEmpty) ...[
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
                      for (final m in item.measurements)
                        SizedBox(
                          width: w,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                GarmentWords.field(context, m.fieldName),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TpText.caption(color: TpColors.inkMuted),
                              ),
                              Text.rich(
                                TextSpan(
                                  children: [
                                    TextSpan(
                                      text: m.fieldValue.isEmpty ? '—' : InchFormat.show(m.fieldValue),
                                      style: TpText.figure(size: 20, weight: FontWeight.w700),
                                    ),
                                    if (m.fieldValue.isNotEmpty && m.unit.isNotEmpty)
                                      TextSpan(
                                        text: ' ${m.unit}',
                                        style: TpText.caption(color: TpColors.inkFaint),
                                      ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                    ],
                  );
                },
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _DeliveryAmountSheet extends StatefulWidget {
  final double balance;
  final AppSizes sizes;

  const _DeliveryAmountSheet({
    required this.balance,
    required this.sizes,
    this.title,
    this.confirmLabel,
    this.mustBePositive = false,
  });

  /// Default to the hand-over question and button.
  final String? title;
  final String? confirmLabel;

  /// Taking a payment needs some money; handing over may take none.
  final bool mustBePositive;

  @override
  State<_DeliveryAmountSheet> createState() => _DeliveryAmountSheetState();
}

class _DeliveryAmountSheetState extends State<_DeliveryAmountSheet> {
  late final TextEditingController _controller;
  String? _error;

  String _fmt(double v) => v == v.roundToDouble() ? v.toStringAsFixed(0) : v.toStringAsFixed(2);
  String _shown(double v) => NumberFormat.decimalPattern('en_IN').format(v);

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: _fmt(widget.balance));
    _controller.selection = TextSelection(baseOffset: 0, extentOffset: _controller.text.length);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _confirm() {
    final l10n = AppLocalizations.of(context)!;
    final value = double.tryParse(_controller.text.trim());

    if (value == null || value < 0 || (widget.mustBePositive && value == 0)) {
      setState(() => _error = l10n.errEnterValidAmount);
      return;
    }
    if (value > widget.balance) {
      setState(() => _error = l10n.errAmountMoreThanBalance);
      return;
    }
    Navigator.of(context).pop(value);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final sizes = widget.sizes;
    final typed = double.tryParse(_controller.text.trim()) ?? 0;
    final remaining = (widget.balance - typed).clamp(0, double.infinity);

    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
      child: Container(
        padding: EdgeInsets.fromLTRB(sizes.horizontalPadding, 20, sizes.horizontalPadding, 24),
        decoration: const BoxDecoration(
          color: AppColors.background,
          borderRadius: BorderRadius.only(topLeft: Radius.circular(28), topRight: Radius.circular(28)),
        ),
        child: SafeArea(
          top: false,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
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
                widget.title ?? l10n.deliveryAmountTitle,
                style: AppFonts.style(
                  color: AppColors.black,
                  fontSize: sizes.titleFontSize - 2,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                '${l10n.balanceDueLabel2}: ₹${_shown(widget.balance)}',
                style: AppFonts.style(color: AppColors.black.withValues(alpha: 0.55), fontSize: sizes.labelFontSize),
              ),
              SizedBox(height: sizes.cardSpacing * 1.2),
              Container(
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: _error != null ? Colors.red.shade400 : AppColors.black.withValues(alpha: 0.08),
                  ),
                ),
                child: TextField(
                  controller: _controller,
                  autofocus: true,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  onChanged: (_) => setState(() => _error = null),
                  onSubmitted: (_) => _confirm(),
                  style: AppFonts.style(
                    color: AppColors.black,
                    fontSize: sizes.labelFontSize + 6,
                    fontWeight: FontWeight.w800,
                  ),
                  decoration: InputDecoration(
                    labelText: l10n.amountReceivedLabel,
                    prefixIcon: Icon(Icons.currency_rupee_rounded, color: AppColors.primaryDark),
                    border: InputBorder.none,
                    contentPadding: const EdgeInsets.symmetric(vertical: 14, horizontal: 12),
                  ),
                ),
              ),
              if (_error != null) ...[
                const SizedBox(height: 6),
                Text(
                  _error!,
                  style: AppFonts.style(color: Colors.red.shade600, fontSize: sizes.labelFontSize - 1),
                ),
              ] else if (remaining > 0) ...[
                const SizedBox(height: 6),
                Text(
                  '${l10n.balanceDueLabel2}: ₹${_shown(remaining.toDouble())}',
                  style: AppFonts.style(
                    color: Colors.orange.shade700,
                    fontSize: sizes.labelFontSize - 1,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
              SizedBox(height: sizes.cardSpacing * 1.4),
              Material(
                color: Colors.transparent,
                borderRadius: BorderRadius.circular(16),
                child: InkWell(
                  borderRadius: BorderRadius.circular(16),
                  onTap: _confirm,
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(vertical: 15),
                    decoration: BoxDecoration(color: AppColors.primary, borderRadius: BorderRadius.circular(16)),
                    child: Center(
                      child: Text(
                        widget.confirmLabel ?? l10n.confirmDeliveredButton,
                        style: AppFonts.style(
                          color: AppColors.white,
                          fontSize: sizes.labelFontSize + 1,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// The order under its pass: where it stands and its next step, who it's for,
// what's being stitched and how, the photo, the facts, and notes.
// ---------------------------------------------------------------------------
class _OrderBody extends StatelessWidget {
  const _OrderBody({required this.order, required this.sizes, required this.onChanged, required this.onChangeStatus});

  final OrderDetailModel order;
  final AppSizes sizes;
  final VoidCallback onChanged;
  final VoidCallback onChangeStatus;

  String _date(BuildContext context, String iso) {
    final d = DateTime.tryParse(iso)?.toLocal();
    return d == null ? '—' : DateFormat.yMMMd(Localizations.localeOf(context).toLanguageTag()).format(d);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final finished = const {'DELIVERED', 'CANCELLED', 'RETURNED'}.contains(order.status.toUpperCase());
    final customer = order.customer;
    final priority = switch (order.priority.toUpperCase()) {
      'LOW' => l10n.priorityLow,
      'HIGH' => l10n.priorityHigh,
      'URGENT' => l10n.priorityUrgent,
      _ => l10n.priorityNormal,
    };

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(TpSpace.gutter, TpSpace.l, TpSpace.gutter, 0),
          child: _StatusTimeline(current: order.status, sizes: sizes),
        ),
        if (!finished)
          Padding(
            padding: const EdgeInsets.fromLTRB(TpSpace.gutter, TpSpace.m, TpSpace.xs, 0),
            child: Row(
              children: [
                Expanded(
                  child: NextStepButton(
                    order: OrderStep(
                      id: order.id,
                      number: order.orderNumber,
                      status: order.status,
                      balance: double.tryParse(order.balanceAmount) ?? 0,
                      customerName: customer?.name ?? '',
                      customerMobile: customer?.mobileNumber ?? '',
                    ),
                    onChanged: onChanged,
                  ),
                ),
                TextButton(onPressed: onChangeStatus, child: Text(l10n.changeStatusLabel)),
              ],
            ),
          ),
        if (customer != null) ...[
          SectionLabel(l10n.sectionCustomer),
          GroupedRows(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(TpSpace.gutter, TpSpace.s, TpSpace.xs, TpSpace.s),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(customer.name, style: TpText.bodyStrong()),
                          Text(
                            customer.mobileNumber,
                            style: TpText.figure(size: 15, weight: FontWeight.w500, color: TpColors.inkMuted),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      tooltip: l10n.callAction,
                      onPressed: () => callNumber(customer.mobileNumber),
                      icon: const Icon(Icons.call_outlined, color: TpColors.brand),
                    ),
                    IconButton(
                      tooltip: l10n.whatsappAction,
                      onPressed: () => openWhatsApp(context, customer.mobileNumber, ''),
                      icon: const Icon(Icons.chat_outlined, color: TpColors.brand),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
        _MoneySection(order: order, onChanged: onChanged),
        if (!order.isQuickOrder) ...[
          SectionLabel(
            l10n.itemsAndMeasurementsLabel,
            trailing: order.items.isEmpty
                ? null
                : TextButton.icon(
                    onPressed: () => _shareMeasurementPdf(context, order),
                    icon: const Icon(Icons.ios_share_rounded, size: 20),
                    label: Text(l10n.shareLabel),
                  ),
          ),
          if (order.items.isEmpty)
            EmptyNote(icon: Icons.checkroom_outlined, title: l10n.noItemsForOrder)
          else
            for (final item in order.items)
              Padding(
                padding: const EdgeInsets.fromLTRB(TpSpace.m, 0, TpSpace.m, TpSpace.s),
                child: _ItemMeasurementCard(item: item, sizes: sizes),
              ),
        ],
        if ((order.referenceImagePath ?? '').isNotEmpty) ...[
          SectionLabel(
            l10n.sectionReferencePhoto,
            trailing: order.isQuickOrder
                ? TextButton.icon(
                    onPressed: () => _shareSlipImage(context, order),
                    icon: const Icon(Icons.ios_share_rounded, size: 20),
                    label: Text(l10n.shareLabel),
                  )
                : null,
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: TpSpace.m),
            child: _ReferencePhotoCard(imagePath: order.referenceImagePath, sizes: sizes),
          ),
        ],
        SectionLabel(l10n.orderDetailsLabel),
        GroupedRows(
          children: [
            FactRow(label: l10n.orderDateLabel, value: _date(context, order.orderDate)),
            FactRow(label: l10n.deliveryLabel, value: _date(context, order.deliveryDate)),
            FactRow(
              label: l10n.priorityLabel,
              value: priority,
              valueColor: order.priority.toUpperCase() == 'URGENT' ? TpColors.late : null,
            ),
            if ((double.tryParse(order.discountAmount) ?? 0) > 0)
              FactRow(label: l10n.discountLabel, value: '₹${order.discountAmount}'),
            if (order.assignedUser != null) FactRow(label: l10n.assignedToLabel, value: order.assignedUser!.name),
          ],
        ),
        if ((order.notes ?? '').trim().isNotEmpty) ...[
          SectionLabel(l10n.sectionNotes),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: TpSpace.gutter),
            child: Text(order.notes!.trim(), style: TpText.body()),
          ),
        ],
      ],
    );
  }
}

Future<void> _shareMeasurementPdf(BuildContext context, OrderDetailModel order) async {
  final l10n = AppLocalizations.of(context)!;
  showDialog(
    context: context,
    barrierDismissible: false,
    builder: (_) => const Center(child: CircularProgressIndicator()),
  );

  try {
    final repository = OrderRepository(ApiClient());
    final Uint8List bytes = await repository.getMeasurementPdf(order.id);

    if (context.mounted) Navigator.of(context).pop();

    if (context.mounted) {
      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => MeasurementPdfScreen(pdfBytes: bytes, orderNumber: order.orderNumber),
        ),
      );
    }
  } catch (e) {
    if (context.mounted) Navigator.of(context).pop(); // close loading dialog
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(l10n.failedToLoadMeasurementPdf),
          backgroundColor: Colors.red.shade600,
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }
}

/// What the order costs, what's been paid and what's owed, with a way to
/// take money at any time — not only at hand-over.
class _MoneySection extends StatelessWidget {
  const _MoneySection({required this.order, required this.onChanged});

  final OrderDetailModel order;
  final VoidCallback onChanged;

  String _rs(String v) => '₹${NumberFormat.decimalPattern('en_IN').format(double.tryParse(v) ?? 0)}';

  Future<void> _take(BuildContext context) async {
    final l10n = AppLocalizations.of(context)!;
    final balance = double.tryParse(order.balanceAmount) ?? 0;
    final amount = await showModalBottomSheet<double>(
      showDragHandle: false,
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _DeliveryAmountSheet(
        balance: balance,
        sizes: AppSizes.of(context),
        title: l10n.takePaymentTitle,
        confirmLabel: l10n.savePaymentButton,
        mustBePositive: true,
      ),
    );
    if (amount == null || amount <= 0 || !context.mounted) return;
    final messenger = ScaffoldMessenger.of(context);
    try {
      await OrderRepository(ApiClient()).recordPayment(order.id, amount);
      HapticFeedback.mediumImpact();
      messenger.showSnackBar(SnackBar(content: Text(l10n.paymentSaved)));
      onChanged();
    } catch (e) {
      messenger.showSnackBar(SnackBar(content: Text(e.toString())));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final balance = double.tryParse(order.balanceAmount) ?? 0;
    final open = !const {'CANCELLED', 'RETURNED'}.contains(order.status.toUpperCase());
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionLabel(l10n.wizStepMoney),
        GroupedRows(
          children: [
            FactRow(label: l10n.wizTotal, value: _rs(order.totalAmount)),
            FactRow(label: l10n.paidSoFarLabel, value: _rs(order.advanceAmount)),
            FactRow(
              label: l10n.wizBalance,
              value: balance > 0 ? _rs(order.balanceAmount) : l10n.fullyPaid,
              valueColor: balance > 0 ? TpColors.brass : TpColors.statusReady,
            ),
            if (open && balance > 0)
              InkWell(
                onTap: () => _take(context),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(TpSpace.m, TpSpace.s, TpSpace.m, TpSpace.s),
                  child: Row(
                    children: [
                      const Icon(Icons.currency_rupee_rounded, color: TpColors.brand),
                      const SizedBox(width: TpSpace.m),
                      Expanded(child: Text(l10n.takePaymentAction, style: TpText.bodyStrong(color: TpColors.brand))),
                      const Icon(Icons.chevron_right_rounded, color: TpColors.inkFaint),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ],
    );
  }
}

Future<double?> _askDeliveryAmount(BuildContext context, OrderDetailModel order) {
  return showModalBottomSheet<double>(
    showDragHandle: false,
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (_) =>
        _DeliveryAmountSheet(balance: double.tryParse(order.balanceAmount) ?? 0, sizes: AppSizes.of(context)),
  );
}

Future<void> _shareSlipImage(BuildContext context, OrderDetailModel order) async {
  final l10n = AppLocalizations.of(context)!;
  final url = order.referenceImagePath;
  if (url == null || url.isEmpty) return;

  showDialog(
    context: context,
    barrierDismissible: false,
    builder: (_) => const Center(child: CircularProgressIndicator()),
  );

  try {
    final dir = await getTemporaryDirectory();
    final ext = Uri.parse(url).path.contains('.') ? Uri.parse(url).path.split('.').last : 'jpg';
    final filePath = '${dir.path}/slip_${order.orderNumber}.$ext';

    await Dio().download(url, filePath);

    if (context.mounted) Navigator.of(context).pop(); // loader band

    await SharePlus.instance.share(
      ShareParams(files: [XFile(filePath)], text: '${order.orderNumber} - ${order.customer?.name ?? ''}'),
    );
  } catch (_) {
    if (context.mounted) Navigator.of(context).pop(); // loader band
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(l10n.photoUnavailable),
          backgroundColor: Colors.red.shade600,
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }
}
