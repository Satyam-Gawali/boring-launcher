import 'dart:typed_data';
import 'package:hive/hive.dart';

import 'app_model.dart';

part 'app_hive_model.g.dart';

@HiveType(typeId: 0)
class AppHiveModel extends HiveObject {
  AppHiveModel({
    required this.name,
    required this.packageName,
    this.icon,
    this.isSystemApp = false,
  });

  @HiveField(0)
  final String name;

  @HiveField(1)
  final String packageName;

  @HiveField(2)
  final Uint8List? icon;

  @HiveField(3)
  final bool isSystemApp;

  /// AppModel -> AppHiveModel
  factory AppHiveModel.fromModel(AppModel model) {
    return AppHiveModel(
      name: model.name,
      packageName: model.packageName,
      icon: model.icon,
      isSystemApp: model.isSystemApp,
    );
  }

  /// AppHiveModel -> AppModel
  AppModel toModel() {
    return AppModel(
      name: name,
      packageName: packageName,
      icon: icon,
      isSystemApp: isSystemApp,
    );
  }
}