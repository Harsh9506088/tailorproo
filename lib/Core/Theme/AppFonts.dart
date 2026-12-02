import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// The one typeface for the whole app.
///
/// Mukta draws Hindi (Devanagari) and English from the same family, so a
/// screen mixing both reads as one voice instead of falling back to the
/// phone's system font for every Hindi word.
class AppFonts {
  AppFonts._();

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
    return GoogleFonts.mukta(
      color: color,
      fontSize: fontSize,
      fontWeight: fontWeight,
      letterSpacing: letterSpacing,
      fontStyle: fontStyle,
      height: height ?? _lineHeight,
    );
  }

  static TextTheme textTheme([TextTheme? base]) =>
      GoogleFonts.muktaTextTheme(base);
}
