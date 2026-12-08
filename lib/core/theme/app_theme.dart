import 'package:flutter/material.dart';

import 'cp_colors.dart';
import 'cp_tokens.dart';

/// The Material theme of visual language v4 (D-168): flat surfaces,
/// hairlines, Inter, the brand blue for text and the deeper brand fill for
/// primary buttons.
ThemeData appTheme(Brightness brightness) {
  final cp = brightness == Brightness.dark ? CpColors.dark : CpColors.light;
  final scheme =
      ColorScheme.fromSeed(
        seedColor: cp.primary,
        brightness: brightness,
      ).copyWith(
        primary: cp.primary,
        onPrimary: cp.onPrimary,
        surface: cp.bg,
        onSurface: cp.text,
        onSurfaceVariant: cp.muted,
        surfaceContainerLowest: cp.bg,
        surfaceContainerLow: cp.alt,
        surfaceContainer: cp.surface,
        surfaceContainerHigh: cp.surface,
        surfaceContainerHighest: cp.raised,
        error: cp.negative,
        outline: cp.borderStrong,
        outlineVariant: cp.border,
      );
  final base = ThemeData(brightness: brightness, colorScheme: scheme);
  final border = OutlineInputBorder(
    borderRadius: BorderRadius.circular(CpRadius.input),
    borderSide: BorderSide(color: cp.borderStrong),
  );
  final buttonShape = RoundedRectangleBorder(
    borderRadius: BorderRadius.circular(CpRadius.button),
  );
  const buttonText = TextStyle(
    fontFamily: CpText.family,
    fontSize: 15,
    fontWeight: FontWeight.w600,
  );
  return ThemeData(
    brightness: brightness,
    colorScheme: scheme,
    fontFamily: CpText.family,
    textTheme: CpText.textTheme(base.textTheme, cp.text),
    scaffoldBackgroundColor: cp.bg,
    canvasColor: cp.bg,
    extensions: [cp],
    appBarTheme: AppBarTheme(
      backgroundColor: cp.bg,
      foregroundColor: cp.text,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: false,
      surfaceTintColor: Colors.transparent,
    ),
    cardTheme: CardThemeData(
      color: cp.surface,
      elevation: 0,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(CpRadius.group),
        side: BorderSide(color: cp.border),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: cp.surface,
      border: border,
      enabledBorder: border,
      focusedBorder: border.copyWith(
        borderSide: BorderSide(color: cp.primary, width: 1.5),
      ),
      errorBorder: border.copyWith(borderSide: BorderSide(color: cp.negative)),
      focusedErrorBorder: border.copyWith(
        borderSide: BorderSide(color: cp.negative, width: 1.5),
      ),
      errorMaxLines: 3,
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: cp.brandFill,
        foregroundColor: cp.onBrandFill,
        minimumSize: const Size(64, 48),
        shape: buttonShape,
        textStyle: buttonText,
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: cp.text,
        minimumSize: const Size(64, 48),
        side: BorderSide(color: cp.borderStrong),
        shape: buttonShape,
        textStyle: buttonText,
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: cp.primary,
        minimumSize: const Size(48, 48),
        shape: buttonShape,
      ),
    ),
    chipTheme: ChipThemeData(
      backgroundColor: cp.surface,
      side: BorderSide(color: cp.border),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(CpRadius.chip),
      ),
    ),
    segmentedButtonTheme: SegmentedButtonThemeData(
      style: SegmentedButton.styleFrom(
        side: BorderSide(color: cp.borderStrong),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(CpRadius.chip),
        ),
      ),
    ),
    tabBarTheme: TabBarThemeData(
      labelColor: cp.text,
      unselectedLabelColor: cp.muted,
      indicatorColor: cp.primary,
      indicatorSize: TabBarIndicatorSize.label,
      dividerColor: cp.border,
    ),
    // v4 (D-168): a flat bar under a hairline; the selected icon takes the
    // brand blue and its label the text colour, no pill behind the icon.
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: cp.bg,
      surfaceTintColor: Colors.transparent,
      indicatorColor: Colors.transparent,
      height: 68,
      iconTheme: WidgetStateProperty.resolveWith(
        (states) => IconThemeData(
          size: 24,
          color: states.contains(WidgetState.selected) ? cp.primary : cp.faint,
        ),
      ),
      labelTextStyle: WidgetStateProperty.resolveWith(
        (states) => TextStyle(
          fontFamily: CpText.family,
          fontSize: 11,
          fontWeight: FontWeight.w500,
          color: states.contains(WidgetState.selected) ? cp.text : cp.faint,
        ),
      ),
    ),
    bottomSheetTheme: BottomSheetThemeData(
      backgroundColor: cp.bg,
      surfaceTintColor: Colors.transparent,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(CpRadius.card),
        ),
      ),
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: cp.bg,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(CpRadius.card),
      ),
    ),
    dividerTheme: DividerThemeData(color: cp.border, space: 1),
  );
}
