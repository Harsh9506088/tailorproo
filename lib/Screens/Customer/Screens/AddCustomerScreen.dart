import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import 'package:tailorproo/Screens/Customer/Bloc/AddCustomerBloc.dart';
import 'package:tailorproo/Screens/Customer/Data/Repository/CustomerRepository.dart';

import '../../../AppColors.dart';
import '../../../Constants/AppSizeClass.dart';
import '../../../Widget/AppHeader.dart';
import '../../../Widget/AppTextField.dart';
import '../../../core/network/api_client.dart';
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

  AppLocalizations get l10n => AppLocalizations.of(context)!;

  @override
  void initState() {
    super.initState();
    final c = widget.existingCustomer;
    _nameController = TextEditingController(text: c?.name ?? '');
    _numberController = TextEditingController(text: c?.mobileNumber ?? '');
    _addressController = TextEditingController(text: c?.address ?? '');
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
          (widget.existingCustomer?.image != null &&
              widget.existingCustomer!.image!.isNotEmpty &&
              !_existingImageRemoved);

  Future<void> _pickImage() async {
    final picker = ImagePicker();

    final action = await showModalBottomSheet<_ImageSheetAction>(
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

    final source =
    action == _ImageSheetAction.camera ? ImageSource.camera : ImageSource.gallery;

    final picked = await picker.pickImage(
      source: source,
      maxWidth: 1080,
      imageQuality: 85,
    );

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
        title: Text(l10n.deleteCustomerTitle, style: GoogleFonts.inter(fontWeight: FontWeight.w700)),
        content: Text(
          l10n.deleteCustomerConfirm(customer.name),
          style: GoogleFonts.inter(color: AppColors.black.withValues(alpha: 0.65)),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(l10n.cancel,
                style: GoogleFonts.inter(color: AppColors.black.withValues(alpha: 0.6))),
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

    context.read<DeleteCustomerBloc>().add(DeleteCustomerRequested(customer.id));
  }

  @override
  Widget build(BuildContext context) {
    final sizes = AppSizes.of(context);
    final title = widget.isEditMode ? l10n.editCustomerTitle : l10n.addCustomerTitle;
    final buttonLabel = widget.isEditMode ? l10n.saveChanges : l10n.saveCustomerButton;

    Widget bodyFor({
      required bool isSaving,
      required bool isDeleting,
      required VoidCallback onSaveTap,
    }) {
      final isBusy = isSaving || isDeleting;

      return AnnotatedRegion<SystemUiOverlayStyle>(
        value: SystemUiOverlayStyle.light,
        child: Scaffold(
          backgroundColor: AppColors.background,
          body: Stack(
            children: [
              Column(
                children: [
                  AppHeader(
                    sizes: sizes,
                    title: title,
                    trailingIcon: widget.isEditMode ? Icons.delete_outline_rounded : null,
                    onTrailingTap: widget.isEditMode && !isBusy ? _confirmDelete : null,
                  ),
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
                                existingImageUrl: _existingImageRemoved
                                    ? null
                                    : widget.existingCustomer?.image,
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
                              SizedBox(height: sizes.cardSpacing * 2.5),

                              _SaveButton(
                                sizes: sizes,
                                isLoading: isBusy,
                                label: buttonLabel,
                                onTap: onSaveTap,
                              ),

                              if (widget.isEditMode) ...[
                                SizedBox(height: sizes.cardSpacing),
                                _DeleteButton(
                                  sizes: sizes,
                                  isLoading: isBusy,
                                  onTap: isBusy ? () {} : _confirmDelete,
                                ),
                              ],
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              if (isBusy)
                Container(
                  color: Colors.black.withValues(alpha: 0.35),
                  child: const Center(
                    child: SpinKitWave(color: AppColors.primary, size: 36),
                  ),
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
                    content: Text(
                      l10n.customerUpdatedSuccess(
                        state.customer?.name ?? l10n.customerLabel,
                      ),
                    ),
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
              content: Text(
                l10n.customerAddedSuccess(state.customer?.name ?? l10n.customerLabel),
              ),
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
        return bodyFor(
          isSaving: isLoading,
          isDeleting: false,
          onSaveTap: isLoading ? () {} : _save,
        );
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
        decoration: BoxDecoration(
          color: AppColors.background,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.photo_camera_outlined, color: AppColors.primaryDark),
              title: Text(l10n.takePhotoOption, style: GoogleFonts.inter()),
              onTap: () => Navigator.of(context).pop(_ImageSheetAction.camera),
            ),
            ListTile(
              leading: const Icon(Icons.photo_library_outlined, color: AppColors.primaryDark),
              title: Text(l10n.chooseFromGalleryOption, style: GoogleFonts.inter()),
              onTap: () => Navigator.of(context).pop(_ImageSheetAction.gallery),
            ),
            if (showRemove)
              ListTile(
                leading: Icon(Icons.delete_outline_rounded, color: Colors.red.shade600),
                title: Text(
                  l10n.removePhoto,
                  style: GoogleFonts.inter(color: Colors.red.shade600),
                ),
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
    final avatarSize = sizes.iconSize * 2.6;
    final hasNetworkImage = existingImageUrl != null && existingImageUrl!.isNotEmpty;

    return Center(
      child: GestureDetector(
        onTap: onTap,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Container(
              width: avatarSize,
              height: avatarSize,
              decoration: BoxDecoration(
                color: AppColors.surface,
                shape: BoxShape.circle,
                border: Border.all(color: AppColors.primary.withValues(alpha: 0.3), width: 1.5),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.shadow,
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
                image: imageFile != null
                    ? DecorationImage(image: FileImage(imageFile!), fit: BoxFit.cover)
                    : hasNetworkImage
                    ? DecorationImage(
                  image: NetworkImage(existingImageUrl!),
                  fit: BoxFit.cover,
                )
                    : null,
              ),
              child: (imageFile == null && !hasNetworkImage)
                  ? Icon(
                Icons.person_rounded,
                color: AppColors.primary.withValues(alpha: 0.6),
                size: avatarSize * 0.5,
              )
                  : null,
            ),
            Positioned(
              bottom: 0,
              right: 0,
              child: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppColors.primary,
                  shape: BoxShape.circle,
                  border: Border.all(color: AppColors.background, width: 2),
                ),
                child: Icon(Icons.camera_alt_rounded, color: AppColors.white, size: sizes.iconSize * 0.45),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SaveButton extends StatelessWidget {
  final AppSizes sizes;
  final bool isLoading;
  final String label;
  final VoidCallback onTap;

  const _SaveButton({
    required this.sizes,
    required this.isLoading,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: isLoading ? null : onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 16),
          decoration: BoxDecoration(
            color: AppColors.primary,
            borderRadius: BorderRadius.circular(18),
            boxShadow: [
              BoxShadow(
                color: AppColors.primary.withValues(alpha: 0.35),
                blurRadius: 12,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: Center(
            child: isLoading
                ? const SizedBox(
              height: 20,
              width: 20,
              child: SpinKitWave(color: AppColors.white, size: 18),
            )
                : Text(
              label,
              style: GoogleFonts.inter(
                color: AppColors.white,
                fontSize: sizes.labelFontSize + 2,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _DeleteButton extends StatelessWidget {
  final AppSizes sizes;
  final bool isLoading;
  final VoidCallback onTap;

  const _DeleteButton({
    required this.sizes,
    required this.isLoading,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Material(
      color: Colors.transparent,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: isLoading ? null : onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 16),
          decoration: BoxDecoration(
            color: Colors.red.shade50,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: Colors.red.shade200, width: 1.2),
          ),
          child: Center(
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.delete_outline_rounded, color: Colors.red.shade600, size: sizes.iconSize * 0.5),
                const SizedBox(width: 8),
                Text(
                  l10n.deleteCustomerButton,
                  style: GoogleFonts.inter(
                    color: Colors.red.shade600,
                    fontSize: sizes.labelFontSize + 1,
                    fontWeight: FontWeight.w700,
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