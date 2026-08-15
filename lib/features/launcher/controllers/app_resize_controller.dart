// lib/features/launcher/controllers/app_resize_controller.dart
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:launcher/features/home/models/grid_span.dart';
import 'package:launcher/features/launcher/controllers/launcher_layout_controller.dart';
import 'package:launcher/features/launcher/models/app_layout_settings.dart';
import 'package:launcher/features/launcher/models/app_position.dart';

final resizeModeProvider = StateProvider<String?>((ref) => null);

class AppResizeController {
  final Ref ref;

  AppResizeController(this.ref);

  GridSpan getSpan(String packageName) {
    final layout = ref.read(launcherLayoutProvider).getLayout(packageName);
    return layout?.span ?? GridSpan.oneByOne;
  }

  double getIconScale(String packageName) {
    final layout = ref.read(launcherLayoutProvider).getLayout(packageName);
    return layout?.iconScale ?? 1.0;
  }

  AppGridPosition? getGridPosition(String packageName) {
    final layout = ref.read(launcherLayoutProvider).getLayout(packageName);
    return layout?.gridPosition;
  }

  void updateGridPosition(String packageName, AppGridPosition position) {
    final notifier = ref.read(launcherLayoutProvider.notifier);
    notifier.updateGridPosition(packageName, position);
  }

  void updateSpan(String packageName, GridSpan newSpan) {
    final notifier = ref.read(launcherLayoutProvider.notifier);
    notifier.updateSpan(packageName, newSpan);
  }

  void updateIconScale(String packageName, double scale) {
    final notifier = ref.read(launcherLayoutProvider.notifier);
    notifier.updateIconScale(packageName, scale);
  }

  void startResizing(String packageName) {
    ref.read(resizeModeProvider.notifier).state = packageName;
  }

  void exitResizing() {
    ref.read(resizeModeProvider.notifier).state = null;
  }

  bool isResizing(String packageName) {
    return ref.read(resizeModeProvider) == packageName;
  }

  AppLayoutSettings? getLayout(String packageName) {
    return ref.read(launcherLayoutProvider).getLayout(packageName);
  }

  void resetLayout(String packageName) {
    final notifier = ref.read(launcherLayoutProvider.notifier);
    notifier.resetLayout(packageName);
  }

  void initializeDefaultLayout(String packageName) {
    final notifier = ref.read(launcherLayoutProvider.notifier);
    notifier.setDefaultLayout(packageName);
  }
}

final appResizeControllerProvider = Provider<AppResizeController>((ref) {
  return AppResizeController(ref);
});