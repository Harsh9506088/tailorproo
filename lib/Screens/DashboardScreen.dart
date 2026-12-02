import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:tailorproo/Core/Theme/AppFonts.dart';

import '../AppColors.dart';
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
        backgroundColor: AppColors.background,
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
// Bottom navigation — floating pill style, consistent icon pairs
// (outlined = inactive, filled = active) so every tab looks uniform.
// Labels come from AppLocalizations so they flip EN/HI with the app locale.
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

    final items = <_NavItem>[
      _NavItem(
        icon: Icons.home_outlined,
        activeIcon: Icons.home_rounded,
        label: l10n.navHome,
      ),
      _NavItem(
        icon: Icons.receipt_long_outlined,
        activeIcon: Icons.receipt_long_rounded,
        label: l10n.navOrders,
      ),
      _NavItem(
        icon: Icons.people_alt_outlined,
        activeIcon: Icons.people_alt_rounded,
        label: l10n.navCustomers,
      ),
      _NavItem(
        icon: Icons.settings_outlined,
        activeIcon: Icons.settings_rounded,
        label: l10n.navSettings,
      ),
    ];

    return Container(
      margin: EdgeInsets.fromLTRB(14, 0, 14, 10),
      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 6),
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: AppColors.shadow,
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        minimum: EdgeInsets.zero,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            for (int i = 0; i < items.length; i++)
              _NavIcon(
                item: items[i],
                active: selectedIndex == i,
                sizes: sizes,
                onTap: () => onSelect(i),
              ),
          ],
        ),
      ),
    );
  }
}

class _NavItem {
  final IconData icon;
  final IconData activeIcon;
  final String label;

  const _NavItem({
    required this.icon,
    required this.activeIcon,
    required this.label,
  });
}

class _NavIcon extends StatelessWidget {
  final _NavItem item;
  final bool active;
  final AppSizes sizes;
  final VoidCallback onTap;

  const _NavIcon({
    required this.item,
    required this.active,
    required this.sizes,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final color = active ? AppColors.primaryDark : AppColors.black.withValues(alpha: 0.6);

    // Every tab always shows its name under the icon: an icon alone is
    // guesswork for someone who doesn't read English menus every day.
    return Expanded(
      child: Semantics(
        button: true,
        selected: active,
        label: item.label,
        excludeSemantics: true,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(18),
          splashColor: AppColors.primaryDark.withValues(alpha: 0.08),
          highlightColor: Colors.transparent,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 56),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                AnimatedContainer(
                  duration: const Duration(milliseconds: 220),
                  curve: Curves.easeOut,
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                  decoration: BoxDecoration(
                    color: active
                        ? AppColors.primaryDark.withValues(alpha: 0.12)
                        : Colors.transparent,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Icon(
                    active ? item.activeIcon : item.icon,
                    color: color,
                    size: sizes.iconSize * 0.75,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  item.label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppFonts.style(
                    color: color,
                    fontSize: sizes.captionFontSize,
                    fontWeight: active ? FontWeight.w700 : FontWeight.w500,
                    height: 1.1,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
