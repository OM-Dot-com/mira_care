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

    final headingColor = isDark ? Colors.white : AppColors.darkText;
    final subtitleColor = isDark ? const Color(0xFFD0C8D8) : AppColors.greyText;

    return AppScaffold(
      bannerText: 'Settings • Preferences & Policies',
      maxContentWidth: 740,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Settings',
            style: TextStyle(
              color: headingColor,
              fontSize: 30,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'Customize display accessibility, notifications, and review DNM Care policies.',
            style: TextStyle(color: subtitleColor, fontSize: 15, height: 1.4),
          ),
          const SizedBox(height: 16),

          SectionCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Appearance & Accessibility',
                  style: TextStyle(
                    color: headingColor,
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 12),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(
                    'Dark Mode',
                    style: TextStyle(
                      color: headingColor,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  subtitle: Text(
                    'Switch between light and dark theme',
                    style: TextStyle(color: subtitleColor),
                  ),
                  value: isDark,
                  activeThumbColor: AppColors.secondary,
                  onChanged: (val) =>
                      ref.read(darkModeProvider.notifier).toggle(val),
                ),
                Divider(
                  color: isDark ? const Color(0xFF494052) : Colors.grey.shade200,
                ),
                const SizedBox(height: 8),
                Text(
                  'Text Size Accessibility',
                  style: TextStyle(
                    color: headingColor,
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
                      backgroundColor: isDark
                          ? const Color(0xFF332A40)
                          : AppColors.cream,
                      labelStyle: TextStyle(
                        color: textScale == 1.0
                            ? AppColors.darkText
                            : headingColor,
                        fontWeight: FontWeight.bold,
                      ),
                      onSelected: (_) =>
                          ref.read(textScaleProvider.notifier).setScale(1.0),
                    ),
                    ChoiceChip(
                      label: const Text('Large'),
                      selected: textScale == 1.15,
                      selectedColor: AppColors.secondary,
                      backgroundColor: isDark
                          ? const Color(0xFF332A40)
                          : AppColors.cream,
                      labelStyle: TextStyle(
                        color: textScale == 1.15
                            ? AppColors.darkText
                            : headingColor,
                        fontWeight: FontWeight.bold,
                      ),
                      onSelected: (_) =>
                          ref.read(textScaleProvider.notifier).setScale(1.15),
                    ),
                    ChoiceChip(
                      label: const Text('Extra Large'),
                      selected: textScale == 1.3,
                      selectedColor: AppColors.secondary,
                      backgroundColor: isDark
                          ? const Color(0xFF332A40)
                          : AppColors.cream,
                      labelStyle: TextStyle(
                        color: textScale == 1.3
                            ? AppColors.darkText
                            : headingColor,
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

          const SizedBox(height: 16),

          SectionCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Notification Preferences',
                  style: TextStyle(
                    color: headingColor,
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 12),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(
                    'Booking Updates',
                    style: TextStyle(
                      color: headingColor,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  subtitle: Text(
                    'Confirmations, assignments & cancellations',
                    style: TextStyle(color: subtitleColor),
                  ),
                  value: notifPrefs.bookingUpdates,
                  activeThumbColor: AppColors.secondary,
                  onChanged: (v) => ref
                      .read(notificationPrefsProvider.notifier)
                      .updatePrefs(notifPrefs.copyWith(bookingUpdates: v)),
                ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(
                    'Live Visit Alerts',
                    style: TextStyle(
                      color: headingColor,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  subtitle: Text(
                    'On the way, arrived, started & completed',
                    style: TextStyle(color: subtitleColor),
                  ),
                  value: notifPrefs.visitStatusAlerts,
                  activeThumbColor: AppColors.secondary,
                  onChanged: (v) => ref
                      .read(notificationPrefsProvider.notifier)
                      .updatePrefs(notifPrefs.copyWith(visitStatusAlerts: v)),
                ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(
                    'Service Reminders',
                    style: TextStyle(
                      color: headingColor,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  subtitle: Text(
                    'Reminders for upcoming scheduled visits',
                    style: TextStyle(color: subtitleColor),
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

          const SizedBox(height: 16),

          SectionCard(
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(
                    Icons.lock_reset,
                    color: AppColors.secondary,
                  ),
                  title: Text(
                    'Change Password',
                    style: TextStyle(
                      color: headingColor,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  trailing: const Icon(
                    Icons.chevron_right,
                    color: AppColors.secondary,
                  ),
                  onTap: () => context.push('/reset-password'),
                ),
                Divider(
                  color: isDark ? const Color(0xFF494052) : Colors.grey.shade200,
                ),
                ListTile(
                  leading: const Icon(
                    Icons.help_outline,
                    color: AppColors.secondary,
                  ),
                  title: Text(
                    'Help & Support',
                    style: TextStyle(
                      color: headingColor,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  trailing: const Icon(
                    Icons.chevron_right,
                    color: AppColors.secondary,
                  ),
                  onTap: () => context.push('/support'),
                ),
                Divider(
                  color: isDark ? const Color(0xFF494052) : Colors.grey.shade200,
                ),
                ListTile(
                  leading: const Icon(
                    Icons.security,
                    color: AppColors.secondary,
                  ),
                  title: Text(
                    'Safety Guidelines',
                    style: TextStyle(
                      color: headingColor,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  trailing: const Icon(
                    Icons.chevron_right,
                    color: AppColors.secondary,
                  ),
                  onTap: () => context.push('/safety'),
                ),
                Divider(
                  color: isDark ? const Color(0xFF494052) : Colors.grey.shade200,
                ),
                ListTile(
                  leading: const Icon(
                    Icons.privacy_tip_outlined,
                    color: AppColors.secondary,
                  ),
                  title: Text(
                    'Privacy Policy',
                    style: TextStyle(
                      color: headingColor,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  trailing: const Icon(
                    Icons.chevron_right,
                    color: AppColors.secondary,
                  ),
                  onTap: () => context.push('/privacy'),
                ),
                Divider(
                  color: isDark ? const Color(0xFF494052) : Colors.grey.shade200,
                ),
                ListTile(
                  leading: const Icon(
                    Icons.description_outlined,
                    color: AppColors.secondary,
                  ),
                  title: Text(
                    'Terms & Conditions',
                    style: TextStyle(
                      color: headingColor,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  trailing: const Icon(
                    Icons.chevron_right,
                    color: AppColors.secondary,
                  ),
                  onTap: () => context.push('/terms'),
                ),
                Divider(
                  color: isDark ? const Color(0xFF494052) : Colors.grey.shade200,
                ),
                ListTile(
                  leading: const Icon(
                    Icons.info_outline,
                    color: AppColors.secondary,
                  ),
                  title: Text(
                    'About DNM Care',
                    style: TextStyle(
                      color: headingColor,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  subtitle: Text(
                    'DNM Care connects families with admin-verified non-clinical senior companions. Version 1.0.0',
                    style: TextStyle(color: subtitleColor),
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
