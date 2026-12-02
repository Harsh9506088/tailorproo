import 'dart:io';

import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import 'package:tailorproo/Screens/DashboardScreen.dart';

import '../../../AppColors.dart';
import '../../../Constants/AppSizeClass.dart';
import '../../../Widget/AppTextField.dart';
import '../../../core/network/api_client.dart';
import '../../../l10n/app_localizations.dart';
import '../Bloc/register_bloc.dart';
import '../Bloc/register_event.dart';
import '../Bloc/register_state.dart';
import '../data/repository/auth_repository.dart';

// ---------------------------------------------------------------------------
// SignupScreen — shop image + ID/password + shop details. Same gradient
// header + gold accent language as LoginScreen. On medium/large screens,
// related fields pair up side-by-side instead of stacking full-width.
// ---------------------------------------------------------------------------

class SignupScreen extends StatelessWidget {
  const SignupScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => RegisterBloc(AuthRepository(ApiClient())),
      child: const _SignupScreenBody(),
    );
  }
}

class _SignupScreenBody extends StatefulWidget {
  const _SignupScreenBody();

  @override
  State<_SignupScreenBody> createState() => _SignupScreenBodyState();
}

class _SignupScreenBodyState extends State<_SignupScreenBody> {
  final _formKey = GlobalKey<FormState>();

  final TextEditingController _idController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _shopNameController = TextEditingController();
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _numberController = TextEditingController();
  final TextEditingController _addressController = TextEditingController();

  File? _shopImage;
  bool _obscurePassword = true;

  AppLocalizations get l10n => AppLocalizations.of(context)!;

  @override
  void dispose() {
    _idController.dispose();
    _passwordController.dispose();
    _shopNameController.dispose();
    _nameController.dispose();
    _numberController.dispose();
    _addressController.dispose();
    super.dispose();
  }

  String? _validateRequired(String? value, String label) {
    if (value == null || value.trim().isEmpty) {
      return l10n.errPleaseEnterField(label);
    }
    return null;
  }

  String? _validatePassword(String? value) {
    if (value == null || value.isEmpty) {
      return l10n.errPleaseEnterPasswordSignup;
    }
    if (value.length < 6) {
      return l10n.errPasswordMinLength;
    }
    return null;
  }

  String? _validateNumber(String? value) {
    if (value == null || value.trim().isEmpty) {
      return l10n.errPleaseEnterMobile;
    }
    final digitsOnly = value.replaceAll(RegExp(r'\D'), '');
    if (digitsOnly.length != 10) {
      return l10n.errValidMobile10Digit;
    }
    return null;
  }

  Future<void> _pickImage() async {
    final picker = ImagePicker();

    final source = await showModalBottomSheet<ImageSource>(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => _ImageSourceSheet(l10n: l10n),
    );

    if (source == null) return;

    final picked = await picker.pickImage(
      source: source,
      maxWidth: 1080,
      imageQuality: 85,
    );

    if (picked != null) {
      setState(() => _shopImage = File(picked.path));
    }
  }

  Future<void> _handleSignup() async {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;

    String? fcmToken;
    try {
      fcmToken = await FirebaseMessaging.instance.getToken();
    } catch (_) {
      fcmToken = null;
    }

    if (!mounted) return;

    context.read<RegisterBloc>().add(
      RegisterSubmitted(
        shopName: _shopNameController.text.trim(),
        ownerName: _nameController.text.trim(),
        mobileNumber: _numberController.text.trim(),
        password: _passwordController.text,
        confirmPassword: _passwordController.text,
        address: _addressController.text.trim(),
        shopLogo: _shopImage,
        fcmToken: fcmToken,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final sizes = AppSizes.of(context);
    final isCompact = sizes.sizeClass == AppSizeClass.small;

    final maxContentWidth = switch (sizes.sizeClass) {
      AppSizeClass.small => double.infinity,
      AppSizeClass.medium => 560.0,
      AppSizeClass.large => 520.0,
    };

    return BlocConsumer<RegisterBloc, RegisterState>(
      listener: (context, state) {
        if (state.status == RegisterStatus.success) {
          Navigator.of(context).pushAndRemoveUntil(
            MaterialPageRoute(builder: (context) => const DashboardScreen()),
                (route) => false,
          );
        }
        if (state.status == RegisterStatus.failure) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.errorMessage ?? l10n.errSomethingWentWrong),
              backgroundColor: Colors.red.shade600,
              behavior: SnackBarBehavior.floating,
            ),
          );
        }
      },
      builder: (context, state) {
        final isLoading = state.status == RegisterStatus.loading;

        return AnnotatedRegion<SystemUiOverlayStyle>(
          value: SystemUiOverlayStyle.light,
          child: Scaffold(
            backgroundColor: AppColors.background,
            resizeToAvoidBottomInset: true,
            body: Stack(
              children: [
                LayoutBuilder(
                  builder: (context, constraints) {
                    return SingleChildScrollView(
                      child: ConstrainedBox(
                        constraints: BoxConstraints(
                          minHeight: constraints.maxHeight,
                        ),
                        child: IntrinsicHeight(
                          child: Column(
                            children: [
                              _SignupHeader(sizes: sizes, l10n: l10n),
                              Expanded(
                                child: Center(
                                  child: ConstrainedBox(
                                    constraints: BoxConstraints(
                                      maxWidth: maxContentWidth,
                                    ),
                                    child: Padding(
                                      padding: EdgeInsets.fromLTRB(
                                        sizes.horizontalPadding,
                                        sizes.cardSpacing * 1.5,
                                        sizes.horizontalPadding,
                                        sizes.cardSpacing * 2,
                                      ),
                                      child: Form(
                                        key: _formKey,
                                        child: Column(
                                          crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                          children: [
                                            Center(
                                              child: _ShopImagePicker(
                                                sizes: sizes,
                                                image: _shopImage,
                                                onTap: isLoading
                                                    ? () {}
                                                    : _pickImage,
                                              ),
                                            ),
                                            SizedBox(
                                              height: sizes.cardSpacing * 2,
                                            ),

                                            // Shop Name + Owner Name
                                            _FieldGroup(
                                              isCompact: isCompact,
                                              spacing: sizes.cardSpacing * 1.5,
                                              children: [
                                                AppTextField(
                                                  controller:
                                                  _shopNameController,
                                                  label: l10n.shopNameLabel,
                                                  hint: l10n.shopNameHint,
                                                  icon:
                                                  Icons.storefront_outlined,
                                                  validator: (v) =>
                                                      _validateRequired(
                                                        v,
                                                        l10n.shopNameLabel,
                                                      ),
                                                ),
                                                AppTextField(
                                                  controller: _nameController,
                                                  label: l10n.ownerNameLabel,
                                                  hint: l10n.ownerNameHint,
                                                  icon: Icons
                                                      .person_outline_rounded,
                                                  validator: (v) =>
                                                      _validateRequired(
                                                        v,
                                                        l10n.ownerNameLabel,
                                                      ),
                                                ),
                                              ],
                                            ),
                                            SizedBox(
                                              height: sizes.cardSpacing * 1.5,
                                            ),

                                            // Mobile Number + Password
                                            _FieldGroup(
                                              isCompact: isCompact,
                                              spacing: sizes.cardSpacing * 1.5,
                                              children: [
                                                AppTextField(
                                                  controller: _numberController,
                                                  label: l10n.mobileNumberLabel,
                                                  hint: l10n.mobileNumberHint,
                                                  icon: Icons
                                                      .phone_android_rounded,
                                                  keyboardType:
                                                  TextInputType.phone,
                                                  validator: _validateNumber,
                                                ),
                                                AppTextField(
                                                  controller:
                                                  _passwordController,
                                                  label: l10n.passwordLabel,
                                                  hint: l10n.createPasswordHint,
                                                  icon: Icons
                                                      .lock_outline_rounded,
                                                  keyboardType: TextInputType
                                                      .visiblePassword,
                                                  obscureText: _obscurePassword,
                                                  validator: _validatePassword,
                                                  suffixIcon: IconButton(
                                                    icon: Icon(
                                                      _obscurePassword
                                                          ? Icons
                                                          .visibility_off_outlined
                                                          : Icons
                                                          .visibility_outlined,
                                                      color: AppColors.black
                                                          .withValues(alpha: 0.45),
                                                    ),
                                                    onPressed: () => setState(
                                                          () => _obscurePassword =
                                                      !_obscurePassword,
                                                    ),
                                                  ),
                                                ),
                                              ],
                                            ),
                                            SizedBox(
                                              height: sizes.cardSpacing * 1.5,
                                            ),

                                            // Address
                                            AppTextField(
                                              controller: _addressController,
                                              label: l10n.addressLabel,
                                              hint: l10n.addressHint,
                                              icon: Icons.location_on_outlined,
                                              maxLines: 3,
                                              validator: (v) =>
                                                  _validateRequired(
                                                    v,
                                                    l10n.addressLabel,
                                                  ),
                                            ),
                                            SizedBox(
                                              height: sizes.cardSpacing * 2.5,
                                            ),

                                            _SignupButton(
                                              sizes: sizes,
                                              l10n: l10n,
                                              isLoading: isLoading,
                                              onTap: _handleSignup,
                                            ),
                                            SizedBox(
                                              height: sizes.cardSpacing * 1.5,
                                            ),

                                            Center(
                                              child: TextButton(
                                                onPressed: isLoading
                                                    ? null
                                                    : () => Navigator.of(
                                                  context,
                                                ).pop(),
                                                child: Text.rich(
                                                  TextSpan(
                                                    text: l10n
                                                        .alreadyHaveAccountPrefix,
                                                    style: GoogleFonts.inter(
                                                      color: AppColors.black
                                                          .withValues(alpha: 0.55),
                                                      fontSize:
                                                      sizes.labelFontSize,
                                                    ),
                                                    children: [
                                                      TextSpan(
                                                        text: l10n.loginLink,
                                                        style: GoogleFonts.inter(
                                                          color: AppColors
                                                              .primaryDark,
                                                          fontSize: sizes
                                                              .labelFontSize,
                                                          fontWeight:
                                                          FontWeight.w700,
                                                        ),
                                                      ),
                                                    ],
                                                  ),
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                ),
                if (isLoading)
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
      },
    );
  }
}

// ---------------------------------------------------------------------------
// Compact gradient header for the signup screen — includes a back button
// since this screen is pushed on top of LoginScreen.
// ---------------------------------------------------------------------------
class _SignupHeader extends StatelessWidget {
  final AppSizes sizes;
  final AppLocalizations l10n;

  const _SignupHeader({required this.sizes, required this.l10n});

  @override
  Widget build(BuildContext context) {
    final isSmall = sizes.sizeClass == AppSizeClass.small;

    return ClipRRect(
      borderRadius: const BorderRadius.only(
        bottomLeft: Radius.circular(32),
        bottomRight: Radius.circular(32),
      ),
      child: Container(
        width: double.infinity,
        padding: EdgeInsets.fromLTRB(
          sizes.horizontalPadding,
          isSmall ? 20 : 24,
          sizes.horizontalPadding,
          isSmall ? 28 : 24,
        ),
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: AppColors.headerGradient,
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: SafeArea(
          bottom: false,
          child: Row(
            children: [
              InkWell(
                borderRadius: BorderRadius.circular(20),
                onTap: () => Navigator.of(context).pop(),
                child: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.12),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.arrow_back_rounded,
                    color: AppColors.white,
                    size: sizes.iconSize * 0.5,
                  ),
                ),
              ),
              SizedBox(width: sizes.cardSpacing),
              Expanded(
                child: Text(
                  l10n.signupHeaderTitle,
                  style: GoogleFonts.inter(
                    color: AppColors.primary,
                    fontSize: sizes.titleFontSize,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.2,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Circular shop-image picker with an edit badge. Size scales with the
// current AppSizeClass.
// ---------------------------------------------------------------------------
class _ShopImagePicker extends StatelessWidget {
  final AppSizes sizes;
  final File? image;
  final VoidCallback onTap;

  const _ShopImagePicker({
    required this.sizes,
    required this.image,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final diameter = switch (sizes.sizeClass) {
      AppSizeClass.small => 96.0,
      AppSizeClass.medium => 112.0,
      AppSizeClass.large => 120.0,
    };

    return GestureDetector(
      onTap: onTap,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Container(
            width: diameter,
            height: diameter,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: AppColors.surface,
              border: Border.all(
                color: AppColors.primary.withValues(alpha: 0.35),
                width: 1.6,
              ),
              image: image != null
                  ? DecorationImage(image: FileImage(image!), fit: BoxFit.cover)
                  : null,
              boxShadow: [
                BoxShadow(
                  color: AppColors.shadow,
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: image == null
                ? Icon(
              Icons.storefront_outlined,
              color: AppColors.black.withValues(alpha: 0.3),
              size: diameter * 0.4,
            )
                : null,
          ),
          Positioned(
            bottom: 0,
            right: 0,
            child: Container(
              padding: const EdgeInsets.all(7),
              decoration: BoxDecoration(
                color: AppColors.primary,
                shape: BoxShape.circle,
                border: Border.all(color: AppColors.background, width: 2),
              ),
              child: const Icon(
                Icons.camera_alt_rounded,
                color: AppColors.white,
                size: 16,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Bottom sheet with Camera / Gallery choices, styled to match the app.
// ---------------------------------------------------------------------------
class _ImageSourceSheet extends StatelessWidget {
  final AppLocalizations l10n;

  const _ImageSourceSheet({required this.l10n});

  @override
  Widget build(BuildContext context) {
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
              leading: const Icon(
                Icons.photo_camera_outlined,
                color: AppColors.primaryDark,
              ),
              title: Text(l10n.takePhoto, style: GoogleFonts.inter()),
              onTap: () => Navigator.of(context).pop(ImageSource.camera),
            ),
            ListTile(
              leading: const Icon(
                Icons.photo_library_outlined,
                color: AppColors.primaryDark,
              ),
              title: Text(l10n.chooseFromGallery, style: GoogleFonts.inter()),
              onTap: () => Navigator.of(context).pop(ImageSource.gallery),
            ),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Lays out two fields side-by-side on tablet/desktop, stacked on mobile.
// ---------------------------------------------------------------------------
class _FieldGroup extends StatelessWidget {
  final bool isCompact;
  final double spacing;
  final List<Widget> children;

  const _FieldGroup({
    required this.isCompact,
    required this.spacing,
    required this.children,
  });

  @override
  Widget build(BuildContext context) {
    if (isCompact || children.length == 1) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (int i = 0; i < children.length; i++) ...[
            if (i > 0) SizedBox(height: spacing),
            children[i],
          ],
        ],
      );
    }

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (int i = 0; i < children.length; i++) ...[
          if (i > 0) SizedBox(width: spacing),
          Expanded(child: children[i]),
        ],
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// Solid gold button, matching LoginScreen's _LoginButton style.
// ---------------------------------------------------------------------------
class _SignupButton extends StatelessWidget {
  final AppSizes sizes;
  final AppLocalizations l10n;
  final bool isLoading;
  final VoidCallback onTap;

  const _SignupButton({
    required this.sizes,
    required this.l10n,
    required this.isLoading,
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
          width: double.infinity,
          decoration: BoxDecoration(
            color: AppColors.primary,
            borderRadius: BorderRadius.circular(18),
            boxShadow: [
              BoxShadow(
                color: AppColors.primary.withValues(alpha: 0.35),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          padding: const EdgeInsets.symmetric(vertical: 16),
          alignment: Alignment.center,
          child: isLoading
              ? SizedBox(
            height: sizes.iconSize * 0.5,
            width: sizes.iconSize * 0.5,
            child: const CircularProgressIndicator(
              strokeWidth: 2.4,
              valueColor: AlwaysStoppedAnimation<Color>(AppColors.white),
            ),
          )
              : Text(
            l10n.signupButton,
            style: GoogleFonts.inter(
              color: AppColors.white,
              fontSize: sizes.labelFontSize + 2,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.3,
            ),
          ),
        ),
      ),
    );
  }
}