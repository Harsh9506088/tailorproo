import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:tailorproo/Core/Theme/AppFonts.dart';
import 'package:image_picker/image_picker.dart';
import 'package:tailorproo/Screens/Customer/Bloc/AddCustomerBloc.dart';
import 'package:tailorproo/Screens/Customer/Data/Repository/CustomerRepository.dart';

import '../../../AppColors.dart';
import '../../../Core/Theme/tokens.dart';
import '../../../Core/UI/tp_widgets.dart';
import '../../../Constants/AppSizeClass.dart';
import '../../../Widget/AppHeader.dart';
import '../../../Widget/AppTextField.dart';
import '../../../Core/Network/api_client.dart';
import '../../../l10n/app_localizations.dart';
import '../Bloc/AddCustomerEvent.dart';
import '../Bloc/AddCustomerState.dart';
import '../Bloc/DeleteCustomerBloc.dart';
import '../Bloc/DeleteCustomerEvent.dart';
import '../Bloc/DeleteCustomerState.dart';
import '../Bloc/EditCustomerBloc.dart';
import '../Bloc/EditCustomerEvent.dart';
import '../Bloc/EditCustomerState.dart';
import '../Data/Models/CustomerModel.dart';

// ---------------------------------------------------------------------------
// Add / Edit Customer Screen — SIMPLIFIED: only Photo, Name, Mobile Number,
// Address (optional). Meant to be fast for elderly tailors to fill in
// seconds, either standalone or from inside the Create Order flow.
//
// Pop result contract:
//  - Add mode success            -> pops with the new CustomerModel
//  - Edit mode save success      -> pops with the updated CustomerModel
//  - Edit mode delete success    -> pops with the string 'deleted'
//  - Cancelled / no change       -> pops with null
// ---------------------------------------------------------------------------

class AddCustomerScreen extends StatelessWidget {
  final CustomerModel? existingCustomer;

  const AddCustomerScreen({super.key, this.existingCustomer});

  bool get _isEditMode => existingCustomer != null;

  @override
  Widget build(BuildContext context) {
    if (_isEditMode) {
      return MultiBlocProvider(
        providers: [
          BlocProvider(create: (_) => EditCustomerBloc(CustomerRepository(ApiClient()))),
          BlocProvider(create: (_) => DeleteCustomerBloc(CustomerRepository(ApiClient()))),
        ],
        child: _AddCustomerScreenBody(existingCustomer: existingCustomer),
      );
    }
    return BlocProvider(
      create: (_) => AddCustomerBloc(CustomerRepository(ApiClient())),
      child: const _AddCustomerScreenBody(existingCustomer: null),
    );
  }
}

class _AddCustomerScreenBody extends StatefulWidget {
  final CustomerModel? existingCustomer;

  const _AddCustomerScreenBody({required this.existingCustomer});

  bool get isEditMode => existingCustomer != null;

  @override
  State<_AddCustomerScreenBody> createState() => _AddCustomerScreenBodyState();
}

class _AddCustomerScreenBodyState extends State<_AddCustomerScreenBody> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _numberController;
  late final TextEditingController _addressController;

  File? _pickedImage;
  bool _existingImageRemoved = false;
  late bool _whatsappOptIn;

  AppLocalizations get l10n => AppLocalizations.of(context)!;

  @override
  void initState() {
    super.initState();
    final c = widget.existingCustomer;
    _nameController = TextEditingController(text: c?.name ?? '');
    _numberController = TextEditingController(text: c?.mobileNumber ?? '');
    _addressController = TextEditingController(text: c?.address ?? '');
    _whatsappOptIn = c?.whatsappOptIn ?? true;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _numberController.dispose();
    _addressController.dispose();
    super.dispose();
  }

  String? _validateRequired(String? value, String label) {
    if (value == null || value.trim().isEmpty) {
      return l10n.errPleaseEnterField2(label);
    }
    return null;
  }

  String? _validateMobile(String? value) {
    if (value == null || value.trim().isEmpty) {
      return l10n.errEnterNumber;
    }
    final digitsOnly = value.replaceAll(RegExp(r'\D'), '');
    if (digitsOnly.length != 10) {
      return l10n.errValidMobile10Digit;
    }
    return null;
  }

  bool get _hasAnyImage =>
      _pickedImage != null ||
      (widget.existingCustomer?.image != null && widget.existingCustomer!.image!.isNotEmpty && !_existingImageRemoved);

  Future<void> _pickImage() async {
    final picker = ImagePicker();

    final action = await showModalBottomSheet<_ImageSheetAction>(
      showDragHandle: false,
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => _ImageSourceSheet(showRemove: _hasAnyImage),
    );

    if (action == null) return;

    if (action == _ImageSheetAction.remove) {
      setState(() {
        _pickedImage = null;
        _existingImageRemoved = true;
      });
      return;
    }

    final source = action == _ImageSheetAction.camera ? ImageSource.camera : ImageSource.gallery;

    final picked = await picker.pickImage(source: source, maxWidth: 1080, imageQuality: 85);

    if (picked != null) {
      setState(() {
        _pickedImage = File(picked.path);
        _existingImageRemoved = false;
      });
    }
  }

  void _save() {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;

    if (widget.isEditMode) {
      context.read<EditCustomerBloc>().add(
        EditCustomerSubmitted(
          customerId: widget.existingCustomer!.id,
          name: _nameController.text.trim(),
          mobileNumber: _numberController.text.trim(),
          email: '',
          address: _addressController.text.trim(),
          city: '',
          state: '',
          pincode: '',
          notes: '',
          image: _pickedImage,
          removeImage: _existingImageRemoved,
          whatsappOptIn: _whatsappOptIn,
        ),
      );
    } else {
      context.read<AddCustomerBloc>().add(
        AddCustomerSubmitted(
          name: _nameController.text.trim(),
          mobileNumber: _numberController.text.trim(),
          email: '',
          address: _addressController.text.trim(),
          city: '',
          state: '',
          pincode: '',
          notes: '',
          image: _pickedImage,
          whatsappOptIn: _whatsappOptIn,
        ),
      );
    }
  }

  Future<void> _confirmDelete() async {
    final customer = widget.existingCustomer;
    if (customer == null) return;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        title: Text(l10n.deleteCustomerTitle, style: AppFonts.style(fontWeight: FontWeight.w700)),
        content: Text(
          l10n.deleteCustomerConfirm(customer.name),
          style: AppFonts.style(color: AppColors.black.withValues(alpha: 0.65)),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(l10n.cancel, style: AppFonts.style(color: AppColors.black.withValues(alpha: 0.6))),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(
              l10n.delete,
              style: AppFonts.style(color: Colors.red.shade600, fontWeight: FontWeight.w700),
            ),
          ),
        ],
      ),
    );

    if (confirmed != true) return;
    if (!context.mounted) return;

    context.read<DeleteCustomerBloc>().add(DeleteCustomerRequested(customer.id));
  }

  @override
  Widget build(BuildContext context) {
    final sizes = AppSizes.of(context);
    final title = widget.isEditMode ? l10n.editCustomerTitle : l10n.addCustomerTitle;
    final buttonLabel = widget.isEditMode ? l10n.saveChanges : l10n.saveCustomerButton;

    Widget bodyFor({required bool isSaving, required bool isDeleting, required VoidCallback onSaveTap}) {
      final isBusy = isSaving || isDeleting;

      return AnnotatedRegion<SystemUiOverlayStyle>(
        value: SystemUiOverlayStyle.dark,
        child: Scaffold(
          body: Stack(
            children: [
              Column(
                children: [
                  AppHeader(sizes: sizes, title: title),
                  Expanded(
                    child: SafeArea(
                      top: false,
                      bottom: false,
                      child: SingleChildScrollView(
                        padding: EdgeInsets.fromLTRB(
                          sizes.horizontalPadding,
                          sizes.cardSpacing * 1.5,
                          sizes.horizontalPadding,
                          sizes.cardSpacing,
                        ),
                        child: Form(
                          key: _formKey,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              _ImagePicker(
                                sizes: sizes,
                                imageFile: _pickedImage,
                                existingImageUrl: _existingImageRemoved ? null : widget.existingCustomer?.image,
                                onTap: isBusy ? () {} : _pickImage,
                              ),
                              SizedBox(height: sizes.cardSpacing * 2),

                              AppTextField(
                                controller: _nameController,
                                label: l10n.nameLabel,
                                hint: l10n.enterCustomerNameHint,
                                icon: Icons.person_rounded,
                                validator: (v) => _validateRequired(v, l10n.aNameLabel),
                              ),
                              SizedBox(height: sizes.cardSpacing * 1.3),

                              AppTextField(
                                controller: _numberController,
                                label: l10n.mobileNumberLabel,
                                hint: l10n.enterPhoneNumberHint,
                                icon: Icons.call_rounded,
                                keyboardType: TextInputType.phone,
                                inputFormatters: [
                                  FilteringTextInputFormatter.digitsOnly,
                                  LengthLimitingTextInputFormatter(10),
                                ],
                                validator: _validateMobile,
                              ),
                              SizedBox(height: sizes.cardSpacing * 1.3),

                              AppTextField(
                                controller: _addressController,
                                label: l10n.addressOptionalLabel,
                                hint: l10n.enterAddressHint,
                                icon: Icons.location_on_rounded,
                                keyboardType: TextInputType.streetAddress,
                                maxLines: 3,
                              ),
                              SizedBox(height: sizes.cardSpacing * 1.3),

                              _WhatsAppConsent(
                                value: _whatsappOptIn,
                                onChanged: isBusy ? null : (v) => setState(() => _whatsappOptIn = v),
                              ),
                              SizedBox(height: sizes.cardSpacing * 2.5),

                              _SaveButton(sizes: sizes, isLoading: isBusy, label: buttonLabel, onTap: onSaveTap),

                              if (widget.isEditMode) ...[
                                SizedBox(height: sizes.cardSpacing),
                                _DeleteButton(sizes: sizes, isLoading: isBusy, onTap: isBusy ? () {} : _confirmDelete),
                              ],
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      );
    }

    if (widget.isEditMode) {
      return MultiBlocListener(
        listeners: [
          BlocListener<EditCustomerBloc, EditCustomerState>(
            listener: (context, state) {
              if (state.status == EditCustomerStatus.success) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(l10n.customerUpdatedSuccess(state.customer?.name ?? l10n.customerLabel)),
                    backgroundColor: Colors.green.shade600,
                    behavior: SnackBarBehavior.floating,
                  ),
                );
                Navigator.of(context).maybePop(state.customer);
              }
              if (state.status == EditCustomerStatus.failure) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(state.errorMessage ?? l10n.somethingWentWrong),
                    backgroundColor: Colors.red.shade600,
                    behavior: SnackBarBehavior.floating,
                  ),
                );
              }
            },
          ),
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
                Navigator.of(context).maybePop('deleted');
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
        child: Builder(
          builder: (context) {
            final saveState = context.watch<EditCustomerBloc>().state;
            final deleteState = context.watch<DeleteCustomerBloc>().state;
            final isSaving = saveState.status == EditCustomerStatus.loading;
            final isDeleting = deleteState.status == DeleteCustomerStatus.loading;

            return bodyFor(
              isSaving: isSaving,
              isDeleting: isDeleting,
              onSaveTap: (isSaving || isDeleting) ? () {} : _save,
            );
          },
        ),
      );
    }

    return BlocConsumer<AddCustomerBloc, AddCustomerState>(
      listener: (context, state) {
        if (state.status == AddCustomerStatus.success) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(l10n.customerAddedSuccess(state.customer?.name ?? l10n.customerLabel)),
              backgroundColor: Colors.green.shade600,
              behavior: SnackBarBehavior.floating,
            ),
          );
          Navigator.of(context).maybePop(state.customer);
        }
        if (state.status == AddCustomerStatus.failure) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.errorMessage ?? l10n.somethingWentWrong),
              backgroundColor: Colors.red.shade600,
              behavior: SnackBarBehavior.floating,
            ),
          );
        }
      },
      builder: (context, state) {
        final isLoading = state.status == AddCustomerStatus.loading;
        return bodyFor(isSaving: isLoading, isDeleting: false, onSaveTap: isLoading ? () {} : _save);
      },
    );
  }
}

enum _ImageSheetAction { camera, gallery, remove }

class _ImageSourceSheet extends StatelessWidget {
  final bool showRemove;

  const _ImageSourceSheet({this.showRemove = false});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return SafeArea(
      child: Container(
        margin: const EdgeInsets.all(12),
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(color: AppColors.background, borderRadius: BorderRadius.circular(20)),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.photo_camera_outlined, color: AppColors.primaryDark),
              title: Text(l10n.takePhotoOption, style: AppFonts.style()),
              onTap: () => Navigator.of(context).pop(_ImageSheetAction.camera),
            ),
            ListTile(
              leading: const Icon(Icons.photo_library_outlined, color: AppColors.primaryDark),
              title: Text(l10n.chooseFromGalleryOption, style: AppFonts.style()),
              onTap: () => Navigator.of(context).pop(_ImageSheetAction.gallery),
            ),
            if (showRemove)
              ListTile(
                leading: Icon(Icons.delete_outline_rounded, color: Colors.red.shade600),
                title: Text(l10n.removePhoto, style: AppFonts.style(color: Colors.red.shade600)),
                onTap: () => Navigator.of(context).pop(_ImageSheetAction.remove),
              ),
          ],
        ),
      ),
    );
  }
}

class _ImagePicker extends StatelessWidget {
  final AppSizes sizes;
  final File? imageFile;
  final String? existingImageUrl;
  final VoidCallback onTap;

  const _ImagePicker({
    required this.sizes,
    required this.imageFile,
    required this.existingImageUrl,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final hasNetworkImage = existingImageUrl != null && existingImageUrl!.isNotEmpty;
    final ImageProvider? image = imageFile != null
        ? FileImage(imageFile!)
        : hasNetworkImage
        ? NetworkImage(existingImageUrl!)
        : null;

    return Row(
      children: [
        CircleAvatar(
          radius: 36,
          backgroundColor: TpColors.sunk,
          backgroundImage: image,
          child: image == null ? const Icon(Icons.person_outline_rounded, color: TpColors.inkFaint, size: 34) : null,
        ),
        const SizedBox(width: TpSpace.m),
        TextButton.icon(
          onPressed: onTap,
          icon: const Icon(Icons.photo_camera_outlined),
          label: Text(AppLocalizations.of(context)!.photoLabel),
        ),
      ],
    );
  }
}

class _SaveButton extends StatelessWidget {
  final AppSizes sizes;
  final bool isLoading;
  final String label;
  final VoidCallback onTap;

  const _SaveButton({required this.sizes, required this.isLoading, required this.label, required this.onTap});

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

class _DeleteButton extends StatelessWidget {
  final AppSizes sizes;
  final bool isLoading;
  final VoidCallback onTap;

  const _DeleteButton({required this.sizes, required this.isLoading, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return TextButton.icon(
      onPressed: isLoading ? null : onTap,
      style: TextButton.styleFrom(foregroundColor: TpColors.late, minimumSize: const Size.fromHeight(52)),
      icon: const Icon(Icons.delete_outline_rounded),
      label: Text(AppLocalizations.of(context)!.deleteCustomerButton),
    );
  }
}

/// Whether the customer agreed to order updates on WhatsApp. The tailor asks
/// out loud; on by default, and nothing is sent when it's off.
class _WhatsAppConsent extends StatelessWidget {
  const _WhatsAppConsent({required this.value, required this.onChanged});

  final bool value;
  final ValueChanged<bool>? onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return GroupedRows(
      children: [
        SwitchListTile(
          value: value,
          onChanged: onChanged,
          contentPadding: const EdgeInsets.symmetric(horizontal: TpSpace.m, vertical: TpSpace.xxs),
          secondary: const Icon(Icons.chat_outlined, color: TpColors.inkMuted),
          title: Text(l10n.whatsappConsentTitle, style: TpText.bodyStrong()),
          subtitle: Text(l10n.whatsappConsentHint, style: TpText.caption(color: TpColors.inkMuted)),
        ),
      ],
    );
  }
}
