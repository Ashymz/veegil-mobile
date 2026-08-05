import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'app_colors.dart';
import 'app_palette.dart';
import 'app_typography.dart';

ThemeData buildDarkTheme() => _buildTheme(AppPalette.dark);

ThemeData buildLightTheme() => _buildTheme(AppPalette.light);

/// Backwards-compatible alias — defaults to the dark product theme.
ThemeData buildAppTheme() => buildDarkTheme();

ThemeData _buildTheme(AppPalette palette) {
  final isDark = palette.isDark;
  final textTheme = buildAppTextThemeFor(palette);

  return ThemeData(
    useMaterial3: true,
    brightness: palette.brightness,
    scaffoldBackgroundColor: palette.background,
    extensions: <ThemeExtension<dynamic>>[palette],
    colorScheme: ColorScheme(
      brightness: palette.brightness,
      primary: AppPalette.accent,
      onPrimary: Colors.white,
      secondary: AppPalette.accentLight,
      onSecondary: Colors.white,
      error: AppPalette.red,
      onError: Colors.white,
      surface: palette.card,
      onSurface: palette.textPrimary,
    ),
    textTheme: textTheme.apply(
      bodyColor: palette.textPrimary,
      displayColor: palette.textPrimary,
    ),
    appBarTheme: AppBarTheme(
      elevation: 0,
      centerTitle: true,
      backgroundColor: palette.background,
      foregroundColor: palette.textPrimary,
      titleTextStyle: textTheme.titleLarge?.copyWith(color: palette.textPrimary),
      iconTheme: IconThemeData(color: palette.textPrimary),
      systemOverlayStyle: isDark ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark,
    ),
    dividerTheme: DividerThemeData(
      color: palette.border,
      thickness: 0.5,
      space: 1,
    ),
    cardColor: palette.card,
    canvasColor: palette.background,
    dialogTheme: DialogThemeData(
      backgroundColor: palette.card,
      surfaceTintColor: Colors.transparent,
    ),
    bottomSheetTheme: BottomSheetThemeData(
      backgroundColor: palette.background,
      surfaceTintColor: Colors.transparent,
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: palette.surface,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: palette.border),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: palette.border),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: AppPalette.accent, width: 1.5),
      ),
      hintStyle: textTheme.bodyLarge?.copyWith(color: palette.textMuted),
      labelStyle: textTheme.bodyLarge?.copyWith(color: palette.textSecondary),
    ),
    switchTheme: SwitchThemeData(
      thumbColor: WidgetStateProperty.resolveWith((s) {
        if (s.contains(WidgetState.selected)) return Colors.white;
        return palette.textMuted;
      }),
      trackColor: WidgetStateProperty.resolveWith((s) {
        if (s.contains(WidgetState.selected)) return AppPalette.accent;
        return palette.border;
      }),
    ),
    segmentedButtonTheme: SegmentedButtonThemeData(
      style: ButtonStyle(
        foregroundColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) return Colors.white;
          return palette.textSecondary;
        }),
        backgroundColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) return AppPalette.accent;
          return palette.background;
        }),
        side: WidgetStatePropertyAll(BorderSide(color: palette.border)),
      ),
    ),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: palette.card,
      contentTextStyle: textTheme.bodyLarge?.copyWith(color: palette.textPrimary),
    ),
    progressIndicatorTheme: const ProgressIndicatorThemeData(
      color: AppPalette.accent,
    ),
    iconTheme: IconThemeData(color: palette.textPrimary),
    listTileTheme: ListTileThemeData(
      iconColor: AppPalette.accent,
      textColor: palette.textPrimary,
    ),
  );
}
