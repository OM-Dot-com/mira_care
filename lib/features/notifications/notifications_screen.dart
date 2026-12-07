import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../core/theme/app_colors.dart';
import '../../services/notification_service.dart';
import '../../widgets/app_scaffold.dart';
import '../../widgets/section_card.dart';

class NotificationsScreen extends ConsumerWidget {
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notificationsAsync = ref.watch(notificationsStreamProvider);
    final unreadCount = ref.watch(unreadNotificationsCountProvider);

    return AppScaffold(
      bannerText: 'Notifications • Mitra Care Updates',
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Expanded(
                child: Text(
                  'Notifications',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 32,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              if (unreadCount > 0)
                ElevatedButton.icon(
                  onPressed: () =>
                      ref.read(notificationServiceProvider).markAllAsRead(),
                  style: ElevatedButton.styleFrom(
                    minimumSize: const Size(0, 44),
                  ),
                  icon: const Icon(Icons.done_all, size: 18),
                  label: const Text('Mark All Read'),
                ),
            ],
          ),
          const SizedBox(height: 8),
          const Text(
            'Real-time updates on bookings, companion assignments, visit status, and account alerts.',
            style: TextStyle(color: AppColors.cream, fontSize: 16),
          ),
          const SizedBox(height: 24),
          notificationsAsync.when(
            loading: () => const SizedBox(
              height: 200,
              child: Center(
                child: CircularProgressIndicator(color: AppColors.secondary),
              ),
            ),
            error: (err, _) => SectionCard(
              child: Column(
                children: [
                  const Icon(
                    Icons.error_outline,
                    color: AppColors.error,
                    size: 40,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Failed to load notifications.\n$err',
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
            data: (notifications) {
              if (notifications.isEmpty) {
                return const SectionCard(
                  child: Column(
                    children: [
                      Icon(
                        Icons.notifications_off_outlined,
                        size: 56,
                        color: AppColors.greyText,
                      ),
                      SizedBox(height: 12),
                      Text(
                        'No notifications yet',
                        style: TextStyle(
                          color: AppColors.darkText,
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      SizedBox(height: 6),
                      Text(
                        'Booking confirmations, visit progress updates, and verification notices will appear here.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: AppColors.greyText,
                          fontSize: 15,
                        ),
                      ),
                    ],
                  ),
                );
              }

              return Column(
                children: notifications.map((notif) {
                  final id = notif['id'] as String?;
                  final title = notif['title'] as String? ?? 'Notification';
                  final body = notif['body'] as String? ?? '';
                  final read = notif['read'] as bool? ?? false;
                  final createdAt = notif['created_at'] != null
                      ? DateFormat(
                          'd MMM, h:mm a',
                        ).format(DateTime.parse(notif['created_at']).toLocal())
                      : '';

                  return Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: InkWell(
                      onTap: !read && id != null
                          ? () => ref
                                .read(notificationServiceProvider)
                                .markAsRead(id)
                          : null,
                      borderRadius: BorderRadius.circular(24),
                      child: SectionCard(
                        backgroundColor: read ? Colors.white : AppColors.cream,
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Icon(
                              read
                                  ? Icons.notifications_none
                                  : Icons.notifications_active,
                              color: read
                                  ? AppColors.greyText
                                  : AppColors.primary,
                              size: 26,
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Expanded(
                                        child: Text(
                                          title,
                                          style: TextStyle(
                                            color: AppColors.darkText,
                                            fontSize: 16,
                                            fontWeight: read
                                                ? FontWeight.w600
                                                : FontWeight.w800,
                                          ),
                                        ),
                                      ),
                                      if (!read)
                                        Container(
                                          width: 10,
                                          height: 10,
                                          decoration: const BoxDecoration(
                                            color: AppColors.secondary,
                                            shape: BoxShape.circle,
                                          ),
                                        ),
                                    ],
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    body,
                                    style: const TextStyle(
                                      color: AppColors.darkText,
                                      fontSize: 15,
                                      height: 1.4,
                                    ),
                                  ),
                                  if (createdAt.isNotEmpty) ...[
                                    const SizedBox(height: 6),
                                    Text(
                                      createdAt,
                                      style: const TextStyle(
                                        color: AppColors.greyText,
                                        fontSize: 12,
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                }).toList(),
              );
            },
          ),
        ],
      ),
    );
  }
}
