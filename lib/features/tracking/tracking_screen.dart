import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/app_colors.dart';
import '../../widgets/app_scaffold.dart';
import '../../widgets/section_card.dart';
import '../../widgets/status_chip.dart';
import '../booking/providers/booking_provider.dart';

/// Non-invasive visit status tracking screen showing real status milestones
/// without fake GPS tracking.
class TrackingScreen extends ConsumerWidget {
  const TrackingScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final bookingsAsync = ref.watch(myBookingsProvider);

    return AppScaffold(
      bannerText: 'Visit Status Tracking • Mitra Care',
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Active Visit Tracking',
            style: TextStyle(
              color: Colors.white,
              fontSize: 32,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Monitor real-time visit milestones posted by your assigned companion.',
            style: TextStyle(color: AppColors.cream, fontSize: 16),
          ),
          const SizedBox(height: 24),
          bookingsAsync.when(
            loading: () => const Center(
              child: CircularProgressIndicator(color: AppColors.secondary),
            ),
            error: (e, _) => SectionCard(child: Text('Error: $e')),
            data: (bookings) {
              final active = bookings
                  .where(
                    (b) =>
                        b.status == 'confirmed' ||
                        b.status == 'assigned' ||
                        b.status == 'in_progress',
                  )
                  .toList();

              if (active.isEmpty) {
                return SectionCard(
                  child: Column(
                    children: [
                      const Icon(
                        Icons.track_changes_outlined,
                        size: 56,
                        color: AppColors.greyText,
                      ),
                      const SizedBox(height: 12),
                      const Text(
                        'No active visits to track right now',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 14),
                      ElevatedButton(
                        onPressed: () => context.go('/bookings'),
                        child: const Text('View All Bookings'),
                      ),
                    ],
                  ),
                );
              }

              return Column(
                children: active.map((b) {
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: SectionCard(
                      child: ListTile(
                        contentPadding: EdgeInsets.zero,
                        title: Text(
                          '${b.service} (${b.displayCode})',
                          style: const TextStyle(fontWeight: FontWeight.w800),
                        ),
                        subtitle: Text(
                          'Stage: ${(b.visitStage ?? b.status).replaceAll('_', ' ')}',
                        ),
                        trailing: StatusChip(status: b.visitStage ?? b.status),
                        onTap: () => context.go('/bookings/${b.id}'),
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
