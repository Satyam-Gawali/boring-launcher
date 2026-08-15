// lib/features/launcher/widgets/free_form_launcher.dart
import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:launcher/core/utils/collision_engine.dart';
import 'package:launcher/core/utils/grid_layout_engine.dart';
import 'package:launcher/features/home/models/grid_span.dart';
import 'package:launcher/features/home/widgets/app_grid_item.dart';
import 'package:launcher/features/launcher/controllers/app_resize_controller.dart';
import 'package:launcher/features/launcher/controllers/launcher_layout_controller.dart';
import 'package:launcher/features/launcher/models/app_layout_settings.dart';
import 'package:launcher/features/launcher/models/app_model.dart';
import 'package:launcher/features/launcher/models/app_position.dart';
import 'package:launcher/features/launcher/widgets/resize_handle.dart';
import 'package:launcher/features/settings/controllers/icon_settings_controller.dart';

class FreeFormLauncher extends ConsumerStatefulWidget {
  const FreeFormLauncher({
    super.key,
    required this.apps,
    required this.onAppTap,
    this.onAppDoubleTap,
    this.isResizeMode = false,
  });

  final List<AppModel> apps;
  final Function(String) onAppTap;
  final Function(AppModel)? onAppDoubleTap;
  final bool isResizeMode;

  @override
  ConsumerState<FreeFormLauncher> createState() => _FreeFormLauncherState();
}

class _FreeFormLauncherState extends ConsumerState<FreeFormLauncher> {
  String? _draggingPackageName;
  Offset? _dragOffset;
  AppGridPosition? _dragStartGridPosition;
  Offset _touchOffsetWithinApp = Offset.zero;
  AppGridPosition? _candidatePosition;
  Offset? _lastGlobalPointerPosition;

  Timer? _scrollTimer;
  late final ScrollController _scrollController;

  late GridConfiguration _gridConfig;

  String? _resizingPackageName;
  GridSpan? _resizingSpan;
  bool _isResizingApp = false;

  @override
  void initState() {
    super.initState();
    _scrollController = ScrollController();
  }

  @override
  void dispose() {
    _scrollTimer?.cancel();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _updateGridConfig();
  }

  void _updateGridConfig() {
    final screenSize = MediaQuery.of(context).size;
    _gridConfig = GridConfigurator.fromScreenSize(
      screenWidth: screenSize.width,
      screenHeight: screenSize.height,
    );
  }

  void _onAppDragStart(String packageName, DragStartDetails details) {
    final layoutState = ref.read(launcherLayoutProvider);
    final layout = layoutState.layouts[packageName];
    if (layout == null) return;

    final RenderBox renderBox = context.findRenderObject() as RenderBox;
    final localStartPoint = renderBox.globalToLocal(details.globalPosition);

    final startPixelPos = _gridConfig.getPositionFromGrid(
      layout.gridPosition.column,
      layout.gridPosition.row,
    );

    setState(() {
      _draggingPackageName = packageName;
      _dragStartGridPosition = layout.gridPosition;
      _touchOffsetWithinApp = Offset(
        localStartPoint.dx - startPixelPos.x,
        localStartPoint.dy - startPixelPos.y,
      );
      _dragOffset = Offset.zero;
      _candidatePosition = layout.gridPosition;
      _lastGlobalPointerPosition = details.globalPosition;
    });

    HapticFeedback.selectionClick();
  }

  void _onAppDragUpdate(DragUpdateDetails details) {
    _updateDragPosition(details.globalPosition);
  }

  void _updateDragPosition(Offset globalPosition) {
    _lastGlobalPointerPosition = globalPosition;

    if (_draggingPackageName == null || _dragStartGridPosition == null) return;

    final RenderBox renderBox = context.findRenderObject() as RenderBox;
    var localPoint = renderBox.globalToLocal(globalPosition);
    if (_scrollController.hasClients) {
      localPoint = Offset(localPoint.dx, localPoint.dy + _scrollController.offset);
    }

    final currentPixelX = localPoint.dx - _touchOffsetWithinApp.dx;
    final currentPixelY = localPoint.dy - _touchOffsetWithinApp.dy;

    final startPixelPos = _gridConfig.getPositionFromGrid(
      _dragStartGridPosition!.column,
      _dragStartGridPosition!.row,
    );

    setState(() {
      _dragOffset = Offset(
        currentPixelX - startPixelPos.x,
        currentPixelY - startPixelPos.y,
      );
    });

    final candidate = _gridConfig.getGridPositionFromPixel(
      AppPosition(x: currentPixelX, y: currentPixelY),
    );

    final layoutState = ref.read(launcherLayoutProvider);
    final layout = layoutState.layouts[_draggingPackageName!];
    if (layout != null) {
      final span = layout.span;
      final withinBounds = candidate.column >= 0 &&
          candidate.column + span.columns <= _gridConfig.columns &&
          candidate.row >= 0 &&
          candidate.row + span.rows <= layoutState.maxRows;

      if (withinBounds) {
        final proposed = layout.copyWith(gridPosition: candidate);
        final others = layoutState.layouts.values
            .where((l) => l.packageName != _draggingPackageName)
            .toList();
        final hasCollision = CollisionEngine.hasCollision(proposed, others);

        if (!hasCollision) {
          if (_candidatePosition != candidate) {
            setState(() {
              _candidatePosition = candidate;
            });
            HapticFeedback.selectionClick();
          }
        } else {
          if (_candidatePosition != null) {
            setState(() {
              _candidatePosition = null;
            });
          }
        }
      } else {
        if (_candidatePosition != null) {
          setState(() {
            _candidatePosition = null;
          });
        }
      }
    }

    _checkAutoScroll(globalPosition.dy);
  }

  void _onAppDragEnd(DragEndDetails details) {
    _scrollTimer?.cancel();
    _scrollTimer = null;

    if (_draggingPackageName != null) {
      if (_candidatePosition != null && _candidatePosition != _dragStartGridPosition) {
        ref.read(launcherLayoutProvider.notifier).updateGridPosition(
          _draggingPackageName!,
          _candidatePosition!,
        );
        HapticFeedback.lightImpact();
      }
    }

    setState(() {
      _draggingPackageName = null;
      _dragOffset = null;
      _dragStartGridPosition = null;
      _candidatePosition = null;
      _lastGlobalPointerPosition = null;
    });
  }

  void _checkAutoScroll(double globalY) {
    final screenHeight = MediaQuery.of(context).size.height;
    const threshold = 120.0;
    const scrollSpeed = 15.0;

    double scrollDirection = 0.0;
    if (globalY < threshold) {
      scrollDirection = -1.0;
    } else if (globalY > screenHeight - threshold) {
      scrollDirection = 1.0;
    }

    if (scrollDirection != 0.0) {
      _scrollTimer ??= Timer.periodic(const Duration(milliseconds: 50), (timer) {
        if (_scrollController.hasClients) {
          final targetOffset = (_scrollController.offset + scrollDirection * scrollSpeed)
              .clamp(0.0, _scrollController.position.maxScrollExtent);
          _scrollController.jumpTo(targetOffset);
          
          if (_lastGlobalPointerPosition != null) {
            _updateDragPosition(_lastGlobalPointerPosition!);
          }
        }
      });
    } else {
      _scrollTimer?.cancel();
      _scrollTimer = null;
    }
  }

  void _onResizeStart(String packageName) {
    final layout = ref.read(launcherLayoutProvider).layouts[packageName];
    if (layout == null) return;
    setState(() {
      _resizingPackageName = packageName;
      _resizingSpan = layout.span;
      _isResizingApp = true;
    });
    HapticFeedback.selectionClick();
  }

  void _onResizeUpdate(GridSpan proposedSpan) {
    if (_resizingPackageName == null || _resizingSpan == null) return;

    final layoutState = ref.read(launcherLayoutProvider);
    final layout = layoutState.layouts[_resizingPackageName!];
    if (layout == null) return;

    final endCol = layout.gridPosition.column + proposedSpan.columns;
    final endRow = layout.gridPosition.row + proposedSpan.rows;
    final withinBounds = endCol <= _gridConfig.columns && endRow <= layoutState.maxRows;

    if (withinBounds) {
      final proposed = layout.copyWith(span: proposedSpan);
      final others = layoutState.layouts.values
          .where((l) => l.packageName != _resizingPackageName)
          .toList();
      final hasCollision = CollisionEngine.hasCollision(proposed, others);

      if (!hasCollision) {
        if (_resizingSpan != proposedSpan) {
          setState(() {
            _resizingSpan = proposedSpan;
          });
          HapticFeedback.selectionClick();
        }
      }
    }
  }

  void _onResizeEnd() {
    if (_resizingPackageName != null && _resizingSpan != null) {
      ref.read(appResizeControllerProvider).updateSpan(
        _resizingPackageName!,
        _resizingSpan!,
      );
      HapticFeedback.lightImpact();
    }
    setState(() {
      _resizingPackageName = null;
      _resizingSpan = null;
      _isResizingApp = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final layoutState = ref.watch(launcherLayoutProvider);
    final isGrayscale = ref.watch(grayscaleIconProvider);
    final resizeController = ref.read(appResizeControllerProvider);

    return LayoutBuilder(
      builder: (context, constraints) {
        final maxOccupiedRow = widget.apps.map((app) {
          final layout = layoutState.layouts[app.packageName];
          if (layout == null) return 0;
          final spanRows = (_resizingPackageName == app.packageName && _resizingSpan != null)
              ? _resizingSpan!.rows
              : layout.span.rows;
          return layout.gridPosition.row + spanRows;
        }).fold(0, (maxVal, row) => row > maxVal ? row : maxVal);

        int dragRowLimit = 0;
        if (_draggingPackageName != null && _candidatePosition != null) {
          final layout = layoutState.layouts[_draggingPackageName!];
          if (layout != null) {
            dragRowLimit = _candidatePosition!.row + layout.span.rows;
          }
        }
        final totalRows = math.max(maxOccupiedRow, dragRowLimit);

        final containerHeight = (totalRows * (_gridConfig.cellSize + _gridConfig.spacing)) +
            (_gridConfig.verticalPadding * 2);

        final contentFits = containerHeight <= constraints.maxHeight;

        Widget buildAppStack() {
          return Stack(
            clipBehavior: Clip.none,
            children: [
              if (_draggingPackageName != null && _candidatePosition != null)
                Positioned(
                  left: _gridConfig.getPositionFromGrid(
                    _candidatePosition!.column,
                    _candidatePosition!.row,
                  ).x,
                  top: _gridConfig.getPositionFromGrid(
                    _candidatePosition!.column,
                    _candidatePosition!.row,
                  ).y,
                  width: _gridConfig.calculateItemSize(
                    layoutState.layouts[_draggingPackageName!]!.span,
                  ).width,
                  height: _gridConfig.calculateItemSize(
                    layoutState.layouts[_draggingPackageName!]!.span,
                  ).height,
                  child: Container(
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.15),
                      border: Border.all(
                        color: Colors.white54,
                        width: 2.0,
                      ),
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                ),
              ...widget.apps.map((app) {
                final layout = layoutState.layouts[app.packageName];
                if (layout == null) return const SizedBox.shrink();

                final isDragging = _draggingPackageName == app.packageName;

                final pixelPosition = _gridConfig.getPositionFromGrid(
                  layout.gridPosition.column,
                  layout.gridPosition.row,
                );

                var posX = pixelPosition.x;
                var posY = pixelPosition.y;

                if (isDragging && _dragOffset != null) {
                  posX += _dragOffset!.dx;
                  posY += _dragOffset!.dy;
                }

                final effectiveSpan = (_resizingPackageName == app.packageName && _resizingSpan != null)
                    ? _resizingSpan!
                    : layout.span;

                final size = _gridConfig.calculateItemSize(effectiveSpan);

                return Positioned(
                  left: posX,
                  top: posY,
                  width: size.width,
                  height: size.height,
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () => widget.onAppTap(app.packageName),
                    onDoubleTap: () => widget.onAppDoubleTap?.call(app),
                    onPanStart: widget.isResizeMode ? null : (details) => _onAppDragStart(app.packageName, details),
                    onPanUpdate: widget.isResizeMode ? null : _onAppDragUpdate,
                    onPanEnd: widget.isResizeMode ? null : _onAppDragEnd,
                    child: _buildAppWidget(
                      app: app,
                      layout: layout,
                      size: size,
                      isDragging: isDragging,
                      isGrayscale: isGrayscale,
                      resizeController: resizeController,
                    ),
                  ),
                );
              }),
            ],
          );
        }

        if (contentFits) {
          return buildAppStack();
        } else {
          return SingleChildScrollView(
            controller: _scrollController,
            physics: const BouncingScrollPhysics(),
            child: SizedBox(
              height: containerHeight,
              child: buildAppStack(),
            ),
          );
        }
      },
    );
  }

  Widget _buildAppWidget({
    required AppModel app,
    required AppLayoutSettings layout,
    required Size size,
    required bool isDragging,
    required bool isGrayscale,
    required AppResizeController resizeController,
  }) {
    final isResizing = widget.isResizeMode && resizeController.isResizing(app.packageName);

    return AnimatedContainer(
      duration: isDragging ? Duration.zero : const Duration(milliseconds: 150),
      curve: Curves.easeOutCubic,
      width: size.width,
      height: size.height,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          AppGridItem(
            app: app,
            onTap: null, // Gesture handled by outer GestureDetector in FreeFormLauncher
            onDoubleTap: null, // Gesture handled by outer GestureDetector in FreeFormLauncher
            isGrayscale: isGrayscale,
            iconScale: layout.iconScale,
            constraints: BoxConstraints.tight(size),
          ),

          if (isResizing)
            ResizeHandle(
              packageName: app.packageName,
              currentSpan: layout.span,
              gridConfig: _gridConfig,
              onResizeStart: () => _onResizeStart(app.packageName),
              onResizeUpdate: _onResizeUpdate,
              onResizeEnd: _onResizeEnd,
            ),

          if (isDragging)
            Positioned.fill(
              child: Container(
                decoration: BoxDecoration(
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.4),
                      blurRadius: 24,
                      spreadRadius: 8,
                    ),
                  ],
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
            ),
        ],
      ),
    );
  }
}