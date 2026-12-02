import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../Core/Theme/tokens.dart';
import '../../../Core/UI/tp_widgets.dart';
import '../../../l10n/app_localizations.dart';
import '../../Dashboard/DashboardTabRefresher.dart';
import '../../Order/OrderModeDialog/OrderModeDialog.dart';
import '../../Profile/Screen/ProfileScreen.dart';
import '../Bloc/HomeBloc.dart';
import '../Bloc/HomeEvent.dart';
import '../Bloc/HomeState.dart';
import '../Data/Models/HomeModel.dart';
import '../Repository/HomeRepository.dart';
import '../Widgets/today_section.dart';

// ---------------------------------------------------------------------------
// Today: the shop's day on one page. The date and what's due said in plain
// words, money to collect, then today's orders as a ruled list, each with
// its next step. New order is the screen's one floating action.
//
// Data: GET /dashboard/stats through HomeBloc. Old numbers stay on screen
// while a refresh runs; a failed first load says so with a retry.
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
          onTabSelected: () => innerContext.read<HomeBloc>().add(const RefreshHomeStats()),
          child: const _HomeScreenBody(),
        ),
      ),
    );
  }
}

/// The latest numbers on screen: loaded, or kept from before a failed refresh.
HomeStats? _statsOf(HomeState state) => switch (state) {
      HomeLoaded(:final stats) => stats,
      HomeError(:final previousStats) => previousStats,
      _ => null,
    };

class _HomeScreenBody extends StatelessWidget {
  const _HomeScreenBody();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    void refresh() => context.read<HomeBloc>().add(const RefreshHomeStats());

    return Scaffold(
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'new-order',
        onPressed: () async {
          await startNewOrderFlow(context);
          if (context.mounted) refresh();
        },
        icon: const Icon(Icons.add_rounded, size: 26),
        label: Text(l10n.actionNewOrder),
      ),
      body: BlocBuilder<HomeBloc, HomeState>(
        builder: (context, state) {
          final stats = _statsOf(state);
          return RefreshIndicator(
            onRefresh: () async {
              refresh();
              await Future.delayed(const Duration(milliseconds: 400));
            },
            child: CustomScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              slivers: [
                const SliverToBoxAdapter(child: SafeArea(bottom: false, child: SizedBox(height: TpSpace.l))),
                if (state is HomeError && stats == null)
                  SliverFillRemaining(
                    hasScrollBody: false,
                    child: Center(
                      child: ErrorNote(
                        message: state.message,
                        retryLabel: l10n.retry,
                        onRetry: () => context.read<HomeBloc>().add(const FetchHomeStats()),
                      ),
                    ),
                  )
                else ...[
                  SliverToBoxAdapter(
                    child: TodaySummary(
                      today: stats?.today ?? TodayWork.empty,
                      loading: stats == null,
                      trailing: IconButton(
                        tooltip: l10n.profileTitle,
                        onPressed: () => Navigator.of(context)
                            .push(MaterialPageRoute(builder: (_) => const ProfileScreen())),
                        icon: const CircleAvatar(
                          radius: 20,
                          backgroundColor: TpColors.sunk,
                          child: Icon(Icons.storefront_outlined, size: 22, color: TpColors.brandDeep),
                        ),
                      ),
                    ),
                  ),
                  if (state is HomeError)
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(TpSpace.gutter, TpSpace.s, TpSpace.gutter, 0),
                        child: Row(
                          children: [
                            const Icon(Icons.cloud_off_rounded, size: 18, color: TpColors.late),
                            const SizedBox(width: TpSpace.xs),
                            Expanded(child: Text(l10n.showingLastKnownNumbers, style: TpText.caption(color: TpColors.late))),
                            TextButton(onPressed: refresh, child: Text(l10n.retry)),
                          ],
                        ),
                      ),
                    ),
                  if (stats == null) ...[
                    SliverToBoxAdapter(child: SectionLabel(l10n.homeTodayList)),
                    const SliverToBoxAdapter(child: TodayListSkeleton()),
                  ] else ...[
                    // Today's list only when there is something today; the
                    // summary above already says when there isn't.
                    if (stats.today.orders.isNotEmpty) ...[
                      SliverToBoxAdapter(child: SectionLabel(l10n.homeTodayList)),
                      SliverToBoxAdapter(child: TodayList(orders: stats.today.orders, onChanged: refresh)),
                    ],
                    if (stats.today.upcoming.isNotEmpty) ...[
                      SliverToBoxAdapter(child: SectionLabel(l10n.homeUpcoming)),
                      SliverToBoxAdapter(
                        child: TodayList(orders: stats.today.upcoming, onChanged: refresh, showDate: true),
                      ),
                    ],
                    if (stats.today.orders.isEmpty && stats.today.upcoming.isEmpty)
                      SliverToBoxAdapter(
                        child: EmptyNote(icon: Icons.event_available_outlined, title: l10n.noOrdersFound),
                      ),
                  ],
                  // Room for the floating New order button over the last row.
                  const SliverToBoxAdapter(child: SizedBox(height: 96)),
                ],
              ],
            ),
          );
        },
      ),
    );
  }
}
