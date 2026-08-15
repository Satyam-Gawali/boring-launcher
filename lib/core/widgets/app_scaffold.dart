/// A reusable scaffold that enforces the app's visual language.
library;

import 'package:flutter/material.dart';

import '../constants/app_colors.dart';

/// Wraps [Scaffold] with the shared AMOLED background.
class AppScaffold extends StatelessWidget {
  /// Creates an [AppScaffold].
  const AppScaffold({
    required this.body,
    this.appBar,
    super.key,
  });

  /// The primary content of the scaffold.
  final Widget body;

  /// Optional app bar.
  final PreferredSizeWidget? appBar;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: appBar,
      body: body,
    );
  }
}
