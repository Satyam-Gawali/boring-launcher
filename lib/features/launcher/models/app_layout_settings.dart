// lib/features/launcher/models/app_layout_settings.dart
import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';
import 'package:launcher/features/home/models/grid_span.dart';
import 'package:launcher/core/utils/grid_layout_engine.dart';
import 'app_position.dart';

class AppLayoutSettings extends Equatable {
  const AppLayoutSettings({
    required this.packageName,
    required this.gridPosition,  // SOURCE OF TRUTH - column, row
    this.span = GridSpan.oneByOne,
    this.iconScale = 1.0,
  });

  final String packageName;
  final AppGridPosition gridPosition;  // Grid-based position (stored in persistence)
  final GridSpan span;
  final double iconScale;

  AppLayoutSettings copyWith({
    String? packageName,
    AppGridPosition? gridPosition,
    GridSpan? span,
    double? iconScale,
  }) {
    return AppLayoutSettings(
      packageName: packageName ?? this.packageName,
      gridPosition: gridPosition ?? this.gridPosition,
      span: span ?? this.span,
      iconScale: iconScale ?? this.iconScale,
    );
  }

  /// Get pixel position (derived from grid position + grid config)
  AppPosition getPixelPosition(GridConfiguration gridConfig) {
    return gridConfig.getPositionFromGrid(
      gridPosition.column,
      gridPosition.row,
    );
  }

  /// Get pixel size (derived from span + grid config)
  Size getPixelSize(GridConfiguration gridConfig) {
    final width = (gridConfig.cellSize * span.columns) +
        (gridConfig.spacing * (span.columns - 1));
    final height = (gridConfig.cellSize * span.rows) +
        (gridConfig.spacing * (span.rows - 1));
    return Size(width, height);
  }

  @override
  List<Object?> get props => [packageName, gridPosition, span, iconScale];
}