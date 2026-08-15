library;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:launcher/core/services/storage_service.dart';

import 'app_colors.dart';
import 'app_typography.dart';


final themeModeNotifierProvider = NotifierProvider<ThemeModeNotifier, ThemeMode>(ThemeModeNotifier.new);

class ThemeModeNotifier extends Notifier<ThemeMode> {
  static const String _themeModeKey = 'selected_theme_mode';

  @override
  ThemeMode build() {
    // Load saved theme mode from Hive, defaulting to ThemeMode.dark
    final savedModeStr = StorageService.settingsBox.get(_themeModeKey, defaultValue: 'dark') as String;
    return _parseThemeMode(savedModeStr);
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    state = mode;
    await StorageService.settingsBox.put(_themeModeKey, mode.name);
  }

  ThemeMode _parseThemeMode(String modeStr) {
    switch (modeStr) {
      case 'light':
        return ThemeMode.light;
      case 'dark':
        return ThemeMode.dark;
      case 'system':
      default:
        return ThemeMode.system;
    }
  }
}

class AppTheme {
  AppTheme._();

  // ==========================================
  // MATERIAL 3 COLOR SCHEMES
  // ==========================================

  /// Complete Material 3 ColorScheme for Dark Mode (True Black & White)
  static const ColorScheme darkColorScheme = ColorScheme(
    brightness: Brightness.dark,
    primary: AppColors.primary,
    onPrimary: AppColors.onPrimary,
    primaryContainer: AppColors.primaryContainer,
    onPrimaryContainer: AppColors.onPrimaryContainer,
    secondary: AppColors.secondary,
    onSecondary: AppColors.onSecondary,
    secondaryContainer: AppColors.secondaryContainer,
    onSecondaryContainer: AppColors.onSecondaryContainer,
    tertiary: AppColors.tertiary,
    onTertiary: AppColors.onTertiary,
    tertiaryContainer: AppColors.tertiaryContainer,
    onTertiaryContainer: AppColors.onTertiaryContainer,
    error: AppColors.error,
    onError: AppColors.onError,
    errorContainer: AppColors.errorContainer,
    onErrorContainer: AppColors.onErrorContainer,
    surface: AppColors.black,
    onSurface: AppColors.white,
    onSurfaceVariant: Color(0xFFE0E0E0),
    outline: Color(0xFF757575),
    outlineVariant: Color(0xFF424242),
    shadow: AppColors.black,
    scrim: AppColors.black,
    inverseSurface: AppColors.white,
    onInverseSurface: AppColors.black,
    inversePrimary: AppColors.black,
    surfaceTint: AppColors.white,

    // M3 Surface Containers (Elevation Depth)
    surfaceDim: Color(0xFF0A0A0A),
    surfaceBright: Color(0xFF1C1C1C),
    surfaceContainerLowest: Color(0xFF050505),
    surfaceContainerLow: Color(0xFF0D0D0D),
    surfaceContainer: Color(0xFF121212),
    surfaceContainerHigh: Color(0xFF171717),
    surfaceContainerHighest: Color(0xFF1C1C1C),
  );

  /// Complete Material 3 ColorScheme for Light Mode (True White & Black)
  static const ColorScheme lightColorScheme = ColorScheme(
    brightness: Brightness.light,
    primary: AppColors.black,
    onPrimary: AppColors.white,
    primaryContainer: Color(0xFFE0E0E0),
    onPrimaryContainer: AppColors.black,
    secondary: Color(0xFF424242),
    onSecondary: AppColors.white,
    secondaryContainer: Color(0xFFEEEEEE),
    onSecondaryContainer: AppColors.black,
    tertiary: Color(0xFF616161),
    onTertiary: AppColors.white,
    tertiaryContainer: Color(0xFFF5F5F5),
    onTertiaryContainer: AppColors.black,
    error: Color(0xFFBA1A1A),
    onError: AppColors.white,
    errorContainer: Color(0xFFFFDAD6),
    onErrorContainer: Color(0xFF410002),
    surface: AppColors.white,
    onSurface: AppColors.black,
    onSurfaceVariant: Color(0xFF424242),
    outline: Color(0xFF757575),
    outlineVariant: Color(0xFFBDBDBD),
    shadow: AppColors.black,
    scrim: AppColors.black,
    inverseSurface: AppColors.black,
    onInverseSurface: AppColors.white,
    inversePrimary: AppColors.white,
    surfaceTint: AppColors.black,

    // M3 Surface Containers (Elevation Depth)
    surfaceDim: Color(0xFFD9D9D9),
    surfaceBright: AppColors.white,
    surfaceContainerLowest: AppColors.white,
    surfaceContainerLow: Color(0xFFF8F8F8),
    surfaceContainer: Color(0xFFF2F2F2),
    surfaceContainerHigh: Color(0xFFECECEC),
    surfaceContainerHighest: Color(0xFFE6E6E6),
  );

  // ==========================================
  // THEMEDATA CONFIGURATIONS
  // ==========================================

  /// App-wide Material 3 Dark Theme accepting a dynamic [fontFamily]
  static ThemeData getDarkTheme(String fontFamily) {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      scaffoldBackgroundColor: AppColors.black,
      colorScheme: darkColorScheme,
      textTheme: AppTypography.buildTextTheme(AppColors.white, fontFamily),
      appBarTheme: const AppBarTheme(
        backgroundColor: AppColors.black,
        foregroundColor: AppColors.white,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: true,
        systemOverlayStyle: SystemUiOverlayStyle(
          statusBarColor: AppColors.black,
          statusBarIconBrightness: Brightness.light,
          systemNavigationBarColor: AppColors.black,
          systemNavigationBarIconBrightness: Brightness.light,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.white,
          side: const BorderSide(color: AppColors.white),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16.0),
          ),
          elevation: 0,
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: AppColors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16.0),
          ),
        ),
      ),
      cardTheme: CardThemeData(
        color: const Color(0xFF121212),
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16.0),
          side: const BorderSide(color: Color(0xFF757575)),
        ),
      ),
      dividerTheme: const DividerThemeData(
        color: Color(0xFF424242),
        thickness: 1,
        space: 1,
      ),
      splashFactory: InkSplash.splashFactory,
    );
  }

  /// App-wide Material 3 Light Theme accepting a dynamic [fontFamily]
  static ThemeData getLightTheme(String fontFamily) {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      scaffoldBackgroundColor: AppColors.white,
      colorScheme: lightColorScheme,
      textTheme: AppTypography.buildTextTheme(AppColors.black, fontFamily),
      appBarTheme: const AppBarTheme(
        backgroundColor: AppColors.white,
        foregroundColor: AppColors.black,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: true,
        systemOverlayStyle: SystemUiOverlayStyle(
          statusBarColor: AppColors.white,
          statusBarIconBrightness: Brightness.dark,
          systemNavigationBarColor: AppColors.white,
          systemNavigationBarIconBrightness: Brightness.dark,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.black,
          side: const BorderSide(color: AppColors.black),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16.0),
          ),
          elevation: 0,
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: AppColors.black,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16.0),
          ),
        ),
      ),
      cardTheme: CardThemeData(
        color: const Color(0xFFF2F2F2),
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16.0),
          side: const BorderSide(color: Color(0xFFBDBDBD)),
        ),
      ),
      dividerTheme: const DividerThemeData(
        color: Color(0xFFE0E0E0),
        thickness: 1,
        space: 1,
      ),
      splashFactory: InkSplash.splashFactory,
    );
  }
}