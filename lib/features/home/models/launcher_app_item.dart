import 'dart:typed_data';
import 'grid_span.dart';

class LauncherAppItem {
  const LauncherAppItem({
    required this.packageName,
    required this.title,
    required this.column,
    required this.row,
    this.span = GridSpan.oneByOne,
    this.iconBytes,
  });

  final String packageName;
  final String title;

  /// Top-left grid position coordinate.
  final int column;
  final int row;

  /// Number of columns/rows occupied.
  final GridSpan span;

  final Uint8List? iconBytes;

  LauncherAppItem copyWith({
    int? column,
    int? row,
    GridSpan? span,
  }) {
    return LauncherAppItem(
      packageName: packageName,
      title: title,
      column: column ?? this.column,
      row: row ?? this.row,
      span: span ?? this.span,
      iconBytes: iconBytes,
    );
  }
}