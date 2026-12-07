import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/app_colors.dart';
import '../../widgets/app_scaffold.dart';
import '../../widgets/section_card.dart';

class SafetyScreen extends StatelessWidget {
  const SafetyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      bannerText: 'Safety & Trust • Mitra Care',
      headerAction: IconButton(
        icon: const Icon(Icons.close, color: AppColors.darkText),
        onPressed: () {
          if (context.canPop()) {
            context.pop();
          } else {
            context.go('/');
          }
        },
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Safety & Trust',
            style: TextStyle(
              color: Colors.white,
              fontSize: 32,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'How we ensure trust, verification, and peace of mind for your family.',
            style: TextStyle(color: AppColors.cream, fontSize: 16),
          ),
          const SizedBox(height: 24),

          SectionCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: const [
                Text(
                  '1. Rigorous Police Verification',
                  style: TextStyle(
                    color: AppColors.primary,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: 6),
                Text(
                  'Every companion undergoes thorough identity checks, police record verification, and reference validation before being approved to visit seniors.',
                  style: TextStyle(
                    color: AppColors.darkText,
                    fontSize: 15,
                    height: 1.5,
                  ),
                ),
                SizedBox(height: 20),
                Text(
                  '2. Non-Clinical Scope',
                  style: TextStyle(
                    color: AppColors.primary,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: 6),
                Text(
                  'Companions provide companionship, conversation, hospital visit accompaniment, and technology assistance. We do NOT provide cooking, housekeeping, clinical nursing, or emergency medical care.',
                  style: TextStyle(
                    color: AppColors.darkText,
                    fontSize: 15,
                    height: 1.5,
                  ),
                ),
                SizedBox(height: 20),
                Text(
                  '3. Emergency Note',
                  style: TextStyle(
                    color: AppColors.error,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: 6),
                Text(
                  'In case of a medical emergency during a visit, companions immediately alert family members and local emergency ambulance services.',
                  style: TextStyle(
                    color: AppColors.darkText,
                    fontSize: 15,
                    height: 1.5,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
