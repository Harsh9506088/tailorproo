import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:tailorproo/Screens/Auth/Bloc/LoginBloc.dart';
import 'package:tailorproo/Screens/DashboardScreen.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import '../../../AppColors.dart';

import '../../../Constants/AppSizeClass.dart';
import '../../../Constants/Local/LocaleCubit.dart';
import '../../../Widget/AppTextField.dart';
import '../../../core/network/api_client.dart';
import '../../../l10n/app_localizations.dart';
import '../Bloc/LoginEvent.dart';
import '../Bloc/LoginState.dart';
import '../data/repository/auth_repository.dart';
import 'SignupScreen.dart';

// ---------------------------------------------------------------------------
// LoginScreen — Mobile Number/password login. Same gradient header + gold
// accent language as the rest of the app. Card width is capped on
// tablet/desktop so the form stays centered and doesn't stretch edge-to-edge.
// Language toggle (EN/HI) pinned top-right, same pattern as Moyo.
// ---------------------------------------------------------------------------

class LoginScreen extends StatelessWidget {
  const LoginScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => LoginBloc(AuthRepository(ApiClient())),
      child: const _LoginScreenBody(),
    );
  }
}

class _LoginScreenBody extends StatefulWidget {
  const _LoginScreenBody();

  @override
  State<_LoginScreenBody> createState() => _LoginScreenBodyState();
}

class _LoginScreenBodyState extends State<_LoginScreenBody> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _numberController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  bool _obscurePassword = true;

  AppLocalizations get l10n => AppLocalizations.of(context)!;

  @override
  void dispose() {
    _numberController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  String? _validateNumber(String? value) {
    if (value == null || value.trim().isEmpty) {
      return l10n.errPleaseEnterMobile;
    }

    final digitsOnly = value.replaceAll(RegExp(r'\D'), '');

    if (digitsOnly.length != 10) {
      return l10n.errValidMobile10Digit;
    }

    if (!RegExp(r'^[6-9]\d{9}$').hasMatch(digitsOnly)) {
      return l10n.errValidMobile;
    }

    if (RegExp(r'^(\d)\1{9}$').hasMatch(digitsOnly)) {
      return l10n.errValidMobile;
    }

    return null;
  }

  String? _validatePassword(String? value) {
    if (value == null || value.isEmpty) {
      return l10n.errPleaseEnterPassword;
    }
    if (value.length < 6) {
      return l10n.errPasswordMinLength;
    }
    return null;
  }

  Future<void> _handleLogin() async {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;

    // Fetch the current device's FCM token right before login — safest
    // point to grab it since Firebase.initializeApp() has already run in
    // main(), and we don't want a stale/absent token if the user logged
    // out and back in later.
    String? fcmToken;
    try {
      fcmToken = await FirebaseMessaging.instance.getToken();
      debugPrint('🔑 FCM TOKEN (login): $fcmToken');
    } catch (_) {
      // If token fetch fails (e.g. no notification permission yet on iOS,
      // or a transient Play Services issue), just proceed without it —
      // login should never be blocked by a push-notification concern.
      fcmToken = null;
    }

    if (!mounted) return;

    context.read<LoginBloc>().add(
      LoginSubmitted(
        mobileNumber: _numberController.text.trim(),
        password: _passwordController.text,
        fcmToken: fcmToken,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final sizes = AppSizes.of(context);

    final maxContentWidth = switch (sizes.sizeClass) {
      AppSizeClass.small => double.infinity,
      AppSizeClass.medium => 480.0,
      AppSizeClass.large => 440.0,
    };

    return BlocConsumer<LoginBloc, LoginState>(
      listener: (context, state) {
        if (state.status == LoginStatus.success) {
          Navigator.of(context).pushReplacement(
            MaterialPageRoute(builder: (context) => const DashboardScreen()),
          );
        }
        if (state.status == LoginStatus.failure) {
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
        final isLoading = state.status == LoginStatus.loading;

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
                              _HeaderArt(sizes: sizes, l10n: l10n),
                              Expanded(
                                child: Center(
                                  child: ConstrainedBox(
                                    constraints: BoxConstraints(
                                      maxWidth: maxContentWidth,
                                    ),
                                    child: Padding(
                                      padding: EdgeInsets.fromLTRB(
                                        sizes.horizontalPadding,
                                        sizes.cardSpacing * 2,
                                        sizes.horizontalPadding,
                                        sizes.cardSpacing * 2,
                                      ),
                                      child: _LoginForm(
                                        sizes: sizes,
                                        l10n: l10n,
                                        formKey: _formKey,
                                        numberController: _numberController,
                                        passwordController: _passwordController,
                                        numberValidator: _validateNumber,
                                        passwordValidator: _validatePassword,
                                        obscurePassword: _obscurePassword,
                                        onToggleObscure: () {
                                          setState(
                                            () => _obscurePassword =
                                                !_obscurePassword,
                                          );
                                        },
                                        isLoading: isLoading,
                                        onLogin: _handleLogin,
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

                // Language toggle pinned top-right, same as Moyo pattern
                Positioned(
                  top: MediaQuery.of(context).padding.top + 12,
                  right: 16,
                  child: const _LanguageToggle(),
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
// EN / HI pill toggle — reads + writes LocaleCubit, exactly like Moyo's
// _buildLanguageToggle but pulled out as its own widget for reuse.
// ---------------------------------------------------------------------------
class _LanguageToggle extends StatelessWidget {
  const _LanguageToggle();

  @override
  Widget build(BuildContext context) {
    final currentCode = context.watch<LocaleCubit>().state.languageCode;

    Widget pill(String code, String label) {
      final isSelected = currentCode == code;
      return GestureDetector(
        onTap: () => context.read<LocaleCubit>().changeLocale(code),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
          decoration: BoxDecoration(
            color: isSelected ? AppColors.primary : Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: isSelected ? AppColors.primary : Colors.grey.shade300,
              width: 1,
            ),
          ),
          child: Text(
            label,
            style: GoogleFonts.inter(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: isSelected ? AppColors.white : Colors.grey.shade700,
            ),
          ),
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: Colors.grey.shade100,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.08),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          pill('en', 'English'),
          const SizedBox(width: 4),
          pill('hi', 'हिन्दी'),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Gradient top section — logo mark + welcome copy. Height scales down a
// touch on tablet/desktop since there's more room for the form below.
// ---------------------------------------------------------------------------
class _HeaderArt extends StatelessWidget {
  final AppSizes sizes;
  final AppLocalizations l10n;

  const _HeaderArt({required this.sizes, required this.l10n});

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
          isSmall ? 48 : 40,
          sizes.horizontalPadding,
          isSmall ? 36 : 28,
        ),
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: AppColors.headerGradient,
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Image.asset(
              'assets/appicon/appicon.png',
              width: sizes.logoSize * (isSmall ? 1.0 : 0.9),
              height: sizes.logoSize * (isSmall ? 1.0 : 0.9),
            ),
            Text(
              l10n.appTitle,
              style: GoogleFonts.inter(
                color: AppColors.primary,
                fontSize: sizes.titleFontSize + 4,
                fontWeight: FontWeight.w700,
                letterSpacing: 0.3,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              l10n.loginSubtitle,
              style: GoogleFonts.inter(
                color: Colors.white.withValues(alpha: 0.7),
                fontSize: sizes.labelFontSize,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// The actual form — Mobile Number field + password field + login button.
// Kept as its own widget so it's easy to re-use inside the width-capped
// ConstrainedBox above.
// ---------------------------------------------------------------------------
class _LoginForm extends StatelessWidget {
  final AppSizes sizes;
  final AppLocalizations l10n;
  final GlobalKey<FormState> formKey;
  final TextEditingController numberController;
  final TextEditingController passwordController;
  final String? Function(String?) numberValidator;
  final String? Function(String?) passwordValidator;
  final bool obscurePassword;
  final VoidCallback onToggleObscure;
  final bool isLoading;
  final VoidCallback onLogin;

  const _LoginForm({
    required this.sizes,
    required this.l10n,
    required this.formKey,
    required this.numberController,
    required this.passwordController,
    required this.numberValidator,
    required this.passwordValidator,
    required this.obscurePassword,
    required this.onToggleObscure,
    required this.isLoading,
    required this.onLogin,
  });

  @override
  Widget build(BuildContext context) {
    return Form(
      key: formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.loginWelcomeBack,
            style: GoogleFonts.inter(
              color: AppColors.black,
              fontSize: sizes.titleFontSize,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            l10n.loginInstruction,
            style: GoogleFonts.inter(
              color: AppColors.black.withValues(alpha: 0.55),
              fontSize: sizes.labelFontSize,
            ),
          ),
          SizedBox(height: sizes.cardSpacing * 2),

          AppTextField(
            controller: numberController,
            label: l10n.mobileNumberLabel,
            hint: l10n.mobileNumberHint,
            icon: Icons.phone_android_rounded,
            keyboardType: TextInputType.phone,
            validator: numberValidator,
            inputFormatters: [
              FilteringTextInputFormatter.digitsOnly,
              LengthLimitingTextInputFormatter(10),
            ],
          ),
          SizedBox(height: sizes.cardSpacing * 1.5),

          AppTextField(
            controller: passwordController,
            label: l10n.passwordLabel,
            hint: l10n.passwordHint,
            icon: Icons.lock_outline_rounded,
            keyboardType: TextInputType.visiblePassword,
            obscureText: obscurePassword,
            validator: passwordValidator,
            suffixIcon: IconButton(
              icon: Icon(
                obscurePassword
                    ? Icons.visibility_off_outlined
                    : Icons.visibility_outlined,
                color: AppColors.black.withValues(alpha: 0.45),
              ),
              onPressed: onToggleObscure,
            ),
          ),
          SizedBox(height: sizes.cardSpacing * 2.5),

          _LoginButton(
            sizes: sizes,
            l10n: l10n,
            isLoading: isLoading,
            onTap: onLogin,
          ),
          SizedBox(height: sizes.cardSpacing * 1.5),

          Center(
            child: Text.rich(
              TextSpan(
                text: l10n.agreeToTermsPrefix,
                style: GoogleFonts.inter(
                  color: AppColors.black.withValues(alpha: 0.45),
                  fontSize: sizes.labelFontSize - 2,
                ),
                children: [
                  TextSpan(
                    text: l10n.termsAndPrivacy,
                    style: GoogleFonts.inter(
                      color: AppColors.primaryDark,
                      fontSize: sizes.labelFontSize - 2,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const TextSpan(text: '.'),
                ],
              ),
              textAlign: TextAlign.center,
            ),
          ),
          SizedBox(height: sizes.cardSpacing * 1.5),
          Center(
            child: TextButton(
              onPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute(builder: (context) => const SignupScreen()),
                );
              },
              child: Text.rich(
                TextSpan(
                  text: l10n.noAccountPrefix,
                  style: GoogleFonts.inter(
                    color: AppColors.black.withValues(alpha: 0.55),
                    fontSize: sizes.labelFontSize,
                  ),
                  children: [
                    TextSpan(
                      text: l10n.signUp,
                      style: GoogleFonts.inter(
                        color: AppColors.primaryDark,
                        fontSize: sizes.labelFontSize,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Solid gold button, matching the _HomeButton fill style from HomeScreen.
// Shows a small spinner in place of the label while "logging in".
// ---------------------------------------------------------------------------
class _LoginButton extends StatelessWidget {
  final AppSizes sizes;
  final AppLocalizations l10n;
  final bool isLoading;
  final VoidCallback onTap;

  const _LoginButton({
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
          child: Text(
            l10n.loginButton,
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
