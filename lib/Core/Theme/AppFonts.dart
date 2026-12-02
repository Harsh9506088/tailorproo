import 'package:flutter/material.dart';

/// The one typeface for the whole app.
///
/// Mukta draws Hindi (Devanagari) and English from the same family, so a
/// screen mixing both reads as one voice instead of falling back to the
/// phone's system font for every Hindi word. The font files ship inside the
/// app (assets/fonts/mukta, see pubspec.yaml), so nothing is downloaded.
class AppFonts {
  AppFonts._();

  static const String family = 'Mukta';

  /// Devanagari letters sit taller than Latin ones; 1.3 keeps the matras
  /// clear without the font's very loose default spacing.
  static const double _lineHeight = 1.3;

  static TextStyle style({
    Color? color,
    double? fontSize,
    FontWeight? fontWeight,
    double? letterSpacing,
    FontStyle? fontStyle,
    double? height,
  }) {
    return TextStyle(
      fontFamily: family,
      color: color,
      fontSize: fontSize,
      fontWeight: fontWeight,
      letterSpacing: letterSpacing,
      fontStyle: fontStyle,
      height: height ?? _lineHeight,
    );
  }

  static TextTheme textTheme([TextTheme? base]) =>
      (base ?? ThemeData.light().textTheme).apply(fontFamily: family);
}
