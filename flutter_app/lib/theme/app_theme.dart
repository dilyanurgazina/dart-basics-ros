// Фирменная тема приложения: Material 3, глубокий бирюзовый цвет
// с фиолетовым акцентом, градиенты, скруглённые карточки.

import 'package:flutter/material.dart';

class AppColors {
  static const teal = Color(0xFF00695C);
  static const tealLight = Color(0xFF26A69A);
  static const violet = Color(0xFF6A1B9A);
  static const violetLight = Color(0xFFAB47BC);
  static const amber = Color(0xFFFF8F00);
  static const red = Color(0xFFC62828);
  static const green = Color(0xFF2E7D32);

  /// Главный градиент шапок и акцентных карточек.
  static const headerGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [teal, Color(0xFF00897B), violet],
  );

  /// Цвет уровня успеваемости по среднему баллу.
  static Color levelColor(double average) {
    if (average >= 90) return green;
    if (average >= 75) return tealLight;
    if (average >= 60) return amber;
    return red;
  }
}

ThemeData buildLightTheme() {
  final scheme = ColorScheme.fromSeed(
    seedColor: AppColors.teal,
    secondary: AppColors.violet,
    brightness: Brightness.light,
  );
  return _base(scheme);
}

ThemeData buildDarkTheme() {
  final scheme = ColorScheme.fromSeed(
    seedColor: AppColors.tealLight,
    secondary: AppColors.violetLight,
    brightness: Brightness.dark,
  );
  return _base(scheme);
}

ThemeData _base(ColorScheme scheme) {
  return ThemeData(
    useMaterial3: true,
    fontFamily: 'Roboto',
    colorScheme: scheme,
    scaffoldBackgroundColor: scheme.surface,
    appBarTheme: AppBarTheme(
      backgroundColor: scheme.surface,
      foregroundColor: scheme.onSurface,
      elevation: 0,
      centerTitle: false,
      titleTextStyle: TextStyle(
        color: scheme.onSurface,
        fontSize: 20, fontFamily: 'Roboto',
        fontWeight: FontWeight.w700,
      ),
    ),
    cardTheme: CardThemeData(
      elevation: 2,
      shadowColor: scheme.shadow.withValues(alpha: 0.15),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      margin: EdgeInsets.zero,
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: const Size.fromHeight(52),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600, fontFamily: 'Roboto'),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: scheme.surfaceContainerHighest.withValues(alpha: 0.5),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide.none,
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide(color: scheme.outlineVariant),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide(color: scheme.primary, width: 2),
      ),
    ),
    chipTheme: ChipThemeData(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    ),
    navigationBarTheme: NavigationBarThemeData(
      elevation: 4,
      indicatorColor: scheme.primaryContainer,
      labelTextStyle: WidgetStateProperty.all(
        const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, fontFamily: 'Roboto'),
      ),
    ),
    sliderTheme: SliderThemeData(
      activeTrackColor: scheme.primary,
      thumbColor: scheme.secondary,
      overlayColor: scheme.secondary.withValues(alpha: 0.15),
      valueIndicatorColor: scheme.secondary,
    ),
  );
}
