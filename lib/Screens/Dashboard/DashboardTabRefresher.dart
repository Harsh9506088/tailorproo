import 'dart:async';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'DashboardTabCubit.dart';


/// Screen ko wrap karo — jab bhi is [tabIndex] wala tab dashboard me select
/// hota hai, [onTabSelected] silently call hota hai (koi loader/rebuild
/// force nahi hota, bas tumhara bloc apna refresh event fire karta hai).
///
/// Agar ye screen dashboard ke bahar standalone push hui ho (jaise
/// CustomerListScreen HomeScreen se direct bhi open hoti hai), to
/// DashboardTabCubit context me milega hi nahi — us case me ye widget
/// chup chaap kuch nahi karta, crash nahi hoga.
class DashboardTabRefresher extends StatefulWidget {
  final int tabIndex;
  final VoidCallback onTabSelected;
  final Widget child;

  const DashboardTabRefresher({
    super.key,
    required this.tabIndex,
    required this.onTabSelected,
    required this.child,
  });

  @override
  State<DashboardTabRefresher> createState() => _DashboardTabRefresherState();
}

class _DashboardTabRefresherState extends State<DashboardTabRefresher> {
  StreamSubscription<int>? _sub;
  bool _attached = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_attached) return;
    _attached = true;

    DashboardTabCubit? cubit;
    try {
      cubit = context.read<DashboardTabCubit>();
    } catch (_) {
      cubit = null; // dashboard ke bahar hai — kuch nahi karna
    }
    if (cubit == null) return;

    _sub = cubit.stream.listen((index) {
      if (index == widget.tabIndex) widget.onTabSelected();
    });
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}