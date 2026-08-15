import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:launcher/features/settings/controllers/icon_settings_controller.dart';
import '../../../core/constants/app_colors.dart';
import '../../app_drawer/controllers/app_drawer_controller.dart';
import '../controllers/folders_controller.dart';
import '../models/folder_model.dart'; // Adjust path if needed

class FolderCardWidget extends ConsumerWidget {
  final FolderModel folder;
  final Color color;
  final VoidCallback onTap;

  const FolderCardWidget({
    super.key,
    required this.folder,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final drawerState = ref.watch(appDrawerControllerProvider);
    final appMap = {for (var app in drawerState.allApps) app.packageName: app};
    final previewApps = folder.packageNames
        .where((pkg) => appMap.containsKey(pkg))
        .map((pkg) => appMap[pkg]!)
        .take(4)
        .toList();
    final isGrayscale = ref.watch(grayscaleIconProvider);

    return DragTarget<String>(
      onWillAcceptWithDetails: (details) => !folder.packageNames.contains(details.data),
      onAcceptWithDetails: (details) {
        ref.read(foldersProvider.notifier).addAppToFolder(folder.id, details.data);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('App added to "${folder.name}"'),
            behavior: SnackBarBehavior.floating,
            duration: const Duration(seconds: 2),
          ),
        );
      },
      builder: (context, candidateData, rejectedData) {
        final isHovered = candidateData.isNotEmpty;

        return Dismissible(
          key: Key(folder.id),
          direction: DismissDirection.endToStart,
          // Full swipe threshold set kele aahe (1.0 mhanje full drag karav lagel)
          dismissThresholds: const {DismissDirection.endToStart: 0.8},
          background: Container(
            alignment: Alignment.centerRight,
            padding: const EdgeInsets.only(right: 24),
            decoration: BoxDecoration(
              color: Colors.red.withValues(alpha: 0.2),
              borderRadius: BorderRadius.circular(20),
            ),
            child: const Icon(Icons.delete_outline, color: Colors.red, size: 28),
          ),
          onDismissed: (direction) {
            ref.read(foldersProvider.notifier).deleteFolder(folder.id);
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('Folder "${folder.name}" deleted'),
                behavior: SnackBarBehavior.floating,
                duration: const Duration(seconds: 2),
              ),
            );
          },
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            decoration: BoxDecoration(
              color: isHovered
                  ? color.withValues(alpha: 0.15)
                  : Colors.white.withValues(alpha: 0.04),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: isHovered ? color : Colors.white.withValues(alpha: 0.08),
                width: isHovered ? 1.5 : 1,
              ),
              boxShadow: [
                if (isHovered)
                  BoxShadow(
                    color: color.withValues(alpha: 0.3),
                    blurRadius: 12,
                    spreadRadius: 2,
                  ),
              ],
            ),
            child: Material(
              color: Colors.transparent,
              borderRadius: BorderRadius.circular(20),
              child: InkWell(
                borderRadius: BorderRadius.circular(20),
                onTap: onTap,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
                  child: Row(
                    children: [
                      Container(
                        width: 52,
                        height: 52,
                        decoration: BoxDecoration(
                          color: color.withValues(alpha: 0.15),
                          shape: BoxShape.circle,
                          border: Border.all(color: color.withValues(alpha: 0.3), width: 1),
                        ),
                        child: previewApps.isEmpty
                            ? Icon(Icons.folder_special_outlined, color: color, size: 26)
                            : ClipOval(
                          child: Padding(
                            padding: const EdgeInsets.all(8.0),
                            child: GridView.count(
                              crossAxisCount: previewApps.length > 1 ? 2 : 1,
                              mainAxisSpacing: 2,
                              crossAxisSpacing: 2,
                              physics: const NeverScrollableScrollPhysics(),
                              children: previewApps.map((app) {
                                return _buildAppIcon(app.icon, isGrayscale, size: 16);
                              }).toList(),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              folder.name,
                              style: const TextStyle(
                                color: AppColors.text,
                                fontWeight: FontWeight.bold,
                                fontSize: 17,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              '${folder.packageNames.length} Apps Inside',
                              style: TextStyle(
                                color: AppColors.text.withValues(alpha: 0.5),
                                fontSize: 13,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Icon(
                        Icons.chevron_right,
                        color: AppColors.text.withValues(alpha: 0.4),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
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