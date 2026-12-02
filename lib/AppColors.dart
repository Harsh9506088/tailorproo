import 'package:flutter/material.dart';

import 'Core/Theme/tokens.dart';

/// Older screens' colour names, now pointing at the design tokens
/// (lib/Core/Theme/tokens.dart). New code uses TpColors directly.
class AppColors {
  static const Color primaryLight = Color(0xFF6E8F81);
  static const Color primary = TpColors.brand;
  static const Color primaryDark = TpColors.brandDeep;

  static const Color secondaryLight = TpColors.brassBright;
  static const Color secondary = TpColors.brass;
  static const Color secondaryDark = Color(0xFF6B4F1D);

  static const Color black = TpColors.ink;
  static const Color white = TpColors.surface;
  static const Color background = TpColors.paper;
  static const Color surface = TpColors.surface;
  static const Color shadow = Color(0x0F000000);

  /// The solid green behind an order or customer "pass" (no gradient).
  static const List<Color> headerGradient = [TpColors.brandDeep, TpColors.brandDeep];

  static const Color statusPending = TpColors.statusNew;
  static const Color statusInProgress = TpColors.statusStitching;
  static const Color statusReady = TpColors.statusReady;
  static const Color statusDelivered = TpColors.statusDone;
}
