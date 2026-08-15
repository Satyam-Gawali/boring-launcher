// lib/core/utils/collision_engine.dart
import 'package:launcher/features/launcher/models/app_layout_settings.dart';
import 'package:launcher/features/launcher/models/app_position.dart';

class CollisionEngine {
  /// Check if two grid rectangles overlap
  static bool gridRectsOverlap(
      int col1, int row1, int cols1, int rows1,
      int col2, int row2, int cols2, int rows2,
      ) {
    return col1 < col2 + cols2 &&
        col1 + cols1 > col2 &&
        row1 < row2 + rows2 &&
        row1 + rows1 > row2;
  }

  /// Check if a layout collides with any other layout
  static bool hasCollision(
      AppLayoutSettings item,
      List<AppLayoutSettings> others, {
        String? ignorePackageName,
      }) {
    for (final other in others) {
      if (other.packageName == ignorePackageName) continue;
      if (other.packageName == item.packageName) continue;

      if (gridRectsOverlap(
        item.gridPosition.column,
        item.gridPosition.row,
        item.span.columns,
        item.span.rows,
        other.gridPosition.column,
        other.gridPosition.row,
        other.span.columns,
        other.span.rows,
      )) {
        return true;
      }
    }
    return false;
  }

  /// Find all collisions for a given item
  static List<AppLayoutSettings> findCollisions(
      AppLayoutSettings item,
      List<AppLayoutSettings> others, {
        String? ignorePackageName,
      }) {
    return others.where((other) {
      if (other.packageName == ignorePackageName) return false;
      if (other.packageName == item.packageName) return false;

      return gridRectsOverlap(
        item.gridPosition.column,
        item.gridPosition.row,
        item.span.columns,
        item.span.rows,
        other.gridPosition.column,
        other.gridPosition.row,
        other.span.columns,
        other.span.rows,
      );
    }).toList();
  }

  /// Find the nearest available grid position for an item
  static AppGridPosition findNearestAvailablePosition(
      AppLayoutSettings item,
      List<AppLayoutSettings> others,
      int maxColumns,
      int maxRows,
      int startColumn,
      int startRow,
      ) {
    for (int radius = 0; radius < 10; radius++) {
      for (int dc = -radius; dc <= radius; dc++) {
        for (int dr = -radius; dr <= radius; dr++) {
          if (dc.abs() != radius && dr.abs() != radius) continue;

          final testCol = startColumn + dc;
          final testRow = startRow + dr;

          if (testCol < 0 || testCol + item.span.columns > maxColumns) continue;
          if (testRow < 0 || testRow + item.span.rows > maxRows) continue;

          final testItem = item.copyWith(
            gridPosition: AppGridPosition(column: testCol, row: testRow),
          );

          if (!hasCollision(testItem, others)) {
            return AppGridPosition(column: testCol, row: testRow);
          }
        }
      }
    }

    return AppGridPosition(column: startColumn, row: startRow);
  }
}