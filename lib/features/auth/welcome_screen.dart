import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/constants/strings.dart';
import '../../core/theme/app_colors.dart';
import '../../widgets/app_scaffold.dart';
import '../../widgets/custom_button.dart';
import '../../widgets/section_card.dart';

class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      bannerText: AppStrings.bannerLaunching,
      showNavigation: false,
      maxContentWidth: 920,
      body: LayoutBuilder(
        builder: (context, constraints) {
          final isWide = constraints.maxWidth >= 760;

          final heroColumn = Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: AppColors.secondary.withValues(alpha: 0.18),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Text(
                  'NON-CLINICAL SENIOR CARE',
                  style: TextStyle(
                    color: AppColors.secondary,
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.8,
                  ),
                ),
              ),
              const SizedBox(height: 20),
              const Text.rich(
                TextSpan(
                  children: [
                    TextSpan(
                      text: 'Someone stays\n',
                      style: TextStyle(color: Colors.white),
                    ),
                    TextSpan(
                      text: 'with them.',
                      style: TextStyle(color: AppColors.secondary),
                    ),
                  ],
                ),
                style: TextStyle(
                  fontSize: 44,
                  fontWeight: FontWeight.w800,
                  height: 1.12,
                ),
              ),
              const SizedBox(height: 18),
              const Text(
                'Connect your elderly parents and loved ones with admin-verified '
                'companions for hospital visits, home companionship, social outings, '
                'daily errands, and technology assistance.',
                style: TextStyle(
                  color: AppColors.cream,
                  fontSize: 17,
                  height: 1.6,
                ),
              ),
              const SizedBox(height: 24),
              const _FeatureBullet(
                icon: Icons.verified_user,
                text: AppStrings.trustPolice,
              ),
              const _FeatureBullet(
                icon: Icons.notifications_active_outlined,
                text: AppStrings.trustLiveUpdates,
              ),
              const _FeatureBullet(
                icon: Icons.receipt_long_outlined,
                text: AppStrings.trustPayLater,
              ),
            ],
          );

          final actionCard = SectionCard(
            backgroundColor: Colors.white,
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Get Started',
                  style: TextStyle(
                    color: AppColors.darkText,
                    fontSize: 24,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Sign in as a family member, companion, or administrator, or create a new account.',
                  style: TextStyle(
                    color: AppColors.greyText,
                    fontSize: 15,
                    height: 1.45,
                  ),
                ),
                const SizedBox(height: 24),
                CustomButton(
                  text: 'Log In to Your Account',
                  icon: Icons.arrow_forward,
                  onPressed: () => context.go('/login'),
                ),
                const SizedBox(height: 14),
                SizedBox(
                  width: double.infinity,
                  height: 60,
                  child: OutlinedButton.icon(
                    onPressed: () => context.go('/register'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.primary,
                      side: const BorderSide(
                        color: AppColors.primary,
                        width: 2,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(35),
                      ),
                    ),
                    icon: const Icon(Icons.person_add_outlined),
                    label: const Text(
                      'Create New Account',
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: AppColors.cream,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: const Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(
                        Icons.info_outline,
                        color: AppColors.primary,
                        size: 20,
                      ),
                      SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          AppStrings.nonClinicalNote,
                          style: TextStyle(
                            color: AppColors.darkText,
                            fontSize: 13,
                            height: 1.45,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                Wrap(
                  spacing: 12,
                  children: [
                    TextButton(
                      onPressed: () => context.push('/safety'),
                      child: const Text('Safety Guidelines'),
                    ),
                    TextButton(
                      onPressed: () => context.push('/privacy'),
                      child: const Text('Privacy Policy'),
                    ),
                    TextButton(
                      onPressed: () => context.push('/terms'),
                      child: const Text('Terms'),
                    ),
                  ],
                ),
              ],
            ),
          );

          if (isWide) {
            return Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(flex: 6, child: heroColumn),
                const SizedBox(width: 32),
                Expanded(flex: 5, child: actionCard),
              ],
            );
          }

          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [heroColumn, const SizedBox(height: 28), actionCard],
          );
        },
      ),
    );
  }
}

class _FeatureBullet extends StatelessWidget {
  final IconData icon;
  final String text;

  const _FeatureBullet({required this.icon, required this.text});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          Icon(icon, color: AppColors.secondary, size: 22),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
