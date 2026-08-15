import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive/hive.dart';
import 'package:launcher/core/services/storage_service.dart';

/// Manages pinned/favorite app package names stored in Hive.
class FavoritesNotifier extends Notifier<List<String>> {
  Box<String>? _box;

  // 🚀 Pinned apps limit to keep the home screen clean and minimal
  static const int maxPinnedApps = 12;

  @override
  List<String> build() {
    if (Hive.isBoxOpen(StorageService.favoritesBoxName)) {
      _box = Hive.box<String>(StorageService.favoritesBoxName);
      return _box!.values.toList();
    }
    return [];
  }

  Future<Box<String>> _getBox() async {
    if (_box != null && _box!.isOpen) return _box!;
    _box = await Hive.openBox<String>(StorageService.favoritesBoxName);
    return _box!;
  }

  /// Toggles whether a package name is pinned.
  /// Returns true if toggled successfully, false if limit reached.
  Future<bool> toggleFavorite(String packageName) async {
    final box = await _getBox();
    final existingKey = box.keys.firstWhere(
          (k) => box.get(k) == packageName,
      orElse: () => null,
    );

    if (existingKey != null) {
      // Already pinned, so remove it
      await box.delete(existingKey);
      state = box.values.toList();
      return true;
    } else {
      // 🚀 Limit check: Prevent adding if max limit is reached
      if (state.length >= maxPinnedApps) {
        return false;
      }
      await box.add(packageName);
      state = box.values.toList();
      return true;
    }
  }

  /// 🚀 Smooth & Exact Reorder without index shifts
  Future<void> reorder(int oldIndex, int newIndex) async {
    if (oldIndex == newIndex) return;

    final currentList = List<String>.from(state);
    if (oldIndex < 0 ||
        oldIndex >= currentList.length ||
        newIndex < 0 ||
        newIndex >= currentList.length) {
      return;
    }

    final item = currentList.removeAt(oldIndex);
    currentList.insert(newIndex, item);

    state = currentList; // ⚡ Instant UI update

    final box = await _getBox();
    await box.clear();
    await box.addAll(currentList);
  }

  /// Returns whether a package name is pinned.
  bool isFavorite(String packageName) => state.contains(packageName);
}

/// Provider for pinned app package names.
final favoritesProvider =
NotifierProvider<FavoritesNotifier, List<String>>(FavoritesNotifier.new);