import 'package:equatable/equatable.dart';

/// Pixel-based position (x, y) - DERIVED from grid position
/// Used ONLY for rendering, NOT for persistence
class AppPosition extends Equatable {
  const AppPosition({
    required this.x,
    required this.y,
  });

  final double x;
  final double y;

  AppPosition translate(double dx, double dy) {
    return AppPosition(
      x: x + dx,
      y: y + dy,
    );
  }

  @override
  List<Object?> get props => [x, y];
}

/// Grid-based position (column, row) - SOURCE OF TRUTH
/// Used for persistence and layout logic
class AppGridPosition extends Equatable {
  const AppGridPosition({
    required this.column,
    required this.row,
  });

  final int column;
  final int row;

  AppGridPosition translate(int dc, int dr) {
    return AppGridPosition(
      column: column + dc,
      row: row + dr,
    );
  }

  @override
  List<Object?> get props => [column, row];
}