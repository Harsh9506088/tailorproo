import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'AppFonts.dart';
import 'tokens.dart';

/// The app's one ThemeData: Material 3 components, themed from the tokens,
/// so screens rarely need to style a button, field or sheet themselves.
abstract final class TpTheme {
  static ThemeData light() {
    final scheme = ColorScheme.fromSeed(
      seedColor: TpColors.brand,
      brightness: Brightness.light,
    ).copyWith(
      primary: TpColors.brand,
      onPrimary: TpColors.onBrand,
      primaryContainer: TpColors.brandTint,
      onPrimaryContainer: TpColors.brandDeep,
      secondary: TpColors.brass,
      onSecondary: TpColors.onBrand,
      surface: TpColors.paper,
      onSurface: TpColors.ink,
      onSurfaceVariant: TpColors.inkMuted,
      surfaceContainerLowest: TpColors.surface,
      surfaceContainerLow: TpColors.surface,
      surfaceContainer: TpColors.surface,
      surfaceContainerHigh: TpColors.sunk,
      surfaceContainerHighest: TpColors.sunk,
      outline: TpColors.lineStrong,
      outlineVariant: TpColors.line,
      error: TpColors.late,
    );

    final buttonText = AppFonts.style(fontSize: 17, fontWeight: FontWeight.w700);
    const buttonShape = RoundedRectangleBorder(borderRadius: TpRadius.controlR);

    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      fontFamily: AppFonts.family,
      scaffoldBackgroundColor: TpColors.paper,
      textTheme: AppFonts.textTheme().apply(bodyColor: TpColors.ink, displayColor: TpColors.ink),
      splashFactory: InkSparkle.splashFactory,
      dividerTheme: const DividerThemeData(color: TpColors.line, thickness: 1, space: 1),
      appBarTheme: AppBarTheme(
        backgroundColor: TpColors.paper,
        foregroundColor: TpColors.ink,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        systemOverlayStyle: SystemUiOverlayStyle.dark,
        titleTextStyle: TpText.heading(),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: TpColors.brand,
          foregroundColor: TpColors.onBrand,
          disabledBackgroundColor: TpColors.sunk,
          disabledForegroundColor: TpColors.inkFaint,
          minimumSize: const Size(64, 56),
          padding: const EdgeInsets.symmetric(horizontal: 20),
          shape: buttonShape,
          textStyle: buttonText,
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: TpColors.brand,
          foregroundColor: TpColors.onBrand,
          elevation: 0,
          minimumSize: const Size(64, 56),
          shape: buttonShape,
          textStyle: buttonText,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: TpColors.ink,
          side: const BorderSide(color: TpColors.lineStrong),
          minimumSize: const Size(64, 56),
          padding: const EdgeInsets.symmetric(horizontal: 20),
          shape: buttonShape,
          textStyle: buttonText,
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: TpColors.brand,
          minimumSize: const Size(48, 48),
          textStyle: AppFonts.style(fontSize: 16, fontWeight: FontWeight.w700),
        ),
      ),
      iconButtonTheme: IconButtonThemeData(
        style: IconButton.styleFrom(foregroundColor: TpColors.ink, minimumSize: const Size(48, 48)),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: TpColors.brand,
        foregroundColor: TpColors.onBrand,
        elevation: 2,
        highlightElevation: 4,
        shape: const RoundedRectangleBorder(borderRadius: BorderRadius.all(Radius.circular(16))),
        extendedTextStyle: buttonText,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: TpColors.surface,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        hintStyle: TpText.body(color: TpColors.inkFaint),
        labelStyle: TpText.label(),
        floatingLabelStyle: TpText.label(color: TpColors.brand),
        border: const OutlineInputBorder(borderRadius: TpRadius.controlR, borderSide: BorderSide(color: TpColors.line)),
        enabledBorder: const OutlineInputBorder(borderRadius: TpRadius.controlR, borderSide: BorderSide(color: TpColors.line)),
        focusedBorder: const OutlineInputBorder(borderRadius: TpRadius.controlR, borderSide: BorderSide(color: TpColors.brand, width: 1.5)),
        errorBorder: const OutlineInputBorder(borderRadius: TpRadius.controlR, borderSide: BorderSide(color: TpColors.late)),
        focusedErrorBorder: const OutlineInputBorder(borderRadius: TpRadius.controlR, borderSide: BorderSide(color: TpColors.late, width: 1.5)),
        errorStyle: TpText.caption(color: TpColors.late),
        prefixIconColor: TpColors.inkMuted,
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: TpColors.surface,
        surfaceTintColor: Colors.transparent,
        indicatorColor: TpColors.brandTint,
        height: 72,
        elevation: 0,
        iconTheme: WidgetStateProperty.resolveWith(
          (s) => IconThemeData(size: 26, color: s.contains(WidgetState.selected) ? TpColors.brandDeep : TpColors.inkMuted),
        ),
        labelTextStyle: WidgetStateProperty.resolveWith(
          (s) => AppFonts.style(
            fontSize: 14,
            fontWeight: s.contains(WidgetState.selected) ? FontWeight.w700 : FontWeight.w500,
            color: s.contains(WidgetState.selected) ? TpColors.brandDeep : TpColors.inkMuted,
          ),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: TpColors.ink,
        contentTextStyle: AppFonts.style(fontSize: 16, color: TpColors.surface),
        actionTextColor: TpColors.brassBright,
        behavior: SnackBarBehavior.floating,
        shape: const RoundedRectangleBorder(borderRadius: TpRadius.controlR),
      ),
      bottomSheetTheme: const BottomSheetThemeData(
        backgroundColor: TpColors.surface,
        surfaceTintColor: Colors.transparent,
        showDragHandle: true,
        dragHandleColor: TpColors.lineStrong,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(TpRadius.sheet))),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: TpColors.surface,
        surfaceTintColor: Colors.transparent,
        shape: const RoundedRectangleBorder(borderRadius: BorderRadius.all(Radius.circular(TpRadius.sheet))),
        titleTextStyle: TpText.heading(),
        contentTextStyle: TpText.body(color: TpColors.inkMuted),
      ),
      progressIndicatorTheme: const ProgressIndicatorThemeData(color: TpColors.brand, linearTrackColor: TpColors.sunk),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith((s) => s.contains(WidgetState.selected) ? TpColors.onBrand : TpColors.inkFaint),
        trackColor: WidgetStateProperty.resolveWith((s) => s.contains(WidgetState.selected) ? TpColors.brand : TpColors.sunk),
        trackOutlineColor: WidgetStateProperty.all(Colors.transparent),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: TpColors.surface,
        selectedColor: TpColors.brand,
        side: const BorderSide(color: TpColors.line),
        labelStyle: TpText.label(color: TpColors.ink),
        secondaryLabelStyle: TpText.label(color: TpColors.onBrand),
        shape: const RoundedRectangleBorder(borderRadius: TpRadius.controlR),
        showCheckmark: false,
      ),
      listTileTheme: ListTileThemeData(
        titleTextStyle: TpText.bodyStrong(),
        subtitleTextStyle: TpText.caption(),
        iconColor: TpColors.inkMuted,
        minVerticalPadding: 12,
      ),
      datePickerTheme: DatePickerThemeData(
        backgroundColor: TpColors.surface,
        surfaceTintColor: Colors.transparent,
        headerBackgroundColor: TpColors.brandDeep,
        headerForegroundColor: TpColors.onBrand,
      ),
    );
  }
}
