// lib/features/settings/views/settings_screen.dart

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/widgets/app_scaffold.dart';
import '../../app_drawer/controllers/app_drawer_controller.dart';
import '../../app_drawer/widgets/alphabet_scrollbar.dart';
import '../../launcher/controllers/favorites_controller.dart';
import '../../launcher/models/app_model.dart';
import '../controllers/icon_settings_controller.dart';

/// Grayscale Color Filter matrix constant
const List<double> _grayscaleMatrix = <double>[
  0.2126, 0.7152, 0.0722, 0, 0,
  0.2126, 0.7152, 0.0722, 0, 0,
  0.2126, 0.7152, 0.0722, 0, 0,
  0,      0,      0,      1, 0,
];

/// Launcher settings view for configuring pinned apps and default behaviors.
class SettingsScreen extends ConsumerStatefulWidget {
  /// Creates a [SettingsScreen].
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  final TextEditingController _searchController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  String _searchQuery = '';

  @override
  void dispose() {
    _searchController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final drawerState = ref.watch(appDrawerControllerProvider);
    final favoritePackages = ref.watch(favoritesProvider);
    final favoritesNotifier = ref.read(favoritesProvider.notifier);
    final isGrayscale = ref.watch(grayscaleIconProvider);

    final Map<String, AppModel> appMap = {
      for (final app in drawerState.allApps) app.packageName: app,
    };

    final filteredApps = drawerState.allApps.where((app) {
      if (_searchQuery.isEmpty) return true;
      return app.name.toLowerCase().contains(_searchQuery) ||
          app.packageName.toLowerCase().contains(_searchQuery);
    }).toList();

    filteredApps.sort((a, b) => a.name.compareTo(b.name));

    final availableAlphabet = filteredApps
        .map((app) => app.name.isNotEmpty ? app.name[0].toUpperCase() : '')
        .where((char) => char.isNotEmpty)
        .toSet()
        .toList()
      ..sort();

    return AppScaffold(
      appBar: AppBar(
        title: const Text('Settings'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppColors.primary),
          onPressed: () => Navigator.of(context).maybePop(),
        ),
      ),
      body: Stack(
        children: [
          ListView(
            controller: _scrollController,
            padding: const EdgeInsets.fromLTRB(16, 16, 36, 16),
            children: [
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 8),
                child: Text(
                  'APPEARANCE',
                  style: TextStyle(
                    color: AppColors.primary,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 1.5,
                  ),
                ),
              ),
              SwitchListTile(
                activeThumbColor: AppColors.primary,
                contentPadding: EdgeInsets.zero,
                title: const Text(
                  'Monochrome / Grayscale Icons',
                  style: TextStyle(color: AppColors.text, fontSize: 15),
                ),
                subtitle: Text(
                  'Render app icons in black & white for minimal aesthetic',
                  style: TextStyle(
                    color: AppColors.text.withValues(alpha: 0.5),
                    fontSize: 12,
                  ),
                ),
                value: isGrayscale,
                onChanged: (val) {
                  ref.read(grayscaleIconProvider.notifier).state = val;
                },
              ),

              const Divider(height: 32),

              const Padding(
                padding: EdgeInsets.symmetric(vertical: 8),
                child: Text(
                  'PINNED APPS',
                  style: TextStyle(
                    color: AppColors.primary,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 1.5,
                  ),
                ),
              ),
              if (favoritePackages.isEmpty)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 8),
                  child: Text(
                    'No pinned apps. Select apps below to add them to your home screen.',
                    style: TextStyle(color: Colors.grey, fontSize: 13),
                  ),
                )
              else
                ReorderableListView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: favoritePackages.length,
                  onReorder: (oldIndex, newIndex) {
                    favoritesNotifier.reorder(oldIndex, newIndex);
                  },
                  itemBuilder: (context, index) {
                    final pkg = favoritePackages[index];
                    final app = appMap[pkg];
                    final name = app?.name ?? pkg;

                    return ListTile(
                      key: ValueKey(pkg),
                      contentPadding: EdgeInsets.zero,
                      leading: app?.icon != null && app!.icon!.isNotEmpty
                          ? ClipRRect(
                        borderRadius: BorderRadius.circular(6),
                        child: ColorFiltered(
                          colorFilter: isGrayscale
                              ? const ColorFilter.matrix(_grayscaleMatrix)
                              : const ColorFilter.mode(
                            Colors.transparent,
                            BlendMode.dst,
                          ),
                          child: Image.memory(
                            app.icon!,
                            width: 32,
                            height: 32,
                            cacheWidth: 64,
                            cacheHeight: 64,
                            fit: BoxFit.cover,
                          ),
                        ),
                      )
                          : null,
                      title: Text(
                        name,
                        style: const TextStyle(color: AppColors.text),
                      ),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                            icon: const Icon(Icons.close, color: Colors.grey),
                            onPressed: () =>
                                favoritesNotifier.toggleFavorite(pkg),
                          ),
                          const Icon(Icons.drag_handle, color: Colors.grey),
                        ],
                      ),
                    );
                  },
                ),

              const Divider(height: 32),

              const Padding(
                padding: EdgeInsets.symmetric(vertical: 8),
                child: Text(
                  'ALL INSTALLED APPS',
                  style: TextStyle(
                    color: AppColors.primary,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 1.5,
                  ),
                ),
              ),

              // 🔍 SEARCH FIELD FOR ALL INSTALLED APPS
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: TextField(
                  controller: _searchController,
                  onChanged: (value) => setState(() => _searchQuery = value.toLowerCase().trim()),
                  style: const TextStyle(color: AppColors.text, fontSize: 14),
                  decoration: InputDecoration(
                    hintText: 'Search installed apps...',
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
                ),
              ),

              const SizedBox(height: 8),

              // 📱 INSTALLED APPS LIST
              filteredApps.isEmpty
                  ? const Padding(
                padding: EdgeInsets.all(24.0),
                child: Center(
                  child: Text(
                    'No apps found',
                    style: TextStyle(color: Colors.grey),
                  ),
                ),
              )
                  : ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: filteredApps.length,
                itemBuilder: (context, index) {
                  final app = filteredApps[index];
                  final isFav = favoritesNotifier.isFavorite(app.packageName);
                  return CheckboxListTile(
                    activeColor: AppColors.primary,
                    checkColor: Colors.black,
                    contentPadding: EdgeInsets.zero,
                    secondary: app.icon != null && app.icon!.isNotEmpty
                        ? ClipRRect(
                      borderRadius: BorderRadius.circular(6),
                      child: ColorFiltered(
                        colorFilter: isGrayscale
                            ? const ColorFilter.matrix(_grayscaleMatrix)
                            : const ColorFilter.mode(
                          Colors.transparent,
                          BlendMode.dst,
                        ),
                        child: Image.memory(
                          app.icon!,
                          width: 32,
                          height: 32,
                          cacheWidth: 64,
                          cacheHeight: 64,
                          fit: BoxFit.cover,
                        ),
                      ),
                    )
                        : null,
                    title: Text(
                      app.name,
                      style: const TextStyle(color: AppColors.text),
                    ),
                    subtitle: Text(
                      app.packageName,
                      style: TextStyle(
                        color: AppColors.text.withValues(alpha: 0.4),
                        fontSize: 11,
                      ),
                    ),
                    value: isFav,
                    onChanged: (_) {
                      favoritesNotifier.toggleFavorite(app.packageName);
                    },
                  );
                },
              ),
            ],
          ),

          if (_searchQuery.isEmpty && availableAlphabet.length > 1)
            Positioned(
              right: 2,
              top: 320,
              bottom: 16,
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                scrollDirection: Axis.horizontal,
                child: AlphabetScrollbar(
                  alphabet: availableAlphabet,
                  onLetterSelected: (letter) {
                    final index = filteredApps.indexWhere(
                          (app) => app.name.toUpperCase().startsWith(letter),
                    );
                    if (index != -1) {
                      final estimatedOffset = 450.0 + (index * 72.0);
                      _scrollController.animateTo(
                        estimatedOffset.clamp(0.0, _scrollController.position.maxScrollExtent),
                        duration: const Duration(milliseconds: 200),
                        curve: Curves.easeInOut,
                      );
                    }
                  },
                ),
              ),
            ),
        ],
      ),
    );
  }
}