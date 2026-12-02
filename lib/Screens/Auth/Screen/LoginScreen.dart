import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:tailorproo/Screens/Auth/Bloc/LoginBloc.dart';
import 'package:tailorproo/Screens/DashboardScreen.dart';
import '../../../Core/Theme/tokens.dart';

import '../../../Constants/AppSizeClass.dart';
import '../../../Constants/Local/LocaleCubit.dart';
import '../../../Widget/AppTextField.dart';
import '../../../Core/Network/api_client.dart';
import '../../../l10n/app_localizations.dart';
import '../Bloc/LoginEvent.dart';
import '../Bloc/LoginState.dart';
import '../Data/repository/auth_repository.dart';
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
    return BlocProvider(create: (_) => LoginBloc(AuthRepository(ApiClient())), child: const _LoginScreenBody());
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
          Navigator.of(context).pushReplacement(MaterialPageRoute(builder: (context) => const DashboardScreen()));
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
          value: SystemUiOverlayStyle.dark,
          child: Scaffold(
            resizeToAvoidBottomInset: true,
            body: Stack(
              children: [
                LayoutBuilder(
                  builder: (context, constraints) {
                    return SingleChildScrollView(
                      child: ConstrainedBox(
                        constraints: BoxConstraints(minHeight: constraints.maxHeight),
                        child: IntrinsicHeight(
                          child: Column(
                            children: [
                              _HeaderArt(sizes: sizes, l10n: l10n),
                              Expanded(
                                child: Center(
                                  child: ConstrainedBox(
                                    constraints: BoxConstraints(maxWidth: maxContentWidth),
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
                                          setState(() => _obscurePassword = !_obscurePassword);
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
                  top: MediaQuery.of(context).padding.top + TpSpace.xs,
                  right: TpSpace.xs,
                  child: const _LanguageToggle(),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

/// English or Hindi, as two words; the one in use is in green and bold.
class _LanguageToggle extends StatelessWidget {
  const _LanguageToggle();

  @override
  Widget build(BuildContext context) {
    final currentCode = context.watch<LocaleCubit>().state.languageCode;

    Widget word(String code, String label) {
      final on = currentCode == code;
      return TextButton(
        onPressed: on ? null : () => context.read<LocaleCubit>().changeLocale(code),
        style: TextButton.styleFrom(
          minimumSize: const Size(48, 40),
          padding: const EdgeInsets.symmetric(horizontal: TpSpace.s),
          disabledForegroundColor: TpColors.brand,
          foregroundColor: TpColors.inkMuted,
          textStyle: TpText.label().copyWith(fontWeight: on ? FontWeight.w700 : FontWeight.w500),
        ),
        child: Text(label),
      );
    }

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        word('hi', 'हिन्दी'),
        Container(width: 1, height: 16, color: TpColors.lineStrong),
        word('en', 'English'),
      ],
    );
  }
}

/// The shop's mark and name at the top of the page, on paper.
class _HeaderArt extends StatelessWidget {
  final AppSizes sizes;
  final AppLocalizations l10n;

  const _HeaderArt({required this.sizes, required this.l10n});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(TpSpace.gutter, MediaQuery.paddingOf(context).top + 72, TpSpace.gutter, 0),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(14),
            child: Image.asset('assets/appicon/appicon.png', width: 56, height: 56),
          ),
          const SizedBox(width: TpSpace.s),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(l10n.appTitle, style: TpText.heading()),
                Text(l10n.loginSubtitle, style: TpText.caption(color: TpColors.inkMuted)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Mobile number, password, and the button that signs in.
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
          Text(l10n.loginWelcomeBack, style: TpText.title()),
          const SizedBox(height: TpSpace.xxs),
          Text(l10n.loginInstruction, style: TpText.body(color: TpColors.inkMuted)),
          const SizedBox(height: TpSpace.l),
          AppTextField(
            controller: numberController,
            label: l10n.mobileNumberLabel,
            hint: l10n.mobileNumberHint,
            icon: Icons.phone_android_rounded,
            keyboardType: TextInputType.phone,
            textInputAction: TextInputAction.next,
            validator: numberValidator,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly, LengthLimitingTextInputFormatter(10)],
          ),
          const SizedBox(height: TpSpace.m),
          AppTextField(
            controller: passwordController,
            label: l10n.passwordLabel,
            hint: l10n.passwordHint,
            icon: Icons.lock_outline_rounded,
            keyboardType: TextInputType.visiblePassword,
            textInputAction: TextInputAction.done,
            obscureText: obscurePassword,
            validator: passwordValidator,
            suffixIcon: IconButton(
              icon: Icon(obscurePassword ? Icons.visibility_off_outlined : Icons.visibility_outlined),
              onPressed: onToggleObscure,
            ),
          ),
          const SizedBox(height: TpSpace.l),
          FilledButton(
            onPressed: isLoading ? null : onLogin,
            style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(56)),
            child: isLoading
                ? const SizedBox(
                    width: 22,
                    height: 22,
                    child: CircularProgressIndicator(strokeWidth: 2.4, color: TpColors.onBrand),
                  )
                : Text(l10n.loginButton),
          ),
          const SizedBox(height: TpSpace.m),
          Center(
            child: TextButton(
              onPressed: () {
                Navigator.of(context).push(MaterialPageRoute(builder: (context) => const SignupScreen()));
              },
              child: Text.rich(
                TextSpan(
                  text: l10n.noAccountPrefix,
                  style: TpText.body(color: TpColors.inkMuted),
                  children: [
                    TextSpan(
                      text: l10n.signUp,
                      style: TpText.bodyStrong(color: TpColors.brand),
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: TpSpace.xs),
          Text.rich(
            TextSpan(
              text: l10n.agreeToTermsPrefix,
              style: TpText.caption(color: TpColors.inkFaint),
              children: [
                TextSpan(
                  text: l10n.termsAndPrivacy,
                  style: TpText.caption(color: TpColors.inkMuted),
                ),
                const TextSpan(text: '.'),
              ],
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
