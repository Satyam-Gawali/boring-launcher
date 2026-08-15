/// Handy Dart extension methods used across the app.
library;

import 'package:flutter/material.dart';

/// Convenience getters on [BuildContext].
extension BuildContextX on BuildContext {
  /// Shortcut for `Theme.of(this)`.
  ThemeData get theme => Theme.of(this);

  /// Shortcut for `Theme.of(this).textTheme`.
  TextTheme get textTheme => Theme.of(this).textTheme;

  /// Shortcut for `Theme.of(this).colorScheme`.
  ColorScheme get colorScheme => Theme.of(this).colorScheme;

  /// Shortcut for `MediaQuery.sizeOf(this)`.
  Size get screenSize => MediaQuery.sizeOf(this);
}
