/// Monochrome color palette for the AMOLED-optimized theme.
library;

import 'dart:ui';

/// Pure black-and-white palette — no accent colors.
class AppColors {
  AppColors._();

  /// Pure black background – AMOLED friendly.
  static const Color background = Color(0xFF000000);

  /// Surface color (same as background for true black).
  static const Color surface = Color(0xFF000000);

  /// Primary color used for text, icons, and active elements.
  static const Color primary = Color(0xFFFFFFFF);

  /// Default text color.
  static const Color text = Color(0xFFFFFFFF);

  /// Subtle outline for cards and input fields.
  static const Color outline = Color(0xFF2A2A2A);

  /// Divider / separator color.
  static const Color divider = Color(0xFF1A1A1A);
}
