import 'package:hive/hive.dart';

part 'folder_model.g.dart';

@HiveType(typeId: 1)
class FolderModel {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String name;

  @HiveField(2)
  final List<String> packageNames;

  FolderModel({
    required this.id,
    required this.name,
    required this.packageNames,
  });

  FolderModel copyWith({
    String? name,
    List<String>? packageNames,
  }) {
    return FolderModel(
      id: id,
      name: name ?? this.name,
      packageNames: packageNames ?? this.packageNames,
    );
  }
}