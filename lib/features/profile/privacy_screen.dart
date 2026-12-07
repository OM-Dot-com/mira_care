import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/app_colors.dart';
import '../../widgets/app_scaffold.dart';
import '../../widgets/section_card.dart';

class PrivacyScreen extends StatelessWidget {
  const PrivacyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      bannerText: 'Privacy Policy • Mitra Care',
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
            'Privacy Policy',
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
              'At Mitra Care, we respect your privacy and protect personal data for elderly care and family companionship.\n\n'
              '1. Information We Collect: Account registration details, phone numbers, addresses, and visit notes required for safe senior companionship.\n\n'
              '2. Data Security: All sensitive documents (ID proof, police verification) are stored securely in encrypted private buckets with strict Row Level Security (RLS).\n\n'
              '3. Third-Party Sharing: We do not sell personal data. Information is shared only with verified assigned companions for scheduled visits.',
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
