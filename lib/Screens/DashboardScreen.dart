import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../Core/Theme/tokens.dart';

import '../Constants/AppSizeClass.dart';
import '../l10n/app_localizations.dart';
import 'Customer/Screens/CustomerListScreen.dart';
import 'Dashboard/DashboardTabCubit.dart';
import 'Home/Screens/HomeScreen.dart';
import 'Order/Screens/OrderListScreen.dart';
import 'SettingsScreen.dart';

// ---------------------------------------------------------------------------
// DashboardScreen — the single place that owns the bottom nav bar. Tabs:
// Home, Orders, Customers, Settings. Uses IndexedStack so switching tabs
// doesn't rebuild/lose scroll position, and each tab keeps its own state.
// ---------------------------------------------------------------------------

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  int _selectedIndex = 0;
  final DashboardTabCubit _tabCubit = DashboardTabCubit();

  static const _tabs = <Widget>[
    HomeScreen(),
    OrderListScreen(showBackButton: false),
    CustomerListScreen(showBackButton: false),
    SettingsScreen(),
  ];

  void _onTabSelected(int index) {
    setState(() => _selectedIndex = index);
    _tabCubit.selectTab(index);
  }

  @override
  void dispose() {
    _tabCubit.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final sizes = AppSizes.of(context);

    return BlocProvider.value(
      value: _tabCubit,
      child: Scaffold(
        body: IndexedStack(index: _selectedIndex, children: _tabs),
        bottomNavigationBar: _BottomNav(
          sizes: sizes,
          selectedIndex: _selectedIndex,
          onSelect: _onTabSelected,
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Bottom navigation: the platform's own navigation bar, on the edge of the
// screen, every destination named in the app's language.
// ---------------------------------------------------------------------------
class _BottomNav extends StatelessWidget {
  final AppSizes sizes;
  final int selectedIndex;
  final ValueChanged<int> onSelect;

  const _BottomNav({
    required this.sizes,
    required this.selectedIndex,
    required this.onSelect,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return DecoratedBox(
      decoration: const BoxDecoration(border: Border(top: BorderSide(color: TpColors.line))),
      child: NavigationBar(
        selectedIndex: selectedIndex,
        onDestinationSelected: (i) {
          HapticFeedback.selectionClick();
          onSelect(i);
        },
        labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
        destinations: [
          NavigationDestination(icon: const Icon(Icons.home_outlined), selectedIcon: const Icon(Icons.home_rounded), label: l10n.navHome),
          NavigationDestination(icon: const Icon(Icons.receipt_long_outlined), selectedIcon: const Icon(Icons.receipt_long_rounded), label: l10n.navOrders),
          NavigationDestination(icon: const Icon(Icons.people_alt_outlined), selectedIcon: const Icon(Icons.people_alt_rounded), label: l10n.navCustomers),
          NavigationDestination(icon: const Icon(Icons.settings_outlined), selectedIcon: const Icon(Icons.settings_rounded), label: l10n.navSettings),
        ],
      ),
    );
  }
}
