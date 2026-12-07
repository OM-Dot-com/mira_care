import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../core/theme/app_colors.dart';
import '../../services/auth_service.dart';
import '../../widgets/app_scaffold.dart';
import '../../widgets/section_card.dart';
import '../../widgets/status_chip.dart';
import '../booking/data/booking_model.dart';
import '../companions/providers/companion_provider.dart';
import 'companion_onboarding_screen.dart';

final companionShiftsProvider = FutureProvider<List<BookingModel>>((ref) async {
  final user = ref.watch(currentUserProvider);
  if (user == null) return [];
  final service = ref.watch(companionAppServiceProvider);
  return service.fetchAssignedShifts();
});

class CompanionHomeScreen extends ConsumerStatefulWidget {
  const CompanionHomeScreen({super.key});

  @override
  ConsumerState<CompanionHomeScreen> createState() =>
      _CompanionHomeScreenState();
}

class _CompanionHomeScreenState extends ConsumerState<CompanionHomeScreen> {
  int _selectedTab =
      0; // 0: Requests & Upcoming, 1: Past & Earnings, 2: Reviews

  Future<void> _refresh() async {
    ref.invalidate(companionDetailsProvider);
    ref.invalidate(companionShiftsProvider);
  }

  int _computeCompletion(Map<String, dynamic>? d, int docCount) {
    if (d == null) return 0;
    int score = 0;
    if ((d['bio'] as String? ?? '').trim().isNotEmpty) score += 25;
    if ((d['city'] as String? ?? '').trim().isNotEmpty) score += 20;
    if ((d['languages'] as List? ?? []).isNotEmpty) score += 15;
    if ((d['skills'] as List? ?? []).isNotEmpty) score += 20;
    if (docCount > 0) score += 20;
    return score;
  }

  Future<void> _respondBooking(String bookingId, bool accept) async {
    try {
      await ref
          .read(companionAppServiceProvider)
          .respondToBooking(bookingId: bookingId, accept: accept);
      ref.invalidate(companionShiftsProvider);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(accept ? 'Booking accepted!' : 'Booking declined.'),
            backgroundColor: accept ? AppColors.success : AppColors.secondary,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(e.toString()),
            backgroundColor: AppColors.error,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(currentUserProvider);
    final profile = ref.watch(userProfileProvider).asData?.value;
    final detailsAsync = ref.watch(companionDetailsProvider);
    final docsCount =
        ref.watch(companionDocumentsProvider).asData?.value.length ?? 0;
    final shiftsAsync = ref.watch(companionShiftsProvider);

    final fullName = (profile?['full_name'] as String? ?? '').trim();

    return AppScaffold(
      bannerText: 'Companion Dashboard • Mitra Care',
      headerAction: IconButton(
        icon: const Icon(Icons.refresh, color: AppColors.darkText),
        tooltip: 'Refresh dashboard',
        onPressed: _refresh,
      ),
      body: detailsAsync.when(
        loading: () => const SizedBox(
          height: 300,
          child: Center(
            child: CircularProgressIndicator(color: AppColors.secondary),
          ),
        ),
        error: (e, _) => SectionCard(child: Text('Error: $e')),
        data: (details) {
          final status =
              details?['verification_status'] as String? ?? 'pending';
          final available = details?['available'] as bool? ?? false;
          final completionPct = _computeCompletion(details, docsCount);

          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Welcome & Verification Banner
              SectionCard(
                backgroundColor: AppColors.cream,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            fullName.isNotEmpty
                                ? 'Hello, $fullName'
                                : 'Companion Dashboard',
                            style: const TextStyle(
                              color: AppColors.darkText,
                              fontSize: 26,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                        StatusChip(status: status),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Profile Completion: $completionPct%',
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.darkText,
                                ),
                              ),
                              const SizedBox(height: 6),
                              ClipRRect(
                                borderRadius: BorderRadius.circular(8),
                                child: LinearProgressIndicator(
                                  value: completionPct / 100.0,
                                  minHeight: 8,
                                  backgroundColor: Colors.white,
                                  valueColor:
                                      const AlwaysStoppedAnimation<Color>(
                                        AppColors.primary,
                                      ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 16),
                        if (status == 'approved' && user != null)
                          Column(
                            children: [
                              Switch(
                                value: available,
                                activeThumbColor: AppColors.success,
                                onChanged: (val) async {
                                  await ref
                                      .read(companionAppServiceProvider)
                                      .toggleOnlineAvailability(user.id, val);
                                  ref.invalidate(companionDetailsProvider);
                                },
                              ),
                              Text(
                                available ? 'Available' : 'Paused',
                                style: const TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    Wrap(
                      spacing: 10,
                      runSpacing: 10,
                      children: [
                        ElevatedButton.icon(
                          onPressed: () => context.go('/companion'),
                          style: ElevatedButton.styleFrom(
                            minimumSize: const Size(0, 46),
                          ),
                          icon: const Icon(Icons.edit_note, size: 18),
                          label: const Text('Profile & Verification'),
                        ),
                        OutlinedButton.icon(
                          onPressed: () =>
                              context.go('/companion/availability'),
                          icon: const Icon(Icons.calendar_month, size: 18),
                          label: const Text('Manage Availability'),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 20),

              if (status != 'approved')
                SectionCard(
                  child: Column(
                    children: [
                      Icon(
                        status == 'rejected'
                            ? Icons.cancel_outlined
                            : Icons.hourglass_top,
                        color: status == 'rejected'
                            ? AppColors.error
                            : AppColors.secondary,
                        size: 56,
                      ),
                      const SizedBox(height: 12),
                      Text(
                        status == 'rejected'
                            ? 'Verification Rejected'
                            : 'Verification Pending Admin Review',
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        'Only companions approved by Mitra Care administrators can receive and manage family visit bookings.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: AppColors.greyText,
                          fontSize: 15,
                        ),
                      ),
                    ],
                  ),
                )
              else
                shiftsAsync.when(
                  loading: () => const SizedBox(
                    height: 240,
                    child: Center(
                      child: CircularProgressIndicator(
                        color: AppColors.secondary,
                      ),
                    ),
                  ),
                  error: (e, _) => SectionCard(child: Text('Error: $e')),
                  data: (shifts) {
                    final now = DateTime.now();
                    final requests = shifts
                        .where(
                          (s) =>
                              s.status == 'assigned' || s.status == 'requested',
                        )
                        .toList();
                    final todays = shifts.where((s) {
                      return s.status != 'cancelled' &&
                          s.startTime.year == now.year &&
                          s.startTime.month == now.month &&
                          s.startTime.day == now.day;
                    }).toList();
                    final upcoming = shifts
                        .where(
                          (s) =>
                              s.status == 'confirmed' ||
                              s.status == 'in_progress' ||
                              s.status == 'assigned',
                        )
                        .toList();
                    final completed = shifts
                        .where((s) => s.status == 'completed')
                        .toList();
                    final double totalEarnings = completed.fold(
                      0,
                      (sum, b) => sum + (b.totalAmount ?? 0),
                    );

                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Quick Stats Row
                        Wrap(
                          spacing: 12,
                          runSpacing: 12,
                          children: [
                            _StatBadge(
                              label: 'Requests',
                              value: requests.length.toString(),
                              color: AppColors.secondary,
                            ),
                            _StatBadge(
                              label: "Today's Visits",
                              value: todays.length.toString(),
                              color: AppColors.success,
                            ),
                            _StatBadge(
                              label: 'Completed',
                              value: completed.length.toString(),
                              color: AppColors.primary,
                            ),
                            _StatBadge(
                              label: 'Visit Value (Demo)',
                              value: '₹${totalEarnings.toStringAsFixed(0)}',
                              color: AppColors.darkText,
                            ),
                          ],
                        ),
                        const SizedBox(height: 20),

                        // Tab Switcher
                        Container(
                          decoration: BoxDecoration(
                            color: AppColors.cream,
                            borderRadius: BorderRadius.circular(28),
                          ),
                          padding: const EdgeInsets.all(4),
                          child: Row(
                            children: [
                              _CompTab(
                                label: 'Active & Upcoming',
                                selected: _selectedTab == 0,
                                onTap: () => setState(() => _selectedTab = 0),
                              ),
                              _CompTab(
                                label: 'Past & Earnings',
                                selected: _selectedTab == 1,
                                onTap: () => setState(() => _selectedTab = 1),
                              ),
                              _CompTab(
                                label: 'My Reviews',
                                selected: _selectedTab == 2,
                                onTap: () => setState(() => _selectedTab = 2),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 18),

                        if (_selectedTab == 0) ...[
                          if (requests.isNotEmpty) ...[
                            const Text(
                              'Booking Requests (Action Required)',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 19,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            const SizedBox(height: 10),
                            ...requests.map(
                              (r) => Padding(
                                padding: const EdgeInsets.only(bottom: 12),
                                child: SectionCard(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.spaceBetween,
                                        children: [
                                          Expanded(
                                            child: Text(
                                              '${r.service} (${r.displayCode})',
                                              style: const TextStyle(
                                                fontSize: 17,
                                                fontWeight: FontWeight.w800,
                                              ),
                                            ),
                                          ),
                                          StatusChip(status: r.status),
                                        ],
                                      ),
                                      const SizedBox(height: 6),
                                      Text(
                                        DateFormat('EEE, d MMM • h:mm a')
                                            .format(r.startTime),
                                      ),
                                      if (r.address != null)
                                        Text(
                                          'Area: ${r.address!}',
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      const SizedBox(height: 12),
                                      Row(
                                        children: [
                                          Expanded(
                                            child: ElevatedButton.icon(
                                              onPressed: () =>
                                                  _respondBooking(r.id, true),
                                              style: ElevatedButton.styleFrom(
                                                backgroundColor:
                                                    AppColors.success,
                                                foregroundColor: Colors.white,
                                                minimumSize: const Size(0, 44),
                                              ),
                                              icon: const Icon(
                                                Icons.check,
                                                size: 18,
                                              ),
                                              label: const Text('Accept'),
                                            ),
                                          ),
                                          const SizedBox(width: 10),
                                          Expanded(
                                            child: OutlinedButton.icon(
                                              onPressed: () =>
                                                  _respondBooking(r.id, false),
                                              style: OutlinedButton.styleFrom(
                                                foregroundColor:
                                                    AppColors.error,
                                                side: const BorderSide(
                                                  color: AppColors.error,
                                                ),
                                              ),
                                              icon: const Icon(
                                                Icons.close,
                                                size: 18,
                                              ),
                                              label: const Text('Decline'),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(height: 12),
                          ],
                          const Text(
                            'Upcoming & Active Visits',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 19,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(height: 10),
                          if (upcoming.isEmpty)
                            const SectionCard(
                              child: Text('No upcoming assigned visits yet.'),
                            )
                          else
                            ...upcoming.map((s) => _ShiftTile(shift: s)),
                        ] else if (_selectedTab == 1) ...[
                          SectionCard(
                            backgroundColor: AppColors.cream,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'Earnings Summary',
                                  style: TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  'Completed Visits: ${completed.length} • Total Booking Value: ₹${totalEarnings.toStringAsFixed(0)}',
                                  style: const TextStyle(
                                    color: AppColors.primary,
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                const Text(
                                  'Note: Live payment & payout disbursement will activate once Razorpay production credentials are configured.',
                                  style: TextStyle(
                                    color: AppColors.greyText,
                                    fontSize: 13,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 14),
                          if (completed.isEmpty)
                            const SectionCard(
                              child: Text('No completed visits yet.'),
                            )
                          else
                            ...completed.map((s) => _ShiftTile(shift: s)),
                        ] else ...[
                          if (user != null)
                            _CompanionReviewsTab(companionId: user.id),
                        ],
                      ],
                    );
                  },
                ),
            ],
          );
        },
      ),
    );
  }
}

class _StatBadge extends StatelessWidget {
  final String label;
  final String value;
  final Color color;

  const _StatBadge({
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(minWidth: 140),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            value,
            style: TextStyle(
              color: color,
              fontSize: 22,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: const TextStyle(
              color: AppColors.greyText,
              fontSize: 13,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

class _CompTab extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _CompTab({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            color: selected ? AppColors.primary : Colors.transparent,
            borderRadius: BorderRadius.circular(24),
          ),
          alignment: Alignment.center,
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: selected ? Colors.white : AppColors.darkText,
              fontSize: 13,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ),
    );
  }
}

class _ShiftTile extends StatelessWidget {
  final BookingModel shift;

  const _ShiftTile({required this.shift});

  @override
  Widget build(BuildContext context) {
    final dateStr = DateFormat('EEE, d MMM • h:mm a').format(shift.startTime);

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        onTap: () => context.go('/companion/shifts/${shift.id}'),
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
                            '${shift.service} (${shift.displayCode})',
                            style: const TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                        StatusChip(status: shift.visitStage ?? shift.status),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      dateStr,
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                    if (shift.address != null)
                      Text(
                        shift.address!,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(color: AppColors.greyText),
                      ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right, color: AppColors.primary),
            ],
          ),
        ),
      ),
    );
  }
}

class _CompanionReviewsTab extends ConsumerWidget {
  final String companionId;

  const _CompanionReviewsTab({required this.companionId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final reviewsAsync = ref.watch(companionReviewsProvider(companionId));
    return reviewsAsync.when(
      loading: () => const Center(
        child: CircularProgressIndicator(color: AppColors.secondary),
      ),
      error: (e, _) => SectionCard(child: Text('Error loading reviews: $e')),
      data: (reviews) {
        if (reviews.isEmpty) {
          return const SectionCard(
            child: Text('No family reviews received yet.'),
          );
        }
        return Column(
          children: reviews.map((r) {
            return Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: SectionCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          r.reviewerName ?? 'Family Member',
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        Row(
                          children: List.generate(
                            5,
                            (i) => Icon(
                              i < r.rating ? Icons.star : Icons.star_border,
                              color: AppColors.secondary,
                              size: 18,
                            ),
                          ),
                        ),
                      ],
                    ),
                    if (r.comment != null && r.comment!.isNotEmpty) ...[
                      const SizedBox(height: 8),
                      Text(r.comment!),
                    ],
                  ],
                ),
              ),
            );
          }).toList(),
        );
      },
    );
  }
}
