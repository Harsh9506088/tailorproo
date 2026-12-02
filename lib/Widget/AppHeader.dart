import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../AppColors.dart';
import '../Constants/AppSizeClass.dart';

// ---------------------------------------------------------------------------
// AppHeader — single reusable gradient header used across every screen.
// Covers all current use cases:
//   - simple title + subtitle text                    (Customers/Orders list)
//   - title + custom subtitle widget (2-line greeting) (HomeScreen)
//   - title only, back button, no trailing              (AddCustomer/CreateOrder)
//   - title + status row as subtitle                    (OrderDetailScreen)
//   - no title at all, just back + action icons + extra (CustomerDetailScreen)
// ---------------------------------------------------------------------------
class AppHeader extends StatelessWidget {
  final AppSizes sizes;
  final bool showBackButton;

  final String? title;
  final String? subtitle;
  final Widget? subtitleWidget; // overrides `subtitle` if provided

  final IconData? trailingIcon;
  final String? trailingInitial; // shows a letter avatar instead of an icon

  final List<Widget>? actions; // e.g. call / edit icon buttons on the right
  final Widget? extra; // extra content below the main row (avatar + name row)

  final double bottomPadding;

  const AppHeader({
    super.key,
    required this.sizes,
    this.showBackButton = true,
    this.title,
    this.subtitle,
    this.subtitleWidget,
    this.trailingIcon,
    this.trailingInitial,
    this.actions,
    this.extra,
    this.bottomPadding = 22, Future<void> Function()? onTrailingTap,
  });

  @override
  Widget build(BuildContext context) {
    final topInset = MediaQuery.of(context).padding.top;

    return ClipRRect(
      borderRadius: const BorderRadius.only(
        bottomLeft: Radius.circular(32),
        bottomRight: Radius.circular(32),
      ),
      child: Container(
        padding: EdgeInsets.fromLTRB(
          sizes.horizontalPadding,
          topInset + 16,
          sizes.horizontalPadding,
          bottomPadding,
        ),
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: AppColors.headerGradient,
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                if (showBackButton) ...[
                  _BackButton(sizes: sizes),
                  SizedBox(width: sizes.cardSpacing),
                ],
                if (title != null)
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title!,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: GoogleFonts.inter(
                            color: AppColors.primary,
                            fontSize: sizes.titleFontSize,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        if (subtitleWidget != null) ...[
                          const SizedBox(height: 4),
                          subtitleWidget!,
                        ] else if (subtitle != null) ...[
                          const SizedBox(height: 4),
                          Text(
                            subtitle!,
                            style: GoogleFonts.inter(
                              color: Colors.white.withValues(alpha: 0.7),
                              fontSize: sizes.labelFontSize,
                            ),
                          ),
                        ],
                      ],
                    ),
                  )
                else
                  const Spacer(),
                if (actions != null)
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      for (int i = 0; i < actions!.length; i++) ...[
                        if (i != 0) SizedBox(width: sizes.cardSpacing * 0.6),
                        actions![i],
                      ],
                    ],
                  ),
                if (trailingIcon != null || trailingInitial != null) ...[
                  if (actions != null) SizedBox(width: sizes.cardSpacing * 0.6),
                  _TrailingAvatar(
                    sizes: sizes,
                    icon: trailingIcon,
                    initial: trailingInitial,
                  ),
                ],
              ],
            ),
            if (extra != null) ...[
              SizedBox(height: sizes.cardSpacing),
              extra!,
            ],
          ],
        ),
      ),
    );
  }

  // Ready-made circular icon button for `actions` (call/edit/etc.), so every
  // screen's action icons look identical.
  static Widget iconButton({
    required IconData icon,
    required VoidCallback onTap,
    required AppSizes sizes,
  }) {
    return InkWell(
      borderRadius: BorderRadius.circular(30),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.15),
          shape: BoxShape.circle,
        ),
        child: Icon(icon, color: Colors.white, size: sizes.iconSize * 0.5),
      ),
    );
  }
}

class _BackButton extends StatelessWidget {
  final AppSizes sizes;

  const _BackButton({required this.sizes});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(30),
      onTap: () => Navigator.of(context).maybePop(),
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.15),
          shape: BoxShape.circle,
        ),
        child: Icon(
          Icons.arrow_back_rounded,
          color: Colors.white,
          size: sizes.iconSize * 0.55,
        ),
      ),
    );
  }
}

class _TrailingAvatar extends StatelessWidget {
  final AppSizes sizes;
  final IconData? icon;
  final String? initial;

  const _TrailingAvatar({required this.sizes, this.icon, this.initial});

  @override
  Widget build(BuildContext context) {
    if (initial != null) {
      return Container(
        padding: const EdgeInsets.all(2.5),
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(color: AppColors.primary.withValues(alpha: 0.5), width: 1.6),
        ),
        child: CircleAvatar(
          radius: sizes.iconSize * 0.5,
          backgroundColor: AppColors.primary.withValues(alpha: 0.15),
          child: Text(
            initial!.isNotEmpty ? initial!.toUpperCase() : '?',
            style: GoogleFonts.inter(
              color: AppColors.white,
              fontSize: sizes.labelFontSize + 2,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      );
    }

    return CircleAvatar(
      radius: sizes.iconSize * 0.5,
      backgroundColor: Colors.white.withValues(alpha: 0.15),
      child: Icon(icon, color: AppColors.white, size: sizes.iconSize * 0.55),
    );
  }
}