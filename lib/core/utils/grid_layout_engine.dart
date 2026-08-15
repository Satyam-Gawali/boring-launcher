// lib/core/utils/grid_layout_engine.dart
import 'package:flutter/material.dart';
import 'package:launcher/features/home/models/grid_span.dart';
import 'package:launcher/features/launcher/models/app_position.dart';

class GridConfiguration {
  const GridConfiguration({
    required this.columns,
    required this.cellSize,
    required this.spacing,
    this.horizontalPadding = 16.0,
    this.verticalPadding = 16.0,
  });

  final int columns;
  final double cellSize;
  final double spacing;
  final double horizontalPadding;
  final double verticalPadding;

  /// Calculate pixel size from grid span
  Size calculateItemSize(GridSpan span) {
    final width = (cellSize * span.columns) + (spacing * (span.columns - 1));
    final height = (cellSize * span.rows) + (spacing * (span.rows - 1));
    return Size(width, height);
  }

  /// Convert grid position to pixel position
  AppPosition getPositionFromGrid(int column, int row) {
    return AppPosition(
      x: horizontalPadding + (column * (cellSize + spacing)),
      y: verticalPadding + (row * (cellSize + spacing)),
    );
  }

  /// Convert pixel position to nearest grid position
  AppGridPosition getGridPositionFromPixel(AppPosition position) {
    final unit = cellSize + spacing;
    final col = ((position.x - horizontalPadding) / unit).round();
    final row = ((position.y - verticalPadding) / unit).round();
    return AppGridPosition(
      column: col.clamp(0, columns - 1),
      row: row.clamp(0, 19),
    );
  }

  /// Snap a pixel position to the nearest grid position
  AppPosition snapToGrid(AppPosition position) {
    final unit = cellSize + spacing;
    final snappedX = (position.x / unit).roundToDouble() * unit;
    final snappedY = (position.y / unit).roundToDouble() * unit;
    return AppPosition(
      x: snappedX + horizontalPadding,
      y: snappedY + verticalPadding,
    );
  }

  /// Get the grid cell rectangle for a given grid position and span
  Rect getGridCellRect(AppGridPosition gridPosition, GridSpan span) {
    final pixelPos = getPositionFromGrid(gridPosition.column, gridPosition.row);
    final size = calculateItemSize(span);
    return Rect.fromLTWH(
      pixelPos.x,
      pixelPos.y,
      size.width,
      size.height,
    );
  }
}

class GridConfigurator {
  static GridConfiguration fromScreenSize({
    required double screenWidth,
    required double screenHeight,
    int columns = 4,
    double spacing = 8.0,
    double horizontalPadding = 16.0,
    double verticalPadding = 16.0,
    double minCellSize = 48.0,
    double maxCellSize = 120.0,
  }) {
    // Adaptive columns based on screen width
    int adaptiveColumns = columns;
    if (screenWidth > 600) {
      adaptiveColumns = 6;
    } else {
      adaptiveColumns = 4;
    }

    final availableWidth = screenWidth - (horizontalPadding * 2);
    final calculatedCellSize = (availableWidth - ((adaptiveColumns - 1) * spacing)) / adaptiveColumns;
    final finalCellSize = calculatedCellSize.clamp(minCellSize, maxCellSize);

    return GridConfiguration(
      columns: adaptiveColumns,
      cellSize: finalCellSize,
      spacing: spacing,
      horizontalPadding: horizontalPadding,
      verticalPadding: verticalPadding,
    );
  }
}