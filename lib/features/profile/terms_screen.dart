import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/app_colors.dart';
import '../../widgets/app_scaffold.dart';
import '../../widgets/section_card.dart';

class TermsScreen extends StatelessWidget {
  const TermsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      bannerText: 'Terms of Service • Mitra Care',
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
        children: const [
          Text(
            'Terms of Service',
            style: TextStyle(
              color: Colors.white,
              fontSize: 32,
              fontWeight: FontWeight.w800,
            ),
          ),
          SizedBox(height: 8),
          Text(
            'Last updated: December 2026',
            style: TextStyle(color: AppColors.cream, fontSize: 15),
          ),
          SizedBox(height: 24),
          SectionCard(
            child: Text(
              'Welcome to Mitra Care. By booking non-clinical senior companions through our mobile app or web platform, you agree to these terms.\n\n'
              '1. Scope of Service: Mitra Care provides verified, non-clinical companions for hospital visits, daily errands, home companionship, and outings. We do not provide cooking, housekeeping, clinical nursing, or emergency medical care.\n\n'
              '2. Family Responsibilities: Families must provide accurate visit addresses and clear instructions. Payment is confirmed after plan confirmation.\n\n'
              '3. Companion Verification: All companions undergo police verification and reference checks.',
              style: TextStyle(
                color: AppColors.darkText,
                fontSize: 16,
                height: 1.6,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
