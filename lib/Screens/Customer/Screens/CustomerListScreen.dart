import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../Core/Theme/tokens.dart';
import '../../../Core/UI/tp_widgets.dart';
import '../../../Constants/AppSizeClass.dart';
import '../../../Widget/AppHeader.dart';
import '../../../Core/Network/api_client.dart';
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

class CustomerListScreen extends StatelessWidget {
  final bool showBackButton;

  const CustomerListScreen({super.key, this.showBackButton = true});

  static const int tabIndex = 2;

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (_) => CustomerListBloc(CustomerRepository(ApiClient()))..add(const CustomerListRequested()),
        ),
        BlocProvider(create: (_) => DeleteCustomerBloc(CustomerRepository(ApiClient()))),
      ],
      child: Builder(
        builder: (innerContext) => DashboardTabRefresher(
          tabIndex: tabIndex,
          onTabSelected: () => innerContext.read<CustomerListBloc>().add(const CustomerListRequested()),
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
  State<_CustomerListScreenBody> createState() => _CustomerListScreenBodyState();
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
      context.read<CustomerListBloc>().add(const CustomerListLoadMoreRequested());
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
      value: SystemUiOverlayStyle.dark,
      child: Scaffold(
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
                  context.read<CustomerListBloc>().add(const CustomerListRequested());
                }
                if (state.status == DeleteCustomerStatus.failure) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(state.errorMessage ?? l10n.failedToDeleteCustomer),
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
              if (state.status == CustomerListStatus.failure && state.errorMessage != null) {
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
                  AppHeader(sizes: sizes, showBackButton: widget.showBackButton, title: l10n.customersTitle),
                  _SearchBar(
                    controller: _searchController,
                    hint: l10n.searchCustomersHint,
                    sizes: sizes,
                    onChanged: _onSearchChanged,
                    onClear: _clearSearch,
                  ),
                  if (state.status == CustomerListStatus.loadingMore && state.searchQuery.isNotEmpty)
                    const LinearProgressIndicator(minHeight: 2, backgroundColor: Colors.transparent)
                  else
                    const SizedBox(height: 2),
                  Expanded(child: SafeArea(top: false, bottom: false, child: _buildBody(context, state, sizes))),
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

  Widget _buildBody(BuildContext context, CustomerListState state, AppSizes sizes) {
    if (state.status == CustomerListStatus.loading && state.customers.isEmpty) {
      return const SingleChildScrollView(child: RowsSkeleton(rows: 7));
    }

    if (state.status == CustomerListStatus.failure && state.customers.isEmpty) {
      return Center(
        child: ErrorNote(
          message: state.errorMessage ?? l10n.failedToLoadCustomers,
          retryLabel: l10n.retry,
          onRetry: () => context.read<CustomerListBloc>().add(const CustomerListRequested()),
        ),
      );
    }

    final customers = state.filteredCustomers;
    final isSearching = state.searchQuery.isNotEmpty;
    final isFetchingMore = state.status == CustomerListStatus.loadingMore;

    if (customers.isEmpty) {
      if (isSearching && isFetchingMore) return const SingleChildScrollView(child: RowsSkeleton(rows: 3));
      return ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        children: [
          EmptyNote(
            icon: isSearching ? Icons.search_off_rounded : Icons.people_outline_rounded,
            title: isSearching ? l10n.noCustomersFound : l10n.noCustomersYet,
          ),
        ],
      );
    }

    return RefreshIndicator(
      onRefresh: _onRefresh,
      child: ListView.separated(
        controller: _scrollController,
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.only(top: TpSpace.xs, bottom: 96),
        itemCount: customers.length + (isFetchingMore && !isSearching ? 1 : 0),
        separatorBuilder: (_, _) => const Divider(indent: 76),
        itemBuilder: (context, index) {
          if (index >= customers.length) {
            return const _LoadMoreIndicator();
          }
          final customer = customers[index];
          return _CustomerTile(
            customer: customer,
            sizes: sizes,
            onEdit: () async {
              final result = await Navigator.of(
                context,
              ).push<dynamic>(MaterialPageRoute(builder: (context) => AddCustomerScreen(existingCustomer: customer)));
              if (!context.mounted) return;
              if (result != null) {
                context.read<CustomerListBloc>().add(const CustomerListRequested());
              }
            },
            onDelete: () => _confirmDelete(context, customer),
          );
        },
      ),
    );
  }

  Future<void> _confirmDelete(BuildContext context, CustomerModel customer) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l10n.deleteCustomerTitle),
        content: Text(l10n.deleteCustomerConfirm(customer.name)),
        actions: [
          TextButton(onPressed: () => Navigator.of(dialogContext).pop(false), child: Text(l10n.cancel)),
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            style: TextButton.styleFrom(foregroundColor: TpColors.late),
            child: Text(l10n.delete),
          ),
        ],
      ),
    );

    if (confirmed != true) return;
    if (!context.mounted) return;

    context.read<DeleteCustomerBloc>().add(DeleteCustomerRequested(customer.id));
  }
}

class _AddCustomerFab extends StatelessWidget {
  final AppSizes sizes;

  const _AddCustomerFab({required this.sizes});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return FloatingActionButton.extended(
      heroTag: null,
      onPressed: () async {
        final result = await Navigator.of(
          context,
        ).push(MaterialPageRoute(builder: (context) => const AddCustomerScreen()));
        if (result != null && context.mounted) {
          context.read<CustomerListBloc>().add(const CustomerListRequested());
        }
      },
      icon: const Icon(Icons.person_add_alt_rounded),
      label: Text(l10n.actionAddCustomer),
    );
  }
}

/// A customer's initial (or photo) in a soft green circle.
class CustomerAvatar extends StatelessWidget {
  const CustomerAvatar({super.key, required this.name, this.image, this.size = 44, this.onDark = false});

  final String name;
  final String? image;
  final double size;
  final bool onDark;

  @override
  Widget build(BuildContext context) {
    final hasImage = image != null && image!.isNotEmpty;
    final initial = name.trim().isEmpty ? '?' : name.trim().characters.first.toUpperCase();
    return CircleAvatar(
      radius: size / 2,
      backgroundColor: onDark ? TpColors.brand : TpColors.brandTint,
      backgroundImage: hasImage ? NetworkImage(image!) : null,
      child: hasImage
          ? null
          : Text(
              initial,
              style: TpText.figure(
                size: size * 0.42,
                weight: FontWeight.w700,
                color: onDark ? TpColors.onBrand : TpColors.brandDeep,
              ),
            ),
    );
  }
}

/// One customer as a ruled row: who, their number, where they live.
class _CustomerTile extends StatelessWidget {
  final CustomerModel customer;
  final AppSizes sizes;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const _CustomerTile({required this.customer, required this.sizes, required this.onEdit, required this.onDelete});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final address = customer.address.trim();

    return InkWell(
      onTap: () {
        Navigator.of(context).push(MaterialPageRoute(builder: (_) => CustomerDetailScreen(customerId: customer.id)));
      },
      child: Padding(
        padding: const EdgeInsets.fromLTRB(TpSpace.gutter, TpSpace.s, TpSpace.xxs, TpSpace.s),
        child: Row(
          children: [
            CustomerAvatar(name: customer.name, image: customer.image),
            const SizedBox(width: TpSpace.s),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(customer.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: TpText.bodyStrong()),
                  Text.rich(
                    TextSpan(
                      children: [
                        TextSpan(
                          text: customer.mobileNumber,
                          style: TpText.figure(size: 15, weight: FontWeight.w500, color: TpColors.inkMuted),
                        ),
                        if (address.isNotEmpty)
                          TextSpan(
                            text: '  ·  $address',
                            style: TpText.caption(color: TpColors.inkFaint),
                          ),
                      ],
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            PopupMenuButton<String>(
              icon: const Icon(Icons.more_vert_rounded, color: TpColors.inkFaint),
              onSelected: (v) {
                if (v == 'edit') onEdit();
                if (v == 'delete') onDelete();
              },
              itemBuilder: (_) => [
                PopupMenuItem(
                  value: 'edit',
                  child: ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(Icons.edit_outlined),
                    title: Text(l10n.editLabel),
                  ),
                ),
                PopupMenuItem(
                  value: 'delete',
                  child: ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(Icons.delete_outline_rounded, color: TpColors.late),
                    title: Text(l10n.delete, style: const TextStyle(color: TpColors.late)),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _LoadMoreIndicator extends StatelessWidget {
  const _LoadMoreIndicator();

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.symmetric(vertical: TpSpace.l),
      child: Center(child: SizedBox(width: 24, height: 24, child: CircularProgressIndicator(strokeWidth: 2))),
    );
  }
}

/// Find a customer by name or mobile number.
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
      padding: const EdgeInsets.fromLTRB(TpSpace.gutter, TpSpace.xs, TpSpace.gutter, TpSpace.xs),
      child: TextField(
        controller: controller,
        onChanged: onChanged,
        textInputAction: TextInputAction.search,
        decoration: InputDecoration(
          hintText: hint,
          prefixIcon: const Icon(Icons.search_rounded),
          suffixIcon: controller.text.isEmpty
              ? null
              : IconButton(icon: const Icon(Icons.close_rounded), onPressed: onClear),
        ),
      ),
    );
  }
}
