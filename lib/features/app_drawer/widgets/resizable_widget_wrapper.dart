import 'package:flutter/material.dart';

class ResizableWidgetWrapper extends StatefulWidget {
  final Widget child;
  final int initialWidthSpan;
  final int initialHeightSpan;
  final int maxColumns;
  final double cellSize;
  final double spacing; // ग्रिडमधील गॅप (उदा. 8.0)
  final bool isResizing;
  final Function(int widthSpan, int heightSpan)? onResizeEnd;

  const ResizableWidgetWrapper({
    super.key,
    required this.child,
    this.initialWidthSpan = 1,
    this.initialHeightSpan = 1,
    this.maxColumns = 4,
    required this.cellSize,
    this.spacing = 8.0,
    this.isResizing = false,
    this.onResizeEnd,
  });

  @override
  State<ResizableWidgetWrapper> createState() => _ResizableWidgetWrapperState();
}

class _ResizableWidgetWrapperState extends State<ResizableWidgetWrapper> {
  late int _currentWidthSpan;
  late int _currentHeightSpan;

  double _dragDx = 0;
  double _dragDy = 0;

  @override
  void initState() {
    super.initState();
    _currentWidthSpan = widget.initialWidthSpan;
    _currentHeightSpan = widget.initialHeightSpan;
  }

  @override
  void didUpdateWidget(covariant ResizableWidgetWrapper oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!widget.isResizing) {
      _currentWidthSpan = widget.initialWidthSpan;
      _currentHeightSpan = widget.initialHeightSpan;
    }
  }

  @override
  Widget build(BuildContext context) {
    // अचूक रुंदी आणि उंची गॅपसह कॅल्क्युलेट करणे (X आणि Y साठी)
    final totalWidth = (_currentWidthSpan * widget.cellSize) + ((_currentWidthSpan - 1) * widget.spacing);
    final totalHeight = (_currentHeightSpan * widget.cellSize) + ((_currentHeightSpan - 1) * widget.spacing);

    return AnimatedContainer(
      duration: const Duration(milliseconds: 150),
      curve: Curves.easeOutCubic,
      width: totalWidth,
      height: totalHeight,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned.fill(
            child: widget.child,
          ),

          if (widget.isResizing) ...[
            Positioned.fill(
              child: IgnorePointer(
                child: Container(
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.blueAccent, width: 2),
                    borderRadius: BorderRadius.circular(16),
                    color: Colors.blueAccent.withValues(alpha: 0.1),
                  ),
                ),
              ),
            ),
            Positioned(
              right: -10,
              bottom: -10,
              child: MouseRegion(
                cursor: SystemMouseCursors.resizeDownRight,
                child: Listener(
                  onPointerDown: (event) {
                    _dragDx = 0;
                    _dragDy = 0;
                  },
                  onPointerMove: (event) {
                    _dragDx += event.delta.dx;
                    _dragDy += event.delta.dy;

                    // प्रत्येक सेल आणि गॅप मिळून एक युनिट बनते
                    final unitSize = widget.cellSize + widget.spacing;
                    final addCols = (_dragDx / unitSize).round();
                    final addRows = (_dragDy / unitSize).round();

                    final newWidth = (widget.initialWidthSpan + addCols).clamp(1, widget.maxColumns);
                    final newHeight = (widget.initialHeightSpan + addRows).clamp(1, 4);

                    if (newWidth != _currentWidthSpan || newHeight != _currentHeightSpan) {
                      setState(() {
                        _currentWidthSpan = newWidth;
                        _currentHeightSpan = newHeight;
                      });
                    }
                  },
                  onPointerUp: (event) {
                    if (widget.onResizeEnd != null) {
                      widget.onResizeEnd!(_currentWidthSpan, _currentHeightSpan);
                    }
                  },
                  child: Container(
                    width: 36,
                    height: 36,
                    decoration: const BoxDecoration(
                      color: Colors.blueAccent,
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black38,
                          blurRadius: 6,
                          offset: Offset(0, 3),
                        ),
                      ],
                    ),
                    child: const Icon(Icons.open_with, size: 18, color: Colors.white),
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}