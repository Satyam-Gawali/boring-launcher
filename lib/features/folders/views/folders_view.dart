// lib/features/folders/views/folders_view.dart

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:launcher/features/folders/widgets/folder_app_tile_widget.dart';
import 'package:launcher/features/folders/widgets/folder_card_widget.dart';
import 'package:launcher/features/settings/controllers/icon_settings_controller.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/widgets/app_scaffold.dart';
import '../../app_drawer/controllers/app_drawer_controller.dart';
import '../../app_drawer/widgets/alphabet_scrollbar.dart';
import '../controllers/folders_controller.dart';
import '../models/folder_model.dart';

class FoldersView extends ConsumerStatefulWidget {
  final PageController? pageController;

  const FoldersView({super.key, this.pageController});

  @override
  ConsumerState<FoldersView> createState() => _FoldersViewState();
}

class _FoldersViewState extends ConsumerState<FoldersView> {
  final TextEditingController _folderNameController = TextEditingController();
  final TextEditingController _searchController = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  String _searchQuery = '';

  @override
  void dispose() {
    _folderNameController.dispose();
    _searchController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final folders = ref.watch(foldersProvider);

    return AppScaffold(
      appBar: AppBar(
        title: const Text(
          'Folders & Groups',
          style: TextStyle(fontWeight: FontWeight.bold, letterSpacing: 0.5),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_forward, color: AppColors.primary),
          tooltip: 'Back to Home',
          onPressed: () {
            if (widget.pageController != null && widget.pageController!.hasClients) {
              widget.pageController!.animateToPage(
                1,
                duration: const Duration(milliseconds: 300),
                curve: Curves.easeInOutCubic,
              );
            }
          },
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.create_new_folder_outlined, color: AppColors.primary),
            tooltip: 'Create Folder',
            onPressed: () => _showCreateFolderDialog(context, ref),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: Column(
        children: [
          _buildSearchField(),
          Expanded(
            child: Builder(
              builder: (context) {
                final drawerState = ref.watch(appDrawerControllerProvider);
                final appMap = {for (var app in drawerState.allApps) app.packageName: app};

                // Folders filtering logic
                final filteredFolders = folders.where((folder) {
                  if (_searchQuery.isEmpty) return true;
                  if (folder.name.toLowerCase().contains(_searchQuery)) return true;

                  for (var pkg in folder.packageNames) {
                    final app = appMap[pkg];
                    if (app != null && app.name.toLowerCase().contains(_searchQuery)) {
                      return true;
                    }
                  }
                  return false;
                }).toList();

                // Folders alphabetical sort
                filteredFolders.sort((a, b) => a.name.compareTo(b.name));

                if (folders.isEmpty) {
                  return _buildEmptyState(
                    icon: Icons.folder_off_outlined,
                    title: 'No folders created yet',
                    subtitle: 'Tap the top-right icon to organize your apps',
                  );
                }

                if (filteredFolders.isEmpty) {
                  return _buildEmptyState(
                    icon: Icons.search_off_rounded,
                    title: 'No matching folders found',
                  );
                }

                return ListView.separated(
                  controller: _scrollController,
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
                  physics: const BouncingScrollPhysics(),
                  itemCount: filteredFolders.length,
                  separatorBuilder: (context, index) => const SizedBox(height: 14),
                  itemBuilder: (context, index) {
                    final folder = filteredFolders[index];
                    return FolderCardWidget(
                      key: ValueKey(folder.id),
                      folder: folder,
                      color: _getFolderColor(index),
                      onTap: () => _showFolderDetailSheet(context, ref, folder),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchField() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
      child: TextField(
        controller: _searchController,
        onChanged: (value) => setState(() => _searchQuery = value.toLowerCase().trim()),
        style: const TextStyle(color: AppColors.text, fontSize: 15),
        decoration: InputDecoration(
          hintText: 'Search folders or apps inside...',
          hintStyle: TextStyle(color: AppColors.text.withValues(alpha: 0.35)),
          prefixIcon: Icon(Icons.search, color: AppColors.text.withValues(alpha: 0.4)),
          suffixIcon: _searchQuery.isNotEmpty
              ? IconButton(
            icon: Icon(Icons.clear, color: AppColors.text.withValues(alpha: 0.4)),
            onPressed: () {
              _searchController.clear();
              setState(() => _searchQuery = '');
            },
          )
              : null,
          filled: true,
          fillColor: Colors.white.withValues(alpha: 0.04),
          contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: BorderSide(color: Colors.white.withValues(alpha: 0.08)),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: BorderSide(color: Colors.white.withValues(alpha: 0.08)),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: const BorderSide(color: AppColors.primary, width: 1.5),
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyState({required IconData icon, required String title, String? subtitle}) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 64, color: AppColors.text.withValues(alpha: 0.2)),
          const SizedBox(height: 16),
          Text(
            title,
            style: TextStyle(
              color: AppColors.text.withValues(alpha: 0.6),
              fontSize: 18,
              fontWeight: FontWeight.w600,
            ),
          ),
          if (subtitle != null) ...[
            const SizedBox(height: 8),
            Text(
              subtitle,
              style: TextStyle(
                color: AppColors.text.withValues(alpha: 0.35),
                fontSize: 14,
              ),
            ),
          ],
        ],
      ),
    );
  }

  // Minimalist / Clean dark shades instead of bright colors
  Color _getFolderColor(int index) {
    const subtleShades = [
      Color(0xFF222222),
      Color(0xFF262626),
      Color(0xFF2A2A2A),
      Color(0xFF1E2226),
      Color(0xFF232529),
    ];
    return subtleShades[index % subtleShades.length];
  }

  void _showFolderDetailSheet(BuildContext context, WidgetRef ref, FolderModel folder) {
    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF161616),
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) {
        return DraggableScrollableSheet(
          initialChildSize: 0.6,
          minChildSize: 0.4,
          maxChildSize: 0.85,
          expand: false,
          builder: (context, scrollController) {
            return Consumer(
              builder: (context, ref, child) {
                final foldersList = ref.watch(foldersProvider);
                final currentFolder = foldersList.firstWhere(
                      (f) => f.id == folder.id,
                  orElse: () => folder,
                );

                final drawerState = ref.watch(appDrawerControllerProvider);
                final appMap = {for (var app in drawerState.allApps) app.packageName: app};
                final folderApps = currentFolder.packageNames
                    .where((pkg) => appMap.containsKey(pkg))
                    .map((pkg) => appMap[pkg]!)
                    .toList();

                return Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildBottomSheetHandle(),
                      const SizedBox(height: 16),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            currentFolder.name,
                            style: const TextStyle(
                              color: AppColors.text,
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          IconButton(
                            icon: const Icon(Icons.add_circle_outline, color: AppColors.primary),
                            tooltip: 'Add Apps to Folder',
                            onPressed: () {
                              Navigator.pop(context);
                              _showAddAppsDialog(context, ref, currentFolder);
                            },
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        '${folderApps.length} applications in this group',
                        style: TextStyle(
                          color: AppColors.text.withValues(alpha: 0.5),
                          fontSize: 13,
                        ),
                      ),
                      const Divider(height: 24, color: Colors.white12),
                      Expanded(
                        child: folderApps.isEmpty
                            ? Center(
                          child: Text(
                            'No apps in this folder yet.\nTap "+" to add apps.',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: AppColors.text.withValues(alpha: 0.4),
                              fontSize: 15,
                            ),
                          ),
                        )
                            : ListView.separated(
                          controller: scrollController,
                          itemCount: folderApps.length,
                          separatorBuilder: (context, index) => const SizedBox(height: 8),
                          itemBuilder: (context, index) {
                            final app = folderApps[index];
                            return FolderAppTileWidget(
                              app: app,
                              folderId: currentFolder.id,
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                );
              },
            );
          },
        );
      },
    );
  }

  Widget _buildBottomSheetHandle() {
    return Center(
      child: Container(
        width: 40,
        height: 4,
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.2),
          borderRadius: BorderRadius.circular(2),
        ),
      ),
    );
  }

  void _showCreateFolderDialog(BuildContext context, WidgetRef ref) {
    _folderNameController.clear();
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF1E1E1E),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text(
          'Create New Folder',
          style: TextStyle(color: AppColors.text, fontWeight: FontWeight.bold),
        ),
        content: TextField(
          controller: _folderNameController,
          autofocus: true,
          style: const TextStyle(color: AppColors.text),
          decoration: InputDecoration(
            hintText: 'e.g. Social, Banking, Work',
            hintStyle: TextStyle(color: AppColors.text.withValues(alpha: 0.3)),
            enabledBorder: UnderlineInputBorder(
              borderSide: BorderSide(color: Colors.white.withValues(alpha: 0.2)),
            ),
            focusedBorder: const UnderlineInputBorder(
              borderSide: BorderSide(color: AppColors.primary),
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel', style: TextStyle(color: Colors.grey)),
          ),
          TextButton(
            onPressed: () {
              final name = _folderNameController.text;
              if (name.isNotEmpty) {
                ref.read(foldersProvider.notifier).createFolder(name);
                Navigator.pop(context);
              }
            },
            child: const Text('Create', style: TextStyle(color: AppColors.primary)),
          ),
        ],
      ),
    );
  }

  void _showAddAppsDialog(BuildContext context, WidgetRef ref, FolderModel folder) {
    final TextEditingController addSearchController = TextEditingController();
    final ScrollController addScrollController = ScrollController();
    String addSearchQuery = '';

    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF161616),
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return DraggableScrollableSheet(
              initialChildSize: 0.75,
              minChildSize: 0.4,
              maxChildSize: 0.9,
              expand: false,
              builder: (context, scrollController) {
                return Consumer(
                  builder: (context, ref, child) {
                    final foldersList = ref.watch(foldersProvider);
                    final currentFolder = foldersList.firstWhere(
                          (f) => f.id == folder.id,
                      orElse: () => folder,
                    );

                    final drawerState = ref.watch(appDrawerControllerProvider);
                    final isGrayscale = ref.watch(grayscaleIconProvider);

                    final availableApps = drawerState.allApps
                        .where((app) => !currentFolder.packageNames.contains(app.packageName))
                        .where((app) {
                      if (addSearchQuery.isEmpty) return true;
                      return app.name.toLowerCase().contains(addSearchQuery) ||
                          app.packageName.toLowerCase().contains(addSearchQuery);
                    })
                        .toList();

                    // Alphabetical sort for apps inside add dialog
                    availableApps.sort((a, b) => a.name.compareTo(b.name));

                    // Available alphabets for the scrollbar
                    final availableAlphabet = availableApps
                        .map((app) => app.name.isNotEmpty ? app.name[0].toUpperCase() : '')
                        .where((char) => char.isNotEmpty)
                        .toSet()
                        .toList()
                      ..sort();

                    return Padding(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildBottomSheetHandle(),
                          const SizedBox(height: 16),
                          const Text(
                            'Select App to Add',
                            style: TextStyle(
                              color: AppColors.text,
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 12),
                          _buildAddSearchField(addSearchController, setModalState, (val) {
                            addSearchQuery = val;
                          }),
                          const SizedBox(height: 12),
                          Expanded(
                            child: availableApps.isEmpty
                                ? Center(
                              child: Text(
                                'No apps found',
                                style: TextStyle(color: AppColors.text.withValues(alpha: 0.4)),
                              ),
                            )
                                : Row(
                              children: [
                                Expanded(
                                  child: ListView.separated(
                                    controller: addScrollController,
                                    itemCount: availableApps.length,
                                    separatorBuilder: (context, index) => const SizedBox(height: 8),
                                    itemBuilder: (context, index) {
                                      final app = availableApps[index];
                                      return ListTile(
                                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                        tileColor: Colors.white.withValues(alpha: 0.03),
                                        leading: _buildAppIcon(app.icon, isGrayscale, size: 36),
                                        title: Text(
                                          app.name,
                                          style: const TextStyle(color: AppColors.text, fontWeight: FontWeight.w600),
                                        ),
                                        trailing: const Icon(Icons.add_circle_outline, color: AppColors.primary),
                                        onTap: () {
                                          ref.read(foldersProvider.notifier).addAppToFolder(currentFolder.id, app.packageName);
                                        },
                                      );
                                    },
                                  ),
                                ),

                                // 🔤 Alphabet Scrollbar added here in Add Apps Dialog
                                if (addSearchQuery.isEmpty && availableAlphabet.length > 1)
                                  Padding(
                                    padding: const EdgeInsets.only(left: 4),
                                    child: AlphabetScrollbar(
                                      alphabet: availableAlphabet,
                                      onLetterSelected: (letter) {
                                        final index = availableApps.indexWhere(
                                              (app) => app.name.toUpperCase().startsWith(letter),
                                        );
                                        if (index != -1) {
                                          final estimatedOffset = index * 64.0; // Tile height approx
                                          addScrollController.animateTo(
                                            estimatedOffset.clamp(0.0, addScrollController.position.maxScrollExtent),
                                            duration: const Duration(milliseconds: 200),
                                            curve: Curves.easeInOut,
                                          );
                                        }
                                      },
                                    ),
                                  ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                );
              },
            );
          },
        );
      },
    );
  }

  Widget _buildAddSearchField(
      TextEditingController controller,
      StateSetter setModalState,
      ValueChanged<String> onChanged,
      ) {
    return TextField(
      controller: controller,
      onChanged: (value) => setModalState(() => onChanged(value.toLowerCase().trim())),
      style: const TextStyle(color: AppColors.text, fontSize: 14),
      decoration: InputDecoration(
        hintText: 'Search apps to add...',
        hintStyle: TextStyle(color: AppColors.text.withValues(alpha: 0.35)),
        prefixIcon: Icon(Icons.search, color: AppColors.text.withValues(alpha: 0.4)),
        filled: true,
        fillColor: Colors.white.withValues(alpha: 0.04),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: Colors.white.withValues(alpha: 0.08)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: Colors.white.withValues(alpha: 0.08)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: AppColors.primary, width: 1.5),
        ),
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