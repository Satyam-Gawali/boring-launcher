class GridSpan {
  const GridSpan({
    required this.columns,
    required this.rows,
  }) : assert(columns > 0, 'Columns must be greater than 0'),
        assert(rows > 0, 'Rows must be greater than 0');

  final int columns;
  final int rows;

  static const oneByOne = GridSpan(columns: 1, rows: 1);
  static const twoByTwo = GridSpan(columns: 2, rows: 2);
  static const threeByThree = GridSpan(columns: 3, rows: 3);

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
          other is GridSpan &&
              columns == other.columns &&
              rows == other.rows;

  @override
  int get hashCode => Object.hash(columns, rows);
}