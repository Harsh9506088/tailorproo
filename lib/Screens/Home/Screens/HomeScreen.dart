import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:tailorproo/Screens/CreateOrderScreen.dart';

import '../../../AppColors.dart';

import '../../../Constants/AppSizeClass.dart';

import '../../../Widget/AppHeader.dart';
import '../../../l10n/app_localizations.dart';
import '../../Customer/Screens/AddCustomerScreen.dart';
import '../../Customer/Screens/CustomerListScreen.dart';
import '../../Dashboard/DashboardTabRefresher.dart';
import '../../Garment/Screen/MeasurementScreen.dart';
import '../../Order/OrderModeDialog/OrderModeDialog.dart';
import '../../Order/Screens/OrderListScreen.dart';
import '../../Order/Widget/OrderListTile.dart';
import '../../Order/Widget/OrderSummaryTile.dart';
import '../Bloc/HomeBloc.dart';
import '../Bloc/HomeEvent.dart';
import '../Bloc/HomeState.dart';
import '../Data/Models/HomeModel.dart';
import '../Repository/HomeRepository.dart';
import '../../OrderDetailScreen.dart';

// ---------------------------------------------------------------------------
// TailorPro Home Screen — modern look, but still simple for basic users.
// Gradient header + rounded cards + soft shadows, bade icons aur chhote
// labels ke saath. Har cheez still bahut easy hai use karne me.
//
// Live-wired to GET /dashboard/stats via HomeBloc:
//  - stat cards + delivery list come from the API
//  - skeleton shimmer on first load
//  - pull-to-refresh keeps old data on screen while re-fetching
//  - inline error banner with retry, without losing the rest of the screen
// ---------------------------------------------------------------------------

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  static const int tabIndex = 0;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => HomeBloc(HomeRepository())..add(const FetchHomeStats()),
      child: Builder(
        builder: (innerContext) => DashboardTabRefresher(
          tabIndex: tabIndex,
          onTabSelected: () =>
              innerContext.read<HomeBloc>().add(const RefreshHomeStats()),
          child: const _HomeScreenBody(),
        ),
      ),
    );
  }
}

class _HomeScreenBody extends StatelessWidget {
  const _HomeScreenBody();

  @override
  Widget build(BuildContext context) {
    final sizes = AppSizes.of(context);
    final l10n = AppLocalizations.of(context)!;

    final items = <_HomeItem>[
      _HomeItem(
        icon: Icons.add_box_rounded,
        label: l10n.actionNewOrder,
        onTap: () async {
          await startNewOrderFlow(context);
          if (context.mounted) {
            context.read<HomeBloc>().add(const RefreshHomeStats());
          }
        },
      ),
      _HomeItem(
        icon: Icons.person_add_alt_1_rounded,
        label: l10n.actionAddCustomer,
        onTap: () async {
          await Navigator.of(context).push(
            MaterialPageRoute(builder: (context) => const AddCustomerScreen()),
          );
          if (context.mounted) {
            context.read<HomeBloc>().add(const RefreshHomeStats());
          }
        },
      ),
      _HomeItem(
        icon: Icons.people_alt_rounded,
        label: l10n.actionCustomers,
        onTap: () {
          Navigator.of(context).push(
            MaterialPageRoute(builder: (context) => const CustomerListScreen()),
          );
        },
      ),
      _HomeItem(
        icon: Icons.straighten_rounded,
        label: l10n.actionMeasurement,
        onTap: () {
          Navigator.of(context).push(
            MaterialPageRoute(builder: (context) => const MeasurementScreen()),
          );
        },
      ),
    ];
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: AppColors.background,
        body: Column(
          children: [
            AppHeader(
              sizes: sizes,
              showBackButton: false,
              title: l10n.appTitle,
              trailingIcon: Icons.person_rounded,
              subtitleWidget: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.homeGreeting,
                    style: GoogleFonts.inter(
                      color: Colors.white,
                      fontSize: sizes.labelFontSize + 4,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  Text(
                    l10n.homeSubtitle,
                    style: GoogleFonts.inter(
                      color: Colors.white.withValues(alpha: 0.7),
                      fontSize: sizes.labelFontSize,
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: SafeArea(
                top: false,
                bottom: false,
                child: BlocBuilder<HomeBloc, HomeState>(
                  builder: (context, state) {
                    return RefreshIndicator(
                      color: AppColors.primary,
                      onRefresh: () async {
                        context.read<HomeBloc>().add(const RefreshHomeStats());
                        // Give the bloc a beat so the indicator doesn't
                        // vanish before the new state has painted.
                        await Future.delayed(const Duration(milliseconds: 400));
                      },
                      child: SingleChildScrollView(
                        physics: const AlwaysScrollableScrollPhysics(),
                        padding: EdgeInsets.fromLTRB(
                          sizes.horizontalPadding,
                          sizes.cardSpacing,
                          sizes.horizontalPadding,
                          sizes.cardSpacing,
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            if (state is HomeError &&
                                state.previousStats == null)
                              _ErrorBanner(
                                message: state.message,
                                onRetry: () => context.read<HomeBloc>().add(
                                  const FetchHomeStats(),
                                ),
                              )
                            else ...[
                              _StatsRow(sizes: sizes, state: state),
                              if (state is HomeError)
                                Padding(
                                  padding: EdgeInsets.only(
                                    top: sizes.cardSpacing * 0.5,
                                  ),
                                  child: _InlineRetryNotice(
                                    message: state.message,
                                    onRetry: () => context.read<HomeBloc>().add(
                                      const RefreshHomeStats(),
                                    ),
                                  ),
                                ),
                            ],
                            SizedBox(height: sizes.cardSpacing * 1.5),

                            // Four main actions, 2 per row, solid color fill.
                            _HomeButtonGrid(items: items, sizes: sizes),
                            SizedBox(height: sizes.cardSpacing * 2),

                            // Today's Delivery — comes from recentOrders.
                            Text(
                              l10n.todaysDelivery,
                              style: GoogleFonts.inter(
                                color: AppColors.black,
                                fontSize: sizes.labelFontSize + 3,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            SizedBox(height: sizes.cardSpacing),
                            _DeliveryList(sizes: sizes, state: state),
                          ],
                        ),
                      ),
                    );
                  },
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
// Stats row — redesigned: icon badge on top, big number, label below,
// color-coded accent per card. mainAxisSize.min throughout so it can never
// overflow a tight parent height again.
// ---------------------------------------------------------------------------
class _StatsRow extends StatelessWidget {
  final AppSizes sizes;
  final HomeState state;

  const _StatsRow({required this.sizes, required this.state});

  HomeStats? get _stats {
    if (state is HomeLoaded) return (state as HomeLoaded).stats;
    if (state is HomeError) return (state as HomeError).previousStats;
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final stats = _stats;
    final isLoading = state is HomeLoading || stats == null;

    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 250),
      child: isLoading
          ? Row(
              key: const ValueKey('stats-skeleton'),
              children: [
                Expanded(child: _StatCardSkeleton(sizes: sizes)),
                SizedBox(width: sizes.cardSpacing),
                Expanded(child: _StatCardSkeleton(sizes: sizes)),
              ],
            )
          : Row(
              key: const ValueKey('stats-loaded'),
              children: [
                Expanded(
                  child: _StatCard(
                    icon: Icons.receipt_long_rounded,
                    value: '${stats.orders.totalOrders}',
                    label: l10n.statTotalOrders,
                    color: AppColors.primary,
                    sizes: sizes,
                  ),
                ),
                SizedBox(width: sizes.cardSpacing),
                Expanded(
                  child: _StatCard(
                    icon: Icons.people_alt_rounded,
                    value: '${stats.customers.total}',
                    label: l10n.statTotalCustomers,
                    color: const Color(0xFF2E7D6B),
                    // teal accent
                    sizes: sizes,
                  ),
                ),
              ],
            ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final IconData icon;
  final String value;
  final String label;
  final Color color;
  final AppSizes sizes;

  const _StatCard({
    required this.icon,
    required this.value,
    required this.label,
    required this.color,
    required this.sizes,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withValues(alpha: 0.12)),
        boxShadow: [
          BoxShadow(
            color: AppColors.shadow,
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: color, size: sizes.iconSize * 0.5),
              ),
              Icon(
                Icons.trending_up_rounded,
                color: color.withValues(alpha: 0.4),
                size: sizes.iconSize * 0.35,
              ),
            ],
          ),
          SizedBox(height: sizes.cardSpacing * 0.6),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              value,
              style: GoogleFonts.inter(
                color: AppColors.black,
                fontSize: sizes.labelFontSize + 10,
                fontWeight: FontWeight.w800,
                height: 1.0,
              ),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: GoogleFonts.inter(
              color: AppColors.black.withValues(alpha: 0.55),
              fontSize: sizes.labelFontSize - 2,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}

class _StatCardSkeleton extends StatelessWidget {
  final AppSizes sizes;

  const _StatCardSkeleton({required this.sizes});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: AppColors.shadow,
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _ShimmerBlock(
                width: sizes.iconSize * 0.5 + 16,
                height: sizes.iconSize * 0.5 + 16,
                radius: 12,
              ),
              _ShimmerBlock(
                width: sizes.iconSize * 0.35,
                height: sizes.iconSize * 0.35,
                radius: 8,
              ),
            ],
          ),
          SizedBox(height: sizes.cardSpacing * 0.6),
          _ShimmerBlock(width: 48, height: sizes.labelFontSize + 10, radius: 6),
          const SizedBox(height: 6),
          _ShimmerBlock(width: 90, height: sizes.labelFontSize - 2, radius: 6),
        ],
      ),
    );
  }
}

/// Small pulsing placeholder block used by the skeleton states — cheap,
/// dependency-free stand-in for a shimmer package.
class _ShimmerBlock extends StatefulWidget {
  final double width;
  final double height;
  final double radius;

  const _ShimmerBlock({
    required this.width,
    required this.height,
    required this.radius,
  });

  @override
  State<_ShimmerBlock> createState() => _ShimmerBlockState();
}

class _ShimmerBlockState extends State<_ShimmerBlock>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
  )..repeat(reverse: true);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: Tween(
        begin: 0.35,
        end: 0.85,
      ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeInOut)),
      child: Container(
        width: widget.width,
        height: widget.height,
        decoration: BoxDecoration(
          color: AppColors.black.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(widget.radius),
        ),
      ),
    );
  }
}

class _ErrorBanner extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;

  const _ErrorBanner({required this.message, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.redAccent.withValues(alpha: 0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.error_outline_rounded,
                color: Colors.redAccent,
                size: 20,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  l10n.dashboardLoadErrorTitle,
                  style: GoogleFonts.inter(
                    fontWeight: FontWeight.w700,
                    color: AppColors.black,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            message,
            style: GoogleFonts.inter(
              fontSize: 12,
              color: AppColors.black.withValues(alpha: 0.6),
            ),
          ),
          const SizedBox(height: 10),
          Align(
            alignment: Alignment.centerRight,
            child: TextButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh_rounded, size: 18),
              label: Text(l10n.retry),
              style: TextButton.styleFrom(
                foregroundColor: AppColors.primaryDark,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _InlineRetryNotice extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;

  const _InlineRetryNotice({required this.message, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Row(
      children: [
        const Icon(Icons.wifi_off_rounded, size: 14, color: Colors.redAccent),
        const SizedBox(width: 6),
        Expanded(
          child: Text(
            l10n.showingLastKnownNumbers,
            style: GoogleFonts.inter(
              fontSize: 11,
              color: AppColors.black.withValues(alpha: 0.5),
            ),
          ),
        ),
        TextButton(
          onPressed: onRetry,
          style: TextButton.styleFrom(
            padding: EdgeInsets.zero,
            minimumSize: Size.zero,
            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
          ),
          child: Text(
            l10n.retry,
            style: GoogleFonts.inter(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: AppColors.primaryDark,
            ),
          ),
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// Home action item model.
// ---------------------------------------------------------------------------
class _HomeItem {
  final IconData icon;
  final String label;
  final VoidCallback? onTap;

  const _HomeItem({required this.icon, required this.label, this.onTap});
}

// ---------------------------------------------------------------------------
// Grid of home buttons — 2 per row (wraps to as many rows as needed),
// instead of cramming all buttons into a single row.
// ---------------------------------------------------------------------------
class _HomeButtonGrid extends StatelessWidget {
  final List<_HomeItem> items;
  final AppSizes sizes;

  const _HomeButtonGrid({required this.items, required this.sizes});

  @override
  Widget build(BuildContext context) {
    const int columns = 2;
    final rows = <Widget>[];

    for (int i = 0; i < items.length; i += columns) {
      final rowItems = items.skip(i).take(columns).toList();

      if (i != 0) rows.add(SizedBox(height: sizes.cardSpacing));

      rows.add(
        Row(
          children: [
            for (int j = 0; j < columns; j++) ...[
              if (j != 0) SizedBox(width: sizes.cardSpacing),
              Expanded(
                child: j < rowItems.length
                    ? _HomeButton(item: rowItems[j], sizes: sizes)
                    : const SizedBox.shrink(),
              ),
            ],
          ],
        ),
      );
    }

    return Column(children: rows);
  }
}

// ---------------------------------------------------------------------------
// Individual action button — solid gold fill, icon + label stacked.
// ---------------------------------------------------------------------------
class _HomeButton extends StatelessWidget {
  final _HomeItem item;
  final AppSizes sizes;

  const _HomeButton({required this.item, required this.sizes});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: item.onTap,
        child: Container(
          decoration: BoxDecoration(
            color: AppColors.primary,
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: AppColors.primary.withValues(alpha: 0.35),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 8),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                item.icon,
                size: sizes.iconSize * 0.6,
                color: AppColors.white,
              ),
              const SizedBox(width: 8),
              Flexible(
                child: Text(
                  item.label,
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.inter(
                    color: AppColors.white,
                    fontSize: sizes.labelFontSize - 1,
                    fontWeight: FontWeight.w700,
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
// Today's Delivery — driven by HomeStats.recentOrders.
// Skeleton rows while loading, empty-state message when the API returns
// no deliveries, real tiles once data arrives.
// ---------------------------------------------------------------------------

class _DeliveryList extends StatelessWidget {
  final AppSizes sizes;
  final HomeState state;

  const _DeliveryList({required this.sizes, required this.state});

  HomeStats? get _stats {
    if (state is HomeLoaded) return (state as HomeLoaded).stats;
    if (state is HomeError) return (state as HomeError).previousStats;
    return null;
  }

  String _fmtShortDate(DateTime d) {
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
    return '${d.day} ${months[d.month - 1]}';
  }

  // Prefer real deliveryDate when the API sends one; otherwise fall back
  // to orderDate with a different label so it's clear this isn't a due
  // date — some recentOrders payloads omit deliveryDate entirely.
  String _dateLabel(AppLocalizations l10n, RecentOrder order) {
    if (order.deliveryDate != null) {
      return l10n.dueDateLabel(_fmtShortDate(order.deliveryDate!));
    }
    if (order.orderDate != null) {
      return l10n.orderedDateLabel(_fmtShortDate(order.orderDate!));
    }
    return '—';
  }

  // Prefer the garment/template name when present; when the API sends
  // template: null (as it now sometimes does), fall back to a balance
  // summary instead of a flat "No items" that hides real info.
  String _summaryLabel(AppLocalizations l10n, RecentOrder order) {
    if (order.template != null && order.template!.name.isNotEmpty) {
      return order.template!.name;
    }
    if (order.balanceAmount > 0) {
      return l10n.balanceDueLabel(order.balanceAmount.toString());
    }
    return l10n.fullyPaid;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final stats = _stats;
    final isLoading = state is HomeLoading || stats == null;

    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 250),
      child: isLoading
          ? Column(
              key: const ValueKey('delivery-skeleton'),
              children: [
                for (int i = 0; i < 3; i++) ...[
                  if (i != 0) SizedBox(height: sizes.cardSpacing * 0.6),
                  _DeliveryTileSkeleton(sizes: sizes),
                ],
              ],
            )
          : stats.recentOrders.isEmpty
          ? Container(
              key: const ValueKey('delivery-empty'),
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 28),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(18),
              ),
              child: Column(
                children: [
                  Icon(
                    Icons.event_available_rounded,
                    color: AppColors.black.withValues(alpha: 0.25),
                    size: 32,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    l10n.noDeliveriesToday,
                    style: GoogleFonts.inter(
                      color: AppColors.black.withValues(alpha: 0.5),
                      fontSize: sizes.labelFontSize - 1,
                    ),
                  ),
                ],
              ),
            )
          : Column(
              key: const ValueKey('delivery-loaded'),
              children: [
                for (int i = 0; i < stats.recentOrders.length; i++) ...[
                  if (i != 0) SizedBox(height: sizes.cardSpacing * 0.6),
                  Builder(
                    builder: (context) {
                      final recent = stats.recentOrders[i];
                      return OrderSummaryTile(
                        customerName: recent.customerName,
                        customerImage: recent.customer.image,
                        orderNumber: recent.orderNumber,
                        status: recent.status,
                        totalAmount: recent.totalAmount.toString(),
                        deliveryDate: recent.deliveryDate,
                        orderDate: recent.orderDate,
                        itemsSummary: recent.template?.name ?? '',
                        balanceAmount: recent.balanceAmount.toDouble(),
                        sizes: sizes,
                        onTap: () async {
                          final result = await Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) => OrderDetailScreen(orderId: recent.id),
                            ),
                          );
                          if (result == true && context.mounted) {
                            context.read<HomeBloc>().add(const RefreshHomeStats());
                          }
                        },
                      );
                    },
                  ),
                ],
              ],
            ),
    );
  }
}

class _DeliveryTileSkeleton extends StatelessWidget {
  final AppSizes sizes;

  const _DeliveryTileSkeleton({required this.sizes});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: AppColors.shadow,
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          _ShimmerBlock(width: 40, height: 40, radius: 12),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _ShimmerBlock(width: 120, height: 14, radius: 6),
                const SizedBox(height: 6),
                _ShimmerBlock(width: 80, height: 12, radius: 6),
              ],
            ),
          ),
          _ShimmerBlock(width: 50, height: 14, radius: 6),
        ],
      ),
    );
  }
}
