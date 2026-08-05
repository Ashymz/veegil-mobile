import 'package:flutter/material.dart';

/// Immutable color tokens for one brightness. Registered on [ThemeData] via
/// [ThemeExtension] so widgets always read the *active* theme — never a stale
/// global flag.
@immutable
class AppPalette extends ThemeExtension<AppPalette> {
  const AppPalette({
    required this.brightness,
    required this.background,
    required this.card,
    required this.surface,
    required this.border,
    required this.textPrimary,
    required this.textSecondary,
    required this.textMuted,
    required this.overlayScrim,
    required this.chipFill,
    required this.chipText,
    required this.chipSelectedBorder,
    required this.badgeFill,
    required this.quickActionFill,
    required this.paymentCardGradient,
  });

  final Brightness brightness;
  final Color background;
  final Color card;
  final Color surface;
  final Color border;
  final Color textPrimary;
  final Color textSecondary;
  final Color textMuted;
  final Color overlayScrim;
  final Color chipFill;
  final Color chipText;
  final Color chipSelectedBorder;
  final Color badgeFill;
  final Color quickActionFill;
  final LinearGradient paymentCardGradient;

  bool get isDark => brightness == Brightness.dark;

  static const accent = Color(0xFF0065FF);
  static const accentLight = Color(0xFF5B9BFF);
  static const chartBlueOpaque = Color(0xFF2B7FFF);
  static const red = Color(0xFFEF4444);
  static const green = Color(0xFF22C55E);
  static const mastercardRed = Color(0xFFEB001B);
  static const mastercardOrange = Color(0xFFFF5F00);
  static const logoutSurface = Color(0xFFFFDADA);
  static const logoutForeground = Color(0xFF7F1D1D);

  static const chartAreaGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [Color(0xFF2B7FFF), Color(0x000047B3)],
  );

  static const dark = AppPalette(
    brightness: Brightness.dark,
    background: Color(0xFF1C1C1D),
    card: Color(0xFF232325),
    surface: Color(0xFF232325),
    border: Color(0xFF272729),
    textPrimary: Color(0xFFFFFFFF),
    textSecondary: Color(0xFF94A3B8),
    textMuted: Color(0xFF475569),
    overlayScrim: Color(0x80000000),
    chipFill: Color(0xFF232325),
    chipText: Color(0xFFFFFFFF),
    chipSelectedBorder: accent,
    badgeFill: Color(0xFF2A2A2C),
    quickActionFill: Color(0xFF272729),
    paymentCardGradient: LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [Color(0xFF0F3460), Color(0xFF16213E)],
    ),
  );

  static const light = AppPalette(
    brightness: Brightness.light,
    background: Color(0xFFF3F4F6),
    card: Color(0xFFFFFFFF),
    surface: Color(0xFFFFFFFF),
    border: Color(0xFFE5E7EB),
    textPrimary: Color(0xFF111827),
    textSecondary: Color(0xFF6B7280),
    textMuted: Color(0xFF9CA3AF),
    overlayScrim: Color(0x66000000),
    chipFill: Color(0xFFE8EAED),
    chipText: Color(0xFF111827),
    chipSelectedBorder: accent,
    badgeFill: Color(0xFFE5E7EB),
    quickActionFill: Color(0xFF1F2937),
    paymentCardGradient: LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [Color(0xFF1D4ED8), Color(0xFF1E3A8A)],
    ),
  );

  static AppPalette of(BuildContext context) {
    final ext = Theme.of(context).extension<AppPalette>();
    if (ext != null) return ext;
    return Theme.of(context).brightness == Brightness.dark ? dark : light;
  }

  static AppPalette forBrightness(Brightness brightness) =>
      brightness == Brightness.dark ? dark : light;

  @override
  AppPalette copyWith({
    Brightness? brightness,
    Color? background,
    Color? card,
    Color? surface,
    Color? border,
    Color? textPrimary,
    Color? textSecondary,
    Color? textMuted,
    Color? overlayScrim,
    Color? chipFill,
    Color? chipText,
    Color? chipSelectedBorder,
    Color? badgeFill,
    Color? quickActionFill,
    LinearGradient? paymentCardGradient,
  }) {
    return AppPalette(
      brightness: brightness ?? this.brightness,
      background: background ?? this.background,
      card: card ?? this.card,
      surface: surface ?? this.surface,
      border: border ?? this.border,
      textPrimary: textPrimary ?? this.textPrimary,
      textSecondary: textSecondary ?? this.textSecondary,
      textMuted: textMuted ?? this.textMuted,
      overlayScrim: overlayScrim ?? this.overlayScrim,
      chipFill: chipFill ?? this.chipFill,
      chipText: chipText ?? this.chipText,
      chipSelectedBorder: chipSelectedBorder ?? this.chipSelectedBorder,
      badgeFill: badgeFill ?? this.badgeFill,
      quickActionFill: quickActionFill ?? this.quickActionFill,
      paymentCardGradient: paymentCardGradient ?? this.paymentCardGradient,
    );
  }

  @override
  AppPalette lerp(ThemeExtension<AppPalette>? other, double t) {
    if (other is! AppPalette) return this;
    if (t < 0.5) return this;
    return other;
  }
}

extension AppPaletteContext on BuildContext {
  AppPalette get palette => AppPalette.of(this);
}
