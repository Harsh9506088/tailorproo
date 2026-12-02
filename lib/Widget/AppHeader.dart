import 'package:flutter/material.dart';

import '../Constants/AppSizeClass.dart';
import '../Core/Theme/tokens.dart';

// ---------------------------------------------------------------------------
// AppHeader — the title of a working screen: written on the page itself, not
// on a coloured banner. A back arrow when there is somewhere to go back to,
// the screen's name in large type, a short line under it when it adds
// something, and the screen's own actions at the right.
// (The green "pass" headers of an order or a customer are separate.)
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
  final Widget? extra; // extra content below the main row

  final double bottomPadding;
  final VoidCallback? onTrailingTap;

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
    this.bottomPadding = TpSpace.s,
    this.onTrailingTap,
  });

  @override
  Widget build(BuildContext context) {
    final topInset = MediaQuery.paddingOf(context).top;

    return Padding(
      padding: EdgeInsets.fromLTRB(
        showBackButton ? TpSpace.xs : TpSpace.gutter,
        topInset + TpSpace.s,
        TpSpace.s,
        bottomPadding,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              if (showBackButton) ...[
                IconButton(
                  tooltip: MaterialLocalizations.of(context).backButtonTooltip,
                  onPressed: () => Navigator.of(context).maybePop(),
                  icon: const Icon(Icons.arrow_back_rounded),
                ),
                const SizedBox(width: TpSpace.xxs),
              ],
              if (title != null)
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(title!, maxLines: 1, overflow: TextOverflow.ellipsis, style: TpText.title()),
                      if (subtitleWidget != null)
                        subtitleWidget!
                      else if (subtitle != null)
                        Text(subtitle!, maxLines: 1, overflow: TextOverflow.ellipsis, style: TpText.caption()),
                    ],
                  ),
                )
              else
                const Spacer(),
              if (actions != null)
                for (final action in actions!) action,
              if (trailingIcon != null || trailingInitial != null)
                _TrailingAvatar(icon: trailingIcon, initial: trailingInitial, onTap: onTrailingTap),
            ],
          ),
          if (extra != null) ...[const SizedBox(height: TpSpace.s), extra!],
        ],
      ),
    );
  }

  /// A header action (call, edit…): a plain icon button in ink.
  static Widget iconButton({
    required IconData icon,
    required VoidCallback onTap,
    required AppSizes sizes,
    String? tooltip,
  }) {
    return IconButton(onPressed: onTap, tooltip: tooltip, icon: Icon(icon));
  }
}

class _TrailingAvatar extends StatelessWidget {
  final IconData? icon;
  final String? initial;
  final VoidCallback? onTap;

  const _TrailingAvatar({this.icon, this.initial, this.onTap});

  @override
  Widget build(BuildContext context) {
    final child = CircleAvatar(
      radius: 20,
      backgroundColor: TpColors.sunk,
      child: initial != null
          ? Text(initial!.isNotEmpty ? initial!.toUpperCase() : '?', style: TpText.bodyStrong(color: TpColors.brandDeep))
          : Icon(icon, color: TpColors.inkMuted, size: 22),
    );
    return Padding(
      padding: const EdgeInsets.only(left: TpSpace.xs, right: TpSpace.xs),
      child: onTap == null ? child : InkResponse(onTap: onTap, radius: 24, child: child),
    );
  }
}
