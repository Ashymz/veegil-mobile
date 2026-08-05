import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../theme/app_colors.dart';
import '../theme/app_palette.dart';

/// Persists and exposes [ThemeMode] for the whole app.
class ThemeProvider extends ChangeNotifier {
  ThemeProvider() {
    _restore();
  }

  static const _kThemeMode = 'app_theme_mode';

  ThemeMode _themeMode = ThemeMode.dark;
  bool _ready = false;

  ThemeMode get themeMode => _themeMode;
  bool get isReady => _ready;

  /// Brightness currently applied for [themeMode] + platform.
  Brightness get resolvedBrightness {
    final platform = PlatformDispatcher.instance.platformBrightness;
    return switch (_themeMode) {
      ThemeMode.light => Brightness.light,
      ThemeMode.dark => Brightness.dark,
      ThemeMode.system => platform,
    };
  }

  AppPalette get resolvedPalette => AppPalette.forBrightness(resolvedBrightness);

  String get label => switch (_themeMode) {
        ThemeMode.light => 'Light',
        ThemeMode.dark => 'Dark',
        ThemeMode.system => 'System',
      };

  Future<void> _restore() async {
    try {
      final p = await SharedPreferences.getInstance();
      final raw = p.getString(_kThemeMode);
      _themeMode = _decode(raw);
    } catch (_) {
      _themeMode = ThemeMode.dark;
    } finally {
      _ready = true;
      AppColors.bind(resolvedPalette);
      notifyListeners();
    }
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    if (_themeMode == mode) return;
    _themeMode = mode;
    AppColors.bind(resolvedPalette);
    notifyListeners();
    final p = await SharedPreferences.getInstance();
    await p.setString(_kThemeMode, _encode(mode));
  }

  /// Prefer [resolvedBrightness] — keeps [AppColors] aligned with [themeMode].
  void applyResolvedPalette() {
    AppColors.bind(resolvedPalette);
  }

  /// Defaults to dark when nothing has been saved yet.
  static ThemeMode _decode(String? raw) {
    switch (raw) {
      case 'light':
        return ThemeMode.light;
      case 'system':
        return ThemeMode.system;
      case 'dark':
      default:
        return ThemeMode.dark;
    }
  }

  static String _encode(ThemeMode mode) => switch (mode) {
        ThemeMode.light => 'light',
        ThemeMode.dark => 'dark',
        ThemeMode.system => 'system',
      };
}
