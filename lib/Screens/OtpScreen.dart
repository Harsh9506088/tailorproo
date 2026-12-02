import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:tailorproo/Screens/DashboardScreen.dart';

import '../AppColors.dart';
import '../Constants/AppSizeClass.dart';

// ---------------------------------------------------------------------------
// OtpScreen — 6-digit OTP verification. Same gradient header + gold accent
// language as LoginScreen. Individual boxes auto-advance on input, and
// there's a resend timer so the flow feels complete, not just decorative.
// ---------------------------------------------------------------------------

class OtpScreen extends StatefulWidget {
  final String phoneNumber;

  const OtpScreen({super.key, required this.phoneNumber});

  @override
  State<OtpScreen> createState() => _OtpScreenState();
}

class _OtpScreenState extends State<OtpScreen> {
  static const int _otpLength = 4;
  static const int _resendSeconds = 30;

  void _onBackspaceEmpty(int index) {
    if (index == 0) return;
    _controllers[index - 1].clear();
    _focusNodes[index - 1].requestFocus();
    if (_errorText != null) setState(() => _errorText = null);
  }

  final List<TextEditingController> _controllers = List.generate(
    _otpLength,
    (_) => TextEditingController(),
  );
  final List<FocusNode> _focusNodes = List.generate(
    _otpLength,
    (_) => FocusNode(),
  );

  Timer? _timer;
  int _secondsLeft = _resendSeconds;
  bool _isVerifying = false;
  String? _errorText;

  @override
  void initState() {
    super.initState();
    _startResendTimer();
  }

  @override
  void dispose() {
    _timer?.cancel();
    for (final c in _controllers) {
      c.dispose();
    }
    for (final f in _focusNodes) {
      f.dispose();
    }
    super.dispose();
  }

  void _startResendTimer() {
    _secondsLeft = _resendSeconds;
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_secondsLeft <= 1) {
        timer.cancel();
        setState(() => _secondsLeft = 0);
      } else {
        setState(() => _secondsLeft -= 1);
      }
    });
  }

  String get _enteredOtp => _controllers.map((c) => c.text).join();

  void _onDigitChanged(int index, String value) {
    if (_errorText != null) setState(() => _errorText = null);

    if (value.isNotEmpty && index < _otpLength - 1) {
      _focusNodes[index + 1].requestFocus();
    } else if (value.isEmpty && index > 0) {
      _focusNodes[index - 1].requestFocus();
    }

    if (_enteredOtp.length == _otpLength) {
      FocusScope.of(context).unfocus();
      _handleVerify();
    }
  }

  Future<void> _handleVerify() async {
    if (_enteredOtp.length != _otpLength) {
      setState(() => _errorText = 'Enter the full 6-digit code');
      return;
    }

    setState(() {
      _isVerifying = true;
      _errorText = null;
    });

    // TODO: replace with real OTP verification API call.
    await Future.delayed(const Duration(milliseconds: 900));

    if (!mounted) return;

    // TODO: replace with real success/failure check from your API.
    const bool isCorrect = true;

    if (!isCorrect) {
      setState(() {
        _isVerifying = false;
        _errorText = 'Incorrect code, please try again';
      });
      for (final c in _controllers) {
        c.clear();
      }
      _focusNodes[0].requestFocus();
      return;
    }

    setState(() => _isVerifying = false);

    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (context) => const DashboardScreen()),
      (route) => false,
    );
  }

  void _handleResend() {
    if (_secondsLeft > 0) return;

    // TODO: trigger real resend-OTP API call.
    for (final c in _controllers) {
      c.clear();
    }
    setState(() => _errorText = null);
    _focusNodes[0].requestFocus();
    _startResendTimer();
  }

  @override
  Widget build(BuildContext context) {
    final sizes = AppSizes.of(context);

    final maxContentWidth = switch (sizes.sizeClass) {
      AppSizeClass.small => double.infinity,
      AppSizeClass.medium => 480.0,
      AppSizeClass.large => 440.0,
    };

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: AppColors.background,
        resizeToAvoidBottomInset: true,
        body: LayoutBuilder(
          builder: (context, constraints) {
            return SingleChildScrollView(
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: constraints.maxHeight),
                child: IntrinsicHeight(
                  child: Column(
                    children: [
                      _HeaderArt(sizes: sizes),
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
                              child: _OtpForm(
                                sizes: sizes,
                                phoneNumber: widget.phoneNumber,
                                controllers: _controllers,
                                focusNodes: _focusNodes,
                                onChanged: _onDigitChanged,
                                onBackspaceEmpty: _onBackspaceEmpty,
                                // NEW
                                errorText: _errorText,
                                isVerifying: _isVerifying,
                                secondsLeft: _secondsLeft,
                                onVerify: _handleVerify,
                                onResend: _handleResend,
                                onEditNumber: () =>
                                    Navigator.of(context).maybePop(),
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
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Gradient top section — same shape/feel as LoginScreen's header.
// ---------------------------------------------------------------------------
class _HeaderArt extends StatelessWidget {
  final AppSizes sizes;

  const _HeaderArt({required this.sizes});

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
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.12),
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.sms_rounded,
                color: AppColors.primary,
                size: sizes.iconSize * (isSmall ? 1.0 : 0.9),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              'Verify OTP',
              style: GoogleFonts.inter(
                color: AppColors.primary,
                fontSize: sizes.titleFontSize + 4,
                fontWeight: FontWeight.w700,
                letterSpacing: 0.3,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              'We sent you a verification code',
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
// Form body — 6 OTP boxes, resend row, verify button.
// ---------------------------------------------------------------------------
class _OtpForm extends StatelessWidget {
  final AppSizes sizes;
  final String phoneNumber;
  final List<TextEditingController> controllers;
  final List<FocusNode> focusNodes;
  final void Function(int index, String value) onChanged;
  final void Function(int index) onBackspaceEmpty; // NEW
  final String? errorText;
  final bool isVerifying;
  final int secondsLeft;
  final VoidCallback onVerify;
  final VoidCallback onResend;
  final VoidCallback onEditNumber;

  const _OtpForm({
    required this.sizes,
    required this.phoneNumber,
    required this.controllers,
    required this.focusNodes,
    required this.onChanged,
    required this.onBackspaceEmpty, // NEW
    required this.errorText,
    required this.isVerifying,
    required this.secondsLeft,
    required this.onVerify,
    required this.onResend,
    required this.onEditNumber,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Enter the code',
          style: GoogleFonts.inter(
            color: AppColors.black,
            fontSize: sizes.titleFontSize,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 6),
        Row(
          children: [
            Flexible(
              child: Text.rich(
                TextSpan(
                  text: 'Code sent to ',
                  style: GoogleFonts.inter(
                    color: AppColors.black.withValues(alpha: 0.55),
                    fontSize: sizes.labelFontSize,
                  ),
                  children: [
                    TextSpan(
                      text: phoneNumber,
                      style: GoogleFonts.inter(
                        color: AppColors.black.withValues(alpha: 0.8),
                        fontSize: sizes.labelFontSize,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
            InkWell(
              onTap: onEditNumber,
              borderRadius: BorderRadius.circular(8),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                child: Text(
                  'Edit',
                  style: GoogleFonts.inter(
                    color: AppColors.primaryDark,
                    fontSize: sizes.labelFontSize,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
          ],
        ),
        SizedBox(height: sizes.cardSpacing * 2.5),

        _OtpBoxRow(
          sizes: sizes,
          controllers: controllers,
          focusNodes: focusNodes,
          onChanged: onChanged,
          onBackspaceEmpty: onBackspaceEmpty,
          hasError: errorText != null,
        ),

        if (errorText != null) ...[
          SizedBox(height: sizes.cardSpacing * 0.8),
          Text(
            errorText!,
            style: GoogleFonts.inter(
              color: Colors.redAccent,
              fontSize: sizes.labelFontSize - 1,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],

        SizedBox(height: sizes.cardSpacing * 2),

        _ResendRow(sizes: sizes, secondsLeft: secondsLeft, onResend: onResend),

        SizedBox(height: sizes.cardSpacing * 2.5),

        _VerifyButton(sizes: sizes, isLoading: isVerifying, onTap: onVerify),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// Row of individually-boxed digit inputs. Same surface/shadow language as
// AppTextField, gold border + glow on the focused box.
// ---------------------------------------------------------------------------
class _OtpBoxRow extends StatelessWidget {
  final AppSizes sizes;
  final List<TextEditingController> controllers;
  final List<FocusNode> focusNodes;
  final void Function(int index, String value) onChanged;
  final void Function(int index) onBackspaceEmpty; // NEW
  final bool hasError;

  const _OtpBoxRow({
    required this.sizes,
    required this.controllers,
    required this.focusNodes,
    required this.onChanged,
    required this.onBackspaceEmpty, // NEW
    required this.hasError,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        for (int i = 0; i < controllers.length; i++)
          _OtpDigitBox(
            sizes: sizes,
            controller: controllers[i],
            focusNode: focusNodes[i],
            hasError: hasError,
            onChanged: (value) => onChanged(i, value),
            onBackspaceEmpty: () => onBackspaceEmpty(i), // NEW
          ),
      ],
    );
  }
}

class _OtpDigitBox extends StatefulWidget {
  final AppSizes sizes;
  final TextEditingController controller;
  final FocusNode focusNode;
  final bool hasError;
  final ValueChanged<String> onChanged;
  final VoidCallback onBackspaceEmpty; // NEW

  const _OtpDigitBox({
    required this.sizes,
    required this.controller,
    required this.focusNode,
    required this.hasError,
    required this.onChanged,
    required this.onBackspaceEmpty, // NEW
  });

  @override
  State<_OtpDigitBox> createState() => _OtpDigitBoxState();
}

class _OtpDigitBoxState extends State<_OtpDigitBox> {
  bool _isFocused = false;

  @override
  void initState() {
    super.initState();
    widget.focusNode.addListener(() {
      setState(() => _isFocused = widget.focusNode.hasFocus);
    });
  }

  @override
  Widget build(BuildContext context) {
    final sizes = widget.sizes;
    final boxSize = sizes.sizeClass == AppSizeClass.small ? 46.0 : 54.0;

    final borderColor = widget.hasError
        ? Colors.redAccent
        : (_isFocused ? AppColors.primary : AppColors.black.withValues(alpha: 0.08));

    return AnimatedContainer(
      duration: const Duration(milliseconds: 180),
      curve: Curves.easeOut,
      width: boxSize,
      height: boxSize + 6,
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: borderColor, width: _isFocused ? 1.6 : 1),
        boxShadow: [
          BoxShadow(
            color: _isFocused
                ? AppColors.primary.withValues(alpha: 0.18)
                : AppColors.shadow,
            blurRadius: _isFocused ? 12 : 6,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      alignment: Alignment.center,
      child: KeyboardListener(
        focusNode: FocusNode(skipTraversal: true, canRequestFocus: false),
        onKeyEvent: (event) {
          if (event is KeyDownEvent &&
              event.logicalKey == LogicalKeyboardKey.backspace &&
              widget.controller.text.isEmpty) {
            widget.onBackspaceEmpty();
          }
        },
        child: TextField(
          controller: widget.controller,
          focusNode: widget.focusNode,
          onChanged: widget.onChanged,
          textAlign: TextAlign.center,
          keyboardType: TextInputType.number,
          maxLength: 1,
          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
          style: GoogleFonts.inter(
            color: AppColors.black,
            fontSize: sizes.titleFontSize,
            fontWeight: FontWeight.w700,
          ),
          decoration: const InputDecoration(
            counterText: '',
            border: InputBorder.none,
            enabledBorder: InputBorder.none,
            focusedBorder: InputBorder.none,
            contentPadding: EdgeInsets.zero,
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// "Didn't get the code? Resend in 00:30" row.
// ---------------------------------------------------------------------------
class _ResendRow extends StatelessWidget {
  final AppSizes sizes;
  final int secondsLeft;
  final VoidCallback onResend;

  const _ResendRow({
    required this.sizes,
    required this.secondsLeft,
    required this.onResend,
  });

  @override
  Widget build(BuildContext context) {
    final canResend = secondsLeft <= 0;

    return Row(
      children: [
        Text(
          "Didn't get the code? ",
          style: GoogleFonts.inter(
            color: AppColors.black.withValues(alpha: 0.55),
            fontSize: sizes.labelFontSize,
          ),
        ),
        InkWell(
          onTap: canResend ? onResend : null,
          borderRadius: BorderRadius.circular(8),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 2),
            child: Text(
              canResend
                  ? 'Resend'
                  : 'Resend in 00:${secondsLeft.toString().padLeft(2, '0')}',
              style: GoogleFonts.inter(
                color: canResend
                    ? AppColors.primaryDark
                    : AppColors.black.withValues(alpha: 0.35),
                fontSize: sizes.labelFontSize,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// Solid gold button — identical style to LoginScreen's button for
// visual consistency across the flow.
// ---------------------------------------------------------------------------
class _VerifyButton extends StatelessWidget {
  final AppSizes sizes;
  final bool isLoading;
  final VoidCallback onTap;

  const _VerifyButton({
    required this.sizes,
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
                  'Verify & Continue',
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
