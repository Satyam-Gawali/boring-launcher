/// Application-wide constants.
///
/// Centralizes magic values to avoid scattering literals across the codebase.
library;

/// General application constants.
class AppConstants {
  AppConstants._();

  /// Display name shown in UI chrome.
  static const String appName = 'Boring Launcher';

  /// Hive box name for persisted app settings.
  static const String settingsBox = 'app_settings';

  /// Default border radius used throughout the app.
  static const double borderRadius = 12.0;
}
