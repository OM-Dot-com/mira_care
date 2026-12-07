import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/providers/accessibility_provider.dart';
import '../../core/theme/app_colors.dart';
import '../../services/auth_service.dart';
import '../../widgets/app_scaffold.dart';
import '../../widgets/section_card.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDark = ref.watch(darkModeProvider);
    final textScale = ref.watch(textScaleProvider);
    final notifPrefs = ref.watch(notificationPrefsProvider);

    return AppScaffold(
      bannerText: 'Settings • Preferences & Policies',
      maxContentWidth: 740,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Settings',
            style: TextStyle(
              color: Colors.white,
              fontSize: 32,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Customize display accessibility, notifications, and review Mitra Care policies.',
            style: TextStyle(color: AppColors.cream, fontSize: 16),
          ),
          const SizedBox(height: 22),

          SectionCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Appearance & Accessibility',
                  style: TextStyle(
                    color: AppColors.darkText,
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 12),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text(
                    'Dark Mode',
                    style: TextStyle(
                      color: AppColors.darkText,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  subtitle: const Text(
                    'Switch between light and dark theme',
                    style: TextStyle(color: AppColors.greyText),
                  ),
                  value: isDark,
                  activeThumbColor: AppColors.secondary,
                  onChanged: (val) =>
                      ref.read(darkModeProvider.notifier).toggle(val),
                ),
                const Divider(),
                const SizedBox(height: 8),
                const Text(
                  'Text Size Accessibility',
                  style: TextStyle(
                    color: AppColors.darkText,
                    fontWeight: FontWeight.w700,
                    fontSize: 16,
                  ),
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 10,
                  children: [
                    ChoiceChip(
                      label: const Text('Normal'),
                      selected: textScale == 1.0,
                      selectedColor: AppColors.secondary,
                      backgroundColor: AppColors.cream,
                      labelStyle: const TextStyle(
                        color: AppColors.darkText,
                        fontWeight: FontWeight.bold,
                      ),
                      onSelected: (_) =>
                          ref.read(textScaleProvider.notifier).setScale(1.0),
                    ),
                    ChoiceChip(
                      label: const Text('Large'),
                      selected: textScale == 1.15,
                      selectedColor: AppColors.secondary,
                      backgroundColor: AppColors.cream,
                      labelStyle: const TextStyle(
                        color: AppColors.darkText,
                        fontWeight: FontWeight.bold,
                      ),
                      onSelected: (_) =>
                          ref.read(textScaleProvider.notifier).setScale(1.15),
                    ),
                    ChoiceChip(
                      label: const Text('Extra Large'),
                      selected: textScale == 1.3,
                      selectedColor: AppColors.secondary,
                      backgroundColor: AppColors.cream,
                      labelStyle: const TextStyle(
                        color: AppColors.darkText,
                        fontWeight: FontWeight.bold,
                      ),
                      onSelected: (_) =>
                          ref.read(textScaleProvider.notifier).setScale(1.3),
                    ),
                  ],
                ),
              ],
            ),
          ),

          const SizedBox(height: 18),

          SectionCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Notification Preferences',
                  style: TextStyle(
                    color: AppColors.darkText,
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 12),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text(
                    'Booking Updates',
                    style: TextStyle(
                      color: AppColors.darkText,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  subtitle: const Text(
                    'Confirmations, assignments & cancellations',
                    style: TextStyle(color: AppColors.greyText),
                  ),
                  value: notifPrefs.bookingUpdates,
                  activeThumbColor: AppColors.secondary,
                  onChanged: (v) => ref
                      .read(notificationPrefsProvider.notifier)
                      .updatePrefs(notifPrefs.copyWith(bookingUpdates: v)),
                ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text(
                    'Live Visit Alerts',
                    style: TextStyle(
                      color: AppColors.darkText,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  subtitle: const Text(
                    'On the way, arrived, started & completed',
                    style: TextStyle(color: AppColors.greyText),
                  ),
                  value: notifPrefs.visitStatusAlerts,
                  activeThumbColor: AppColors.secondary,
                  onChanged: (v) => ref
                      .read(notificationPrefsProvider.notifier)
                      .updatePrefs(notifPrefs.copyWith(visitStatusAlerts: v)),
                ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text(
                    'Service Reminders',
                    style: TextStyle(
                      color: AppColors.darkText,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  subtitle: const Text(
                    'Reminders for upcoming scheduled visits',
                    style: TextStyle(color: AppColors.greyText),
                  ),
                  value: notifPrefs.serviceReminders,
                  activeThumbColor: AppColors.secondary,
                  onChanged: (v) => ref
                      .read(notificationPrefsProvider.notifier)
                      .updatePrefs(notifPrefs.copyWith(serviceReminders: v)),
                ),
              ],
            ),
          ),

          const SizedBox(height: 18),

          SectionCard(
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(
                    Icons.lock_reset,
                    color: AppColors.primary,
                  ),
                  title: const Text(
                    'Change Password',
                    style: TextStyle(
                      color: AppColors.darkText,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  trailing: const Icon(Icons.chevron_right, color: AppColors.primary),
                  onTap: () => context.push('/reset-password'),
                ),
                const Divider(),
                ListTile(
                  leading: const Icon(
                    Icons.help_outline,
                    color: AppColors.primary,
                  ),
                  title: const Text(
                    'Help & Support',
                    style: TextStyle(
                      color: AppColors.darkText,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  trailing: const Icon(Icons.chevron_right, color: AppColors.primary),
                  onTap: () => context.push('/support'),
                ),
                const Divider(),
                ListTile(
                  leading: const Icon(Icons.security, color: AppColors.primary),
                  title: const Text(
                    'Safety Guidelines',
                    style: TextStyle(
                      color: AppColors.darkText,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  trailing: const Icon(Icons.chevron_right, color: AppColors.primary),
                  onTap: () => context.push('/safety'),
                ),
                const Divider(),
                ListTile(
                  leading: const Icon(
                    Icons.privacy_tip_outlined,
                    color: AppColors.primary,
                  ),
                  title: const Text(
                    'Privacy Policy',
                    style: TextStyle(
                      color: AppColors.darkText,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  trailing: const Icon(Icons.chevron_right, color: AppColors.primary),
                  onTap: () => context.push('/privacy'),
                ),
                const Divider(),
                ListTile(
                  leading: const Icon(
                    Icons.description_outlined,
                    color: AppColors.primary,
                  ),
                  title: const Text(
                    'Terms & Conditions',
                    style: TextStyle(
                      color: AppColors.darkText,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  trailing: const Icon(Icons.chevron_right, color: AppColors.primary),
                  onTap: () => context.push('/terms'),
                ),
                const Divider(),
                const ListTile(
                  leading: Icon(Icons.info_outline, color: AppColors.primary),
                  title: Text(
                    'About Mitra Care',
                    style: TextStyle(
                      color: AppColors.darkText,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  subtitle: Text(
                    'Mitra Care connects families with admin-verified non-clinical senior companions. Version 1.0.0',
                    style: TextStyle(color: AppColors.greyText),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 20),

          SizedBox(
            width: double.infinity,
            height: 58,
            child: OutlinedButton.icon(
              onPressed: () => ref.read(authServiceProvider).signOut(),
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.error,
                side: const BorderSide(color: AppColors.error, width: 2),
              ),
              icon: const Icon(Icons.logout),
              label: const Text(
                'Sign Out',
                style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
              ),
            ),
          ),

          const SizedBox(height: 30),
        ],
      ),
    );
  }
}
