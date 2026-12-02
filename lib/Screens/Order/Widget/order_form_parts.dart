import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';

import '../../../Constants/AppSizeClass.dart';
import '../../../Core/Theme/tokens.dart';
import '../../../Core/UI/tp_widgets.dart';
import '../../../Widget/AppTextField.dart';
import '../../../l10n/app_localizations.dart';
import '../../Customer/Bloc/AddCustomerBloc.dart';
import '../../Customer/Bloc/AddCustomerEvent.dart';
import '../../Customer/Bloc/AddCustomerState.dart';
import '../../Customer/Bloc/CustomerListBloc.dart';
import '../../Customer/Bloc/CustomerListEvent.dart';
import '../../Customer/Bloc/CustomerListState.dart';
import '../../Customer/Data/Models/CustomerModel.dart';
import '../../Customer/Screens/CustomerListScreen.dart' show CustomerAvatar;

// The pieces of the quick-order form: a section name, the chosen customer,
// the delivery date, the voice-notes mic, the save bar, and the sheet that
// picks or adds a customer.

/// Speak the notes instead of typing them; red while it's listening.
class MicButton extends StatelessWidget {
  final bool isListening;
  final VoidCallback onTap;
  final AppSizes sizes;

  const MicButton({super.key, required this.isListening, required this.onTap, required this.sizes});

  @override
  Widget build(BuildContext context) {
    return IconButton.filled(
      onPressed: onTap,
      iconSize: 26,
      style: IconButton.styleFrom(
        backgroundColor: isListening ? TpColors.late : TpColors.brandTint,
        foregroundColor: isListening ? TpColors.onBrand : TpColors.brandDeep,
        minimumSize: const Size(52, 52),
      ),
      icon: Icon(isListening ? Icons.mic_rounded : Icons.mic_none_rounded),
    );
  }
}

/// A section's name above its part of the form.
class SectionLabel extends StatelessWidget {
  final String text;
  final AppSizes sizes;

  const SectionLabel({super.key, required this.text, required this.sizes});

  @override
  Widget build(BuildContext context) => Text(text, style: TpText.heading());
}

/// A full-width outlined action, like "choose customer".
class OutlinedAddButton extends StatelessWidget {
  final String label;
  final IconData icon;
  final AppSizes sizes;
  final VoidCallback onTap;

  const OutlinedAddButton({
    super.key,
    required this.label,
    this.icon = Icons.add_rounded,
    required this.sizes,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return OutlinedButton.icon(
      onPressed: onTap,
      icon: Icon(icon),
      label: Text(label),
      style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(56)),
    );
  }
}

/// The customer this order is for, with a way to change them.
class SelectedCustomerCard extends StatelessWidget {
  final CustomerModel customer;
  final AppSizes sizes;
  final VoidCallback onChange;

  const SelectedCustomerCard({super.key, required this.customer, required this.sizes, required this.onChange});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Container(
      padding: const EdgeInsets.fromLTRB(TpSpace.m, TpSpace.s, TpSpace.xs, TpSpace.s),
      decoration: BoxDecoration(
        color: TpColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: TpColors.line),
      ),
      child: Row(
        children: [
          CustomerAvatar(name: customer.name, image: customer.image),
          const SizedBox(width: TpSpace.s),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(customer.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: TpText.bodyStrong()),
                Text(
                  customer.mobileNumber,
                  style: TpText.figure(size: 15, weight: FontWeight.w500, color: TpColors.inkMuted),
                ),
              ],
            ),
          ),
          TextButton(onPressed: onChange, child: Text(l10n.changeLabel)),
        ],
      ),
    );
  }
}

class _CustomerPickTile extends StatelessWidget {
  final CustomerModel customer;
  final AppSizes sizes;
  final VoidCallback onTap;

  const _CustomerPickTile({required this.customer, required this.sizes, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: TpSpace.s),
        child: Row(
          children: [
            CustomerAvatar(name: customer.name, image: customer.image),
            const SizedBox(width: TpSpace.s),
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
            const Icon(Icons.chevron_right_rounded, color: TpColors.inkFaint),
          ],
        ),
      ),
    );
  }
}

class _SheetSearchField extends StatelessWidget {
  final TextEditingController controller;
  final String hint;

  final ValueChanged<String> onChanged;

  const _SheetSearchField({required this.controller, required this.hint, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,

      onChanged: onChanged,
      decoration: InputDecoration(hintText: hint, prefixIcon: const Icon(Icons.search_rounded)),
    );
  }
}

/// The delivery date as a tappable line; opens the date picker.
class DeliveryDatePicker extends StatelessWidget {
  final DateTime? date;
  final AppSizes sizes;
  final VoidCallback onTap;

  const DeliveryDatePicker({super.key, required this.date, required this.sizes, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final locale = Localizations.localeOf(context).toLanguageTag();
    return Material(
      color: TpColors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(TpRadius.control),
        side: const BorderSide(color: TpColors.line),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(TpRadius.control),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(TpSpace.m, TpSpace.s, TpSpace.s, TpSpace.s),
          child: Row(
            children: [
              const Icon(Icons.event_outlined, color: TpColors.inkMuted),
              const SizedBox(width: TpSpace.s),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(l10n.deliveryDateLabel, style: TpText.caption(color: TpColors.inkMuted)),
                    Text(
                      date != null ? DateFormat.yMMMMEEEEd(locale).format(date!) : l10n.selectDeliveryDateHint,
                      style: TpText.bodyStrong(color: date != null ? TpColors.ink : TpColors.inkFaint),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right_rounded, color: TpColors.inkFaint),
            ],
          ),
        ),
      ),
    );
  }
}

class _PrimaryButton extends StatelessWidget {
  final String label;
  final AppSizes sizes;
  final bool isLoading;
  final VoidCallback onTap;

  const _PrimaryButton({required this.label, required this.sizes, this.isLoading = false, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return FilledButton(
      onPressed: isLoading ? null : onTap,
      style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(56)),
      child: isLoading
          ? const SizedBox(
              width: 22,
              height: 22,
              child: CircularProgressIndicator(strokeWidth: 2.4, color: TpColors.onBrand),
            )
          : Text(label),
    );
  }
}

/// The save action, fixed at the bottom above a hairline.
class BottomBar extends StatelessWidget {
  final AppSizes sizes;
  final double maxWidth;
  final bool isLoading;
  final String label;
  final VoidCallback onCreate;

  const BottomBar({
    super.key,
    required this.sizes,
    required this.maxWidth,
    this.isLoading = false,
    required this.onCreate,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: TpColors.paper,
        border: Border(top: BorderSide(color: TpColors.line)),
      ),
      child: SafeArea(
        top: false,
        child: Center(
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: maxWidth),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(TpSpace.m, TpSpace.s, TpSpace.m, TpSpace.s),
              child: _PrimaryButton(label: label, sizes: sizes, isLoading: isLoading, onTap: onCreate),
            ),
          ),
        ),
      ),
    );
  }
}

/// Picks a customer for the order, or adds a new one, in a bottom sheet.
class CustomerPickerSheet extends StatefulWidget {
  final AppSizes sizes;
  final TextEditingController searchController;

  const CustomerPickerSheet({super.key, required this.sizes, required this.searchController});

  @override
  State<CustomerPickerSheet> createState() => CustomerPickerSheetState();
}

class CustomerPickerSheetState extends State<CustomerPickerSheet> {
  final ScrollController _scrollController = ScrollController();
  String _query = '';
  bool _showAddForm = false;

  // Quick-add fields — kept minimal on purpose.
  final _addNameController = TextEditingController();
  final _addNumberController = TextEditingController();
  final _addAddressController = TextEditingController();
  File? _addImage;

  AppLocalizations get l10n => AppLocalizations.of(context)!;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    _addNameController.dispose();
    _addNumberController.dispose();
    _addAddressController.dispose();

    super.dispose();
  }

  void _onScroll() {
    if (!_scrollController.hasClients) return;
    final threshold = _scrollController.position.maxScrollExtent - 150;
    if (_scrollController.position.pixels >= threshold) {
      context.read<CustomerListBloc>().add(const CustomerListLoadMoreRequested());
    }
  }

  List<CustomerModel> _filter(List<CustomerModel> customers) {
    if (_query.trim().isEmpty) return customers;
    final q = _query.toLowerCase();
    return customers.where((c) => c.name.toLowerCase().contains(q) || c.mobileNumber.contains(q)).toList();
  }

  Future<void> _pickAddImage() async {
    final source = await showModalBottomSheet<ImageSource>(
      showDragHandle: false,
      context: context,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) {
        return SafeArea(
          child: Container(
            margin: const EdgeInsets.all(12),
            padding: const EdgeInsets.symmetric(vertical: 12),
            decoration: BoxDecoration(color: TpColors.surface, borderRadius: BorderRadius.circular(20)),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                ListTile(
                  leading: const Icon(Icons.photo_camera_outlined, color: TpColors.brand),
                  title: Text(l10n.takePhotoOption, style: TpText.body()),
                  onTap: () => Navigator.of(sheetContext).pop(ImageSource.camera),
                ),
                ListTile(
                  leading: const Icon(Icons.photo_library_outlined, color: TpColors.brand),
                  title: Text(l10n.chooseFromGalleryOption, style: TpText.body()),
                  onTap: () => Navigator.of(sheetContext).pop(ImageSource.gallery),
                ),
              ],
            ),
          ),
        );
      },
    );

    if (source == null) return;
    final picked = await ImagePicker().pickImage(source: source, maxWidth: 1080, imageQuality: 85);
    if (picked != null) {
      setState(() => _addImage = File(picked.path));
    }
  }

  String? _validateAddName(String? v) => (v == null || v.trim().isEmpty) ? l10n.errEnterName : null;

  String? _validateAddNumber(String? v) {
    if (v == null || v.trim().isEmpty) return l10n.errEnterNumber;
    final digitsOnly = v.replaceAll(RegExp(r'\D'), '');
    if (digitsOnly.length != 10) return l10n.errValidMobile10Digit;
    return null;
  }

  final _addFormKey = GlobalKey<FormState>();

  void _submitAdd() {
    FocusScope.of(context).unfocus();
    if (!_addFormKey.currentState!.validate()) return;

    context.read<AddCustomerBloc>().add(
      AddCustomerSubmitted(
        name: _addNameController.text.trim(),
        mobileNumber: _addNumberController.text.trim(),
        email: '',
        address: _addAddressController.text.trim(),
        city: '',
        state: '',
        pincode: '',
        notes: '',
        image: _addImage,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final sizes = widget.sizes;

    return BlocListener<AddCustomerBloc, AddCustomerState>(
      listener: (context, state) {
        if (state.status == AddCustomerStatus.success && state.customer != null) {
          Navigator.of(context).pop(state.customer);
        }
        if (state.status == AddCustomerStatus.failure) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.errorMessage ?? l10n.failedToAddCustomer),
              backgroundColor: Colors.red.shade600,
              behavior: SnackBarBehavior.floating,
            ),
          );
        }
      },
      child: Padding(
        padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
        child: Container(
          constraints: BoxConstraints(maxHeight: MediaQuery.of(context).size.height * 0.85),
          padding: EdgeInsets.fromLTRB(sizes.horizontalPadding, 20, sizes.horizontalPadding, 24),
          decoration: const BoxDecoration(
            color: TpColors.paper,
            borderRadius: BorderRadius.only(
              topLeft: Radius.circular(TpRadius.sheet),
              topRight: Radius.circular(TpRadius.sheet),
            ),
          ),
          child: _showAddForm ? _buildAddForm(sizes) : _buildPickerList(sizes),
        ),
      ),
    );
  }

  Widget _buildPickerList(AppSizes sizes) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Center(
          child: Container(
            width: 36,
            height: 4,
            decoration: BoxDecoration(color: TpColors.lineStrong, borderRadius: BorderRadius.circular(2)),
          ),
        ),
        SizedBox(height: sizes.cardSpacing),
        Text(l10n.selectCustomerSheetTitle, style: TpText.heading()),
        SizedBox(height: sizes.cardSpacing),
        _SheetSearchField(
          controller: widget.searchController,
          hint: l10n.searchByNameOrNumberHint,
          onChanged: (query) => setState(() => _query = query),
        ),
        SizedBox(height: sizes.cardSpacing),
        Flexible(
          child: BlocBuilder<CustomerListBloc, CustomerListState>(
            builder: (context, state) {
              final isFirstLoad = state.status == CustomerListStatus.loading && state.customers.isEmpty;

              if (isFirstLoad) {
                return const Padding(
                  padding: EdgeInsets.symmetric(vertical: 40),
                  child: Center(
                    child: SizedBox(
                      width: 32,
                      height: 32,
                      child: CircularProgressIndicator(strokeWidth: 2, color: TpColors.brand),
                    ),
                  ),
                );
              }

              if (state.status == CustomerListStatus.failure && state.customers.isEmpty) {
                return ErrorNote(
                  message: state.errorMessage ?? l10n.failedToLoadCustomers,
                  retryLabel: l10n.retry,
                  onRetry: () => context.read<CustomerListBloc>().add(const CustomerListRequested()),
                );
              }

              final filtered = _filter(state.customers);

              if (filtered.isEmpty) {
                return EmptyNote(icon: Icons.person_search_rounded, title: l10n.noMatchingCustomer);
              }

              final showLoadMore = _query.trim().isEmpty && state.status == CustomerListStatus.loadingMore;

              return ListView.separated(
                controller: _scrollController,
                shrinkWrap: true,
                itemCount: filtered.length + (showLoadMore ? 1 : 0),
                separatorBuilder: (_, _) => const Divider(indent: 64),
                itemBuilder: (context, index) {
                  if (index >= filtered.length) {
                    return const Padding(
                      padding: EdgeInsets.symmetric(vertical: 14),
                      child: Center(
                        child: SizedBox(
                          width: 22,
                          height: 22,
                          child: CircularProgressIndicator(strokeWidth: 2, color: TpColors.brand),
                        ),
                      ),
                    );
                  }
                  final customer = filtered[index];
                  return _CustomerPickTile(
                    customer: customer,
                    sizes: sizes,
                    onTap: () => Navigator.of(context).pop(customer),
                  );
                },
              );
            },
          ),
        ),
        SizedBox(height: sizes.cardSpacing),
        OutlinedAddButton(
          label: l10n.addNewCustomerButton,
          sizes: sizes,
          onTap: () => setState(() => _showAddForm = true),
        ),
      ],
    );
  }

  Widget _buildAddForm(AppSizes sizes) {
    return BlocBuilder<AddCustomerBloc, AddCustomerState>(
      builder: (context, state) {
        final isLoading = state.status == AddCustomerStatus.loading;

        return SingleChildScrollView(
          child: Form(
            key: _addFormKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    IconButton(
                      onPressed: isLoading ? null : () => setState(() => _showAddForm = false),
                      icon: const Icon(Icons.arrow_back_rounded),
                    ),
                    Text(l10n.addNewCustomerButton, style: TpText.heading()),
                  ],
                ),
                SizedBox(height: sizes.cardSpacing),

                // Photo
                Row(
                  children: [
                    CircleAvatar(
                      radius: 32,
                      backgroundColor: TpColors.sunk,
                      backgroundImage: _addImage != null ? FileImage(_addImage!) : null,
                      child: _addImage == null
                          ? const Icon(Icons.person_outline_rounded, color: TpColors.inkFaint, size: 30)
                          : null,
                    ),
                    const SizedBox(width: TpSpace.m),
                    TextButton.icon(
                      onPressed: isLoading ? null : _pickAddImage,
                      icon: const Icon(Icons.photo_camera_outlined),
                      label: Text(l10n.photoLabel),
                    ),
                  ],
                ),
                const SizedBox(height: TpSpace.m),

                AppTextField(
                  controller: _addNameController,
                  label: l10n.nameLabel,
                  hint: l10n.enterCustomerNameHint,
                  icon: Icons.person_rounded,
                  validator: _validateAddName,
                ),
                SizedBox(height: sizes.cardSpacing * 1.1),

                AppTextField(
                  controller: _addNumberController,
                  label: l10n.mobileNumberLabel,
                  hint: l10n.enterPhoneNumberHint,
                  icon: Icons.call_rounded,
                  keyboardType: TextInputType.phone,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly, LengthLimitingTextInputFormatter(10)],
                  validator: _validateAddNumber,
                ),
                SizedBox(height: sizes.cardSpacing * 1.1),

                AppTextField(
                  controller: _addAddressController,
                  label: l10n.addressOptionalLabel,
                  hint: l10n.enterAddressHint,
                  icon: Icons.location_on_rounded,
                  maxLines: 2,
                ),
                SizedBox(height: sizes.cardSpacing * 1.6),

                _PrimaryButton(
                  label: l10n.saveCustomerButton,
                  sizes: sizes,
                  isLoading: isLoading,
                  onTap: isLoading ? () {} : _submitAdd,
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
