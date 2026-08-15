/// The app drawer screen.
library;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/widgets/app_scaffold.dart';
import '../controllers/app_drawer_controller.dart';
import '../widgets/alphabet_scrollbar.dart';
import '../widgets/app_list_tile.dart';
import '../widgets/quick_access_dock.dart';

/// The app drawer screen.
class AppDrawerView extends ConsumerStatefulWidget {
  final PageController? pageController;

  const AppDrawerView({super.key, this.pageController});

  @override
  ConsumerState<AppDrawerView> createState() => _AppDrawerViewState();
}

class _AppDrawerViewState extends ConsumerState<AppDrawerView> {
  final _searchController = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  static const double _itemTileHeight = 64.0;

  @override
  void dispose() {
    _searchController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _scrollToLetter(String letter, List filteredApps) {
    final targetIndex = filteredApps.indexWhere((app) =>
    app.name.isNotEmpty && app.name[0].toUpperCase() == letter);

    if (targetIndex != -1) {
      final double offset = targetIndex * _itemTileHeight;
      final double maxScroll = _scrollController.position.maxScrollExtent;

      _scrollController.animateTo(
        offset.clamp(0.0, maxScroll),
        duration: const Duration(milliseconds: 250),
        curve: Curves.fastOutSlowIn,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final drawerState = ref.watch(appDrawerControllerProvider);
    final controller = ref.read(appDrawerControllerProvider.notifier);

    // Sync TextEditingController if cleared externally or via controller
    if (_searchController.text != drawerState.searchQuery) {
      _searchController.value = TextEditingController.fromValue(
        TextEditingValue(
          text: drawerState.searchQuery,
          selection: TextSelection.collapsed(offset: drawerState.searchQuery.length),
        ),
      ).value;
    }

    final availableLetters = drawerState.filteredApps
        .map((app) => app.name.isNotEmpty ? app.name[0].toUpperCase() : '')
        .where((letter) => letter.contains(RegExp(r'[A-Z0-9]')))
        .toSet()
        .toList()
      ..sort();

    return AppScaffold(
      appBar: AppBar(
        title: const Text('Apps'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppColors.primary),
          onPressed: () {
            if (widget.pageController != null && widget.pageController!.hasClients) {
              widget.pageController!.animateToPage(
                1,
                duration: const Duration(milliseconds: 300),
                curve: Curves.easeInOutCubic,
              );
            } else {
              Navigator.of(context).maybePop();
            }
          },
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh, color: AppColors.primary),
            onPressed: () {
              controller.clearSearch();
              controller.refreshApps();
            },
          ),
        ],
      ),
      body: Column(
        children: [
          // 🔍 Search Bar managed via Controller
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
            child: TextField(
              controller: _searchController,
              onChanged: (val) => controller.search(val),
              style: const TextStyle(color: AppColors.text, fontSize: 14),
              decoration: InputDecoration(
                hintText: 'Search apps...',
                hintStyle: TextStyle(color: AppColors.text.withValues(alpha: 0.35)),
                prefixIcon: Icon(Icons.search, color: AppColors.text.withValues(alpha: 0.4)),
                // ❌ Clear Button calling correct controller.clearSearch() method
                suffixIcon: drawerState.searchQuery.isNotEmpty
                    ? IconButton(
                  icon: Icon(Icons.clear, color: AppColors.text.withValues(alpha: 0.5)),
                  onPressed: () {
                    controller.clearSearch();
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
          const QuickAccessDock(),
          const Divider(height: 1),
          Expanded(
            child: Stack(
              children: [
                _buildBody(drawerState, controller),
                if (!drawerState.isLoading &&
                    drawerState.error == null &&
                    drawerState.searchQuery.isEmpty &&
                    drawerState.filteredApps.isNotEmpty)
                  Positioned(
                    right: 4,
                    top: 0,
                    bottom: 0,
                    child: AlphabetScrollbar(
                      alphabet: availableLetters,
                      onLetterSelected: (letter) => _scrollToLetter(
                        letter,
                        drawerState.filteredApps,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBody(
      AppDrawerState drawerState,
      AppDrawerController controller,
      ) {
    if (drawerState.isLoading) {
      return const Center(
        child: CircularProgressIndicator(color: AppColors.primary),
      );
    }

    if (drawerState.error != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                drawerState.error!,
                style: const TextStyle(color: AppColors.text),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              OutlinedButton(
                onPressed: controller.refreshApps,
                child: const Text('Retry'),
              ),
            ],
          ),
        ),
      );
    }

    if (drawerState.filteredApps.isEmpty) {
      final message = drawerState.searchQuery.isEmpty
          ? 'No apps found'
          : 'No apps matching "${drawerState.searchQuery}"';
      return Center(
        child: Text(
          message,
          style: TextStyle(
            color: AppColors.text.withValues(alpha: 0.5),
            fontSize: 16,
          ),
        ),
      );
    }

    return ListView.separated(
      controller: _scrollController,
      padding: const EdgeInsets.only(right: 32),
      itemCount: drawerState.filteredApps.length,
      separatorBuilder: (_, _) => const Divider(height: 1),
      physics: const AlwaysScrollableScrollPhysics(
        parent: BouncingScrollPhysics(),
      ),
      addAutomaticKeepAlives: false,
      addRepaintBoundaries: true,
      itemBuilder: (context, index) {
        final app = drawerState.filteredApps[index];
        return AppListTile(
          key: ValueKey(app.packageName),
          name: app.name,
          packageName: app.packageName,
          icon: app.icon,
          onTap: () => controller.launchApp(app.packageName),
        );
      },
    );
  }
}