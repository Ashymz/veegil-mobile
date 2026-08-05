import 'package:flutter/material.dart';

import 'app_palette.dart';

/// Design tokens used across the app.
///
/// Prefer [AppPalette.of] / `context.palette` in new code. Static getters stay
/// for existing call sites and are kept in sync by [AppThemeBinding] whenever
/// the active [ThemeMode] changes.
abstract final class AppColors {
  static AppPalette _palette = AppPalette.dark;

  static Brightness get brightness => _palette.brightness;
  static bool get isDark => _palette.isDark;

  static void bind(AppPalette palette) {
    _palette = palette;
  }

  static void setBrightness(Brightness value) {
    _palette = AppPalette.forBrightness(value);
  }

  static AppPalette get palette => _palette;

  // Brand / semantic (shared)
  static const Color accent = AppPalette.accent;
  static const Color accentLight = AppPalette.accentLight;
  static const Color chartBlueOpaque = AppPalette.chartBlueOpaque;
  static const Color chartBlueTransparent = Color(0x000047B3);
  static const Color red = AppPalette.red;
  static const Color green = AppPalette.green;
  static const Color mastercardRed = AppPalette.mastercardRed;
  static const Color mastercardOrange = AppPalette.mastercardOrange;
  static const Color logoutSurface = AppPalette.logoutSurface;
  static const Color logoutForeground = AppPalette.logoutForeground;
  static const LinearGradient chartAreaGradient = AppPalette.chartAreaGradient;

  static Color get background => _palette.background;
  static Color get card => _palette.card;
  static Color get surface => _palette.surface;
  static Color get border => _palette.border;
  static Color get textPrimary => _palette.textPrimary;
  static Color get textSecondary => _palette.textSecondary;
  static Color get textMuted => _palette.textMuted;
  static Color get overlayScrim => _palette.overlayScrim;
  static Color get chipFill => _palette.chipFill;
  static Color get chipText => _palette.chipText;
  static Color get badgeFill => _palette.badgeFill;
  static Color get quickActionFill => _palette.quickActionFill;
  static LinearGradient get paymentCardGradient => _palette.paymentCardGradient;
}

/// Forces [AppColors] (and the widget subtree) to match the active theme.
class AppThemeBinding extends StatelessWidget {
  const AppThemeBinding({
    super.key,
    required this.brightness,
    required this.child,
  });

  final Brightness brightness;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.forBrightness(brightness);
    AppColors.bind(palette);
    return KeyedSubtree(
      key: ValueKey<Brightness>(brightness),
      child: child,
    );
  }
}
