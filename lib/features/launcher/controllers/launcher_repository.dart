library;

import 'package:flutter/foundation.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:installed_apps/app_info.dart';
import 'package:installed_apps/installed_apps.dart';

import '../../../core/services/storage_service.dart';
import '../models/app_hive_model.dart';
import '../models/app_model.dart';

/// Provides access to the device's installed applications.
class LauncherRepository {
  Box<AppHiveModel> get _box => StorageService.appsBox;

  /// Retrieves cached applications safely from Hive.
  List<AppModel> getCachedApps() {
    if (!_box.isOpen) return [];

    final hiveApps = _box.values.toList();
    if (hiveApps.isEmpty) return [];

    final apps = hiveApps.map((e) => e.toModel()).toList();
    apps.sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
    return apps;
  }

  /// Fetches installed apps from the platform and updates local Hive cache.
  Future<List<AppModel>> getInstalledApps() async {
    // 💡 FIX 1: set withIcon: true to fetch actual PNG byte array
    final List<AppInfo> rawApps = await InstalledApps.getInstalledApps(
      excludeSystemApps: false,
      excludeNonLaunchableApps: true,
      withIcon: true,
    );

    final freshApps = await compute(_parseAndSortApps, rawApps);

    await _syncToHive(freshApps);

    return freshApps;
  }

  Future<void> _syncToHive(List<AppModel> freshApps) async {
    if (!_box.isOpen) return;

    final Map<String, AppHiveModel> appMap = {
      for (final app in freshApps)
        app.packageName: AppHiveModel.fromModel(app),
    };

    await _box.clear();
    await _box.putAll(appMap);
  }

  /// Helper function executed inside a background Isolate.
  static List<AppModel> _parseAndSortApps(List<AppInfo> rawApps) {
    final apps = rawApps.map((info) {
      return AppModel(
        name: info.name,
        packageName: info.packageName,
        icon: info.icon,
        isSystemApp: info.isSystemApp,
      );
    }).toList();

    apps.sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
    return apps;
  }

  /// Launches an app by its [packageName].
  Future<void> launchApp(String packageName) async {
    await InstalledApps.startApp(packageName);
  }
}