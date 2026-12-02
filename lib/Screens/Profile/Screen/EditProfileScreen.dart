import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:tailorproo/Core/Theme/AppFonts.dart';
import 'package:image_picker/image_picker.dart';
import 'package:tailorproo/Screens/Profile/Data/Repository/ProfileRepository.dart';

import '../../../AppColors.dart';
import '../../../Core/Theme/tokens.dart';
import '../../../Widget/AppHeader.dart';
import '../../../Constants/AppSizeClass.dart';
import '../../../Core/Network/api_client.dart';
import '../../../l10n/app_localizations.dart';
import '../Bloc/EditProfileBloc.dart';
import '../Bloc/EditProfileEvent.dart';
import '../Bloc/EditProfileState.dart';
import '../Data/Model/ProfileModel.dart';

class EditProfileScreen extends StatelessWidget {
  const EditProfileScreen({super.key, required this.profile});

  final ProfileModel profile;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => EditProfileBloc(ProfileRepository(ApiClient())),
      child: _EditProfileView(profile: profile),
    );
  }
}

class _EditProfileView extends StatefulWidget {
  const _EditProfileView({required this.profile});

  final ProfileModel profile;

  @override
  State<_EditProfileView> createState() => _EditProfileViewState();
}

class _EditProfileViewState extends State<_EditProfileView> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _nameController;
  late final TextEditingController _mobileController;
  late final TextEditingController _shopNameController;
  late final TextEditingController _shopAddressController;
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  bool _changePassword = false;
  File? _pickedLogo;

  AppLocalizations get l10n => AppLocalizations.of(context)!;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.profile.name);
    _mobileController = TextEditingController(text: widget.profile.mobileNumber);
    _shopNameController = TextEditingController(text: widget.profile.shop?.name ?? '');
    _shopAddressController = TextEditingController(text: widget.profile.shop?.address ?? '');
  }

  @override
  void dispose() {
    _nameController.dispose();
    _mobileController.dispose();
    _shopNameController.dispose();
    _shopAddressController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  Future<void> _pickLogo() async {
    final picker = ImagePicker();
    final file = await picker.pickImage(source: ImageSource.gallery, imageQuality: 85);
    if (file != null) {
      setState(() => _pickedLogo = File(file.path));
    }
  }

  void _submit(BuildContext context) {
    if (!_formKey.currentState!.validate()) return;

    context.read<EditProfileBloc>().add(
      EditProfileSubmitted(
        name: _nameController.text.trim(),
        mobileNumber: _mobileController.text.trim(),
        password: _changePassword ? _passwordController.text : null,
        confirmPassword: _changePassword ? _confirmPasswordController.text : null,
        shopName: _shopNameController.text.trim(),
        shopAddress: _shopAddressController.text.trim(),
        shopLogo: _pickedLogo,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final sizes = AppSizes.of(context);

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark,
      child: Scaffold(
        body: Column(
          children: [
            AppHeader(sizes: sizes, title: l10n.editProfileTitle),
            Expanded(
              child: SafeArea(
                top: false,
                bottom: false,
                child: BlocConsumer<EditProfileBloc, EditProfileState>(
                  listener: (context, state) {
                    if (state.status == EditProfileStatus.success) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text(l10n.profileUpdatedSuccess)),
                      );
                      Navigator.of(context).pop(state.profile);
                    } else if (state.status == EditProfileStatus.failure) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            state.errorMessage ?? l10n.failedToUpdateProfile,
                          ),
                        ),
                      );
                    }
                  },
                  builder: (context, state) {
                    final isSubmitting = state.status == EditProfileStatus.submitting;

                    return SingleChildScrollView(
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
                            Center(
                              child: GestureDetector(
                                onTap: isSubmitting ? null : _pickLogo,
                                child: Stack(
                                  alignment: Alignment.bottomRight,
                                  children: [
                                    CircleAvatar(
                                      radius: sizes.iconSize * 1.3,
                                      backgroundColor: AppColors.primary.withValues(alpha: 0.18),
                                      backgroundImage: _pickedLogo != null
                                          ? FileImage(_pickedLogo!)
                                          : (widget.profile.shop?.logo != null &&
                                          widget.profile.shop!.logo!.isNotEmpty)
                                          ? NetworkImage(widget.profile.shop!.logo!)
                                      as ImageProvider
                                          : null,
                                      child: (_pickedLogo == null &&
                                          (widget.profile.shop?.logo == null ||
                                              widget.profile.shop!.logo!.isEmpty))
                                          ? Icon(
                                        Icons.person_rounded,
                                        color: AppColors.primaryDark,
                                        size: sizes.iconSize * 1.3,
                                      )
                                          : null,
                                    ),
                                    Container(
                                      padding: const EdgeInsets.all(6),
                                      decoration: const BoxDecoration(
                                        color: AppColors.primary,
                                        shape: BoxShape.circle,
                                      ),
                                      child: const Icon(
                                        Icons.edit_rounded,
                                        color: AppColors.white,
                                        size: 16,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            SizedBox(height: sizes.cardSpacing * 2),

                            _FieldLabel(l10n.nameLabel, sizes),
                            _buildTextField(
                              controller: _nameController,
                              hint: l10n.fullNameHint,
                              validator: (v) =>
                              (v == null || v.trim().isEmpty) ? l10n.errNameRequired : null,
                            ),
                            SizedBox(height: sizes.cardSpacing),

                            _FieldLabel(l10n.mobileNumberLabel, sizes),
                            _buildTextField(
                              controller: _mobileController,
                              hint: l10n.mobileNumberHintShort,
                              keyboardType: TextInputType.phone,
                              validator: (v) {
                                if (v == null || v.trim().isEmpty) {
                                  return l10n.errMobileRequired;
                                }
                                if (v.trim().length < 10) return l10n.errValidMobile;
                                return null;
                              },
                            ),
                            SizedBox(height: sizes.cardSpacing),

                            _FieldLabel(l10n.shopNameLabel2, sizes),
                            _buildTextField(
                              controller: _shopNameController,
                              hint: l10n.shopNameHint2,
                            ),
                            SizedBox(height: sizes.cardSpacing),

                            _FieldLabel(l10n.shopAddressLabel, sizes),
                            _buildTextField(
                              controller: _shopAddressController,
                              hint: l10n.shopAddressHint,
                              maxLines: 2,
                            ),
                            SizedBox(height: sizes.cardSpacing * 1.5),

                            SwitchListTile.adaptive(
                              contentPadding: EdgeInsets.zero,
                              value: _changePassword,
                              onChanged: isSubmitting
                                  ? null
                                  : (v) => setState(() => _changePassword = v),
                              title: Text(
                                l10n.changePassword,
                                style: AppFonts.style(
                                  fontWeight: FontWeight.w600,
                                  fontSize: sizes.labelFontSize + 1,
                                ),
                              ),
                            ),

                            if (_changePassword) ...[
                              SizedBox(height: sizes.cardSpacing),
                              _FieldLabel(l10n.newPasswordLabel, sizes),
                              _buildTextField(
                                controller: _passwordController,
                                hint: l10n.newPasswordHint,
                                obscureText: true,
                                validator: (v) {
                                  if (!_changePassword) return null;
                                  if (v == null || v.length < 6) {
                                    return l10n.errPasswordMinLength;
                                  }
                                  return null;
                                },
                              ),
                              SizedBox(height: sizes.cardSpacing),
                              _FieldLabel(l10n.confirmPasswordLabel, sizes),
                              _buildTextField(
                                controller: _confirmPasswordController,
                                hint: l10n.confirmPasswordHint,
                                obscureText: true,
                                validator: (v) {
                                  if (!_changePassword) return null;
                                  if (v != _passwordController.text) {
                                    return l10n.errPasswordsDoNotMatch;
                                  }
                                  return null;
                                },
                              ),
                            ],

                            SizedBox(height: sizes.cardSpacing * 2.5),

                            FilledButton(
                              onPressed: isSubmitting ? null : () => _submit(context),
                              style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(56)),
                              child: isSubmitting
                                  ? const SizedBox(
                                      width: 22,
                                      height: 22,
                                      child: CircularProgressIndicator(strokeWidth: 2.4, color: TpColors.onBrand),
                                    )
                                  : Text(l10n.saveChanges),
                            ),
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

  Widget _buildTextField({
    required TextEditingController controller,
    required String hint,
    TextInputType? keyboardType,
    bool obscureText = false,
    int maxLines = 1,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      obscureText: obscureText,
      maxLines: obscureText ? 1 : maxLines,
      validator: validator,
      style: TpText.body(),
      decoration: InputDecoration(hintText: hint),
    );
  }
}

class _FieldLabel extends StatelessWidget {
  const _FieldLabel(this.text, this.sizes);

  final String text;
  final AppSizes sizes;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: TpSpace.xs),
      child: Text(text, style: TpText.label(color: TpColors.ink)),
    );
  }
}
