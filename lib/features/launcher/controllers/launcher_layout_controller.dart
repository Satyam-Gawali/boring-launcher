// lib/features/launcher/controllers/launcher_layout_controller.dart
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive/hive.dart';
import 'package:launcher/core/utils/collision_engine.dart';
import 'package:launcher/core/utils/grid_occupancy_map.dart';
import 'package:launcher/features/home/models/grid_span.dart';
import 'package:launcher/features/home/models/launcher_app_item.dart';
import 'package:launcher/features/launcher/models/app_layout_settings.dart';
import 'package:launcher/features/launcher/models/app_position.dart';

class LauncherLayoutState {
  const LauncherLayoutState({
    this.layouts = const {},
    this.maxColumns = 4,
    this.maxRows = 20,
  });

  final Map<String, AppLayoutSettings> layouts;
  final int maxColumns;
  final int maxRows;

  LauncherLayoutState copyWith({
    Map<String, AppLayoutSettings>? layouts,
    int? maxColumns,
    int? maxRows,
  }) {
    return LauncherLayoutState(
      layouts: layouts ?? this.layouts,
      maxColumns: maxColumns ?? this.maxColumns,
      maxRows: maxRows ?? this.maxRows,
    );
  }

  AppLayoutSettings? getLayout(String packageName) {
    return layouts[packageName];
  }

  bool containsKey(String packageName) {
    return layouts.containsKey(packageName);
  }

  AppLayoutSettings? operator [](String packageName) {
    return layouts[packageName];
  }
}

class LauncherLayoutNotifier extends StateNotifier<LauncherLayoutState> {
  LauncherLayoutNotifier() : super(const LauncherLayoutState()) {
    _loadLayouts();
  }

  Box? _box;
  bool _isLoaded = false;

  Future<Box> _getBox() async {
    if (_box != null && _box!.isOpen) return _box!;
    _box = await Hive.openBox('launcher_layout');
    return _box!;
  }

  Future<void> _loadLayouts() async {
    try {
      final box = await _getBox();
      final data = box.get('layouts') as Map?;

      if (data == null) {
        _isLoaded = true;
        return;
      }

      final loadedLayouts = <String, AppLayoutSettings>{};

      data.forEach((key, value) {
        try {
          if (value is Map) {
            final map = value;
            final position = map['gridPosition'] as Map?;
            final span = map['span'] as Map?;

            if (position != null && span != null) {
              final settings = AppLayoutSettings(
                packageName: key.toString(),
                gridPosition: AppGridPosition(
                  column: (position['column'] ?? 0).toInt(),
                  row: (position['row'] ?? 0).toInt(),
                ),
                span: GridSpan(
                  columns: (span['columns'] ?? 1).toInt(),
                  rows: (span['rows'] ?? 1).toInt(),
                ),
                iconScale: (map['iconScale'] ?? 1.0).toDouble(),
              );
              loadedLayouts[key.toString()] = settings;
            }
          }
        } catch (e) {
          // Skip invalid entries
        }
      });

      state = state.copyWith(layouts: loadedLayouts);
      _isLoaded = true;
    } catch (e) {
      _isLoaded = true;
    }
  }

  Future<void> _persist() async {
    try {
      final box = await _getBox();
      final data = <String, Map>{};

      state.layouts.forEach((key, settings) {
        data[key] = {
          'gridPosition': {
            'column': settings.gridPosition.column,
            'row': settings.gridPosition.row,
          },
          'span': {
            'columns': settings.span.columns,
            'rows': settings.span.rows,
          },
          'iconScale': settings.iconScale,
        };
      });

      await box.put('layouts', data);
    } catch (e) {
      // Handle persistence error
    }
  }

  /// Update grid position (validates boundaries and collisions, rejects if invalid)
  void updateGridPosition(String packageName, AppGridPosition newPosition) {
    final current = state.layouts[packageName];
    if (current == null) return;

    // Check boundaries
    final endCol = newPosition.column + current.span.columns;
    final endRow = newPosition.row + current.span.rows;
    if (newPosition.column < 0 || endCol > state.maxColumns || newPosition.row < 0 || endRow > state.maxRows) {
      return; // Reject out of bounds
    }

    // Create updated layout
    final updated = current.copyWith(gridPosition: newPosition);

    // Check for collisions
    final others = state.layouts.values
        .where((l) => l.packageName != packageName)
        .toList();

    if (CollisionEngine.hasCollision(updated, others)) {
      return; // Reject collision
    }

    state = state.copyWith(
      layouts: {
        ...state.layouts,
        packageName: updated,
      },
    );

    _persist();
  }

  /// Update span (validates boundaries and collisions, rejects if invalid)
  void updateSpan(String packageName, GridSpan newSpan) {
    final current = state.layouts[packageName];
    if (current == null) return;

    // Check if new span fits within grid bounds
    final endCol = current.gridPosition.column + newSpan.columns;
    final endRow = current.gridPosition.row + newSpan.rows;

    if (endCol > state.maxColumns || endRow > state.maxRows) {
      return; // Reject out of bounds
    }

    final updated = current.copyWith(span: newSpan);

    // Check collisions
    final others = state.layouts.values
        .where((l) => l.packageName != packageName)
        .toList();

    if (CollisionEngine.hasCollision(updated, others)) {
      return; // Reject collision
    }

    state = state.copyWith(
      layouts: {
        ...state.layouts,
        packageName: updated,
      },
    );

    _persist();
  }

  /// Update icon scale
  void updateIconScale(String packageName, double scale) {
    final current = state.layouts[packageName];
    if (current == null) return;

    final updated = current.copyWith(iconScale: scale.clamp(0.5, 2.0));

    state = state.copyWith(
      layouts: {
        ...state.layouts,
        packageName: updated,
      },
    );

    _persist();
  }

  /// Set default layout for a new app by searching for the first available cell
  void setDefaultLayout(String packageName) {
    if (state.layouts.containsKey(packageName)) return;

    final appItems = state.layouts.values.map((l) => LauncherAppItem(
      packageName: l.packageName,
      title: '',
      column: l.gridPosition.column,
      row: l.gridPosition.row,
      span: l.span,
    )).toList();

    final occupancy = GridOccupancyMap(
      columns: state.maxColumns,
      rows: state.maxRows,
    );
    occupancy.populate(appItems);

    AppGridPosition defaultPos = const AppGridPosition(column: 0, row: 0);
    bool found = false;

    // Search row-by-row, column-by-column for the first empty cell
    for (int r = 0; r < state.maxRows; r++) {
      for (int c = 0; c < state.maxColumns; c++) {
        if (occupancy.getAppAt(c, r) == null) {
          defaultPos = AppGridPosition(column: c, row: r);
          found = true;
          break;
        }
      }
      if (found) break;
    }

    final settings = AppLayoutSettings(
      packageName: packageName,
      gridPosition: defaultPos,
      span: GridSpan.oneByOne,
      iconScale: 1.0,
    );

    state = state.copyWith(
      layouts: {
        ...state.layouts,
        packageName: settings,
      },
    );

    _persist();
  }

  void resetLayout(String packageName) {
    final newLayouts = Map<String, AppLayoutSettings>.from(state.layouts);
    newLayouts.remove(packageName);
    state = state.copyWith(layouts: newLayouts);
    _persist();
  }

  AppLayoutSettings? getLayout(String packageName) {
    return state.layouts[packageName];
  }

  bool get isLoaded => _isLoaded;
}

final launcherLayoutProvider = StateNotifierProvider<LauncherLayoutNotifier, LauncherLayoutState>(
      (ref) => LauncherLayoutNotifier(),
);