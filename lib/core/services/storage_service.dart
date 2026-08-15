import 'package:flutter/foundation.dart';
import 'package:hive_flutter/hive_flutter.dart';

import '../constants/app_constants.dart';
import '../../features/launcher/models/app_hive_model.dart';
import '../../features/folders/models/folder_model.dart';

class StorageService {
  StorageService._();

  static const String installedAppsBoxName = 'installed_apps';
  static const String favoritesBoxName = 'favorite_apps';
  static const String foldersBoxName = 'folders_box';
  static const String _fontKey = 'selected_font_family';

  /// Initialize Hive, register adapters, and open required boxes.
  static Future<void> init() async {
    await Hive.initFlutter();

    // 1. Register Adapters FIRST before opening typed boxes
    if (!Hive.isAdapterRegistered(0)) {
      Hive.registerAdapter(AppHiveModelAdapter());
    }
    if (!Hive.isAdapterRegistered(1)) {
      Hive.registerAdapter(FolderModelAdapter());
    }

    // 2. Open all required boxes concurrently
    await Future.wait([
      Hive.openBox<dynamic>(AppConstants.settingsBox),
      Hive.openBox<AppHiveModel>(installedAppsBoxName),
      Hive.openBox<String>(favoritesBoxName),
      Hive.openBox<FolderModel>(foldersBoxName),
    ]);

    debugPrint('StorageService: All boxes initialized successfully');
  }

  // Safe getters pointing directly to opened Hive instances
  static Box<dynamic> get settingsBox => Hive.box<dynamic>(AppConstants.settingsBox);
  static Box<AppHiveModel> get appsBox => Hive.box<AppHiveModel>(installedAppsBoxName);
  static Box<String> get favoritesBox => Hive.box<String>(favoritesBoxName);
  static Box<FolderModel> get foldersBox => Hive.box<FolderModel>(foldersBoxName);

  // ==========================================
  // THEME / FONT PERSISTENCE HELPERS
  // ==========================================

  static Future<void> saveFontFamily(String fontFamily) async {
    await settingsBox.put(_fontKey, fontFamily);
  }

  static String getSavedFontFamily({String defaultFont = 'Playfair Display'}) {
    return settingsBox.get(_fontKey, defaultValue: defaultFont) as String;
  }
}