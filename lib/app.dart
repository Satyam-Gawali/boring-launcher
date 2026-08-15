library;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'core/constants/app_constants.dart';
import 'core/theme/app_theme.dart';
import 'core/theme/app_typography.dart';
import 'routes/app_router.dart';

class BoringLauncherApp extends ConsumerWidget {
  const BoringLauncherApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currentFont = ref.watch(fontNotifierProvider);
    final currentThemeMode = ref.watch(themeModeNotifierProvider);

    return MaterialApp.router(
      title: AppConstants.appName,
      debugShowCheckedModeBanner: false,

      theme: AppTheme.getLightTheme(currentFont),
      darkTheme: AppTheme.getDarkTheme(currentFont),
      themeMode: currentThemeMode,

      routerConfig: AppRouter.router,
    );
  }
}