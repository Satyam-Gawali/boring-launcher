import 'package:flutter/material.dart';
import 'package:launcher/core/utils/grid_layout_engine.dart';
import 'package:launcher/features/home/models/grid_span.dart';

class ResizeHandle extends StatefulWidget {
  const ResizeHandle({
    super.key,
    required this.packageName,
    required this.currentSpan,
    required this.gridConfig,
    required this.onResizeStart,
    required this.onResizeUpdate,
    required this.onResizeEnd,
  });

  final String packageName;
  final GridSpan currentSpan;
  final GridConfiguration gridConfig;
  final VoidCallback onResizeStart;
  final Function(GridSpan) onResizeUpdate;
  final VoidCallback onResizeEnd;

  @override
  State<ResizeHandle> createState() => _ResizeHandleState();
}

class _ResizeHandleState extends State<ResizeHandle> {
  double _accumulatedDx = 0.0;
  double _accumulatedDy = 0.0;
  late GridSpan _startSpan;

  @override
  Widget build(BuildContext context) {
    return Positioned(
      right: -8,
      bottom: -8,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onPanStart: (details) {
          _accumulatedDx = 0.0;
          _accumulatedDy = 0.0;
          _startSpan = widget.currentSpan;
          widget.onResizeStart();
        },
        onPanUpdate: (details) {
          _accumulatedDx += details.delta.dx;
          _accumulatedDy += details.delta.dy;

          final unitSize = widget.gridConfig.cellSize + widget.gridConfig.spacing;
          final addCols = (_accumulatedDx / unitSize).round();
          final addRows = (_accumulatedDy / unitSize).round();

          final newCols = (_startSpan.columns + addCols).clamp(1, widget.gridConfig.columns);
          final newRows = (_startSpan.rows + addRows).clamp(1, 20); // maxRows

          widget.onResizeUpdate(GridSpan(columns: newCols, rows: newRows));
        },
        onPanEnd: (details) {
          widget.onResizeEnd();
        },
        child: Container(
          width: 32,
          height: 32,
          decoration: BoxDecoration(
            color: Colors.blueAccent,
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.4),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: const Icon(
            Icons.open_with,
            size: 18,
            color: Colors.white,
          ),
        ),
      ),
    );
  }
}