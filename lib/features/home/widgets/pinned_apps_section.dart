// lib/features/launcher/widgets/pinned_apps_section.dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:launcher/core/constants/app_colors.dart';
import 'package:launcher/features/launcher/controllers/app_resize_controller.dart';
import 'package:launcher/features/launcher/controllers/launcher_layout_controller.dart';
import 'package:launcher/features/launcher/models/app_model.dart';
import 'package:launcher/features/launcher/controllers/favorites_controller.dart';
import 'package:launcher/features/launcher/widgets/free_form_launcher.dart';
import 'empty_state.dart';

class PinnedAppsSection extends ConsumerStatefulWidget {
  final List<AppModel> pinnedApps;
  final bool isLoading;
  final Function(String) onAppTap;

  const PinnedAppsSection({
    super.key,
    required this.pinnedApps,
    required this.isLoading,
    required this.onAppTap,
  });

  @override
  ConsumerState<PinnedAppsSection> createState() => _PinnedAppsSectionState();
}

class _PinnedAppsSectionState extends ConsumerState<PinnedAppsSection> {
  bool _isResizeMode = false;

  @override
  Widget build(BuildContext context) {
    final layoutNotifier = ref.read(launcherLayoutProvider.notifier);
    final layoutState = ref.watch(launcherLayoutProvider);
    final resizeController = ref.read(appResizeControllerProvider);

    if (widget.isLoading) {
      return const Center(
        child: SizedBox(
          width: 28,
          height: 28,
          child: CircularProgressIndicator(
            strokeWidth: 2.5,
            color: AppColors.primary,
          ),
        ),
      );
    }

    if (widget.pinnedApps.isEmpty) {
      return const EmptyState();
    }

    // Initialize default layouts for apps that don't have one yet
    WidgetsBinding.instance.addPostFrameCallback((_) {
      for (final app in widget.pinnedApps) {
        if (!layoutState.layouts.containsKey(app.packageName)) {
          layoutNotifier.setDefaultLayout(app.packageName);
        }
      }
    });

    return Column(
      children: [
        // Resize mode toggle button
        if (widget.pinnedApps.isNotEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 4.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '${widget.pinnedApps.length} pinned apps',
                  style: const TextStyle(
                    color: Colors.white54,
                    fontSize: 12,
                  ),
                ),
                IconButton(
                  icon: Icon(
                    _isResizeMode ? Icons.check_circle_outline : Icons.aspect_ratio,
                    color: _isResizeMode ? Colors.blueAccent : Colors.white54,
                    size: 22,
                  ),
                  onPressed: () {
                    setState(() {
                      _isResizeMode = !_isResizeMode;
                      if (!_isResizeMode) {
                        resizeController.exitResizing();
                      }
                    });
                  },
                  tooltip: _isResizeMode ? 'Exit Resize Mode' : 'Enter Resize Mode',
                ),
              ],
            ),
          ),

        // Free-form launcher with onAppDoubleTap callback
        Expanded(
          child: FreeFormLauncher(
            apps: widget.pinnedApps,
            onAppTap: widget.onAppTap,
            onAppDoubleTap: (app) {
              _showAppOptions(context, app);
            },
            isResizeMode: _isResizeMode,
          ),
        ),
      ],
    );
  }

  void _showAppOptions(BuildContext context, AppModel app) async {
    final favoritesNotifier = ref.read(favoritesProvider.notifier);
    final resizeController = ref.read(appResizeControllerProvider);

    final selected = await showMenu<String>(
      context: context,
      position: const RelativeRect.fromLTRB(100, 100, 0, 0),
      color: const Color(0xFF1A1A1A),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: Colors.white.withValues(alpha: 0.1)),
      ),
      items: [
        PopupMenuItem<String>(
          enabled: false,
          child: Text(
            app.name,
            style: const TextStyle(
              color: AppColors.text,
              fontSize: 14,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        const PopupMenuDivider(),
        const PopupMenuItem<String>(
          value: 'open',
          child: Row(
            children: [
              Icon(Icons.open_in_new_rounded, color: Colors.white70, size: 20),
              SizedBox(width: 12),
              Text('Open', style: TextStyle(color: AppColors.text, fontSize: 13)),
            ],
          ),
        ),
        const PopupMenuItem<String>(
          value: 'resize',
          child: Row(
            children: [
              Icon(Icons.aspect_ratio_rounded, color: Colors.white70, size: 20),
              SizedBox(width: 12),
              Text('Resize', style: TextStyle(color: AppColors.text, fontSize: 13)),
            ],
          ),
        ),
        const PopupMenuItem<String>(
          value: 'info',
          child: Row(
            children: [
              Icon(Icons.info_outline_rounded, color: Colors.white70, size: 20),
              SizedBox(width: 12),
              Text('App Info', style: TextStyle(color: AppColors.text, fontSize: 13)),
            ],
          ),
        ),
        const PopupMenuItem<String>(
          value: 'remove',
          child: Row(
            children: [
              Icon(Icons.push_pin_outlined, color: Colors.redAccent, size: 20),
              SizedBox(width: 12),
              Text('Remove from Favorites', style: TextStyle(color: Colors.redAccent, fontSize: 13)),
            ],
          ),
        ),
      ],
    );

    if (!context.mounted) return;

    switch (selected) {
      case 'open':
        widget.onAppTap(app.packageName);
        break;
      case 'resize':
        resizeController.startResizing(app.packageName);
        setState(() {
          _isResizeMode = true;
        });
        break;
      case 'info':
      // Show app info dialog
        break;
      case 'remove':
        favoritesNotifier.toggleFavorite(app.packageName);
        break;
    }
  }
}