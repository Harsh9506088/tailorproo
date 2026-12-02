import 'package:flutter/material.dart';
import '../order_status.dart';
import '../Widget/next_step_button.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import 'package:tailorproo/Core/Theme/AppFonts.dart';

import '../../../AppColors.dart';
import '../../../Constants/AppSizeClass.dart';
import '../../../Widget/AppHeader.dart';
import '../../../Core/Network/api_client.dart';
import '../../../l10n/app_localizations.dart';
import '../../Dashboard/DashboardTabRefresher.dart';
import '../../OrderDetailScreen.dart';
import '../Bloc/DeleteOrderBloc.dart';
import '../Bloc/DeleteOrderEvent.dart';
import '../Bloc/DeleteOrderState.dart';
import '../Bloc/OrderListBloc.dart';
import '../Bloc/OrderListEvent.dart';
import '../Bloc/OrderListState.dart';
import '../Data/Models/OrderModel.dart';
import '../Data/Repository/OrderRepository.dart';
import '../../CreateOrderScreen.dart';
import '../OrderModeDialog/OrderModeDialog.dart';
import '../Widget/OrderListTile.dart';
import '../Widget/OrderSummaryTile.dart';

// ---------------------------------------------------------------------------
// OrderListScreen — backed by GET /orders with dynamic pagination and
// optional status + date-range filters. Filters are OFF by default (fetch
// everything); the user must explicitly pick a status/date range to narrow
// the results, matching the API's "status/startDate/endDate all optional"
// contract.
// ---------------------------------------------------------------------------

const List<String> kOrderStatuses = [
  'PENDING',
  'IN_PROGRESS',
  'READY',
  'DELIVERED',
  'CANCELLED',
];

Color statusColor(String status) => OrderStatusWords.color(status);

/// The status in the app's language (New, Stitching, Ready…).
String statusLabel(BuildContext context, String status) =>
    OrderStatusWords.label(context, status);

class OrderListScreen extends StatelessWidget {
  final bool showBackButton;

  const OrderListScreen({super.key, this.showBackButton = true});

  static const int tabIndex = 1;

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (_) =>
              OrderListBloc(OrderRepository(ApiClient()))
                ..add(const OrderListRequested()),
        ),
        BlocProvider(
          create: (_) => DeleteOrderBloc(OrderRepository(ApiClient())),
        ),
      ],
      child: Builder(
        builder: (innerContext) => DashboardTabRefresher(
          tabIndex: tabIndex,
          onTabSelected: () {
            final bloc = innerContext.read<OrderListBloc>();
            final current = bloc.state;
            bloc.add(
              OrderListRequested(
                status: current.statusFilter,
                startDate: current.startDate,
                endDate: current.endDate,
              ),
            );
          },
          child: _OrderListScreenBody(showBackButton: showBackButton),
        ),
      ),
    );
  }
}

class _OrderListScreenBody extends StatefulWidget {
  final bool showBackButton;

  const _OrderListScreenBody({required this.showBackButton});

  @override
  State<_OrderListScreenBody> createState() => _OrderListScreenBodyState();
}

class _OrderListScreenBodyState extends State<_OrderListScreenBody> {
  final ScrollController _scrollController = ScrollController();
  final TextEditingController _searchController = TextEditingController();
  String _query = '';

  AppLocalizations get l10n => AppLocalizations.of(context)!;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
  }

  Future<void> _handleEditTap(OrderSummary order) async {
    final repo = OrderRepository(ApiClient());
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) =>
          const Center(child: SpinKitWave(color: AppColors.primary, size: 36)),
    );

    try {
      final fullOrder = await repo.getOrderById(order.id);
      if (!mounted) return;
      Navigator.of(context).pop();

      final result = await openOrderEditor(context, fullOrder);

      if (result != null && mounted) {
        final current = context.read<OrderListBloc>().state;
        context.read<OrderListBloc>().add(
          OrderListRequested(
            status: current.statusFilter,
            startDate: current.startDate,
            endDate: current.endDate,
          ),
        );
      }
    } catch (e) {
      if (!mounted) return;
      Navigator.of(context).pop();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(l10n.failedToLoadOrder(e.toString())),
          backgroundColor: Colors.red.shade600,
        ),
      );
    }
  }

  @override
  void dispose() {
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (!_scrollController.hasClients) return;
    final threshold = _scrollController.position.maxScrollExtent - 200;
    if (_scrollController.position.pixels >= threshold) {
      context.read<OrderListBloc>().add(const OrderListLoadMoreRequested());
    }
  }

  Future<void> _onRefresh() async {
    final current = context.read<OrderListBloc>().state;
    context.read<OrderListBloc>().add(
      OrderListRequested(
        status: current.statusFilter,
        startDate: current.startDate,
        endDate: current.endDate,
      ),
    );
    await Future.delayed(const Duration(milliseconds: 300));
  }

  void _applyStatusFilter(String? status) {
    final current = context.read<OrderListBloc>().state;
    context.read<OrderListBloc>().add(
      OrderListRequested(
        status: status,
        startDate: current.startDate,
        endDate: current.endDate,
      ),
    );
  }

  Future<void> _pickDateRange() async {
    final current = context.read<OrderListBloc>().state;
    final now = DateTime.now();

    final picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime(now.year - 2),
      lastDate: DateTime(now.year + 2),
      initialDateRange: (current.startDate != null && current.endDate != null)
          ? DateTimeRange(start: current.startDate!, end: current.endDate!)
          : null,
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: AppColors.primary,
              onPrimary: AppColors.black,
              onSurface: AppColors.black,
            ),
          ),
          child: child!,
        );
      },
    );

    if (picked != null && mounted) {
      context.read<OrderListBloc>().add(
        OrderListRequested(
          status: current.statusFilter,
          startDate: picked.start,
          endDate: picked.end,
        ),
      );
    }
  }

  void _clearDateRange() {
    final current = context.read<OrderListBloc>().state;
    context.read<OrderListBloc>().add(
      OrderListRequested(status: current.statusFilter),
    );
  }

  List<OrderSummary> _filterBySearch(List<OrderSummary> orders) {
    if (_query.trim().isEmpty) return orders;
    final q = _query.toLowerCase();
    return orders.where((o) {
      final customerName = o.customer?.name.toLowerCase() ?? '';
      final orderNumber = o.orderNumber.toLowerCase();
      final garmentNames = o.items
          .map((i) => (i.garmentTypeName ?? '').toLowerCase())
          .join(' ');
      return customerName.contains(q) ||
          orderNumber.contains(q) ||
          garmentNames.contains(q);
    }).toList();
  }

  Future<void> _confirmDeleteOrder(OrderSummary order) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: AppColors.background,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        title: Text(
          l10n.deleteOrderTitle,
          style: AppFonts.style(
            fontWeight: FontWeight.w700,
            color: AppColors.black,
          ),
        ),
        content: Text(
          l10n.deleteOrderConfirm(order.orderNumber),
          style: AppFonts.style(
            color: AppColors.black.withValues(alpha: 0.6),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(
              l10n.cancel,
              style: AppFonts.style(
                color: AppColors.black.withValues(alpha: 0.6),
              ),
            ),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(
              l10n.delete,
              style: AppFonts.style(
                color: Colors.red.shade600,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );

    if (confirmed == true && mounted) {
      context.read<DeleteOrderBloc>().add(DeleteOrderSubmitted(order.id));
    }
  }

  @override
  Widget build(BuildContext context) {
    final sizes = AppSizes.of(context);
    final isGrid = sizes.sizeClass != AppSizeClass.small;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: AppColors.background,
        body: MultiBlocListener(
          listeners: [
            BlocListener<DeleteOrderBloc, DeleteOrderState>(
              listener: (context, state) {
                if (state.status == DeleteOrderStatus.success &&
                    state.orderId != null) {
                  context.read<OrderListBloc>().add(
                    OrderRemovedLocally(state.orderId!),
                  );
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(l10n.orderDeletedSuccess),
                      backgroundColor: Colors.green.shade600,
                      behavior: SnackBarBehavior.floating,
                    ),
                  );
                }
                if (state.status == DeleteOrderStatus.failure) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        state.errorMessage ?? l10n.failedToDeleteOrder,
                      ),
                      backgroundColor: Colors.red.shade600,
                      behavior: SnackBarBehavior.floating,
                    ),
                  );
                }
              },
            ),
          ],
          child: BlocConsumer<OrderListBloc, OrderListState>(
            listener: (context, state) {
              if (state.status == OrderListStatus.failure &&
                  state.errorMessage != null) {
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
              final visibleOrders = _filterBySearch(state.orders);

              return Column(
                children: [
                  AppHeader(
                    sizes: sizes,
                    showBackButton: widget.showBackButton,
                    title: l10n.ordersTitle,
                    subtitle: l10n.totalCountSuffix(state.totalCount),
                    trailingIcon: Icons.receipt_long_rounded,
                  ),
                  Expanded(
                    child: SafeArea(
                      top: false,
                      bottom: false,
                      child: Column(
                        children: [
                          Padding(
                            padding: EdgeInsets.fromLTRB(
                              sizes.horizontalPadding,
                              sizes.cardSpacing,
                              sizes.horizontalPadding,
                              0,
                            ),
                            child: _SearchBar(
                              controller: _searchController,
                              sizes: sizes,
                              onChanged: (value) =>
                                  setState(() => _query = value),
                            ),
                          ),
                          SizedBox(height: sizes.cardSpacing),
                          _StatusFilterRow(
                            sizes: sizes,
                            selected: state.statusFilter,
                            onSelected: _applyStatusFilter,
                          ),
                          SizedBox(height: sizes.cardSpacing * 0.5),
                          Padding(
                            padding: EdgeInsets.symmetric(
                              horizontal: sizes.horizontalPadding,
                            ),
                            child: _DateRangeRow(
                              sizes: sizes,
                              startDate: state.startDate,
                              endDate: state.endDate,
                              onPick: _pickDateRange,
                              onClear: _clearDateRange,
                            ),
                          ),
                          SizedBox(height: sizes.cardSpacing * 0.5),
                          Expanded(
                            child: _buildBody(
                              context,
                              state,
                              visibleOrders,
                              sizes,
                              isGrid,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
        ),
        floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
        floatingActionButton: _NewOrderFab(sizes: sizes),
      ),
    );
  }

  Widget _buildBody(
    BuildContext context,
    OrderListState state,
    List<OrderSummary> orders,
    AppSizes sizes,
    bool isGrid,
  ) {
    if (state.status == OrderListStatus.loading && state.orders.isEmpty) {
      return const Center(
        child: SpinKitWave(color: AppColors.primary, size: 36),
      );
    }

    if (state.status == OrderListStatus.failure && state.orders.isEmpty) {
      return _ErrorState(
        message: state.errorMessage ?? l10n.failedToLoadOrders,
        onRetry: () => context.read<OrderListBloc>().add(
          OrderListRequested(
            status: state.statusFilter,
            startDate: state.startDate,
            endDate: state.endDate,
          ),
        ),
      );
    }

    if (orders.isEmpty) {
      return _EmptyState(sizes: sizes);
    }

    return RefreshIndicator(
      color: AppColors.primary,
      onRefresh: _onRefresh,
      child: isGrid
          ? _OrderGrid(
              orders: orders,
              sizes: sizes,
              scrollController: _scrollController,
              showLoadMore: state.status == OrderListStatus.loadingMore,
              onEdit: _handleEditTap,
              onDelete: _confirmDeleteOrder,
            )
          : _OrderList(
              orders: orders,
              sizes: sizes,
              scrollController: _scrollController,
              showLoadMore: state.status == OrderListStatus.loadingMore,
              onEdit: _handleEditTap,
              onDelete: _confirmDeleteOrder,
            ),
    );
  }
}

class _NewOrderFab extends StatelessWidget {
  final AppSizes sizes;

  const _NewOrderFab({required this.sizes});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return FloatingActionButton.extended(
      backgroundColor: AppColors.primary,
      heroTag: null,
      foregroundColor: AppColors.black,
      elevation: 4,
      onPressed: () async {
        final result = await startNewOrderFlow(context);
        if (result != null && context.mounted) {
          final current = context.read<OrderListBloc>().state;
          context.read<OrderListBloc>().add(
            OrderListRequested(
              status: current.statusFilter,
              startDate: current.startDate,
              endDate: current.endDate,
            ),
          );
        }
      },
      icon: Icon(
        Icons.add_rounded,
        size: sizes.iconSize * 0.55,
        color: AppColors.white,
      ),
      label: Text(
        l10n.actionNewOrder,
        style: AppFonts.style(
          fontWeight: FontWeight.w700,
          color: AppColors.white,
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Search bar — filters the currently loaded page(s) client-side.
// ---------------------------------------------------------------------------
class _SearchBar extends StatelessWidget {
  final TextEditingController controller;
  final AppSizes sizes;
  final ValueChanged<String> onChanged;

  const _SearchBar({
    required this.controller,
    required this.sizes,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Container(
      height: 48,
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.black.withValues(alpha: 0.05)),
        boxShadow: [
          BoxShadow(
            color: AppColors.shadow,
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: TextField(
        controller: controller,
        onChanged: onChanged,
        style: AppFonts.style(
          fontSize: sizes.labelFontSize + 1,
          color: AppColors.black,
        ),
        decoration: InputDecoration(
          hintText: l10n.searchOrdersHint,
          hintStyle: AppFonts.style(
            fontSize: sizes.labelFontSize,
            color: AppColors.black.withValues(alpha: 0.4),
          ),
          prefixIcon: Icon(Icons.search_rounded, color: AppColors.primaryDark),
          border: InputBorder.none,
          isDense: true,
          contentPadding: const EdgeInsets.symmetric(vertical: 14),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Status filter chips — "All" (null) selected by default, meaning no
// status filter is sent to the API.
// ---------------------------------------------------------------------------
class _StatusFilterRow extends StatelessWidget {
  final AppSizes sizes;
  final String? selected;
  final ValueChanged<String?> onSelected;

  const _StatusFilterRow({
    required this.sizes,
    required this.selected,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return SizedBox(
      height: 38,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: EdgeInsets.symmetric(horizontal: sizes.horizontalPadding),
        children: [
          _FilterChip(
            label: l10n.allFilter,
            active: selected == null,
            color: AppColors.black,
            onTap: () => onSelected(null),
            sizes: sizes,
          ),
          for (final status in kOrderStatuses) ...[
            SizedBox(width: sizes.cardSpacing * 0.5),
            _FilterChip(
              label: statusLabel(context, status),
              active: selected == status,
              color: statusColor(status),
              onTap: () => onSelected(status),
              sizes: sizes,
            ),
          ],
        ],
      ),
    );
  }
}

class _FilterChip extends StatelessWidget {
  final String label;
  final bool active;
  final Color color;
  final VoidCallback onTap;
  final AppSizes sizes;

  const _FilterChip({
    required this.label,
    required this.active,
    required this.color,
    required this.onTap,
    required this.sizes,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        alignment: Alignment.center,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        decoration: BoxDecoration(
          color: active ? color.withValues(alpha: 0.12) : AppColors.surface,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: active ? color : AppColors.black.withValues(alpha: 0.08),
            width: 1.2,
          ),
        ),
        child: Text(
          label,
          style: AppFonts.style(
            fontSize: sizes.labelFontSize - 1,
            fontWeight: active ? FontWeight.w700 : FontWeight.w500,
            color: active ? color : AppColors.black.withValues(alpha: 0.55),
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Date range row — optional. Shows a picker button; once a range is picked,
// shows the range with a clear (X) button.
// ---------------------------------------------------------------------------
class _DateRangeRow extends StatelessWidget {
  final AppSizes sizes;
  final DateTime? startDate;
  final DateTime? endDate;
  final VoidCallback onPick;
  final VoidCallback onClear;

  const _DateRangeRow({
    required this.sizes,
    required this.startDate,
    required this.endDate,
    required this.onPick,
    required this.onClear,
  });

  String _fmt(DateTime d) => '${d.day}/${d.month}/${d.year}';

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final hasRange = startDate != null && endDate != null;

    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: onPick,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
        decoration: BoxDecoration(
          color: hasRange
              ? AppColors.primary.withValues(alpha: 0.08)
              : AppColors.surface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: hasRange
                ? AppColors.primary.withValues(alpha: 0.5)
                : AppColors.black.withValues(alpha: 0.08),
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.date_range_rounded,
              size: sizes.labelFontSize + 2,
              color: AppColors.primaryDark,
            ),
            const SizedBox(width: 6),
            Text(
              hasRange
                  ? '${_fmt(startDate!)} - ${_fmt(endDate!)}'
                  : l10n.filterByDeliveryDate,
              style: AppFonts.style(
                fontSize: sizes.labelFontSize - 1,
                fontWeight: FontWeight.w600,
                color: hasRange
                    ? AppColors.primaryDark
                    : AppColors.black.withValues(alpha: 0.55),
              ),
            ),
            if (hasRange) ...[
              const SizedBox(width: 6),
              InkWell(
                onTap: onClear,
                borderRadius: BorderRadius.circular(12),
                child: Icon(
                  Icons.close_rounded,
                  size: sizes.labelFontSize + 2,
                  color: AppColors.black.withValues(alpha: 0.4),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Phone layout — vertical list, with infinite-scroll load-more footer.
// ---------------------------------------------------------------------------
class _OrderList extends StatelessWidget {
  final List<OrderSummary> orders;
  final AppSizes sizes;
  final ScrollController scrollController;
  final bool showLoadMore;
  final ValueChanged<OrderSummary> onEdit;
  final ValueChanged<OrderSummary> onDelete; // NEW

  const _OrderList({
    required this.orders,
    required this.sizes,
    required this.scrollController,
    required this.showLoadMore,
    required this.onEdit,
    required this.onDelete, // NEW
  });

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      controller: scrollController,
      physics: const AlwaysScrollableScrollPhysics(),
      padding: EdgeInsets.fromLTRB(
        sizes.horizontalPadding,
        sizes.cardSpacing * 0.5,
        sizes.horizontalPadding,
        sizes.cardSpacing * 6,
      ),
      itemCount: orders.length + (showLoadMore ? 1 : 0),
      separatorBuilder: (_, _) => SizedBox(height: sizes.cardSpacing * 0.7),
      itemBuilder: (context, index) {
        if (index >= orders.length) {
          return const Padding(
            padding: EdgeInsets.symmetric(vertical: 20),
            child: Center(
              child: SpinKitWave(color: AppColors.primary, size: 24),
            ),
          );
        }
        return _OrderTile(
          order: orders[index],
          sizes: sizes,
          onEdit: onEdit,
          onDelete: onDelete,
        );
      },
    );
  }
}

// ---------------------------------------------------------------------------
// Tablet / desktop layout — responsive grid.
// ---------------------------------------------------------------------------
class _OrderGrid extends StatelessWidget {
  final List<OrderSummary> orders;
  final AppSizes sizes;
  final ScrollController scrollController;
  final bool showLoadMore;
  final ValueChanged<OrderSummary> onEdit;
  final ValueChanged<OrderSummary> onDelete; // NEW

  const _OrderGrid({
    required this.orders,
    required this.sizes,
    required this.scrollController,
    required this.showLoadMore,
    required this.onEdit,
    required this.onDelete, // NEW
  });

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      controller: scrollController,
      physics: const AlwaysScrollableScrollPhysics(),
      padding: EdgeInsets.fromLTRB(
        sizes.horizontalPadding,
        sizes.cardSpacing * 0.5,
        sizes.horizontalPadding,
        sizes.cardSpacing * 6,
      ),
      itemCount: orders.length,
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: sizes.gridColumns,
        crossAxisSpacing: sizes.cardSpacing,
        mainAxisSpacing: sizes.cardSpacing,
        mainAxisExtent: 150,
      ),
      itemBuilder: (context, index) => _OrderTile(
        order: orders[index],
        sizes: sizes,
        onEdit: onEdit,
        onDelete: onDelete, // NEW
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// One order tile — restyled to match the home screen's delivery list look:
// leading status-colored icon badge, customer name as the title, order
// number + garments as subtitle, amount + due date on the trailing side,
// and edit/delete tucked into a compact 3-dot menu (top-right) instead of
// cluttering the header row.
// ---------------------------------------------------------------------------
class _OrderTile extends StatelessWidget {
  final OrderSummary order;
  final AppSizes sizes;
  final ValueChanged<OrderSummary> onEdit;
  final ValueChanged<OrderSummary> onDelete;

  const _OrderTile({
    required this.order,
    required this.sizes,
    required this.onEdit,
    required this.onDelete,
  });

  String _fmtDate(BuildContext context, String iso) {
    final l10n = AppLocalizations.of(context)!;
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
      return l10n.dueDateLabel('${d.day} ${months[d.month - 1]}');
    } catch (_) {
      return iso;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final garmentSummary = order.items
        .map((i) => '${i.garmentTypeName ?? 'Item'} x${i.quantity}')
        .join(', ');

    return BlocBuilder<DeleteOrderBloc, DeleteOrderState>(
      builder: (context, deleteState) {
        final isDeleting =
            deleteState.status == DeleteOrderStatus.loading &&
            deleteState.orderId == order.id;

        return OrderSummaryTile(
          customerName: order.customer?.name ?? 'Unknown customer',
          customerImage: order.customer?.image,
          orderNumber: order.orderNumber,
          status: order.status,
          balanceAmount: double.tryParse(order.balanceAmount) ?? 0,
          totalAmount: order.totalAmount,
          deliveryDate: DateTime.tryParse(order.deliveryDate)?.toLocal(),
          itemsSummary: garmentSummary,
          isQuickOrder: order.isQuickOrder,
          sizes: sizes,
          isBusy: isDeleting,
          onTap: isDeleting
              ? null
              : () async {
                  final result = await Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (context) =>
                          OrderDetailScreen(orderId: order.id),
                    ),
                  );
                  if (result == true && context.mounted) {
                    final current = context.read<OrderListBloc>().state;
                    context.read<OrderListBloc>().add(
                      OrderListRequested(
                        status: current.statusFilter,
                        startDate: current.startDate,
                        endDate: current.endDate,
                      ),
                    );
                  }
                },
          onEdit: () => onEdit(order),
          onDelete: () => onDelete(order),
          action: OrderStatusWords.next(order.status) == null || isDeleting
              ? null
              : NextStepButton(
                  compact: true,
                  order: OrderStep(
                    id: order.id,
                    number: order.orderNumber,
                    status: order.status,
                    balance: double.tryParse(order.balanceAmount) ?? 0,
                    customerName: order.customer?.name ?? '',
                    customerMobile: order.customer?.mobileNumber ?? '',
                  ),
                  onChanged: () {
                    final current = context.read<OrderListBloc>().state;
                    context.read<OrderListBloc>().add(
                      OrderListRequested(
                        status: current.statusFilter,
                        startDate: current.startDate,
                        endDate: current.endDate,
                      ),
                    );
                  },
                ),
        );
      },
    );
  }
}

// ---------------------------------------------------------------------------
// Error state — shown when the first page fails to load, with a retry.
// ---------------------------------------------------------------------------
class _ErrorState extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;

  const _ErrorState({required this.message, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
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
              message,
              textAlign: TextAlign.center,
              style: AppFonts.style(
                color: AppColors.black.withValues(alpha: 0.6),
                fontSize: 14,
              ),
            ),
            const SizedBox(height: 16),
            TextButton(
              onPressed: onRetry,
              child: Text(
                l10n.retry,
                style: AppFonts.style(
                  color: AppColors.primaryDark,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Empty state.
// ---------------------------------------------------------------------------
class _EmptyState extends StatelessWidget {
  final AppSizes sizes;

  const _EmptyState({required this.sizes});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.inventory_2_outlined,
            size: sizes.iconSize * 1.4,
            color: AppColors.black.withValues(alpha: 0.25),
          ),
          const SizedBox(height: 12),
          Text(
            l10n.noOrdersFound,
            style: AppFonts.style(
              fontSize: sizes.labelFontSize + 2,
              fontWeight: FontWeight.w700,
              color: AppColors.black.withValues(alpha: 0.6),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            l10n.tryDifferentSearchOrFilter,
            style: AppFonts.style(
              fontSize: sizes.labelFontSize - 1,
              color: AppColors.black.withValues(alpha: 0.4),
            ),
          ),
        ],
      ),
    );
  }
}
