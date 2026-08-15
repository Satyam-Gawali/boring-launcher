import 'package:flutter/material.dart';

/// Centralized app colors strictly defined for a pure Black & White M3 theme.
class AppColors {
  AppColors._();

  // Foundation
  static const Color black = Color(0xFF000000);
  static const Color white = Color(0xFFFFFFFF);

  // Tonal Mapping (Using white/black for pure monochrome)
  static const Color primary = white;
  static const Color onPrimary = black;
  static const Color primaryContainer = Color(0xFF212121); // Slightly elevated
  static const Color onPrimaryContainer = white;

  static const Color secondary = Color(0xFFB3B3B3);
  static const Color onSecondary = black;
  static const Color secondaryContainer = Color(0xFF1F1F1F);
  static const Color onSecondaryContainer = white;

  static const Color tertiary = Color(0xFF757575);
  static const Color onTertiary = black;
  static const Color tertiaryContainer = Color(0xFF121212);
  static const Color onTertiaryContainer = white;

  // Error
  static const Color error = Color(0xFFFFB4AB);
  static const Color onError = Color(0xFF690005);
  static const Color errorContainer = Color(0xFF93000A);
  static const Color onErrorContainer = Color(0xFFFFDAD6);
}