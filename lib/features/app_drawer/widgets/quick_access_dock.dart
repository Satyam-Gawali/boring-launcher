import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/constants/app_colors.dart';
import '../utils/quick_app_launcher.dart';

class QuickAccessDock extends ConsumerWidget {
  const QuickAccessDock({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          _buildItem(
            ref,
            icon: Icons.phone_outlined,
            label: 'Phone',
            type: QuickAppType.phone,
          ),
          _buildItem(
            ref,
            icon: Icons.message_outlined,
            label: 'Messages',
            type: QuickAppType.messages,
          ),
          _buildItem(
            ref,
            icon: Icons.camera_alt_outlined,
            label: 'Camera',
            type: QuickAppType.camera,
          ),
          _buildItem(
            ref,
            icon: Icons.calculate_outlined,
            label: 'Calc',
            type: QuickAppType.calculator,
          ),
        ],
      ),
    );
  }

  Widget _buildItem(
      WidgetRef ref, {
        required IconData icon,
        required String label,
        required QuickAppType type,
      }) {
    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: () {
        HapticFeedback.lightImpact();
        QuickAppLauncher.launch(ref, type);
      },
      child: Padding(
        padding: const EdgeInsets.all(8.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: AppColors.primary, size: 24),
            const SizedBox(height: 4),
            Text(
              label,
              style: const TextStyle(
                color: AppColors.text,
                fontSize: 11,
              ),
            ),
          ],
        ),
      ),
    );
  }
}