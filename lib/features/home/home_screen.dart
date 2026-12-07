import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../core/constants/strings.dart';
import '../../core/theme/app_colors.dart';
import '../../services/auth_service.dart';
import '../../services/notification_service.dart';
import '../../widgets/app_scaffold.dart';
import '../../widgets/section_card.dart';
import '../../widgets/service_card.dart';
import '../../widgets/status_chip.dart';
import '../booking/data/booking_model.dart';
import '../booking/providers/booking_provider.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profileAsync = ref.watch(userProfileProvider);
    final bookingsAsync = ref.watch(myBookingsProvider);
    final servicesAsync = ref.watch(servicesProvider);
    final notificationsAsync = ref.watch(notificationsStreamProvider);

    final profile = profileAsync.asData?.value;
    final fullName = (profile?['full_name'] as String? ?? '').trim();
    final phone = (profile?['phone'] as String? ?? '').trim();
    final isProfileIncomplete = fullName.isEmpty || phone.isEmpty;

    return AppScaffold(
      bannerText: AppStrings.bannerLaunching,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Welcome & Quick Book Hero
          SectionCard(
            backgroundColor: AppColors.cream,
            padding: const EdgeInsets.all(24),
            child: LayoutBuilder(
              builder: (context, constraints) {
                final isWide = constraints.maxWidth >= 640;
                final welcomeInfo = Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      fullName.isNotEmpty
                          ? 'Welcome back, $fullName'
                          : 'Welcome to Mitra Care',
                      style: const TextStyle(
                        color: AppColors.darkText,
                        fontSize: 28,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Book admin-verified, non-clinical companions for hospital visits, home companionship, social outings, daily errands, and tech help.',
                      style: TextStyle(
                        color: AppColors.greyText,
                        fontSize: 16,
                        height: 1.5,
                      ),
                    ),
                    if (isProfileIncomplete) ...[
                      const SizedBox(height: 14),
                      InkWell(
                        onTap: () => context.go('/profile-setup'),
                        borderRadius: BorderRadius.circular(14),
                        child: Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: AppColors.secondary.withValues(alpha: 0.25),
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: const Row(
                            children: [
                              Icon(
                                Icons.info_outline,
                                color: AppColors.darkText,
                              ),
                              SizedBox(width: 10),
                              Expanded(
                                child: Text(
                                  'Complete your profile (name & phone) for faster booking.',
                                  style: TextStyle(
                                    color: AppColors.darkText,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                              Icon(
                                Icons.chevron_right,
                                color: AppColors.darkText,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ],
                );

                final quickActions = Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    ElevatedButton.icon(
                      onPressed: () => context.go('/book'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        foregroundColor: Colors.white,
                        minimumSize: const Size(0, 60),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(30),
                        ),
                      ),
                      icon: const Icon(Icons.add_circle_outline),
                      label: const Text(
                        'Quick Book Companion',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                    OutlinedButton.icon(
                      onPressed: () => context.go('/companions'),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.primary,
                        side: const BorderSide(
                          color: AppColors.primary,
                          width: 1.5,
                        ),
                        minimumSize: const Size(0, 52),
                      ),
                      icon: const Icon(Icons.verified_user_outlined),
                      label: const Text(
                        'Browse Verified Companions',
                        style: TextStyle(fontWeight: FontWeight.w700),
                      ),
                    ),
                  ],
                );

                if (isWide) {
                  return Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Expanded(flex: 3, child: welcomeInfo),
                      const SizedBox(width: 24),
                      Expanded(flex: 2, child: quickActions),
                    ],
                  );
                }

                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    welcomeInfo,
                    const SizedBox(height: 20),
                    quickActions,
                  ],
                );
              },
            ),
          ),

          const SizedBox(height: 24),

          // Active & Upcoming & Previous Visits Summary
          bookingsAsync.when(
            loading: () => const SectionCard(
              child: Center(
                child: Padding(
                  padding: EdgeInsets.all(24),
                  child: CircularProgressIndicator(color: AppColors.primary),
                ),
              ),
            ),
            error: (err, _) => SectionCard(
              child: Row(
                children: [
                  const Icon(Icons.error_outline, color: AppColors.error),
                  const SizedBox(width: 12),
                  Expanded(child: Text('Could not load bookings: $err')),
                  TextButton(
                    onPressed: () => ref.invalidate(myBookingsProvider),
                    child: const Text('Retry'),
                  ),
                ],
              ),
            ),
            data: (bookings) {
              final active = bookings
                  .where((b) => b.status == 'in_progress')
                  .toList();
              final upcoming = bookings
                  .where(
                    (b) =>
                        b.status == 'requested' ||
                        b.status == 'confirmed' ||
                        b.status == 'assigned',
                  )
                  .toList();
              final previous = bookings
                  .where(
                    (b) => b.status == 'completed' || b.status == 'cancelled',
                  )
                  .toList();

              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (active.isNotEmpty) ...[
                    const _SectionHeader(
                      title: 'Active Visits Now',
                      actionLabel: 'View All',
                      route: '/bookings',
                    ),
                    const SizedBox(height: 12),
                    ...active
                        .take(2)
                        .map((b) => _BookingSummaryTile(booking: b)),
                    const SizedBox(height: 20),
                  ],
                  _SectionHeader(
                    title: 'Upcoming Bookings (${upcoming.length})',
                    actionLabel: 'All Bookings',
                    route: '/bookings',
                  ),
                  const SizedBox(height: 12),
                  if (upcoming.isEmpty)
                    SectionCard(
                      child: Row(
                        children: [
                          const Icon(
                            Icons.event_available,
                            color: AppColors.primary,
                            size: 32,
                          ),
                          const SizedBox(width: 14),
                          const Expanded(
                            child: Text(
                              'No upcoming visits scheduled yet. Tap Quick Book Companion to schedule a visit.',
                              style: TextStyle(
                                color: AppColors.greyText,
                                fontSize: 15,
                              ),
                            ),
                          ),
                        ],
                      ),
                    )
                  else
                    ...upcoming
                        .take(3)
                        .map((b) => _BookingSummaryTile(booking: b)),
                  if (previous.isNotEmpty) ...[
                    const SizedBox(height: 20),
                    _SectionHeader(
                      title: 'Previous Visits (${previous.length})',
                      actionLabel: 'History',
                      route: '/bookings',
                    ),
                    const SizedBox(height: 12),
                    ...previous
                        .take(2)
                        .map((b) => _BookingSummaryTile(booking: b)),
                  ],
                ],
              );
            },
          ),

          const SizedBox(height: 28),

          // Services Section
          const _SectionHeader(
            title: 'Non-Clinical Services',
            actionLabel: 'See All Services',
            route: '/services',
          ),
          const SizedBox(height: 12),
          servicesAsync.when(
            loading: () => const Center(
              child: CircularProgressIndicator(color: AppColors.secondary),
            ),
            error: (e, _) =>
                SectionCard(child: Text('Unable to load services: $e')),
            data: (services) {
              return LayoutBuilder(
                builder: (context, constraints) {
                  final columns = constraints.maxWidth >= 820
                      ? 3
                      : (constraints.maxWidth >= 560 ? 2 : 1);
                  const spacing = 14.0;
                  final itemWidth =
                      (constraints.maxWidth - spacing * (columns - 1)) /
                      columns;

                  return Wrap(
                    spacing: spacing,
                    runSpacing: spacing,
                    children: services.map((s) {
                      return SizedBox(
                        width: itemWidth,
                        child: ServiceCard(
                          service: s,
                          onBook: () => context.go('/book?serviceId=${s.id}'),
                        ),
                      );
                    }).toList(),
                  );
                },
              );
            },
          ),

          const SizedBox(height: 24),

          // Non-clinical disclaimer card
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.cream,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: AppColors.secondary, width: 1.5),
            ),
            child: const Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  Icons.health_and_safety_outlined,
                  color: AppColors.primary,
                  size: 26,
                ),
                SizedBox(width: 12),
                Expanded(
                  child: Text(
                    AppStrings.nonClinicalNote,
                    style: TextStyle(
                      color: AppColors.darkText,
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      height: 1.45,
                    ),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 24),

          // Notifications & Support Row
          LayoutBuilder(
            builder: (context, constraints) {
              final isWide = constraints.maxWidth >= 700;
              final notifCard = SectionCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Recent Notifications',
                          style: TextStyle(
                            color: AppColors.darkText,
                            fontSize: 18,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        TextButton(
                          onPressed: () => context.go('/notifications'),
                          child: const Text('View All'),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    notificationsAsync.when(
                      loading: () => const Text('Loading updates...'),
                      error: (_, _) =>
                          const Text('Could not load notifications.'),
                      data: (items) {
                        if (items.isEmpty) {
                          return const Text(
                            'No notifications yet. Booking confirmations and visit updates appear here.',
                            style: TextStyle(color: AppColors.greyText),
                          );
                        }
                        return Column(
                          children: items.take(3).map((n) {
                            return ListTile(
                              contentPadding: EdgeInsets.zero,
                              leading: Icon(
                                n['read'] == true
                                    ? Icons.notifications_none
                                    : Icons.notifications_active,
                                color: AppColors.primary,
                              ),
                              title: Text(
                                n['title'] as String? ?? 'Update',
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 14,
                                ),
                              ),
                              subtitle: Text(
                                n['body'] as String? ?? '',
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              ),
                            );
                          }).toList(),
                        );
                      },
                    ),
                  ],
                ),
              );

              final supportCard = SectionCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Support & Safety',
                      style: TextStyle(
                        color: AppColors.darkText,
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Questions about bookings, verification, or safety guidelines? Reach our support desk or manage senior profiles.',
                      style: TextStyle(
                        color: AppColors.greyText,
                        fontSize: 14,
                        height: 1.45,
                      ),
                    ),
                    const SizedBox(height: 14),
                    Wrap(
                      spacing: 10,
                      runSpacing: 10,
                      children: [
                        ElevatedButton.icon(
                          onPressed: () => context.go('/support'),
                          style: ElevatedButton.styleFrom(
                            minimumSize: const Size(0, 48),
                          ),
                          icon: const Icon(Icons.support_agent, size: 18),
                          label: const Text('Help & Support'),
                        ),
                        OutlinedButton.icon(
                          onPressed: () => context.go('/safety'),
                          icon: const Icon(
                            Icons.verified_user_outlined,
                            size: 18,
                          ),
                          label: const Text('Safety Guidelines'),
                        ),
                        OutlinedButton.icon(
                          onPressed: () => context.go('/profile'),
                          icon: const Icon(Icons.elderly_outlined, size: 18),
                          label: const Text('Senior Profiles'),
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
                    Expanded(child: notifCard),
                    const SizedBox(width: 16),
                    Expanded(child: supportCard),
                  ],
                );
              }
              return Column(
                children: [notifCard, const SizedBox(height: 16), supportCard],
              );
            },
          ),
        ],
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String title;
  final String actionLabel;
  final String route;

  const _SectionHeader({
    required this.title,
    required this.actionLabel,
    required this.route,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: Text(
            title,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 22,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
        TextButton(
          onPressed: () => context.go(route),
          child: Text(
            actionLabel,
            style: const TextStyle(
              color: AppColors.secondary,
              fontWeight: FontWeight.bold,
              fontSize: 15,
            ),
          ),
        ),
      ],
    );
  }
}

class _BookingSummaryTile extends StatelessWidget {
  final BookingModel booking;

  const _BookingSummaryTile({required this.booking});

  @override
  Widget build(BuildContext context) {
    final dateStr = DateFormat('EEE, d MMM • h:mm a').format(booking.startTime);

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        onTap: () => context.go('/bookings/${booking.id}'),
        borderRadius: BorderRadius.circular(24),
        child: SectionCard(
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            booking.service,
                            style: const TextStyle(
                              color: AppColors.darkText,
                              fontSize: 17,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                        StatusChip(status: booking.status),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      '${booking.displayCode} • $dateStr',
                      style: const TextStyle(
                        color: AppColors.greyText,
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    if (booking.seniorName != null &&
                        booking.seniorName!.isNotEmpty) ...[
                      const SizedBox(height: 4),
                      Text(
                        'Senior: ${booking.seniorName}',
                        style: const TextStyle(
                          color: AppColors.primary,
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(width: 8),
              const Icon(Icons.chevron_right, color: AppColors.primary),
            ],
          ),
        ),
      ),
    );
  }
}
