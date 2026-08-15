// lib/core/utils/layout_migration.dart
import 'package:launcher/features/launcher/models/app_layout_settings.dart';
import 'package:launcher/features/launcher/models/app_position.dart';
import 'package:launcher/features/home/models/grid_span.dart';

class LayoutMigration {
  /// Migrate from old grid-based layout to new free-grid layout
  static Map<String, AppLayoutSettings> migrateOldLayout(
      Map<String, Map<String, int>> oldSpans,
      List<String> pinnedApps,
      int columns,
      double cellSize,
      double spacing,
      double padding,
      ) {
    final result = <String, AppLayoutSettings>{};

    for (int i = 0; i < pinnedApps.length; i++) {
      final packageName = pinnedApps[i];
      final col = i % columns;
      final row = i ~/ columns;

      final span = oldSpans[packageName] ?? {'w': 1, 'h': 1};

      // Use AppGridPosition instead of AppPosition
      final gridPosition = AppGridPosition(
        column: col,
        row: row,
      );

      result[packageName] = AppLayoutSettings(
        packageName: packageName,
        gridPosition: gridPosition,  // Use grid position
        span: GridSpan(
          columns: span['w']!,
          rows: span['h']!,
        ),
        iconScale: 1.0,
      );
    }

    return result;
  }

  /// Check if old data exists and needs migration
  static bool needsMigration(Map<String, dynamic>? existingData) {
    if (existingData == null) return false;
    // Check if data exists in old format (using 'spans' key)
    return existingData.containsKey('spans') ||
        existingData.values.any((v) =>
        v is Map && (v).containsKey('w'));
  }

  /// Convert old AppSizeNotifier data to new format
  static Map<String, Map<String, dynamic>> convertOldDataToNew(
      Map<String, Map<String, int>> oldSpans,
      List<String> pinnedApps,
      int columns,
      ) {
    final result = <String, Map<String, dynamic>>{};

    for (int i = 0; i < pinnedApps.length; i++) {
      final packageName = pinnedApps[i];
      final col = i % columns;
      final row = i ~/ columns;
      final span = oldSpans[packageName] ?? {'w': 1, 'h': 1};

      result[packageName] = {
        'gridPosition': {
          'column': col,
          'row': row,
        },
        'span': {
          'columns': span['w']!,
          'rows': span['h']!,
        },
        'iconScale': 1.0,
      };
    }

    return result;
  }
}