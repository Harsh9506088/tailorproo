import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../AppColors.dart';
import '../../../Constants/AppSizeClass.dart';
import '../../../Widget/AppHeader.dart';
import '../../../core/network/api_client.dart';
import '../../../l10n/app_localizations.dart';
import '../../Dashboard/DashboardTabRefresher.dart';
import '../Bloc/CustomerListBloc.dart';
import '../Bloc/CustomerListEvent.dart';
import '../Bloc/CustomerListState.dart';
import '../Bloc/DeleteCustomerBloc.dart';
import '../Bloc/DeleteCustomerEvent.dart';
import '../Bloc/DeleteCustomerState.dart';
import '../Data/Models/CustomerModel.dart';
import '../Data/Repository/CustomerRepository.dart';
import 'AddCustomerScreen.dart';
import '../../Customer Details/CustomerDetailScreen.dart';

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

class CustomerListScreen extends StatelessWidget {
  final bool showBackButton;

  const CustomerListScreen({super.key, this.showBackButton = true});

  static const int tabIndex = 2;

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (_) =>
              CustomerListBloc(CustomerRepository(ApiClient()))
                ..add(const CustomerListRequested()),
        ),
        BlocProvider(
          create: (_) => DeleteCustomerBloc(CustomerRepository(ApiClient())),
        ),
      ],
      child: Builder(
        builder: (innerContext) => DashboardTabRefresher(
          tabIndex: tabIndex,
          onTabSelected: () => innerContext.read<CustomerListBloc>().add(
            const CustomerListRequested(),
          ),
          child: _CustomerListScreenBody(showBackButton: showBackButton),
        ),
      ),
    );
  }
}

class _CustomerListScreenBody extends StatefulWidget {
  final bool showBackButton;

  const _CustomerListScreenBody({required this.showBackButton});

  @override
  State<_CustomerListScreenBody> createState() =>
      _CustomerListScreenBodyState();
}

class _CustomerListScreenBodyState extends State<_CustomerListScreenBody> {
  final ScrollController _scrollController = ScrollController();
  final TextEditingController _searchController = TextEditingController();
  Timer? _debounce;

  AppLocalizations get l10n => AppLocalizations.of(context)!;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _searchController.dispose();
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (!_scrollController.hasClients) return;
    final threshold = _scrollController.position.maxScrollExtent - 200;
    if (_scrollController.position.pixels >= threshold) {
      context.read<CustomerListBloc>().add(
        const CustomerListLoadMoreRequested(),
      );
    }
  }

  void _onSearchChanged(String value) {
    setState(() {}); // clear icon toggle ke liye
    context.read<CustomerListBloc>().add(CustomerListSearchChanged(value));
  }

  void _clearSearch() {
    _searchController.clear();
    setState(() {});
    context.read<CustomerListBloc>().add(const CustomerListSearchChanged(''));
  }

  Future<void> _onRefresh() async {
    context.read<CustomerListBloc>().add(const CustomerListRequested());
    await Future.delayed(const Duration(milliseconds: 300));
  }

  @override
  Widget build(BuildContext context) {
    final sizes = AppSizes.of(context);

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: AppColors.background,
        body: MultiBlocListener(
          listeners: [
            BlocListener<DeleteCustomerBloc, DeleteCustomerState>(
              listener: (context, state) {
                if (state.status == DeleteCustomerStatus.success) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(l10n.customerDeletedSuccess),
                      backgroundColor: Colors.green.shade600,
                      behavior: SnackBarBehavior.floating,
                    ),
                  );
                  context.read<CustomerListBloc>().add(
                    const CustomerListRequested(),
                  );
                }
                if (state.status == DeleteCustomerStatus.failure) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        state.errorMessage ?? l10n.failedToDeleteCustomer,
                      ),
                      backgroundColor: Colors.red.shade600,
                      behavior: SnackBarBehavior.floating,
                    ),
                  );
                }
              },
            ),
          ],
          child: BlocConsumer<CustomerListBloc, CustomerListState>(
            listener: (context, state) {
              if (state.status == CustomerListStatus.failure &&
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
              return Column(
                children: [
                  AppHeader(
                    sizes: sizes,
                    showBackButton: widget.showBackButton,
                    title: l10n.customersTitle,
                    trailingIcon: Icons.people_alt_rounded,
                  ),
                  _SearchBar(
                    controller: _searchController,
                    hint: l10n.searchCustomersHint,
                    sizes: sizes,
                    onChanged: _onSearchChanged,
                    onClear: _clearSearch,
                  ),
                  if (state.status == CustomerListStatus.loadingMore &&
                      state.searchQuery.isNotEmpty)
                    const LinearProgressIndicator(
                      minHeight: 2,
                      color: AppColors.primary,
                      backgroundColor: Colors.transparent,
                    )
                  else
                    const SizedBox(height: 2),
                  Expanded(
                    child: SafeArea(
                      top: false,
                      bottom: false,
                      child: _buildBody(context, state, sizes),
                    ),
                  ),
                ],
              );
            },
          ),
        ),
        floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
        floatingActionButton: _AddCustomerFab(sizes: sizes),
      ),
    );
  }

  Widget _buildBody(
    BuildContext context,
    CustomerListState state,
    AppSizes sizes,
  ) {
    if (state.status == CustomerListStatus.loading && state.customers.isEmpty) {
      return const _LoadingState();
    }

    if (state.status == CustomerListStatus.failure && state.customers.isEmpty) {
      return _ErrorState(
        message: state.errorMessage ?? l10n.failedToLoadCustomers,
        onRetry: () =>
            context.read<CustomerListBloc>().add(const CustomerListRequested()),
      );
    }

    final customers = state.filteredCustomers;
    final isSearching = state.searchQuery.isNotEmpty;
    final isFetchingMore = state.status == CustomerListStatus.loadingMore;

    if (customers.isEmpty) {
      if (isSearching && isFetchingMore) return const _LoadingState();
      return _EmptyState(sizes: sizes, isSearching: isSearching);
    }

    return RefreshIndicator(
      color: AppColors.primary,
      onRefresh: _onRefresh,
      child: ListView.separated(
        controller: _scrollController,
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        physics: const AlwaysScrollableScrollPhysics(),
        padding: EdgeInsets.fromLTRB(
          sizes.horizontalPadding,
          sizes.cardSpacing * 0.6,
          sizes.horizontalPadding,
          sizes.cardSpacing * 6,
        ),
        itemCount: customers.length + (isFetchingMore && !isSearching ? 1 : 0),
        separatorBuilder: (_, _) => SizedBox(height: sizes.cardSpacing * 0.7),
        itemBuilder: (context, index) {
          if (index >= customers.length) {
            return const _LoadMoreIndicator();
          }
          final customer = customers[index];
          return _CustomerTile(
            customer: customer,
            sizes: sizes,
            onEdit: () async {
              final result = await Navigator.of(context).push<dynamic>(
                MaterialPageRoute(
                  builder: (context) =>
                      AddCustomerScreen(existingCustomer: customer),
                ),
              );
              if (!context.mounted) return;
              if (result != null) {
                context.read<CustomerListBloc>().add(
                  const CustomerListRequested(),
                );
              }
            },
            onDelete: () => _confirmDelete(context, customer),
          );
        },
      ),
    );
  }

  Future<void> _confirmDelete(
    BuildContext context,
    CustomerModel customer,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        title: Text(
          l10n.deleteCustomerTitle,
          style: GoogleFonts.inter(fontWeight: FontWeight.w700),
        ),
        content: Text(
          l10n.deleteCustomerConfirm(customer.name),
          style: GoogleFonts.inter(
            color: AppColors.black.withValues(alpha: 0.65),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(
              l10n.cancel,
              style: GoogleFonts.inter(
                color: AppColors.black.withValues(alpha: 0.6),
              ),
            ),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(
              l10n.delete,
              style: GoogleFonts.inter(
                color: Colors.red.shade600,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );

    if (confirmed != true) return;
    if (!context.mounted) return;

    context.read<DeleteCustomerBloc>().add(
      DeleteCustomerRequested(customer.id),
    );
  }
}

// ---------------------------------------------------------------------------
// Gold "+" FAB — the clear, single way to add a new customer.
// ---------------------------------------------------------------------------
class _AddCustomerFab extends StatelessWidget {
  final AppSizes sizes;

  const _AddCustomerFab({required this.sizes});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return FloatingActionButton.extended(
      backgroundColor: AppColors.primary,
      foregroundColor: AppColors.black,
      heroTag: null,
      elevation: 4,
      onPressed: () async {
        final result = await Navigator.of(context).push(
          MaterialPageRoute(builder: (context) => const AddCustomerScreen()),
        );
        // If a customer was added, refresh the list to show it.
        if (result != null && context.mounted) {
          context.read<CustomerListBloc>().add(const CustomerListRequested());
        }
      },
      icon: Icon(
        Icons.add_rounded,
        size: sizes.iconSize * 0.55,
        color: AppColors.white,
      ),
      label: Text(
        l10n.actionAddCustomer,
        style: GoogleFonts.inter(
          fontWeight: FontWeight.w700,
          color: AppColors.white,
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// One row in the list — ring avatar, name + number, divider, chevron.
// Now driven by CustomerModel (real API data) instead of a local mock class.
// ---------------------------------------------------------------------------
class _CustomerTile extends StatelessWidget {
  final CustomerModel customer;
  final AppSizes sizes;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const _CustomerTile({
    required this.customer,
    required this.sizes,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final hasImage = customer.image != null && customer.image!.isNotEmpty;
    final address = (customer.address ?? '').trim();

    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: () {
          Navigator.of(context).push(
            MaterialPageRoute(
              builder: (_) => CustomerDetailScreen(customerId: customer.id),
            ),
          );
        },
        splashColor: AppColors.primary.withValues(alpha: 0.12),
        highlightColor: AppColors.primary.withValues(alpha: 0.06),
        child: Ink(
          padding: const EdgeInsets.fromLTRB(14, 14, 6, 12),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: AppColors.black.withValues(alpha: 0.06)),
            boxShadow: [
              BoxShadow(
                color: AppColors.black.withValues(alpha: 0.06),
                blurRadius: 14,
                offset: const Offset(0, 5),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ───── Header ─────
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(2.5),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: AppColors.primary.withValues(alpha: 0.5),
                        width: 1.6,
                      ),
                    ),
                    child: CircleAvatar(
                      radius: sizes.iconSize * 0.5,
                      backgroundColor: AppColors.primary.withValues(
                        alpha: 0.15,
                      ),
                      backgroundImage: hasImage
                          ? NetworkImage(customer.image!)
                          : null,
                      child: hasImage
                          ? null
                          : Text(
                              customer.name.isNotEmpty
                                  ? customer.name[0].toUpperCase()
                                  : '?',
                              style: GoogleFonts.inter(
                                color: AppColors.primaryDark,
                                fontSize: sizes.labelFontSize + 3,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      customer.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.inter(
                        color: AppColors.black,
                        fontSize: sizes.labelFontSize + 3,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  PopupMenuButton<String>(
                    icon: Icon(
                      Icons.more_vert_rounded,
                      color: AppColors.black.withValues(alpha: 0.4),
                    ),
                    padding: EdgeInsets.zero,
                    color: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                    onSelected: (v) {
                      if (v == 'edit') onEdit();
                      if (v == 'delete') onDelete();
                    },
                    itemBuilder: (_) => [
                      PopupMenuItem(
                        value: 'edit',
                        child: Row(
                          children: [
                            const Icon(
                              Icons.edit_outlined,
                              size: 18,
                              color: AppColors.primaryDark,
                            ),
                            const SizedBox(width: 10),
                            Text(
                              l10n.editLabel,
                              style: GoogleFonts.inter(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                      PopupMenuItem(
                        value: 'delete',
                        child: Row(
                          children: [
                            Icon(
                              Icons.delete_outline_rounded,
                              size: 18,
                              color: Colors.red.shade600,
                            ),
                            const SizedBox(width: 10),
                            Text(
                              l10n.delete,
                              style: GoogleFonts.inter(
                                color: Colors.red.shade600,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ),

              const SizedBox(height: 12),

              // ───── Info strip ─────
              Container(
                width: double.infinity,
                margin: const EdgeInsets.only(right: 8),
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 10,
                ),
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.05),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: AppColors.primary.withValues(alpha: 0.10),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _InfoRow(
                      icon: Icons.call_rounded,
                      text: customer.mobileNumber,
                      sizes: sizes,
                      bold: true,
                    ),
                    if (address.isNotEmpty) ...[
                      const SizedBox(height: 8),
                      _InfoRow(
                        icon: Icons.location_on_rounded,
                        text: address,
                        sizes: sizes,
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final IconData icon;
  final String text;
  final AppSizes sizes;
  final bool bold;

  const _InfoRow({
    required this.icon,
    required this.text,
    required this.sizes,
    this.bold = false,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: sizes.labelFontSize + 3, color: AppColors.primaryDark),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            text,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: GoogleFonts.inter(
              color: AppColors.black.withValues(alpha: bold ? 0.85 : 0.6),
              fontSize: sizes.labelFontSize,
              fontWeight: bold ? FontWeight.w700 : FontWeight.w500,
            ),
          ),
        ),
      ],
    );
  }
}

class _LoadingState extends StatelessWidget {
  const _LoadingState();

  @override
  Widget build(BuildContext context) {
    return const Center(child: SpinKitWave(color: AppColors.primary, size: 36));
  }
}

// ---------------------------------------------------------------------------
// Small footer spinner shown at the bottom of the list while the next
// page is being fetched.
// ---------------------------------------------------------------------------
class _LoadMoreIndicator extends StatelessWidget {
  const _LoadMoreIndicator();

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.symmetric(vertical: 20),
      child: Center(child: SpinKitWave(color: AppColors.primary, size: 24)),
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
              style: GoogleFonts.inter(
                color: AppColors.black.withValues(alpha: 0.6),
                fontSize: 14,
              ),
            ),
            const SizedBox(height: 16),
            TextButton(
              onPressed: onRetry,
              child: Text(
                l10n.retry,
                style: GoogleFonts.inter(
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
// Empty state — shown if there are no customers yet.
// ---------------------------------------------------------------------------
class _EmptyState extends StatelessWidget {
  final AppSizes sizes;
  final bool isSearching;

  const _EmptyState({required this.sizes, this.isSearching = false});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return LayoutBuilder(
      builder: (context, constraints) {
        return SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: constraints.maxHeight),
            child: Center(
              child: Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: sizes.horizontalPadding,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      isSearching
                          ? Icons.search_off_rounded
                          : Icons.people_outline_rounded,
                      size: sizes.iconSize * 2,
                      color: AppColors.black.withValues(alpha: 0.2),
                    ),
                    SizedBox(height: sizes.cardSpacing),
                    Text(
                      isSearching ? l10n.noCustomersFound : l10n.noCustomersYet,
                      textAlign: TextAlign.center,
                      style: GoogleFonts.inter(
                        color: AppColors.black.withValues(alpha: 0.5),
                        fontSize: sizes.labelFontSize + 1,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

// ---------------------------------------------------------------------------
// Small pill showing total order count — now icon-led for quicker scanning.
// ---------------------------------------------------------------------------
class _OrderCountBadge extends StatelessWidget {
  final int count;
  final AppSizes sizes;

  const _OrderCountBadge({required this.count, required this.sizes});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 10),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [AppColors.primaryLight, AppColors.primary],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withValues(alpha: 0.3),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.shopping_bag_rounded,
            color: AppColors.white,
            size: sizes.labelFontSize + 2,
          ),
          const SizedBox(width: 4),
          Text(
            '$count',
            style: GoogleFonts.inter(
              color: AppColors.white,
              fontSize: sizes.labelFontSize + 1,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Search bar — name ya mobile number se customer dhundo.
// ---------------------------------------------------------------------------
class _SearchBar extends StatelessWidget {
  final TextEditingController controller;
  final String hint;
  final AppSizes sizes;
  final ValueChanged<String> onChanged;
  final VoidCallback onClear;

  const _SearchBar({
    required this.controller,
    required this.hint,
    required this.sizes,
    required this.onChanged,
    required this.onClear,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(
        sizes.horizontalPadding,
        sizes.cardSpacing,
        sizes.horizontalPadding,
        sizes.cardSpacing * 0.4,
      ),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.black.withValues(alpha: 0.06)),
          boxShadow: [
            BoxShadow(
              color: AppColors.black.withValues(alpha: 0.05),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: TextField(
          controller: controller,
          onChanged: onChanged,
          textInputAction: TextInputAction.search,
          style: GoogleFonts.inter(
            color: AppColors.black,
            fontSize: sizes.labelFontSize + 1,
          ),
          cursorColor: AppColors.primaryDark,
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: GoogleFonts.inter(
              color: AppColors.black.withValues(alpha: 0.4),
              fontSize: sizes.labelFontSize + 1,
            ),
            prefixIcon: Icon(
              Icons.search_rounded,
              color: AppColors.black.withValues(alpha: 0.45),
            ),
            suffixIcon: controller.text.isEmpty
                ? null
                : IconButton(
                    icon: Icon(
                      Icons.close_rounded,
                      color: AppColors.black.withValues(alpha: 0.5),
                    ),
                    onPressed: onClear,
                  ),
            border: InputBorder.none,
            contentPadding: const EdgeInsets.symmetric(vertical: 14),
          ),
        ),
      ),
    );
  }
}
