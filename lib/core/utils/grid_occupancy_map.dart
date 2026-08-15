import '../../features/home/models/launcher_app_item.dart';

class GridOccupancyMap {
  GridOccupancyMap({
    required this.columns,
    required this.rows,
  }) {
    clear();
  }

  final int columns;
  final int rows;
  late List<List<String?>> _grid;

  void clear() {
    _grid = List.generate(rows, (_) => List.filled(columns, null));
  }

  bool populate(List<LauncherAppItem> items) {
    clear();
    for (var item in items) {
      final endCol = item.column + item.span.columns;
      final endRow = item.row + item.span.rows;

      if (item.column < 0 || item.row < 0 || endCol > columns || endRow > rows) {
        return false; // Out of bounds
      }

      for (int r = item.row; r < endRow; r++) {
        for (int c = item.column; c < endCol; c++) {
          if (_grid[r][c] != null) {
            return false; // Collision found during population
          }
          _grid[r][c] = item.packageName;
        }
      }
    }
    return true;
  }

  String? getAppAt(int column, int row) {
    if (column < 0 || column >= columns || row < 0 || row >= rows) return null;
    return _grid[row][column];
  }
}