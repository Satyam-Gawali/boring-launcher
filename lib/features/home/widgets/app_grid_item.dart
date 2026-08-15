import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/widgets/base_app_icon.dart';
import '../../launcher/models/app_model.dart';

/// Grid item for the launcher.
///
/// The outer layout remains fixed:
/// - Padding stays fixed
/// - Label size stays fixed
/// - Label gap stays fixed
/// - Only the visual icon scales
class AppGridItem extends ConsumerWidget {
  final AppModel app;
  final VoidCallback? onTap;
  final VoidCallback? onDoubleTap;
  final bool isGrayscale;

  /// Visual scale of the icon.
  ///
  /// This changes only the icon's visual size.
  /// It does NOT change the grid item's layout size.
  final double iconScale;

  /// Optional constraints to control the item size.
  /// If not provided, the widget will use LayoutBuilder.
  final BoxConstraints? constraints;

  const AppGridItem({
    super.key,
    required this.app,
    this.onTap,
    this.onDoubleTap,
    this.isGrayscale = false,
    this.iconScale = 1.0,
    this.constraints,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // If constraints are provided, use them directly
    if (constraints != null) {
      return _buildWithConstraints(constraints!);
    }

    // Otherwise, use LayoutBuilder to get constraints
    return LayoutBuilder(
      builder: (context, constraints) {
        return _buildWithConstraints(constraints);
      },
    );
  }

  Widget _buildWithConstraints(BoxConstraints constraints) {
    // ------------------------------------------------------------
    // Fixed layout values
    // ------------------------------------------------------------

    const double horizontalPadding = 4.0;
    const double verticalPadding = 4.0;

    const double fixedFontSize = 12.0;
    const double labelGap = 4.0;

    const double labelHeight = fixedFontSize * 1.4;

    // ------------------------------------------------------------
    // Calculate the maximum space available for the icon.
    //
    // Padding + icon + gap + label must ALWAYS fit inside
    // the available grid cell.
    // ------------------------------------------------------------

    final availableHeight = constraints.maxHeight.isFinite
        ? constraints.maxHeight
        : 56.0;

    final availableWidth = constraints.maxWidth.isFinite
        ? constraints.maxWidth
        : 56.0;

    final maxIconSlotHeight =
        availableHeight -
            (verticalPadding * 2) -
            labelGap -
            labelHeight;

    final maxIconSlotWidth =
        availableWidth -
            (horizontalPadding * 2);

    final iconSlotSize = maxIconSlotHeight
        .clamp(0.0, maxIconSlotWidth)
        .clamp(0.0, double.infinity);

    // ------------------------------------------------------------
    // Visual scale (clamp within the recommended range: 0.6 -> 1.4)
    // ------------------------------------------------------------
    final safeScale = iconScale.clamp(0.6, 1.4);

    final mainContent = Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: horizontalPadding,
        vertical: verticalPadding,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.max,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // ==================================================
          // FIXED ICON SLOT
          // ==================================================
          SizedBox(
            width: iconSlotSize,
            height: iconSlotSize,
            child: Center(
              child: BaseAppIcon(
                iconBytes: app.icon,
                fallbackIconData: Icons.apps_rounded,
                fallbackText: app.name,
                size: iconSlotSize,
                iconScale: safeScale,
                borderRadius: iconSlotSize * 0.24,
                displayMode: isGrayscale
                    ? IconDisplayMode.grayscale
                    : IconDisplayMode.normal,
                semanticLabel: app.name,
              ),
            ),
          ),

          // ==================================================
          // FIXED GAP
          // ==================================================
          const SizedBox(height: labelGap),

          // ==================================================
          // FIXED LABEL
          // ==================================================
          SizedBox(
            height: labelHeight,
            width: double.infinity,
            child: Text(
              app.name,
              maxLines: 1,
              textAlign: TextAlign.center,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: isGrayscale
                    ? AppColors.text.withValues(alpha: 0.5)
                    : AppColors.text.withValues(alpha: 0.85),
                fontSize: fixedFontSize,
                fontWeight: FontWeight.w400,
                letterSpacing: 0.2,
              ),
            ),
          ),
        ],
      ),
    );

    if (onTap == null && onDoubleTap == null) {
      return ClipRect(child: mainContent);
    }

    return ClipRect(
      child: InkWell(
        onTap: onTap,
        onDoubleTap: onDoubleTap,
        borderRadius: BorderRadius.circular(16),
        child: mainContent,
      ),
    );
  }
}