import 'package:flutter/material.dart';

import 'AppFonts.dart';

/// TailorPro's colours. Quiet paper-white working screens, the logo's bottle
/// green as the one brand colour, and brass kept for exactly two meanings:
/// an order's token number and money still to collect.
abstract final class TpColors {
  // Surfaces
  static const paper = Color(0xFFF4F4F0); // the screen
  static const surface = Color(0xFFFFFFFF); // sheets, inputs, the rare raised block
  static const sunk = Color(0xFFEAEAE4); // fields, segmented tracks, pressed rows
  static const line = Color(0xFFE0DFD8); // hairline dividers
  static const lineStrong = Color(0xFFC9C8BF);

  // Ink
  static const ink = Color(0xFF161D19);
  static const inkMuted = Color(0xFF545E58);
  static const inkFaint = Color(0xFF858D88);

  // Brand
  static const brand = Color(0xFF1E4D3B); // bottle green: primary actions, selection
  static const brandDeep = Color(0xFF143628); // the green "pass" behind an order or customer
  static const brandTint = Color(0xFFE2EBE5);
  static const onBrand = Color(0xFFFFFFFF);
  static const onBrandMuted = Color(0xFFB9CCC2);

  // Brass: tokens and money owed, nothing else
  static const brass = Color(0xFF8E6A2B);
  static const brassBright = Color(0xFFD7B26A); // brass on the green pass
  static const brassTint = Color(0xFFF2EADA);

  // Order states (each also has a word and a shape; colour is never alone)
  static const statusNew = Color(0xFF4D5D78);
  static const statusStitching = Color(0xFF8E6A2B);
  static const statusReady = Color(0xFF2C7A4B);
  static const statusDone = Color(0xFF858D88);
  static const late = Color(0xFFB03E28);
  static const lateTint = Color(0xFFF6E3DE);
  static const readyTint = Color(0xFFE0EFE5);
}

/// Spacing steps. Tight inside a group, generous between groups.
abstract final class TpSpace {
  static const double xxs = 4;
  static const double xs = 8;
  static const double s = 12;
  static const double m = 16;
  static const double gutter = 20; // the page's left and right edge
  static const double l = 24;
  static const double xl = 32;
  static const double xxl = 48;
}

/// Corners: controls are softly rounded, sheets more; nothing is a pill except
/// a token and an avatar, which are true circles.
abstract final class TpRadius {
  static const double control = 12;
  static const double sheet = 20;
  static const controlR = BorderRadius.all(Radius.circular(control));
}

/// The type scale, all in Mukta (Hindi and English from one family).
/// Figures are tabular wherever numbers line up: money, inches, counts.
abstract final class TpText {
  static const _tab = [FontFeature.tabularFigures()];

  static TextStyle display({Color color = TpColors.ink}) =>
      AppFonts.style(fontSize: 34, fontWeight: FontWeight.w700, color: color, height: 1.15)
          .copyWith(fontFeatures: _tab, letterSpacing: -0.4);

  static TextStyle title({Color color = TpColors.ink}) =>
      AppFonts.style(fontSize: 26, fontWeight: FontWeight.w700, color: color, height: 1.2)
          .copyWith(letterSpacing: -0.2);

  static TextStyle heading({Color color = TpColors.ink}) =>
      AppFonts.style(fontSize: 20, fontWeight: FontWeight.w700, color: color, height: 1.25);

  static TextStyle bodyStrong({Color color = TpColors.ink}) =>
      AppFonts.style(fontSize: 17, fontWeight: FontWeight.w600, color: color, height: 1.3);

  static TextStyle body({Color color = TpColors.ink}) =>
      AppFonts.style(fontSize: 17, fontWeight: FontWeight.w400, color: color, height: 1.35);

  static TextStyle label({Color color = TpColors.inkMuted}) =>
      AppFonts.style(fontSize: 15, fontWeight: FontWeight.w600, color: color, height: 1.3);

  static TextStyle caption({Color color = TpColors.inkMuted}) =>
      AppFonts.style(fontSize: 14, fontWeight: FontWeight.w500, color: color, height: 1.3);

  /// Numbers in rows (money, counts, inches): tabular so columns line up.
  static TextStyle figure({double size = 17, FontWeight weight = FontWeight.w700, Color color = TpColors.ink}) =>
      AppFonts.style(fontSize: size, fontWeight: weight, color: color, height: 1.2).copyWith(fontFeatures: _tab);
}
