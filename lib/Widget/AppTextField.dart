import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';

import '../AppColors.dart';
import '../Constants/AppSizeClass.dart';

// ---------------------------------------------------------------------------
// AppTextField — ek hi text field widget jo poore app me reuse hoga.
// Focus hone par border + icon animate hoke gold ho jaate hain, thoda
// glow bhi aata hai — isse UI zyada premium aur polished lagta hai.
// ---------------------------------------------------------------------------

class AppTextField extends StatefulWidget {
  final TextEditingController? controller;
  final String label;
  final String? hint;
  final IconData icon;
  final TextInputType keyboardType;
  final int maxLines;
  final bool obscureText;
  final Widget? suffixIcon;
  final String? Function(String?)? validator;
  final ValueChanged<String>? onChanged;

  // Optional — not required, so existing AppTextField(...) calls elsewhere
  // in the app keep working without any changes.
  final List<TextInputFormatter>? inputFormatters;

  const AppTextField({
    super.key,
    this.controller,
    required this.label,
    this.hint,
    required this.icon,
    this.keyboardType = TextInputType.text,
    this.maxLines = 1,
    this.obscureText = false,
    this.suffixIcon,
    this.validator,
    this.onChanged,
    this.inputFormatters,
  });

  @override
  State<AppTextField> createState() => _AppTextFieldState();
}

class _AppTextFieldState extends State<AppTextField> {
  final FocusNode _focusNode = FocusNode();
  bool _isFocused = false;
  bool _hasError = false;

  @override
  void initState() {
    super.initState();
    _focusNode.addListener(() {
      setState(() => _isFocused = _focusNode.hasFocus);
    });
  }

  @override
  void dispose() {
    _focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final sizes = AppSizes.of(context);
    final borderColor = _hasError
        ? Colors.redAccent
        : (_isFocused ? AppColors.primary : Colors.black.withValues(alpha: 0.08));

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AnimatedDefaultTextStyle(
          duration: const Duration(milliseconds: 180),
          style: GoogleFonts.inter(
            color: _isFocused
                ? AppColors.primaryDark
                : AppColors.black.withValues(alpha: 0.75),
            fontSize: sizes.labelFontSize,
            fontWeight: FontWeight.w600,
            letterSpacing: 0.2,
          ),
          child: Text(widget.label),
        ),
        const SizedBox(height: 8),
        AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          curve: Curves.easeOut,
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: borderColor, width: _isFocused ? 1.6 : 1),
            boxShadow: [
              BoxShadow(
                color: _isFocused
                    ? AppColors.primary.withValues(alpha: 0.18)
                    : AppColors.shadow,
                blurRadius: _isFocused ? 14 : 8,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Row(
            crossAxisAlignment: widget.maxLines > 1
                ? CrossAxisAlignment.start
                : CrossAxisAlignment.center,
            children: [
              Padding(
                padding: const EdgeInsets.only(left: 12, top: 10, bottom: 10),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 180),
                  padding: const EdgeInsets.all(9),
                  decoration: BoxDecoration(
                    color: _isFocused
                        ? AppColors.primary.withValues(alpha: 0.18)
                        : AppColors.black.withValues(alpha: 0.05),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    widget.icon,
                    color: _isFocused
                        ? AppColors.primaryDark
                        : AppColors.black.withValues(alpha: 0.45),
                    size: sizes.iconSize * 0.46,
                  ),
                ),
              ),
              Expanded(
                child: TextFormField(
                  controller: widget.controller,
                  focusNode: _focusNode,
                  keyboardType: widget.keyboardType,
                  maxLines: widget.obscureText ? 1 : widget.maxLines,
                  obscureText: widget.obscureText,
                  onChanged: widget.onChanged,
                  inputFormatters: widget.inputFormatters,
                  validator: (value) {
                    final result = widget.validator?.call(value);
                    final hasError = result != null;
                    if (hasError != _hasError) {
                      WidgetsBinding.instance.addPostFrameCallback((_) {
                        if (mounted) setState(() => _hasError = hasError);
                      });
                    }
                    return result;
                  },
                  style: GoogleFonts.inter(
                    color: AppColors.black,
                    fontSize: sizes.labelFontSize + 1,
                    fontWeight: FontWeight.w500,
                  ),
                  decoration: InputDecoration(
                    hintText: widget.hint,
                    hintStyle: GoogleFonts.inter(
                      color: AppColors.black.withValues(alpha: 0.32),
                      fontSize: sizes.labelFontSize + 1,
                    ),
                    isDense: true,
                    filled: false,
                    contentPadding: const EdgeInsets.symmetric(
                      vertical: 16,
                      horizontal: 4,
                    ),
                    border: InputBorder.none,
                    enabledBorder: InputBorder.none,
                    focusedBorder: InputBorder.none,
                    errorBorder: InputBorder.none,
                    focusedErrorBorder: InputBorder.none,
                    errorStyle: GoogleFonts.inter(
                      color: Colors.redAccent,
                      fontSize: sizes.labelFontSize - 3,
                    ),
                  ),
                ),
              ),
              if (widget.suffixIcon != null) ...[
                Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: widget.suffixIcon,
                ),
              ] else
                const SizedBox(width: 8),
            ],
          ),
        ),
      ],
    );
  }
}
