/// Centralized GoRouter configuration.
library;

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../features/home/views/home_screen.dart';
import '../features/settings/views/settings_screen.dart';

/// Route path constants.
class RoutePaths {
  RoutePaths._();

  static const String splash = '/';
  static const String home = '/home';
  static const String appDrawer = '/app-drawer';
  static const String settings = '/settings';
}

/// Provides the application [GoRouter] instance.
class AppRouter {
  AppRouter._();

  static final GoRouter router = GoRouter(
    initialLocation: RoutePaths.splash,
    debugLogDiagnostics: true,
    routes: <RouteBase>[
      GoRoute(
        path: RoutePaths.splash,
        redirect: (BuildContext context, GoRouterState state) =>
        RoutePaths.home,
      ),
      GoRoute(
        path: RoutePaths.home,
        builder: (BuildContext context, GoRouterState state) =>
        const HomeScreen(),
      ),
      GoRoute(
        path: RoutePaths.settings,
        builder: (BuildContext context, GoRouterState state) =>
        const SettingsScreen(),
      ),
    ],
  );
}