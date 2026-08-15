library;

import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/constants/app_colors.dart';
import '../../settings/controllers/icon_settings_controller.dart';

/// Minimal list tile for an installed app with long press support
class AppListTile extends ConsumerWidget {
  const AppListTile({
    required this.name,
    required this.packageName,
    required this.onTap,
    this.icon,
    this.onLongPress,
    super.key,
  });

  final String name;
  final String packageName;
  final Uint8List? icon;
  final VoidCallback onTap;
  final VoidCallback? onLongPress;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isGrayscale = ref.watch(grayscaleIconProvider);

    return InkWell(
      onTap: onTap,
      onLongPress: onLongPress,
      splashColor: AppColors.outline.withValues(alpha: 0.1),
      highlightColor: AppColors.outline.withValues(alpha: 0.05),
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
        child: Row(
          children: [
            _buildIcon(isGrayscale),
            const SizedBox(width: 14),
            Expanded(
              child: Text(
                name,
                style: TextStyle(
                  color: isGrayscale
                      ? AppColors.text.withValues(alpha: 0.8)
                      : AppColors.text,
                  fontSize: 15,
                  fontWeight: FontWeight.w400,
                  letterSpacing: 0.2,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            Icon(
              Icons.chevron_right_rounded,
              size: 18,
              color: AppColors.text.withValues(alpha: 0.15),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildIcon(bool isGrayscale) {
    if (icon != null && icon!.isNotEmpty) {
      return RepaintBoundary(
        child: ClipRRect(
          borderRadius: BorderRadius.circular(10),
          child: ColorFiltered(
            colorFilter: isGrayscale
                ? const ColorFilter.matrix(<double>[
              0.2126, 0.7152, 0.0722, 0, 0,
              0.2126, 0.7152, 0.0722, 0, 0,
              0.2126, 0.7152, 0.0722, 0, 0,
              0,      0,      0,      1, 0,
            ])
                : const ColorFilter.mode(
              Colors.transparent,
              BlendMode.dst,
            ),
            child: Image.memory(
              icon!,
              width: 44,
              height: 44,
              fit: BoxFit.cover,
              gaplessPlayback: true,
              errorBuilder: (_, _, _) => _buildFallbackIcon(isGrayscale),
            ),
          ),
        ),
      );
    }

    return _buildFallbackIcon(isGrayscale);
  }

  Widget _buildFallbackIcon(bool isGrayscale) {
    final color = isGrayscale
        ? AppColors.text.withValues(alpha: 0.3)
        : AppColors.outline;

    return Container(
      width: 44,
      height: 44,
      decoration: BoxDecoration(
        border: Border.all(
          color: color,
          width: 1.2,
        ),
        borderRadius: BorderRadius.circular(10),
        color: isGrayscale
            ? AppColors.text.withValues(alpha: 0.05)
            : Colors.transparent,
      ),
      alignment: Alignment.center,
      child: Text(
        name.isNotEmpty ? name[0].toUpperCase() : '?',
        style: TextStyle(
          color: isGrayscale
              ? AppColors.text.withValues(alpha: 0.4)
              : AppColors.text.withValues(alpha: 0.6),
          fontSize: 18,
          fontWeight: FontWeight.w300,
        ),
      ),
    );
  }
}