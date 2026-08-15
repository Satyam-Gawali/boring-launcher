/// Controller for the App Drawer feature.
///
/// Manages the list of installed applications and provides
/// search/filter functionality via Riverpod.
library;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../launcher/controllers/launcher_repository.dart';
import '../../launcher/models/app_model.dart';

// ── State ──────────────────────────────────────────────────────

/// Immutable state for the app drawer.
class AppDrawerState {
  /// Creates an [AppDrawerState].
  const AppDrawerState({
    this.allApps = const [],
    this.filteredApps = const [],
    this.searchQuery = '',
    this.isLoading = false,
    this.error,
  });

  /// Complete list of installed apps (unfiltered).
  final List<AppModel> allApps;

  /// Apps matching the current [searchQuery].
  final List<AppModel> filteredApps;

  /// Current search text.
  final String searchQuery;

  /// Whether apps are currently being loaded.
  final bool isLoading;

  /// Optional error message.
  final String? error;

  /// Creates a copy with the given fields replaced.
  AppDrawerState copyWith({
    List<AppModel>? allApps,
    List<AppModel>? filteredApps,
    String? searchQuery,
    bool? isLoading,
    String? error,
  }) {
    return AppDrawerState(
      allApps: allApps ?? this.allApps,
      filteredApps: filteredApps ?? this.filteredApps,
      searchQuery: searchQuery ?? this.searchQuery,
      isLoading: isLoading ?? this.isLoading,
      error: error,
    );
  }
}

// ── Notifier ───────────────────────────────────────────────────

/// Manages app drawer state: loading, searching, and launching.
class AppDrawerController extends Notifier<AppDrawerState>
    with WidgetsBindingObserver {
  late final LauncherRepository _repository;

  @override
  AppDrawerState build() {
    _repository = ref.read(launcherRepositoryProvider);

    // Register lifecycle listener
    WidgetsBinding.instance.addObserver(this);
    ref.onDispose(() => WidgetsBinding.instance.removeObserver(this));

    // Schedule initial load strictly AFTER the first frame is rendered
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadApps();
    });

    return const AppDrawerState(isLoading: true);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // Only refresh if explicitly needed and list was empty
    if (state == AppLifecycleState.resumed && this.state.allApps.isEmpty) {
      _loadApps();
    }
  }

  /// Loads apps using a 2-step caching pattern:
  /// 1. Instantly load local Hive cache (0ms delay).
  /// 2. Fetch fresh app list from Android Native channel in background and sync Hive.
  Future<void> _loadApps({bool forceRefresh = false}) async {
    if (!forceRefresh) {
      final cachedApps = _repository.getCachedApps();
      if (cachedApps.isNotEmpty) {
        state = state.copyWith(
          allApps: cachedApps,
          filteredApps: state.searchQuery.isEmpty
              ? cachedApps
              : _filter(cachedApps, state.searchQuery),
          isLoading: false,
        );
      }
    } else {
      state = state.copyWith(isLoading: true, error: null);
    }

    try {
      final freshApps = await _repository.getInstalledApps();

      state = state.copyWith(
        allApps: freshApps,
        filteredApps: state.searchQuery.isEmpty
            ? freshApps
            : _filter(freshApps, state.searchQuery),
        isLoading: false,
      );
    } catch (e) {
      // Show error only if Hive cache was empty as well
      if (state.allApps.isEmpty) {
        state = state.copyWith(
          isLoading: false,
          error: 'Failed to load apps: $e',
        );
      }
    }
  }

  /// Explicitly re-scans installed apps from device.
  Future<void> refreshApps() async {
    await _loadApps(forceRefresh: true);
  }

  /// Helper method for efficient filtering.
  List<AppModel> _filter(List<AppModel> source, String query) {
    final trimmed = query.trim().toLowerCase();
    if (trimmed.isEmpty) return source;
    return source.where((app) {
      final nameMatches = app.name.toLowerCase().contains(trimmed);
      final packageMatches = app.packageName.toLowerCase().contains(trimmed);
      return nameMatches || packageMatches;
    }).toList();
  }

  /// Filters the app list by [query].
  void search(String query) {
    final trimmed = query.trim().toLowerCase();
    state = state.copyWith(
      searchQuery: query,
      filteredApps: _filter(state.allApps, trimmed),
    );
  }

  /// Clears the search query and restores full app list.
  void clearSearch() {
    state = state.copyWith(
      searchQuery: '',
      filteredApps: state.allApps,
    );
  }

  /// Launches an app.
  Future<void> launchApp(String packageName) async {
    await _repository.launchApp(packageName);
  }
}

// ── Providers ──────────────────────────────────────────────────

/// Provides a singleton [LauncherRepository].
final launcherRepositoryProvider = Provider<LauncherRepository>((ref) {
  return LauncherRepository();
});

/// Provides the [AppDrawerController] and its state.
final appDrawerControllerProvider =
NotifierProvider<AppDrawerController, AppDrawerState>(
  AppDrawerController.new,
);