library;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:launcher/core/services/storage_service.dart';

// ==========================================
// RIVERPOD STATE PROVIDER FOR FONT FAMILY
// ==========================================

final fontNotifierProvider = NotifierProvider<FontNotifier, String>(FontNotifier.new);

class FontNotifier extends Notifier<String> {
  @override
  String build() {
    return StorageService.getSavedFontFamily();
  }

  Future<void> setFont(String fontFamily) async {
    state = fontFamily;
    await StorageService.saveFontFamily(fontFamily);
  }
}

// ==========================================
// APP TYPOGRAPHY CONFIGURATION
// ==========================================

class AppTypography {
  AppTypography._();

  static const List<String> availableFonts = [
    'Playfair Display',
    'BitcountPropSingle',
    'BlackOpsOne',
    'IBM Plex Mono',
    'Inconsolata',
    'Righteous',
  ];

  static TextTheme buildTextTheme(Color textColor, String fontFamily) {
    return TextTheme(
      // Display Styles (Large hero headers)
      displayLarge: TextStyle(
        color: textColor,
        fontSize: 57,
        fontWeight: FontWeight.w300,
        letterSpacing: -0.25,
        fontFamily: fontFamily,
      ),
      displayMedium: TextStyle(
        color: textColor,
        fontSize: 45,
        fontWeight: FontWeight.w300,
        letterSpacing: 0,
        fontFamily: fontFamily,
      ),
      displaySmall: TextStyle(
        color: textColor,
        fontSize: 36,
        fontWeight: FontWeight.w300,
        letterSpacing: 0,
        fontFamily: fontFamily,
      ),

      // Headline Styles
      headlineLarge: TextStyle(
        color: textColor,
        fontSize: 32,
        fontWeight: FontWeight.w400,
        letterSpacing: 0,
        fontFamily: fontFamily,
      ),
      headlineMedium: TextStyle(
        color: textColor,
        fontSize: 28,
        fontWeight: FontWeight.w400,
        letterSpacing: 0,
        fontFamily: fontFamily,
      ),
      headlineSmall: TextStyle(
        color: textColor,
        fontSize: 24,
        fontWeight: FontWeight.w400,
        letterSpacing: 0,
        fontFamily: fontFamily,
      ),

      // Title Styles
      titleLarge: TextStyle(
        color: textColor,
        fontSize: 22,
        fontWeight: FontWeight.w500,
        letterSpacing: 0,
        fontFamily: fontFamily,
      ),
      titleMedium: TextStyle(
        color: textColor,
        fontSize: 16,
        fontWeight: FontWeight.w500,
        letterSpacing: 0.15,
        fontFamily: fontFamily,
      ),
      titleSmall: TextStyle(
        color: textColor,
        fontSize: 14,
        fontWeight: FontWeight.w500,
        letterSpacing: 0.1,
        fontFamily: fontFamily,
      ),

      // Body Styles (Main content and paragraphs)
      bodyLarge: TextStyle(
        color: textColor,
        fontSize: 16,
        fontWeight: FontWeight.w400,
        letterSpacing: 0.5,
        fontFamily: fontFamily,
      ),
      bodyMedium: TextStyle(
        color: textColor,
        fontSize: 14,
        fontWeight: FontWeight.w400,
        letterSpacing: 0.25,
        fontFamily: fontFamily,
      ),
      bodySmall: TextStyle(
        color: textColor,
        fontSize: 12,
        fontWeight: FontWeight.w400,
        letterSpacing: 0.4,
        fontFamily: fontFamily,
      ),

      // Label Styles (Buttons, captions, overlines)
      labelLarge: TextStyle(
        color: textColor,
        fontSize: 14,
        fontWeight: FontWeight.w500,
        letterSpacing: 0.1,
        fontFamily: fontFamily,
      ),
      labelMedium: TextStyle(
        color: textColor,
        fontSize: 12,
        fontWeight: FontWeight.w500,
        letterSpacing: 0.5,
        fontFamily: fontFamily,
      ),
      labelSmall: TextStyle(
        color: textColor,
        fontSize: 11,
        fontWeight: FontWeight.w500,
        letterSpacing: 0.5,
        fontFamily: fontFamily,
      ),
    );
  }
}