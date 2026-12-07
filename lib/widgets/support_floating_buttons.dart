import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../core/theme/app_colors.dart';

class SupportFloatingButtons extends StatelessWidget {
  const SupportFloatingButtons({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12, right: 12),
      child: FloatingActionButton.extended(
        heroTag: 'supportFab',
        onPressed: () => context.go('/support'),
        backgroundColor: AppColors.secondary,
        foregroundColor: AppColors.darkText,
        icon: const Icon(Icons.support_agent),
        label: const Text(
          'Help & Support',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
    );
  }
}
