library;

import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../features/settings/controllers/icon_settings_controller.dart';

enum IconDisplayMode {
  normal,
  grayscale,
  pureMonochrome,
}

class BaseAppIcon extends ConsumerStatefulWidget {
  const BaseAppIcon({
    super.key,
    this.iconBytes,
    this.fallbackIconData,
    this.fallbackText,
    this.size = 48.0,
    this.iconScale = 1.0,
    this.borderRadius = 12.0,
    this.borderWidth = 1.0,
    this.backgroundColor,
    this.fit = BoxFit.contain,
    this.displayMode = IconDisplayMode.grayscale,
    this.onTap,
    this.onLongPress,
    this.onDoubleTap,
    this.semanticLabel,
  });

  final Uint8List? iconBytes;
  final IconData? fallbackIconData;
  final String? fallbackText;
  final double size;
  final double iconScale; // NEW
  final double borderRadius;
  final double borderWidth;
  final Color? backgroundColor;
  final BoxFit fit;
  final IconDisplayMode displayMode;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;
  final VoidCallback? onDoubleTap;
  final String? semanticLabel;

  @override
  ConsumerState<BaseAppIcon> createState() => _BaseAppIconState();
}

class _BaseAppIconState extends ConsumerState<BaseAppIcon> {
  bool _isPressed = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isGlobalGrayscale = ref.watch(grayscaleIconProvider);

    final effectiveMode = widget.displayMode == IconDisplayMode.grayscale && isGlobalGrayscale
        ? IconDisplayMode.grayscale
        : widget.displayMode;

    Widget content = Container(
      width: widget.size,
      height: widget.size,
      decoration: BoxDecoration(
        color: widget.backgroundColor ?? Colors.transparent,
        borderRadius: BorderRadius.circular(widget.borderRadius),
      ),
      child: _buildContent(effectiveMode, colorScheme),
    );

    content = AnimatedScale(
      scale: _isPressed ? 0.92 : 1.0,
      duration: const Duration(milliseconds: 120),
      curve: Curves.easeInOutCubic,
      child: content,
    );

    if (widget.onTap != null || widget.onLongPress != null || widget.onDoubleTap != null) {
      content = Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(widget.borderRadius),
        child: InkWell(
          onTap: widget.onTap,
          onLongPress: widget.onLongPress,
          onDoubleTap: widget.onDoubleTap, // इथे डबल टॅप जोडला आहे
          onHighlightChanged: (pressed) {
            setState(() {
              _isPressed = pressed;
            });
          },
          borderRadius: BorderRadius.circular(widget.borderRadius),
          child: content,
        ),
      );
    }

    if (widget.semanticLabel != null && widget.semanticLabel!.isNotEmpty) {
      content = Semantics(
        label: widget.semanticLabel,
        button: true,
        child: content,
      );
    }

    return content;
  }

  Widget _buildContent(IconDisplayMode mode, ColorScheme colorScheme) {
    Widget content;

    if (widget.iconBytes != null && widget.iconBytes!.isNotEmpty) {
      content = RepaintBoundary(
        child: ClipRRect(
          borderRadius: BorderRadius.circular(widget.borderRadius),
          child: ColorFiltered(
            colorFilter: _getColorFilter(mode),
            child: Image.memory(
              widget.iconBytes!,
              width: widget.size,
              height: widget.size,
              fit: widget.fit,
              gaplessPlayback: true,
              errorBuilder: (_, _, _) => _buildFallbackContent(mode, colorScheme),
            ),
          ),
        ),
      );
    } else {
      content = _buildFallbackContent(mode, colorScheme);
    }

    // Apply iconScale via Transform.scale
    if (widget.iconScale != 1.0) {
      content = Transform.scale(
        scale: widget.iconScale,
        child: content,
      );
    }

    return content;
  }

  Widget _buildFallbackContent(IconDisplayMode mode, ColorScheme colorScheme) {
    final isMuted = mode != IconDisplayMode.normal;
    final borderColor = isMuted
        ? colorScheme.outline.withValues(alpha: 0.4)
        : colorScheme.outline;

    return Container(
      width: widget.size,
      height: widget.size,
      decoration: BoxDecoration(
        border: Border.all(
          color: borderColor,
          width: widget.borderWidth,
        ),
        borderRadius: BorderRadius.circular(widget.borderRadius),
        color: isMuted ? colorScheme.surfaceContainerHighest.withValues(alpha: 0.2) : Colors.transparent,
      ),
      alignment: Alignment.center,
      child: _buildFallbackChild(isMuted, colorScheme),
    );
  }

  ColorFilter _getColorFilter(IconDisplayMode mode) {
    switch (mode) {
      case IconDisplayMode.grayscale:
        return const ColorFilter.matrix(<double>[
          0.2126, 0.7152, 0.0722, 0, 0,
          0.2126, 0.7152, 0.0722, 0, 0,
          0.2126, 0.7152, 0.0722, 0, 0,
          0,      0,      0,      1, 0,
        ]);
      case IconDisplayMode.pureMonochrome:
        return const ColorFilter.matrix(<double>[
          0.33, 0.59, 0.11, 0, 0,
          0.33, 0.59, 0.11, 0, 0,
          0.33, 0.59, 0.11, 0, 0,
          0,    0,    0,    1, 0,
        ]);
      case IconDisplayMode.normal:
        return const ColorFilter.mode(Colors.transparent, BlendMode.dst);
    }
  }
  

  Widget _buildFallbackChild(bool isMuted, ColorScheme colorScheme) {
    if (widget.fallbackIconData != null) {
      return Icon(
        widget.fallbackIconData,
        size: widget.size * 0.5,
        color: isMuted ? colorScheme.onSurfaceVariant : colorScheme.primary,
      );
    }

    final textToShow = widget.fallbackText != null && widget.fallbackText!.isNotEmpty
        ? widget.fallbackText![0].toUpperCase()
        : '?';

    return Text(
      textToShow,
      style: TextStyle(
        color: isMuted ? colorScheme.onSurfaceVariant : colorScheme.onSurface,
        fontSize: widget.size * 0.38,
        fontWeight: FontWeight.w500,
      ),
    );
  }
}