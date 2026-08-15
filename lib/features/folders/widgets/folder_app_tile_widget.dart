import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:launcher/features/launcher/models/app_model.dart';
import 'package:launcher/features/settings/controllers/icon_settings_controller.dart';
import '../../../core/constants/app_colors.dart';
import '../../app_drawer/controllers/app_drawer_controller.dart';
import '../controllers/folders_controller.dart';

class FolderAppTileWidget extends ConsumerWidget {
  final AppModel app;
  final String folderId;

  const FolderAppTileWidget({
    super.key,
    required this.app,
    required this.folderId,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isGrayscale = ref.watch(grayscaleIconProvider);
    final drawerController = ref.read(appDrawerControllerProvider.notifier);

    return LongPressDraggable<String>(
      data: app.packageName,
      feedback: Material(
        color: Colors.transparent,
        child: Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: Colors.black54,
            borderRadius: BorderRadius.circular(16),
          ),
          child: _buildAppIcon(app.icon, isGrayscale, size: 48),
        ),
      ),
      childWhenDragging: Opacity(
        opacity: 0.4,
        child: _buildTileContainer(app, isGrayscale, context, ref, isDragging: true),
      ),
      child: Dismissible(
        key: Key(app.packageName),
        direction: DismissDirection.endToStart,
        dismissThresholds: const {DismissDirection.endToStart: 0.8}, // Full swipe requirement
        background: Container(
          alignment: Alignment.centerRight,
          padding: const EdgeInsets.only(right: 20),
          decoration: BoxDecoration(
            color: Colors.red.withValues(alpha: 0.2),
            borderRadius: BorderRadius.circular(12),
          ),
          child: const Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              Text('Remove', style: TextStyle(color: Colors.redAccent, fontWeight: FontWeight.bold)),
              SizedBox(width: 8),
              Icon(Icons.remove_circle_outline, color: Colors.redAccent, size: 24),
            ],
          ),
        ),
        onDismissed: (direction) {
          ref.read(foldersProvider.notifier).removeAppFromFolder(folderId, app.packageName);
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('${app.name} removed from folder'),
              behavior: SnackBarBehavior.floating,
              duration: const Duration(seconds: 2),
            ),
          );
        },
        child: _buildTileContainer(app, isGrayscale, context, ref, onTap: () {
          Navigator.pop(context);
          drawerController.launchApp(app.packageName);
        }),
      ),
    );
  }

  Widget _buildTileContainer(AppModel app, bool isGrayscale, BuildContext context, WidgetRef ref, {VoidCallback? onTap, bool isDragging = false}) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.03),
        borderRadius: BorderRadius.circular(12),
      ),
      child: ListTile(
        leading: _buildAppIcon(app.icon, isGrayscale, size: 40),
        title: Text(
          app.name,
          style: const TextStyle(
            color: AppColors.text,
            fontWeight: FontWeight.w600,
          ),
        ),
        onTap: onTap,
      ),
    );
  }

  Widget _buildAppIcon(dynamic iconBytes, bool isGrayscale, {double size = 40}) {
    Widget iconWidget;
    if (iconBytes != null) {
      iconWidget = Image.memory(iconBytes, width: size, height: size, fit: BoxFit.cover);
      if (isGrayscale) {
        iconWidget = ColorFiltered(
          colorFilter: const ColorFilter.matrix(<double>[
            0.2126, 0.7152, 0.0722, 0, 0,
            0.2126, 0.7152, 0.0722, 0, 0,
            0.2126, 0.7152, 0.0722, 0, 0,
            0,      0,      0,      1, 0,
          ]),
          child: iconWidget,
        );
      }
    } else {
      iconWidget = Icon(Icons.android, color: Colors.white, size: size);
    }
    return iconWidget;
  }
}