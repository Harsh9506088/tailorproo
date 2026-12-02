import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:tailorproo/Core/Theme/AppFonts.dart';

import '../../../../AppColors.dart';
import '../../../../Core/Theme/tokens.dart';
import '../inch_format.dart';

/// A big on-screen keypad, so numbers never need the phone keyboard.
///
/// With [fractions] it has ¼ ½ ¾ keys for inches; without, a 00 key for
/// money. The last key moves on ([actionLabel]), e.g. to the next measurement.
class NumberPad extends StatelessWidget {
  const NumberPad({
    super.key,
    required this.onKey,
    this.fractions = false,
    this.actionLabel,
    this.onAction,
  });

  final ValueChanged<String> onKey;
  final bool fractions;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final rows = fractions
        ? const [
            ['1', '2', '3', '¼'],
            ['4', '5', '6', '½'],
            ['7', '8', '9', '¾'],
            ['.', '0', '⌫', 'action'],
          ]
        : const [
            ['1', '2', '3'],
            ['4', '5', '6'],
            ['7', '8', '9'],
            ['00', '0', '⌫'],
          ];

    return Container(
      color: TpColors.sunk,
      padding: const EdgeInsets.fromLTRB(8, 8, 8, 4),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final row in rows)
            Row(
              children: [
                for (final key in row)
                  Expanded(
                    child: key == 'action'
                        ? _Key(
                            label: actionLabel ?? '→',
                            filled: true,
                            onTap: onAction,
                          )
                        : _Key(
                            label: key,
                            accent: InchFormat.fractionKeys.containsKey(key),
                            onTap: () => onKey(key),
                          ),
                  ),
              ],
            ),
        ],
      ),
    );
  }
}

class _Key extends StatelessWidget {
  const _Key({
    required this.label,
    this.onTap,
    this.accent = false,
    this.filled = false,
  });

  final String label;
  final VoidCallback? onTap;
  final bool accent;
  final bool filled;

  @override
  Widget build(BuildContext context) {
    final background = filled
        ? AppColors.primary
        : accent
            ? TpColors.brassTint
            : AppColors.white;
    final foreground = filled ? AppColors.white : AppColors.black;

    return Padding(
      padding: const EdgeInsets.all(4),
      child: Material(
        color: background,
        borderRadius: BorderRadius.circular(14),
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: onTap == null
              ? null
              : () {
                  HapticFeedback.selectionClick();
                  onTap!();
                },
          child: SizedBox(
            height: 56,
            child: Center(
              child: label == '⌫'
                  ? Icon(Icons.backspace_outlined, color: foreground, size: 26)
                  : Text(
                      label,
                      maxLines: 1,
                      style: AppFonts.style(
                        fontSize: filled ? 18 : 26,
                        fontWeight: FontWeight.w600,
                        color: foreground,
                        height: 1.1,
                      ),
                    ),
            ),
          ),
        ),
      ),
    );
  }
}
