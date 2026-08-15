/// Data model for an installed application.
///
/// Wraps the raw data from the [installed_apps] plugin into an
/// immutable, domain-specific object used throughout the app.
library;

import 'dart:typed_data';

/// Represents a single launchable application on the device.
class AppModel {
  /// Creates an [AppModel].
  const AppModel({
    required this.name,
    required this.packageName,
    this.icon,
    this.isSystemApp = false,
    this.version,
    this.size,
  });

  /// Human-readable display name.
  final String name;

  /// Android package identifier (e.g. `com.example.app`).
  final String packageName;

  /// Raw PNG icon bytes, if available.
  final Uint8List? icon;

  /// Whether this app is a pre-installed system app.
  final bool isSystemApp;

  /// App version name (e.g. "1.2.3")
  final String? version;

  /// App size in bytes
  final int? size;

  /// Getter for lowercase name used in fast search filtering.
  String get searchableName => name.toLowerCase();

  /// Get formatted size string (e.g. "12.5 MB")
  String get formattedSize {
    if (size == null || size == 0) return 'N/A';

    const units = ['B', 'KB', 'MB', 'GB'];
    var bytes = size!.toDouble();
    var unitIndex = 0;

    while (bytes >= 1024 && unitIndex < units.length - 1) {
      bytes /= 1024;
      unitIndex++;
    }

    return '${bytes.toStringAsFixed(1)} ${units[unitIndex]}';
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
          other is AppModel &&
              runtimeType == other.runtimeType &&
              packageName == other.packageName;

  @override
  int get hashCode => packageName.hashCode;

  @override
  String toString() => 'AppModel(name: $name, pkg: $packageName)';
}