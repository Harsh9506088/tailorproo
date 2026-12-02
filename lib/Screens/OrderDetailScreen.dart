import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import '../Constants/GarmentColors.dart';
import 'Order/OrderModeDialog/OrderModeDialog.dart';
import 'Order/Screens/MeasurementPdfScreen.dart';
import '../AppColors.dart';
import '../Constants/AppSizeClass.dart';
import '../core/network/api_client.dart';
import '../l10n/app_localizations.dart';
import 'Order/Bloc/OrderDetailBloc.dart';
import 'Order/Bloc/OrderDetailEvent.dart';
import 'Order/Bloc/OrderDetailState.dart';
import 'Order/Data/Models/OrderModel.dart';
import 'Order/Data/Repository/OrderRepository.dart';
import 'CreateOrderScreen.dart';
import 'Order/Screens/OrderListScreen.dart';

// ---------------------------------------------------------------------------
// Order Detail Screen — backed by GET /orders/{id}. Shows status, full
// order info, every item with its measurements, amount breakdown, notes,
// and assigned staff. "Edit" in the header opens CreateOrderScreen
// pre-filled for this order.
// ---------------------------------------------------------------------------

class OrderDetailScreen extends StatelessWidget {
  final int orderId;

  const OrderDetailScreen({super.key, required this.orderId});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) =>
          OrderDetailBloc(OrderRepository(ApiClient()))
            ..add(OrderDetailRequested(orderId)),
      child: const _OrderDetailScreenBody(),
    );
  }
}

class _OrderDetailScreenBody extends StatelessWidget {
  const _OrderDetailScreenBody();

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
          backgroundColor: AppColors.background,
          body: BlocConsumer<OrderDetailBloc, OrderDetailState>(
            listenWhen: (previous, current) =>
                previous.errorMessage != current.errorMessage,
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
                            state.errorMessage ?? l10n.failedToLoadOrderDetail,
                            textAlign: TextAlign.center,
                            style: GoogleFonts.inter(
                              color: AppColors.black.withValues(alpha: 0.6),
                            ),
                          ),
                          const SizedBox(height: 16),
                          TextButton(
                            onPressed: () =>
                                context.read<OrderDetailBloc>().add(
                                  OrderDetailRequested((state.order?.id) ?? 0),
                                ),
                            child: Text(
                              l10n.retry,
                              style: GoogleFonts.inter(
                                color: AppColors.primaryDark,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                          const SizedBox(height: 8),
                          TextButton(
                            onPressed: () => Navigator.of(context).maybePop(),
                            child: Text(
                              l10n.goBack,
                              style: GoogleFonts.inter(
                                color: AppColors.black.withValues(alpha: 0.5),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }
                // covers loading, initial, or any other status while order is still null
                return const Center(
                  child: SpinKitWave(color: AppColors.primary, size: 36),
                );
              }

              final order = state.order!;

              return Stack(
                children: [
                  Column(
                    children: [
                      _Header(
                        sizes: sizes,
                        order: order,
                        onEdit: () => _openEdit(context, order),
                      ),
                      Expanded(
                        child: SafeArea(
                          top: false,
                          bottom: false,
                          child: Center(
                            child: ConstrainedBox(
                              constraints: BoxConstraints(maxWidth: maxWidth),
                              child: RefreshIndicator(
                                color: AppColors.primary,
                                onRefresh: () async {
                                  context.read<OrderDetailBloc>().add(
                                    OrderDetailRequested(order.id),
                                  );
                                  await Future.delayed(
                                    const Duration(milliseconds: 300),
                                  );
                                },
                                child: SingleChildScrollView(
                                  physics:
                                      const AlwaysScrollableScrollPhysics(),
                                  padding: EdgeInsets.fromLTRB(
                                    sizes.horizontalPadding,
                                    sizes.cardSpacing * 1.3,
                                    sizes.horizontalPadding,
                                    sizes.cardSpacing * 3,
                                  ),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      _SectionLabel(
                                        text: l10n.orderDetailStatusLabel,
                                        sizes: sizes,
                                      ),
                                      SizedBox(height: sizes.cardSpacing * 0.7),
                                      _StatusTimeline(
                                        current: order.status,
                                        sizes: sizes,
                                      ),
                                      SizedBox(height: sizes.cardSpacing * 2),

                                      _SectionLabel(
                                        text: l10n.orderDetailsLabel,
                                        sizes: sizes,
                                      ),
                                      SizedBox(height: sizes.cardSpacing * 0.7),
                                      _OrderInfoGrid(
                                        order: order,
                                        sizes: sizes,
                                      ),
                                      SizedBox(height: sizes.cardSpacing * 2),

                                      _SectionLabel(
                                        text: l10n.sectionCustomer,
                                        sizes: sizes,
                                      ),
                                      SizedBox(height: sizes.cardSpacing * 0.7),
                                      _CustomerCard(
                                        customer: order.customer,
                                        sizes: sizes,
                                      ),
                                      SizedBox(height: sizes.cardSpacing * 2),

                                      Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.spaceBetween,
                                        children: [
                                          _SectionLabel(
                                            text: l10n.sectionReferencePhoto,
                                            sizes: sizes,
                                          ),
                                          // Quick order: slip photo share
                                          if (order.isQuickOrder &&
                                              (order.referenceImagePath ?? '')
                                                  .isNotEmpty)
                                            _ShareMeasurementChip(
                                              sizes: sizes,
                                              onTap: () => _shareSlipImage(
                                                context,
                                                order,
                                              ),
                                            ),
                                        ],
                                      ),
                                      SizedBox(height: sizes.cardSpacing * 0.7),
                                      _ReferencePhotoCard(
                                        imagePath: order.referenceImagePath,
                                        sizes: sizes,
                                      ),
                                      SizedBox(height: sizes.cardSpacing * 2),

                                      // Items & Measurements: sirf normal order me
                                      if (!order.isQuickOrder) ...[
                                        Row(
                                          mainAxisAlignment:
                                              MainAxisAlignment.spaceBetween,
                                          children: [
                                            _SectionLabel(
                                              text: l10n
                                                  .itemsAndMeasurementsLabel,
                                              sizes: sizes,
                                            ),
                                            _ShareMeasurementChip(
                                              sizes: sizes,
                                              onTap: () => _shareMeasurementPdf(
                                                context,
                                                order,
                                              ),
                                            ),
                                          ],
                                        ),
                                        SizedBox(
                                          height: sizes.cardSpacing * 0.7,
                                        ),
                                        if (order.items.isEmpty)
                                          _EmptyStateCard(
                                            icon: Icons.checkroom_outlined,
                                            text: l10n.noItemsForOrder,
                                            sizes: sizes,
                                          )
                                        else
                                          for (
                                            int i = 0;
                                            i < order.items.length;
                                            i++
                                          ) ...[
                                            _ItemMeasurementCard(
                                              item: order.items[i],
                                              sizes: sizes,
                                            ),
                                            if (i != order.items.length - 1)
                                              SizedBox(
                                                height: sizes.cardSpacing * 0.8,
                                              ),
                                          ],
                                        SizedBox(height: sizes.cardSpacing * 2),
                                      ],
                                      SizedBox(height: sizes.cardSpacing * 2),

                                      _SectionLabel(
                                        text: l10n.amountLabel,
                                        sizes: sizes,
                                      ),
                                      SizedBox(height: sizes.cardSpacing * 0.7),
                                      _AmountCard(
                                        total: order.totalAmount,
                                        advance: order.advanceAmount,
                                        balance: order.balanceAmount,
                                        discount: order.discountAmount,
                                        sizes: sizes,
                                      ),
                                      SizedBox(height: sizes.cardSpacing * 2),

                                      if (order.assignedUser != null) ...[
                                        _SectionLabel(
                                          text: l10n.assignedToLabel,
                                          sizes: sizes,
                                        ),
                                        SizedBox(
                                          height: sizes.cardSpacing * 0.7,
                                        ),
                                        _AssignedUserCard(
                                          user: order.assignedUser!,
                                          sizes: sizes,
                                        ),
                                        SizedBox(height: sizes.cardSpacing * 2),
                                      ],

                                      _SectionLabel(
                                        text: l10n.sectionNotes,
                                        sizes: sizes,
                                      ),
                                      SizedBox(height: sizes.cardSpacing * 0.7),
                                      _NotesCard(
                                        notes: order.notes,
                                        sizes: sizes,
                                      ),
                                      SizedBox(height: sizes.cardSpacing * 0.7),
                                      if (![
                                        'DELIVERED',
                                        'CANCELLED',
                                      ].contains(order.status.toUpperCase()))
                                        _StatusBottomBar(
                                          sizes: sizes,
                                          maxWidth: maxWidth,
                                          status: order.status,
                                          onTap: () => _showChangeStatusSheet(
                                            context,
                                            order,
                                          ),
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
                  if (state.isUpdatingStatus)
                    Container(
                      color: Colors.black.withValues(alpha: 0.35),
                      child: const Center(
                        child: SpinKitWave(color: AppColors.primary, size: 36),
                      ),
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
      return _EmptyStateCard(
        icon: Icons.image_outlined,
        text: l10n.noReferencePhotoForOrder,
        sizes: sizes,
      );
    }

    return ClipRRect(
      borderRadius: BorderRadius.circular(18),
      child: GestureDetector(
        onTap: () => _openFullScreen(context, imagePath!),
        child: AspectRatio(
          aspectRatio: 16 / 10,
          child: Image.network(
            imagePath!,
            fit: BoxFit.cover,
            loadingBuilder: (context, child, progress) {
              if (progress == null) return child;
              return Container(
                color: AppColors.surface,
                child: const Center(
                  child: SpinKitWave(color: AppColors.primary, size: 28),
                ),
              );
            },
            errorBuilder: (context, error, stackTrace) => Container(
              color: AppColors.surface,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.broken_image_outlined,
                    color: AppColors.black.withValues(alpha: 0.3),
                    size: sizes.iconSize,
                  ),
                  const SizedBox(height: 6),
                  Text(
                    l10n.photoUnavailable,
                    style: GoogleFonts.inter(
                      color: AppColors.black.withValues(alpha: 0.4),
                      fontSize: sizes.labelFontSize - 2,
                    ),
                  ),
                ],
              ),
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
            child: InteractiveViewer(
              child: Image.network(url, fit: BoxFit.contain),
            ),
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Compact "Share" chip next to the Items & Measurements label — small,
// contextual, right where the measurements live.
// ---------------------------------------------------------------------------
class _ShareMeasurementChip extends StatelessWidget {
  final AppSizes sizes;
  final VoidCallback onTap;

  const _ShareMeasurementChip({required this.sizes, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Material(
      color: Colors.transparent,
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
          decoration: BoxDecoration(
            color: AppColors.primary.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.share_rounded,
                color: AppColors.primaryDark,
                size: sizes.labelFontSize + 2,
              ),
              const SizedBox(width: 5),
              Text(
                l10n.shareLabel,
                style: GoogleFonts.inter(
                  color: AppColors.primaryDark,
                  fontSize: sizes.labelFontSize - 1,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

Future<void> _shareMeasurementPdf(
  BuildContext context,
  OrderDetailModel order,
) async {
  final l10n = AppLocalizations.of(context)!;
  showDialog(
    context: context,
    barrierDismissible: false,
    builder: (_) =>
        const Center(child: SpinKitWave(color: AppColors.primary, size: 36)),
  );

  try {
    final repository = OrderRepository(ApiClient());
    final Uint8List bytes = await repository.getMeasurementPdf(order.id);

    if (context.mounted) Navigator.of(context).pop();

    if (context.mounted) {
      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => MeasurementPdfScreen(
            pdfBytes: bytes,
            orderNumber: order.orderNumber,
          ),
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

// Quick order ki slip ka photo download karke share sheet kholta hai.
Future<void> _shareSlipImage(
  BuildContext context,
  OrderDetailModel order,
) async {
  final l10n = AppLocalizations.of(context)!;
  final url = order.referenceImagePath;
  if (url == null || url.isEmpty) return;

  showDialog(
    context: context,
    barrierDismissible: false,
    builder: (_) =>
        const Center(child: SpinKitWave(color: AppColors.primary, size: 36)),
  );

  try {
    final dir = await getTemporaryDirectory();
    final ext = Uri.parse(url).path.contains('.')
        ? Uri.parse(url).path.split('.').last
        : 'jpg';
    final filePath = '${dir.path}/slip_${order.orderNumber}.$ext';

    await Dio().download(url, filePath);

    if (context.mounted) Navigator.of(context).pop(); // loader band

    await SharePlus.instance.share(
      ShareParams(
        files: [XFile(filePath)],
        text: '${order.orderNumber} - ${order.customer?.name ?? ''}',
      ),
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

// ---------------------------------------------------------------------------
// Header — order number, status, priority, edit button.
// ---------------------------------------------------------------------------
class _Header extends StatelessWidget {
  final AppSizes sizes;
  final OrderDetailModel order;
  final VoidCallback onEdit;

  const _Header({
    required this.sizes,
    required this.order,
    required this.onEdit,
  });

  @override
  Widget build(BuildContext context) {
    final topInset = MediaQuery.of(context).padding.top;
    final color = statusColor(order.status);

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
          22,
        ),
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: AppColors.headerGradient,
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: Row(
          children: [
            InkWell(
              borderRadius: BorderRadius.circular(30),
              onTap: () => Navigator.of(context).pop(true),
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
            SizedBox(width: sizes.cardSpacing),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    order.orderNumber,
                    style: GoogleFonts.inter(
                      color: AppColors.primary,
                      fontSize: sizes.titleFontSize,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Container(
                        width: 7,
                        height: 7,
                        decoration: BoxDecoration(
                          color: color,
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 6),
                      Text(
                        statusLabel(order.status),
                        style: GoogleFonts.inter(
                          color: Colors.white.withValues(alpha: 0.85),
                          fontSize: sizes.labelFontSize,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          order.priority,
                          style: GoogleFonts.inter(
                            color: Colors.white,
                            fontSize: sizes.labelFontSize - 3,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            InkWell(
              borderRadius: BorderRadius.circular(30),
              onTap: onEdit,
              child: Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.15),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.edit_rounded,
                  color: Colors.white,
                  size: sizes.iconSize * 0.5,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  final String text;
  final AppSizes sizes;

  const _SectionLabel({required this.text, required this.sizes});

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: GoogleFonts.inter(
        color: AppColors.black,
        fontSize: sizes.labelFontSize + 2,
        fontWeight: FontWeight.w700,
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

  const _StatusOptionTile({
    required this.status,
    required this.isSelected,
    required this.sizes,
    required this.onTap,
  });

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
            color: isSelected
                ? AppColors.primary.withValues(alpha: 0.08)
                : AppColors.surface,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: isSelected
                  ? AppColors.primary.withValues(alpha: 0.5)
                  : AppColors.black.withValues(alpha: 0.06),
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
                  statusLabel(status),
                  style: GoogleFonts.inter(
                    color: AppColors.black,
                    fontSize: sizes.labelFontSize + 1,
                    fontWeight: isSelected ? FontWeight.w800 : FontWeight.w600,
                  ),
                ),
              ),
              if (isSelected)
                Icon(
                  Icons.check_circle_rounded,
                  color: AppColors.primaryDark,
                  size: sizes.iconSize * 0.45,
                ),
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
Future<void> _showChangeStatusSheet(
  BuildContext context,
  OrderDetailModel order,
) async {
  final sizes = AppSizes.of(context);
  final l10n = AppLocalizations.of(context)!;
  final bloc = context.read<OrderDetailBloc>();
  const statuses = [
    'PENDING',
    'IN_PROGRESS',
    'READY',
    'DELIVERED',
    'CANCELLED',
  ];
  final currentStatus = order.status.toUpperCase();

  await showModalBottomSheet<void>(
    context: context,
    backgroundColor: Colors.transparent,
    builder: (sheetContext) {
      return Container(
        padding: EdgeInsets.fromLTRB(
          sizes.horizontalPadding,
          20,
          sizes.horizontalPadding,
          24,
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
                style: GoogleFonts.inter(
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
                      bloc.add(
                        OrderStatusChangeRequested(order.id, s, amount: amount),
                      );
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

  const _EmptyStateCard({
    required this.icon,
    required this.text,
    required this.sizes,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.black.withValues(alpha: 0.05)),
      ),
      child: Row(
        children: [
          Icon(
            icon,
            color: AppColors.black.withValues(alpha: 0.3),
            size: sizes.iconSize * 0.5,
          ),
          SizedBox(width: sizes.cardSpacing * 0.7),
          Expanded(
            child: Text(
              text,
              style: GoogleFonts.inter(
                color: AppColors.black.withValues(alpha: 0.45),
                fontSize: sizes.labelFontSize,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Status timeline — driven by the real status string, mapped against the
// canonical order of statuses used across the app.
// ---------------------------------------------------------------------------
class _StatusTimeline extends StatelessWidget {
  final String current;
  final AppSizes sizes;

  const _StatusTimeline({required this.current, required this.sizes});

  static const _flow = ['PENDING', 'IN_PROGRESS', 'READY', 'DELIVERED'];

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    if (current.toUpperCase() == 'CANCELLED') {
      return Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.red.shade50,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: Colors.red.shade200),
        ),
        child: Row(
          children: [
            Icon(Icons.cancel_rounded, color: Colors.red.shade600),
            const SizedBox(width: 10),
            Text(
              l10n.orderCancelled,
              style: GoogleFonts.inter(
                color: Colors.red.shade600,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      );
    }

    final currentIndex = _flow
        .indexOf(current.toUpperCase())
        .clamp(0, _flow.length - 1);

    return Container(
      padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 10),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.black.withValues(alpha: 0.05)),
      ),
      child: Row(
        children: [
          for (int i = 0; i < _flow.length; i++) ...[
            _StageDot(
              label: statusLabel(_flow[i]),
              color: statusColor(_flow[i]),
              done: i <= currentIndex,
              isCurrent: i == currentIndex,
              sizes: sizes,
            ),
            if (i != _flow.length - 1)
              Expanded(
                child: Container(
                  height: 2,
                  margin: const EdgeInsets.symmetric(horizontal: 2),
                  color: i < currentIndex
                      ? AppColors.primary.withValues(alpha: 0.6)
                      : AppColors.black.withValues(alpha: 0.08),
                ),
              ),
          ],
        ],
      ),
    );
  }
}

class _StageDot extends StatelessWidget {
  final String label;
  final Color color;
  final bool done;
  final bool isCurrent;
  final AppSizes sizes;

  const _StageDot({
    required this.label,
    required this.color,
    required this.done,
    required this.isCurrent,
    required this.sizes,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: isCurrent ? 30 : 24,
          height: isCurrent ? 30 : 24,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: done ? color : AppColors.background,
            border: Border.all(
              color: done ? color : AppColors.black.withValues(alpha: 0.15),
              width: isCurrent ? 2.4 : 1.4,
            ),
          ),
          child: done
              ? Icon(
                  Icons.check_rounded,
                  size: isCurrent ? 17 : 14,
                  color: Colors.white,
                )
              : null,
        ),
        const SizedBox(height: 6),
        SizedBox(
          width: 62,
          child: Text(
            label,
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: GoogleFonts.inter(
              fontSize: sizes.labelFontSize - 4,
              fontWeight: isCurrent ? FontWeight.w700 : FontWeight.w500,
              color: isCurrent
                  ? AppColors.black
                  : AppColors.black.withValues(alpha: 0.4),
            ),
          ),
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// Order info grid — Order#, Order Date, Delivery Date, Priority.
// ---------------------------------------------------------------------------
class _OrderInfoGrid extends StatelessWidget {
  final OrderDetailModel order;
  final AppSizes sizes;

  const _OrderInfoGrid({required this.order, required this.sizes});

  String _fmt(String iso) {
    if (iso.isEmpty) return '—';
    try {
      final d = DateTime.parse(iso).toLocal();
      const months = [
        'Jan',
        'Feb',
        'Mar',
        'Apr',
        'May',
        'Jun',
        'Jul',
        'Aug',
        'Sep',
        'Oct',
        'Nov',
        'Dec',
      ];
      return '${d.day} ${months[d.month - 1]} ${d.year}';
    } catch (_) {
      return iso;
    }
  }

  String _dueLabel(AppLocalizations l10n) {
    try {
      final d = DateTime.parse(order.deliveryDate).toLocal();
      final now = DateTime.now();
      final diff = DateTime(
        d.year,
        d.month,
        d.day,
      ).difference(DateTime(now.year, now.month, now.day)).inDays;
      if (diff == 0) return l10n.dueToday;
      if (diff == 1) return l10n.dueTomorrow;
      if (diff < 0) return l10n.overdueByDays(-diff);
      return l10n.dueInDays(diff);
    } catch (_) {
      return _fmt(order.deliveryDate);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final dueText = _dueLabel(l10n);
    final isOverdue =
        order.status.toUpperCase() != 'DELIVERED' &&
        dueText.contains(
          l10n.overdueByDays(0).replaceAll('0', '').trim().isEmpty
              ? 'overdue'
              : dueText,
        ); // fallback guard, see isOverdue2 below
    final columns = sizes.sizeClass == AppSizeClass.small ? 2 : 4;

    final tiles = [
      _InfoTile(
        icon: Icons.tag_rounded,
        label: l10n.orderNumberLabel,
        value: order.orderNumber,
        sizes: sizes,
      ),
      _InfoTile(
        icon: Icons.event_available_rounded,
        label: l10n.orderDateLabel,
        value: _fmt(order.orderDate),
        sizes: sizes,
      ),
      _InfoTile(
        icon: Icons.event_rounded,
        label: l10n.deliveryLabel,
        value: dueText,
        valueColor: _isOverdue(order, dueText) ? Colors.redAccent : null,
        sizes: sizes,
      ),
      _InfoTile(
        icon: Icons.flag_rounded,
        label: l10n.priorityLabel,
        value: order.priority,
        sizes: sizes,
      ),
    ];

    return GridView.count(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisCount: columns,
      crossAxisSpacing: sizes.cardSpacing * 0.6,
      mainAxisSpacing: sizes.cardSpacing * 0.6,
      childAspectRatio: columns == 2 ? 2.1 : 1.5,
      children: tiles,
    );
  }

  // Determines overdue purely from the actual date diff, independent of
  // locale text — avoids matching against translated strings.
  bool _isOverdue(OrderDetailModel order, String _) {
    if (order.status.toUpperCase() == 'DELIVERED') return false;
    try {
      final d = DateTime.parse(order.deliveryDate).toLocal();
      final now = DateTime.now();
      final diff = DateTime(
        d.year,
        d.month,
        d.day,
      ).difference(DateTime(now.year, now.month, now.day)).inDays;
      return diff < 0;
    } catch (_) {
      return false;
    }
  }
}

class _InfoTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color? valueColor;
  final AppSizes sizes;

  const _InfoTile({
    required this.icon,
    required this.label,
    required this.value,
    this.valueColor,
    required this.sizes,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.black.withValues(alpha: 0.05)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, color: AppColors.primaryDark, size: sizes.iconSize * 0.42),
          const SizedBox(height: 6),
          Text(
            label,
            style: GoogleFonts.inter(
              fontSize: sizes.labelFontSize - 3,
              color: AppColors.black.withValues(alpha: 0.45),
              fontWeight: FontWeight.w600,
            ),
          ),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: GoogleFonts.inter(
              fontSize: sizes.labelFontSize + 1,
              color: valueColor ?? AppColors.black,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Customer card.
// ---------------------------------------------------------------------------
class _CustomerCard extends StatelessWidget {
  final OrderCustomerSummary? customer;
  final AppSizes sizes;

  const _CustomerCard({required this.customer, required this.sizes});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    if (customer == null) {
      return _EmptyStateCard(
        icon: Icons.person_outline_rounded,
        text: l10n.noCustomerInfoAvailable,
        sizes: sizes,
      );
    }

    final hasImage = customer!.image != null && customer!.image!.isNotEmpty;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.black.withValues(alpha: 0.05)),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: sizes.iconSize * 0.5,
            backgroundColor: AppColors.primary.withValues(alpha: 0.15),
            backgroundImage: hasImage ? NetworkImage(customer!.image!) : null,
            child: hasImage
                ? null
                : Text(
                    customer!.name.isNotEmpty
                        ? customer!.name[0].toUpperCase()
                        : '?',
                    style: GoogleFonts.inter(
                      color: AppColors.primaryDark,
                      fontWeight: FontWeight.w700,
                      fontSize: sizes.labelFontSize + 2,
                    ),
                  ),
          ),
          SizedBox(width: sizes.cardSpacing),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  customer!.name,
                  style: GoogleFonts.inter(
                    color: AppColors.black,
                    fontWeight: FontWeight.w700,
                    fontSize: sizes.labelFontSize + 1,
                  ),
                ),
                Text(
                  customer!.mobileNumber,
                  style: GoogleFonts.inter(
                    color: AppColors.black.withValues(alpha: 0.55),
                    fontSize: sizes.labelFontSize - 1,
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

// ---------------------------------------------------------------------------
// One card per order item — quantity, price, and every measurement.
// ---------------------------------------------------------------------------
class _ItemMeasurementCard extends StatelessWidget {
  final OrderItemDetail item;
  final AppSizes sizes;

  const _ItemMeasurementCard({required this.item, required this.sizes});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final columns = sizes.sizeClass == AppSizeClass.small ? 2 : 3;
    final color = GarmentColors.colorFor(item.garmentTypeName ?? '');
    final darkColor = GarmentColors.darken(color);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.06),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: color.withValues(alpha: 0.35)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.checkroom_rounded,
                color: darkColor,
                size: sizes.iconSize * 0.5,
              ),
              SizedBox(width: sizes.cardSpacing * 0.6),
              Expanded(
                child: Text(
                  item.garmentTypeName ?? 'Item',
                  style: GoogleFonts.inter(
                    color: AppColors.black,
                    fontSize: sizes.labelFontSize + 1,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  'x${item.quantity}',
                  style: GoogleFonts.inter(
                    color: darkColor,
                    fontSize: sizes.labelFontSize - 1,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: sizes.cardSpacing * 0.5),
          Row(
            children: [
              Text(
                l10n.unitPriceTotalLabel(
                  item.unitPrice.toString(),
                  item.totalPrice.toString(),
                ),
                style: GoogleFonts.inter(
                  color: AppColors.black.withValues(alpha: 0.55),
                  fontSize: sizes.labelFontSize - 1,
                ),
              ),
            ],
          ),
          if (item.description != null && item.description!.isNotEmpty) ...[
            const SizedBox(height: 4),
            Text(
              item.description!,
              style: GoogleFonts.inter(
                color: AppColors.black.withValues(alpha: 0.45),
                fontSize: sizes.labelFontSize - 2,
                fontStyle: FontStyle.italic,
              ),
            ),
          ],
          if (item.measurements.isNotEmpty) ...[
            SizedBox(height: sizes.cardSpacing * 0.8),
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: item.measurements.length,
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: columns,
                crossAxisSpacing: sizes.cardSpacing * 0.6,
                mainAxisSpacing: sizes.cardSpacing * 0.6,
                mainAxisExtent: 50,
              ),
              itemBuilder: (context, index) {
                final m = item.measurements[index];
                return Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.08),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: color.withValues(alpha: 0.2)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        m.fieldName,
                        style: GoogleFonts.inter(
                          fontSize: sizes.labelFontSize - 4,
                          color: darkColor.withValues(alpha: 0.85),
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      Text(
                        m.fieldValue.isEmpty
                            ? '—'
                            : '${m.fieldValue} ${m.unit}',
                        style: GoogleFonts.inter(
                          fontSize: sizes.labelFontSize - 1,
                          color: AppColors.black,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ],
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Amount card — Total, Discount, Advance, Balance.
// ---------------------------------------------------------------------------
class _AmountCard extends StatelessWidget {
  final String total;
  final String advance;
  final String balance;
  final String discount;
  final AppSizes sizes;

  const _AmountCard({
    required this.total,
    required this.advance,
    required this.balance,
    required this.discount,
    required this.sizes,
  });

  Widget _row(
    String label,
    String value,
    AppSizes sizes, {
    bool emphasize = false,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: GoogleFonts.inter(
              color: Colors.white.withValues(alpha: 0.7),
              fontSize: sizes.labelFontSize - 1,
            ),
          ),
          Text(
            '₹$value',
            style: GoogleFonts.inter(
              color: AppColors.primary,
              fontSize: emphasize
                  ? sizes.titleFontSize + 2
                  : sizes.labelFontSize + 2,
              fontWeight: emphasize ? FontWeight.w800 : FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: AppColors.headerGradient,
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _row(l10n.totalAmountAmountLabel, total, sizes, emphasize: true),
          if (double.tryParse(discount) != null && double.parse(discount) > 0)
            _row(l10n.discountLabel, discount, sizes),
          Divider(
            color: Colors.white.withValues(alpha: 0.15),
            height: sizes.cardSpacing,
          ),
          _row(l10n.advancePaidLabel, advance, sizes),
          _row(l10n.balanceDueLabel2, balance, sizes),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Assigned staff card.
// ---------------------------------------------------------------------------
class _AssignedUserCard extends StatelessWidget {
  final OrderAssignedUser user;
  final AppSizes sizes;

  const _AssignedUserCard({required this.user, required this.sizes});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.black.withValues(alpha: 0.05)),
      ),
      child: Row(
        children: [
          Icon(
            Icons.badge_outlined,
            color: AppColors.primaryDark,
            size: sizes.iconSize * 0.5,
          ),
          SizedBox(width: sizes.cardSpacing * 0.7),
          Expanded(
            child: Text(
              user.name,
              style: GoogleFonts.inter(
                color: AppColors.black,
                fontWeight: FontWeight.w700,
                fontSize: sizes.labelFontSize + 1,
              ),
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
            decoration: BoxDecoration(
              color: AppColors.primary.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              user.role,
              style: GoogleFonts.inter(
                color: AppColors.primaryDark,
                fontSize: sizes.labelFontSize - 3,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Notes card.
// ---------------------------------------------------------------------------
class _NotesCard extends StatelessWidget {
  final String? notes;
  final AppSizes sizes;

  const _NotesCard({required this.notes, required this.sizes});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final hasNotes = notes != null && notes!.trim().isNotEmpty;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.black.withValues(alpha: 0.05)),
      ),
      child: Text(
        hasNotes ? notes! : l10n.noNotesForOrder,
        style: GoogleFonts.inter(
          color: AppColors.black.withValues(alpha: hasNotes ? 0.75 : 0.45),
          fontSize: sizes.labelFontSize,
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Fixed bottom bar — current status dikhata hai aur ek bada, clear
// "Change Status" button deta hai.
// ---------------------------------------------------------------------------
class _StatusBottomBar extends StatelessWidget {
  final AppSizes sizes;
  final double maxWidth;
  final String status;
  final VoidCallback onTap;

  const _StatusBottomBar({
    required this.sizes,
    required this.maxWidth,
    required this.status,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final color = statusColor(status);

    return Container(
      decoration: BoxDecoration(
        color: AppColors.background,
        boxShadow: [
          BoxShadow(
            color: AppColors.shadow,
            blurRadius: 12,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Center(
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: maxWidth),
            child: Padding(
              padding: EdgeInsets.fromLTRB(
                sizes.horizontalPadding,
                sizes.cardSpacing * 0.7,
                sizes.horizontalPadding,
                sizes.cardSpacing * 0.7,
              ),
              child: Row(
                children: [
                  // Current status pill
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 14,
                    ),
                    decoration: BoxDecoration(
                      color: color.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: color.withValues(alpha: 0.4)),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 9,
                          height: 9,
                          decoration: BoxDecoration(
                            color: color,
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 7),
                        Text(
                          statusLabel(status),
                          style: GoogleFonts.inter(
                            color: color,
                            fontSize: sizes.labelFontSize,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(width: sizes.cardSpacing * 0.7),

                  // Change status button
                  Expanded(
                    child: Material(
                      color: Colors.transparent,
                      borderRadius: BorderRadius.circular(16),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(16),
                        onTap: onTap,
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 15),
                          decoration: BoxDecoration(
                            color: AppColors.primary,
                            borderRadius: BorderRadius.circular(16),
                            boxShadow: [
                              BoxShadow(
                                color: AppColors.primary.withValues(
                                  alpha: 0.35,
                                ),
                                blurRadius: 10,
                                offset: const Offset(0, 4),
                              ),
                            ],
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.sync_alt_rounded,
                                color: AppColors.white,
                                size: sizes.labelFontSize + 4,
                              ),
                              const SizedBox(width: 8),
                              Flexible(
                                child: Text(
                                  l10n.changeStatusLabel,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: GoogleFonts.inter(
                                    color: AppColors.white,
                                    fontSize: sizes.labelFontSize + 1,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

Future<double?> _askDeliveryAmount(
  BuildContext context,
  OrderDetailModel order,
) {
  return showModalBottomSheet<double>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (_) => _DeliveryAmountSheet(
      balance: double.tryParse(order.balanceAmount) ?? 0,
      sizes: AppSizes.of(context),
    ),
  );
}

class _DeliveryAmountSheet extends StatefulWidget {
  final double balance;
  final AppSizes sizes;

  const _DeliveryAmountSheet({required this.balance, required this.sizes});

  @override
  State<_DeliveryAmountSheet> createState() => _DeliveryAmountSheetState();
}

class _DeliveryAmountSheetState extends State<_DeliveryAmountSheet> {
  late final TextEditingController _controller;
  String? _error;

  String _fmt(double v) =>
      v == v.roundToDouble() ? v.toStringAsFixed(0) : v.toStringAsFixed(2);

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: _fmt(widget.balance));
    _controller.selection = TextSelection(
      baseOffset: 0,
      extentOffset: _controller.text.length,
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _confirm() {
    final l10n = AppLocalizations.of(context)!;
    final value = double.tryParse(_controller.text.trim());

    if (value == null || value < 0) {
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
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
      ),
      child: Container(
        padding: EdgeInsets.fromLTRB(
          sizes.horizontalPadding,
          20,
          sizes.horizontalPadding,
          24,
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
                l10n.deliveryAmountTitle,
                style: GoogleFonts.inter(
                  color: AppColors.black,
                  fontSize: sizes.titleFontSize - 2,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                '${l10n.balanceDueLabel2}: ₹${_fmt(widget.balance)}',
                style: GoogleFonts.inter(
                  color: AppColors.black.withValues(alpha: 0.55),
                  fontSize: sizes.labelFontSize,
                ),
              ),
              SizedBox(height: sizes.cardSpacing * 1.2),
              Container(
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: _error != null
                        ? Colors.red.shade400
                        : AppColors.black.withValues(alpha: 0.08),
                  ),
                ),
                child: TextField(
                  controller: _controller,
                  autofocus: true,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  onChanged: (_) => setState(() => _error = null),
                  onSubmitted: (_) => _confirm(),
                  style: GoogleFonts.inter(
                    color: AppColors.black,
                    fontSize: sizes.labelFontSize + 6,
                    fontWeight: FontWeight.w800,
                  ),
                  decoration: InputDecoration(
                    labelText: l10n.amountReceivedLabel,
                    prefixIcon: Icon(
                      Icons.currency_rupee_rounded,
                      color: AppColors.primaryDark,
                    ),
                    border: InputBorder.none,
                    contentPadding: const EdgeInsets.symmetric(
                      vertical: 14,
                      horizontal: 12,
                    ),
                  ),
                ),
              ),
              if (_error != null) ...[
                const SizedBox(height: 6),
                Text(
                  _error!,
                  style: GoogleFonts.inter(
                    color: Colors.red.shade600,
                    fontSize: sizes.labelFontSize - 1,
                  ),
                ),
              ] else if (remaining > 0) ...[
                const SizedBox(height: 6),
                Text(
                  '${l10n.balanceDueLabel2}: ₹${_fmt(remaining.toDouble())}',
                  style: GoogleFonts.inter(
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
                    decoration: BoxDecoration(
                      color: AppColors.primary,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Center(
                      child: Text(
                        l10n.confirmDeliveredButton,
                        style: GoogleFonts.inter(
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
