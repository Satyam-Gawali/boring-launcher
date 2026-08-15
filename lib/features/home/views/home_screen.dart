// lib/features/home/screens/home_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:launcher/features/launcher/controllers/app_resize_controller.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/widgets/app_scaffold.dart';
import '../../app_drawer/controllers/app_drawer_controller.dart';
import '../../app_drawer/views/app_drawer_view.dart';
import '../../app_drawer/widgets/quick_access_dock.dart';
import '../../launcher/controllers/favorites_controller.dart';
import '../../folders/views/folders_view.dart';
import '../widgets/header_clock.dart';
import '../widgets/pinned_apps_section.dart';

/// Modern Minimal Home Screen with 3-Page Side-by-Side Flow (Folders | Home | Drawer)
class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  late final PageController _pageController;

  @override
  void initState() {
    super.initState();
    _pageController = PageController(initialPage: 1);
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // 🌟 Check if any app is in resize mode using the new resizeModeProvider
    final resizeModePackage = ref.watch(resizeModeProvider);
    final isAnyAppResizing = resizeModePackage != null;

    return PopScope(
      canPop: false,
      child: AppScaffold(
        body: PageView(
          controller: _pageController,
          physics: isAnyAppResizing
              ? const NeverScrollableScrollPhysics()
              : const BouncingScrollPhysics(),
          children: [
            // Page 0: Left Folders Page
            FoldersView(pageController: _pageController),

            // Page 1: Main Home Screen
            _buildMainHome(context, ref),

            // Page 2: Right App Drawer
            AppDrawerView(pageController: _pageController),
          ],
        ),
      ),
    );
  }

  /// Main Home Layout Structure
  Widget _buildMainHome(BuildContext context, WidgetRef ref) {
    final favoritePackages = ref.watch(favoritesProvider);
    final drawerState = ref.watch(appDrawerControllerProvider);
    final drawerController = ref.read(appDrawerControllerProvider.notifier);

    final appMap = {
      for (final app in drawerState.allApps) app.packageName: app,
    };

    final pinnedApps = favoritePackages
        .where((pkg) => appMap.containsKey(pkg))
        .map((pkg) => appMap[pkg]!)
        .toList();

    return Column(
      children: [
        Expanded(
          child: SafeArea(
            child: Column(
              children: [
                // Header with Clock & Settings
                Padding(
                  padding: const EdgeInsets.fromLTRB(24, 16, 24, 8),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      const Expanded(
                        child: HeaderClock(),
                      ),
                      const SizedBox(width: 16),
                      _buildSettingsButton(context),
                    ],
                  ),
                ),

                const SizedBox(height: 12),

                // Pinned Apps Section (Integrated with Grid/Layout Engine & BaseAppIcon)
                Expanded(
                  child: PinnedAppsSection(
                    pinnedApps: pinnedApps,
                    isLoading: drawerState.isLoading,
                    onAppTap: (packageName) =>
                        drawerController.launchApp(packageName),
                  ),
                ),
              ],
            ),
          ),
        ),

        // Bottom Section - Clean & Minimal Dock Area
        Container(
          padding: const EdgeInsets.only(bottom: 24),
          decoration: BoxDecoration(
            border: Border(
              top: BorderSide(
                color: Colors.white.withValues(alpha: 0.05),
                width: 0.5,
              ),
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const SizedBox(height: 16),

              // Quick Access Dock
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 20),
                child: QuickAccessDock(),
              ),

              const SizedBox(height: 16),

              // Nav/Page Indicator Dots
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  _buildPageIndicatorDot(0),
                  const SizedBox(width: 6),
                  _buildPageIndicatorDot(1, isCurrent: true),
                  const SizedBox(width: 6),
                  _buildPageIndicatorDot(2),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }

  /// Page Indicator Dot Widget
  Widget _buildPageIndicatorDot(int targetPage, {bool isCurrent = false}) {
    return GestureDetector(
      onTap: () {
        _pageController.animateToPage(
          targetPage,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeInOutCubic,
        );
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        width: isCurrent ? 20 : 6,
        height: 6,
        decoration: BoxDecoration(
          color: isCurrent
              ? AppColors.primary
              : Colors.white.withValues(alpha: 0.2),
          borderRadius: BorderRadius.circular(3),
        ),
      ),
    );
  }

  Widget _buildSettingsButton(BuildContext context) {
    return Container(
      width: 44,
      height: 44,
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.06),
        shape: BoxShape.circle,
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.1),
          width: 1,
        ),
      ),
      child: IconButton(
        icon: const Icon(
          Icons.settings_outlined,
          color: AppColors.primary,
          size: 22,
        ),
        padding: EdgeInsets.zero,
        splashRadius: 22,
        onPressed: () => context.push('/settings'),
      ),
    );
  }
}