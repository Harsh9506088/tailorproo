import 'dart:math' as math;

import 'package:flutter/material.dart';

/// Coarse device class, decided by the shortest screen side.
///  - small  : phones            (shortestSide < 600)
///  - medium : tablets / foldables (shortestSide < 1024)
///  - large  : big tablets / desktop windows
enum AppSizeClass { small, medium, large }

extension AppSizeClassX on AppSizeClass {
  bool get isSmall => this == AppSizeClass.small;
  bool get isMedium => this == AppSizeClass.medium;
  bool get isLarge => this == AppSizeClass.large;
}

/// Responsive design tokens (PhonePe / Paytm style: compact on phones,
/// centered + capped width on tablets, never overflowing).
///
/// USAGE
///   final s = AppSizes.of(context);          // or context.sizes
///
///   // Page body that stays centered on tablets
///   Center(
///     child: ConstrainedBox(
///       constraints: BoxConstraints(maxWidth: s.maxContentWidth),
///       child: ListView(padding: s.screenPadding, children: [...]),
///     ),
///   )
///
///   // Grid whose cells can never overflow vertically
///   GridView.builder(
///     padding: s.screenPadding,
///     gridDelegate: s.gridDelegate,
///     itemBuilder: ...,
///   )
///
/// All values are plain logical pixels, already clamped, so they are safe on
/// any device (tiny 320 phones, foldables, split-screen, landscape, tablets).
/// System text scaling is NOT applied here (Flutter applies it when drawing
/// text), but it is read to size [cardHeight] so labels have room to grow.
@immutable
class AppSizes {
  const AppSizes._({
    required this.sizeClass,
    required this.screenWidth,
    required this.screenHeight,
    required this.isLandscape,
    required this.textScale,
    required this.maxContentWidth,
    required this.contentWidth,
    required this.gridColumns,
    required this.cardWidth,
    required this.cardHeight,
    required this.cardPadding,
    required this.cardRadius,
    required this.cardSpacing,
    required this.iconSize,
    required this.logoSize,
    required this.headlineFontSize,
    required this.titleFontSize,
    required this.bodyFontSize,
    required this.labelFontSize,
    required this.captionFontSize,
    required this.horizontalPadding,
    required this.sectionSpacing,
    required this.buttonHeight,
  });

  // ── Existing API (names and formulas kept) ────────────────────────────
  final AppSizeClass sizeClass;
  final int gridColumns;
  final double iconSize;
  final double logoSize;
  final double titleFontSize;
  final double labelFontSize;
  final double horizontalPadding;
  final double cardSpacing;

  // ── New tokens ────────────────────────────────────────────────────────
  final double screenWidth;
  final double screenHeight;
  final bool isLandscape;

  /// Effective system text scale (0.8 – 2.0).
  final double textScale;

  /// Widest the page content should get (centers content on tablets).
  final double maxContentWidth;

  /// Width left for content after [horizontalPadding] on both sides.
  final double contentWidth;

  /// Width of one grid card for the current [gridColumns].
  final double cardWidth;

  /// Height for an "icon + 2 line label" card. Use as `mainAxisExtent` so the
  /// text-scale never causes "RenderFlex overflowed".
  final double cardHeight;
  final double cardPadding;
  final double cardRadius;

  final double headlineFontSize; // big screen titles ("Enter OTP")
  final double bodyFontSize;
  final double captionFontSize;

  final double sectionSpacing; // gap between sections
  final double buttonHeight;

  bool get isSmall => sizeClass.isSmall;
  bool get isMedium => sizeClass.isMedium;
  bool get isLarge => sizeClass.isLarge;

  /// Horizontal page padding as EdgeInsets.
  EdgeInsets get screenPadding =>
      EdgeInsets.symmetric(horizontal: horizontalPadding);

  /// Ready-made delegate: fixed columns + fixed cell height (no overflow).
  SliverGridDelegate get gridDelegate =>
      SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: gridColumns,
        mainAxisSpacing: cardSpacing,
        crossAxisSpacing: cardSpacing,
        mainAxisExtent: cardHeight,
      );

  // ── Factories ─────────────────────────────────────────────────────────

  /// Reads size and text scale from [context].
  /// [minCardWidth] / [maxGridColumns] let a screen tune the grid.
  factory AppSizes.of(
      BuildContext context, {
        double? minCardWidth,
        int? maxGridColumns,
      }) {
    return AppSizes.fromSize(
      MediaQuery.sizeOf(context),
      textScale: _readTextScale(MediaQuery.textScalerOf(context)),
      minCardWidth: minCardWidth,
      maxGridColumns: maxGridColumns,
    );
  }

  /// Pure version without BuildContext (handy for unit tests).
  factory AppSizes.fromSize(
      Size size, {
        double textScale = 1.0,
        double? minCardWidth,
        int? maxGridColumns,
      }) {
    // Guard against 0 / NaN / infinite sizes (first frame, tests, odd embedders).
    final double width = _sane(size.width, _fallbackWidth);
    final double height = _sane(size.height, _fallbackHeight);
    final double shortestSide = math.min(width, height);
    final bool landscape = width > height;
    final double scale = _clamp(_sane(textScale, 1.0), 0.8, 2.0);

    final AppSizeClass sizeClass;
    final double iconSize, logoSize;
    final double headlineFontSize, titleFontSize, bodyFontSize;
    final double labelFontSize, captionFontSize;
    final double horizontalPadding, cardSpacing, cardPadding, cardRadius;
    final double sectionSpacing, buttonHeight;
    final double maxContentWidth, defaultMinCardWidth;
    final int defaultMaxColumns;

    if (shortestSide < 600) {
      // ── Phones ──────────────────────────────────────────────────────
      sizeClass = AppSizeClass.small;
      iconSize = _clamp(width * 0.085, 28, 34);
      logoSize = _clamp(width * 0.18, 60, 72);
      headlineFontSize = _clamp(width * 0.065, 24, 28);
      titleFontSize = _clamp(width * 0.048, 18, 20);
      bodyFontSize = _clamp(width * 0.042, 16, 17);
      labelFontSize = _clamp(width * 0.040, 16, 17);
      captionFontSize = _clamp(width * 0.036, 14, 15);
      horizontalPadding = _clamp(width * 0.042, 12, 16);
      cardSpacing = _clamp(height * 0.015, 8, 12);
      cardPadding = _clamp(width * 0.032, 10, 14);
      cardRadius = _clamp(width * 0.038, 12, 16);
      sectionSpacing = _clamp(height * 0.03, 16, 28);
      buttonHeight = _clamp(height * 0.066, 54, 58);
      maxContentWidth = 600;
      defaultMinCardWidth = 140;
      defaultMaxColumns = landscape ? 3 : 2;
    } else if (shortestSide < 1024) {
      // ── Tablets / foldables ─────────────────────────────────────────
      sizeClass = AppSizeClass.medium;
      iconSize = _clamp(shortestSide * 0.065, 34, 40);
      logoSize = _clamp(shortestSide * 0.14, 72, 88);
      headlineFontSize = _clamp(shortestSide * 0.04, 26, 30);
      titleFontSize = _clamp(shortestSide * 0.033, 18, 20);
      bodyFontSize = _clamp(shortestSide * 0.021, 16, 17);
      labelFontSize = _clamp(shortestSide * 0.023, 16, 17);
      captionFontSize = _clamp(shortestSide * 0.016, 14, 15);
      horizontalPadding = _clamp(width * 0.035, 20, 32);
      cardSpacing = _clamp(height * 0.018, 12, 16);
      cardPadding = _clamp(shortestSide * 0.02, 14, 18);
      cardRadius = _clamp(shortestSide * 0.025, 16, 20);
      sectionSpacing = _clamp(height * 0.025, 24, 36);
      buttonHeight = _clamp(shortestSide * 0.07, 54, 58);
      maxContentWidth = 720;
      defaultMinCardWidth = 260;
      defaultMaxColumns = 3;
    } else {
      // ── Large tablets / desktop windows ─────────────────────────────
      sizeClass = AppSizeClass.large;
      iconSize = _clamp(shortestSide * 0.045, 40, 46);
      logoSize = _clamp(shortestSide * 0.095, 88, 96);
      headlineFontSize = _clamp(shortestSide * 0.03, 30, 34);
      titleFontSize = _clamp(shortestSide * 0.022, 20, 22);
      bodyFontSize = _clamp(shortestSide * 0.014, 16, 17);
      labelFontSize = _clamp(shortestSide * 0.015, 16, 17);
      captionFontSize = _clamp(shortestSide * 0.011, 14, 15);
      horizontalPadding = _clamp(width * 0.045, 32, 64);
      cardSpacing = _clamp(height * 0.022, 16, 20);
      cardPadding = _clamp(shortestSide * 0.015, 16, 20);
      cardRadius = _clamp(shortestSide * 0.02, 18, 22);
      sectionSpacing = _clamp(height * 0.03, 28, 40);
      buttonHeight = _clamp(shortestSide * 0.05, 56, 60);
      maxContentWidth = 960;
      defaultMinCardWidth = 190;
      defaultMaxColumns = 5;
    }

    // ── Layout maths (shared) ─────────────────────────────────────────
    final double availableWidth = math.min(width, maxContentWidth);
    final double contentWidth = math.max(
      availableWidth - horizontalPadding * 2,
      0,
    );

    final double minCard = math.max(minCardWidth ?? defaultMinCardWidth, 1);
    final int maxCols = math.max(maxGridColumns ?? defaultMaxColumns, 1);
    final int fitCols =
    ((contentWidth + cardSpacing) / (minCard + cardSpacing)).floor();
    final int columns = fitCols.clamp(1, maxCols).toInt();

    final double cardWidth = math.max(
      (contentWidth - cardSpacing * (columns - 1)) / columns,
      0,
    );

    // icon + gap + two label lines (scaled by the system text scale)
    final double labelLineHeight = labelFontSize * scale * 1.35;
    final double cardHeight =
        cardPadding * 2 + iconSize + cardSpacing + labelLineHeight * 2;

    return AppSizes._(
      sizeClass: sizeClass,
      screenWidth: width,
      screenHeight: height,
      isLandscape: landscape,
      textScale: scale,
      maxContentWidth: maxContentWidth,
      contentWidth: contentWidth,
      gridColumns: columns,
      cardWidth: cardWidth,
      cardHeight: cardHeight,
      cardPadding: cardPadding,
      cardRadius: cardRadius,
      cardSpacing: cardSpacing,
      iconSize: iconSize,
      logoSize: logoSize,
      headlineFontSize: headlineFontSize,
      titleFontSize: titleFontSize,
      bodyFontSize: bodyFontSize,
      labelFontSize: labelFontSize,
      captionFontSize: captionFontSize,
      horizontalPadding: horizontalPadding,
      sectionSpacing: sectionSpacing,
      buttonHeight: buttonHeight,
    );
  }

  // ── Helpers ───────────────────────────────────────────────────────────
  static const double _fallbackWidth = 375;
  static const double _fallbackHeight = 812;

  static double _sane(double value, double fallback) =>
      (value.isFinite && value > 0) ? value : fallback;

  static double _clamp(double value, double min, double max) =>
      value.clamp(min, max).toDouble();

  static double _readTextScale(TextScaler scaler) {
    final double scaled = scaler.scale(100) / 100;
    return _clamp(_sane(scaled, 1.0), 0.8, 2.0);
  }

  @override
  String toString() =>
      'AppSizes($sizeClass, ${screenWidth.toStringAsFixed(0)}x'
          '${screenHeight.toStringAsFixed(0)}, columns: $gridColumns, '
          'cardWidth: ${cardWidth.toStringAsFixed(1)}, textScale: $textScale)';
}

/// `context.sizes` shortcut.
extension AppSizesContextX on BuildContext {
  AppSizes get sizes => AppSizes.of(this);
}