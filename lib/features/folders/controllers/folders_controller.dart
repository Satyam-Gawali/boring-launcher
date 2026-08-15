import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:launcher/features/folders/models/folder_model.dart';
import 'package:launcher/core/services/storage_service.dart';

class FoldersNotifier extends StateNotifier<List<FolderModel>> {
  FoldersNotifier() : super([]) {
    _loadFolders();
  }

  void _loadFolders() {
    final box = StorageService.foldersBox;
    if (box.isEmpty) {
      final defaultFolders = [
        FolderModel(id: '1', name: 'Social & Chat', packageNames: []),
        FolderModel(id: '2', name: 'Utilities & Tools', packageNames: []),
        FolderModel(id: '3', name: 'Games', packageNames: []),
      ];
      for (var folder in defaultFolders) {
        box.put(folder.id, folder);
      }
      state = defaultFolders;
    } else {
      state = box.values.toList();
    }
  }

  void createFolder(String name) {
    if (name.trim().isEmpty) return;
    final newFolder = FolderModel(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      name: name.trim(),
      packageNames: [],
    );

    StorageService.foldersBox.put(newFolder.id, newFolder);
    state = [...state, newFolder];
  }

  void createFolderWithApps(String folderName, String firstPackage, String secondPackage) {
    final newFolder = FolderModel(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      name: folderName.isEmpty ? 'New Folder' : folderName.trim(),
      packageNames: [firstPackage, secondPackage],
    );

    StorageService.foldersBox.put(newFolder.id, newFolder);
    state = [...state, newFolder];
  }

  void addAppToFolder(String folderId, String packageName) {
    state = [
      for (final folder in state)
        if (folder.id == folderId)
          if (!folder.packageNames.contains(packageName))
            _updatedAndSaved(folder.copyWith(packageNames: [...folder.packageNames, packageName]))
          else
            folder
        else
          folder
    ];
  }

  void removeAppFromFolder(String folderId, String packageName) {
    state = [
      for (final folder in state)
        if (folder.id == folderId)
          _updatedAndSaved(folder.copyWith(
            packageNames: folder.packageNames.where((pkg) => pkg != packageName).toList(),
          ))
        else
          folder
    ];
  }

  void deleteFolder(String id) {
    StorageService.foldersBox.delete(id);
    state = state.where((folder) => folder.id != id).toList();
  }

  FolderModel _updatedAndSaved(FolderModel folder) {
    StorageService.foldersBox.put(folder.id, folder);
    return folder;
  }
}

final foldersProvider = StateNotifierProvider<FoldersNotifier, List<FolderModel>>(
      (ref) => FoldersNotifier(),
);